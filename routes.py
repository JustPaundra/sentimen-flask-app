# routes.py
from __future__ import annotations
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Dict, Optional
import io, json, hashlib
from time import perf_counter

import pandas as pd
import numpy as np
from flask import render_template, request, redirect, url_for, flash, send_file, session, jsonify, abort
from flask_login import login_required, current_user

from preprocess import load_csv_flex, normalize_columns, html_preview, normalizer, clean_series, finalize_dataframe
from models import ModelService  # pastikan ModelService kamu sudah support NB/SVM sesuai implementasi
# === DB LOG: import model tambahan ===
from db_models import db, Dataset, PreprocessResult, ModelsRegistry, TrainRun, TestRun
from werkzeug.utils import secure_filename

import re

LABEL_ORDER = ["positif", "negatif", "netral"]

def _sort_weeks_unique(weeks):
    # METHOD: _sort_weeks_unique — sort dan uniq daftar kode minggu (numeric-aware)
    # FIX FutureWarning: pastikan masuk sebagai ndarray/Series terlebih dahulu
    arr = pd.Series(list(weeks))
    def key(w):
        m = re.search(r'(\d+)', str(w))
        return int(m.group(1)) if m else 10**9
    return sorted(pd.unique(arr), key=key)

def build_weekly_counts(df: pd.DataFrame, week_col="weeks", label_col="label"):
    # METHOD: build_weekly_counts — agregasi hitungan per minggu untuk setiap label
    if df is None or df.empty or not {week_col, label_col}.issubset(df.columns):
        return {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}

    tmp = df[[week_col, label_col]].copy()
    tmp[label_col] = tmp[label_col].astype(str).str.lower()

    pv = (tmp.groupby([week_col, label_col]).size()
              .unstack(fill_value=0)
              .reindex(columns=LABEL_ORDER, fill_value=0))

    weeks = _sort_weeks_unique(pv.index.tolist())
    pv = pv.reindex(index=weeks, fill_value=0)

    return {
        'weeks': list(pv.index),
        'positif': pv['positif'].astype(int).tolist() if 'positif' in pv else [0]*len(weeks),
        'negatif': pv['negatif'].astype(int).tolist() if 'negatif' in pv else [0]*len(weeks),
        'netral' : pv['netral' ].astype(int).tolist() if 'netral'  in pv else [0]*len(weeks),
    }

# ====== TAMBAHAN: helper deteksi bulan dari "weeks" + agregasi bulanan ======
MONTH_ALIASES = {
    "agustus": "Agustus", "aug": "Agustus", "august": "Agustus", "08": "Agustus",
    "september": "September", "sep": "September", "09": "September"
}

def infer_month_from_weeks(v) -> str | None:
    # METHOD: infer_month_from_weeks — deteksi bulan dari string 'weeks' jika berisi nama/angka bulan
    s = str(v or "").lower()
    for key, mon in MONTH_ALIASES.items():
        if key in s:
            return mon
    m = re.search(r'20\d{2}[-/_ ]?(0[89])', s)
    if m:
        return "Agustus" if m.group(1) == "08" else "September"
    return None

# >>> PATCH: fallback bila weeks hanya "week1..week4" tanpa penanda bulan
def infer_month_by_cycle(df: pd.DataFrame, week_col="weeks") -> Optional[pd.Series]:
    # METHOD: infer_month_by_cycle — fallback deteksi bulan jika hanya ada pola week1..week4
    """
    Fallback: anggap urutan baris adalah urutan waktu.
    Setiap kali 'week1' muncul, mulai siklus (bulan) berikutnya.
      - Siklus 1 -> 'Agustus'
      - Siklus 2 -> 'September'
      - Sisanya -> 'Bulan-{n}'
    """
    if week_col not in df.columns:
        return None
    s = df[week_col].astype(str).str.lower().str.strip()
    if not s.str.match(r'^week[1-4]$').all():
        return None
    starts = (s == "week1").astype(int).cumsum()
    name_map = {1: "Agustus", 2: "September"}
    return starts.map(lambda k: name_map.get(int(k), f"Bulan-{int(k)}"))

def build_monthly_counts(df: pd.DataFrame, month_col="month", label_col="label"):
    # METHOD: build_monthly_counts — agregasi hitungan per bulan
    if df is None or df.empty:
        return {'months': [], 'positif': [], 'negatif': [], 'netral': []}
    if month_col not in df.columns or label_col not in df.columns:
        return {'months': [], 'positif': [], 'negatif': [], 'netral': []}

    tmp = df[[month_col, label_col]].copy()
    tmp[label_col] = tmp[label_col].astype(str).str.lower()

    month_order = ["Agustus", "September"]
    pv = (tmp.groupby([month_col, label_col]).size()
              .unstack(fill_value=0)
              .reindex(columns=LABEL_ORDER, fill_value=0))

    idx = [m for m in month_order if m in pv.index] + [m for m in pv.index if m not in month_order]
    pv = pv.reindex(index=idx, fill_value=0)

    return {
        'months': list(pv.index),
        'positif': pv['positif'].astype(int).tolist() if 'positif' in pv else [0]*len(pv),
        'negatif': pv['negatif'].astype(int).tolist() if 'negatif' in pv else [0]*len(pv),
        'netral' : pv['netral' ].astype(int).tolist() if 'netral'  in pv else [0]*len(pv),
    }

# ====== TAMBAHAN: per-minggu DIPISAH per-bulan ======
def build_weekly_by_month(df: pd.DataFrame):
    # METHOD: build_weekly_by_month — bagi data per bulan lalu panggil build_weekly_counts per bulan
    """
    Kembalikan dict: { 'Agustus': {...weekly_counts...}, 'September': {...}, ... }
    """
    if df is None or df.empty or not {"weeks","label"}.issubset(df.columns):
        return {}
    # pastikan ada kolom month (infer normal; kalau gagal pakai fallback siklus)
    if "month" not in df.columns and "weeks" in df.columns:
        df = df.copy()
        month1 = df["weeks"].apply(infer_month_from_weeks)
        if month1.isna().any():
            month2 = infer_month_by_cycle(df, "weeks")
            if month2 is not None:
                month1 = month1.fillna(month2)
        df["month"] = month1

    if "month" not in df.columns:
        return {}

    out = {}
    for mon, dsub in df.groupby("month"):
        out[mon] = build_weekly_counts(dsub, week_col="weeks", label_col="label")
    return out

class Config:
    BASE_DIR    = Path(__file__).resolve().parent
    UPLOAD_DIR  = BASE_DIR / "uploads"
    MODELS_DIR  = BASE_DIR / "models"
    OUTPUTS_DIR = BASE_DIR / "outputs"
    SECRET_KEY  = "dev-secret-key-change-this"
    ALLOWED_EXT = {".csv"}

PREPROC_VERSION = "v1"
PIPE_VERSION    = "pre-v1"
ALGO_DEFAULT    = "nb"

def preprocess_cache_path(checksum: str) -> Path:
    # METHOD: preprocess_cache_path — path untuk file preprocessed berdasarkan checksum
    return Config.OUTPUTS_DIR / f"pre_{PREPROC_VERSION}_{checksum}.xlsx"

def ensure_dirs():
    # METHOD: ensure_dirs — buat direktori uploads/models/outputs jika belum ada
    for d in (Config.UPLOAD_DIR, Config.MODELS_DIR, Config.OUTPUTS_DIR):
        d.mkdir(parents=True, exist_ok=True)

def allowed_file(filename: str) -> bool:
    # METHOD: allowed_file — cek ekstensi file yang diizinkan untuk upload
    return Path(filename).suffix.lower() in Config.ALLOWED_EXT

def _canonical_bytes_for_hash(df: pd.DataFrame) -> bytes:
    # METHOD: _canonical_bytes_for_hash — canonicalize subset kolom ke bytes sebelum hashing
    cols = []
    if "weeks" in df.columns:
        cols.append("weeks")
    cols += ["teks", "label"]
    sub = df[cols].astype(str)
    buf = io.StringIO()
    sub.to_csv(buf, index=False)
    return buf.getvalue().encode("utf-8")

def _sha256_bytes(b: bytes) -> str:
    # METHOD: _sha256_bytes — ambil sha256 hex digest dari bytes
    return hashlib.sha256(b).hexdigest()

def _save_upload_temp(f, tmp_dir: Path) -> Path:
    # METHOD: _save_upload_temp — simpan file upload sementara ke tmp dir
    tmp_dir.mkdir(parents=True, exist_ok=True)
    ts = datetime.now().strftime('%Y%m%d_%H%M%S')
    path = tmp_dir / f"{ts}_{secure_filename(f.filename)}"
    f.save(path)
    return path

def _xlsx_preview(path: Path, max_rows: int = 20):
    # METHOD: _xlsx_preview — baca sebagian file excel untuk preview
    try:
      df = pd.read_excel(path, nrows=max_rows)
      cols = [c for c in ["weeks", "month", "teks", "clean", "label"] if c in df.columns]
      df = df[cols]
      return df.to_dict(orient="records")
    except Exception:
      return []

def _unique_dest_path(user_dir: Path, original_name: str) -> Path:
    # METHOD: _unique_dest_path — buat nama file unik menggunakan timestamp untuk penyimpanan final
    user_dir.mkdir(parents=True, exist_ok=True)
    ts = datetime.now().strftime('%Y%m%d_%H%M%S')
    return user_dir / f"{ts}_{secure_filename(original_name)}"

def _selected_algo() -> str:
    # METHOD: _selected_algo — ambil pilihan algoritma dari form/args/session (default nb)
    algo = (request.form.get("algo")
            or request.args.get("algo")
            or session.get("last_algo")
            or ALGO_DEFAULT).lower()
    return "svm" if algo == "svm" else "nb"

def _make_model_service(algo: str):
    # METHOD: _make_model_service — factory ModelService prekonfigurasi untuk 'svm' atau 'nb'
    if algo == "svm":
        return ModelService(
            model_path=Config.MODELS_DIR / "svm_model.pkl",
            algo="svm",
            max_features=20000,
            ngram_range=(1, 2),
            svm_params={"epochs": 8, "lr": 0.1, "reg": 1e-4},
        )
    else:
        return ModelService(
            model_path=Config.MODELS_DIR / "nb_model.pkl",
            algo="nb",
            max_features=20000,
            ngram_range=(1, 2),
            alpha=1.0,
        )

def _get_algo():
    # METHOD: _get_algo — ambil param algo dari request (args/form)
    return (
        request.args.get("algo")
        or request.form.get("algo")
        or ALGO_DEFAULT
    ).lower()

def resolve_active_dataset():
    # METHOD: resolve_active_dataset — resolve dataset aktif berdasarkan args/form/session/user
    ds_id = (
        request.args.get("ds_id", type=int)
        or request.form.get("ds_id", type=int)
        or session.get("last_uploaded_ds_id")
    )
    if ds_id:
        ds = Dataset.query.get(ds_id)
        if ds and (ds.user_id == current_user.id or getattr(current_user, "role", "user") == "admin"):
            return ds
    return (Dataset.query
            .filter_by(user_id=current_user.id, kind="train")
            .order_by(Dataset.created_at.desc())
            .first())

# === ADD: helper ambil/ingat ds_id aktif dari args/form/session ===
def _get_active_ds_id() -> Optional[int]:
    # METHOD: _get_active_ds_id — helper: ambil dan simpan active ds_id ke session
    ds_id = (
        request.args.get("ds_id", type=int)
        or request.form.get("ds_id", type=int)
        or session.get("active_ds_id")
    )
    if ds_id:
        session["active_ds_id"] = ds_id
        session.modified = True
    return ds_id

# ========== SESSION STATE MANAGEMENT ==========

def save_upload_state(ds_id: int, ds_name: str, n_rows: int, n_cols: int, preview_data: list):
    """Simpan state upload dataset ke session"""
    session["upload_state"] = {
        "ds_id": ds_id,
        "ds_name": ds_name,
        "n_rows": n_rows,
        "n_cols": n_cols,
        "preview_data": preview_data[:10],  # simpan max 10 rows
        "timestamp": datetime.now().isoformat()
    }
    session.modified = True

def get_upload_state() -> Optional[dict]:
    """Ambil state upload dataset dari session"""
    return session.get("upload_state")

def save_preprocess_state(preproc_id: int, preview_rows: list, elapsed: float, n_rows: int):
    """Simpan state preprocessing ke session"""
    session["preprocess_state"] = {
        "preproc_id": preproc_id,
        "preview_rows": preview_rows[:20],  # simpan max 20 rows
        "elapsed": elapsed,
        "n_rows": n_rows,
        "timestamp": datetime.now().isoformat()
    }
    session.modified = True

def get_preprocess_state() -> Optional[dict]:
    """Ambil state preprocessing dari session"""
    return session.get("preprocess_state")

def save_train_state(algo: str, metrics: dict, conf_rows: list, rows_preview: list):
    """Simpan state training ke session"""
    session_key = f"train_state_{algo}"
    session[session_key] = {
        "algo": algo,
        "metrics": metrics,
        "conf_rows": conf_rows,
        "rows_preview": rows_preview[:50],  # simpan max 50 rows
        "timestamp": datetime.now().isoformat()
    }
    session.modified = True

def get_train_state(algo: str) -> Optional[dict]:
    """Ambil state training dari session untuk algoritma tertentu"""
    return session.get(f"train_state_{algo}")

def save_test_state(preview_html: str, n_rows: int, dist: dict):
    """Simpan state testing ke session"""
    session["test_state"] = {
        "preview_html": preview_html,
        "n_rows": n_rows,
        "dist": dist,
        "timestamp": datetime.now().isoformat()
    }
    session.modified = True

def get_test_state() -> Optional[dict]:
    """Ambil state testing dari session"""
    return session.get("test_state")

def clear_session_state():
    """Hapus semua state dari session (untuk reset project)"""
    keys_to_clear = [
        "upload_state", "preprocess_state", "test_state",
        "train_state_svm", "train_state_nb",
        "last_uploaded_ds_id", "last_preproc_id", "active_ds_id", "last_algo"
    ]
    for key in keys_to_clear:
        session.pop(key, None)
    session.modified = True

def check_prerequisite_dataset() -> bool:
    """Check apakah ada dataset yang sudah di-upload"""
    upload_state = get_upload_state()
    if upload_state:
        ds_id = upload_state.get("ds_id")
        if ds_id:
            ds = Dataset.query.get(ds_id)
            return ds is not None and (ds.user_id == current_user.id or getattr(current_user, "role", "user") == "admin")
    
    # Fallback: cek dari database
    ds = resolve_active_dataset()
    return ds is not None

def check_prerequisite_preprocess() -> bool:
    """Check apakah preprocessing sudah dijalankan"""
    preprocess_state = get_preprocess_state()
    if preprocess_state:
        return True
    
    # Fallback: cek dari database
    preproc_id = session.get("last_preproc_id")
    if preproc_id:
        pr = PreprocessResult.query.get(preproc_id)
        return pr is not None
    
    return False

def check_prerequisite_models() -> tuple[bool, list]:
    """Check apakah kedua model (SVM & NB) sudah di-train"""
    svc_svm = _make_model_service("svm")
    svc_nb = _make_model_service("nb")
    
    svm_exists = svc_svm.model_path.exists()
    nb_exists = svc_nb.model_path.exists()
    
    missing = []
    if not svm_exists:
        missing.append("SVM")
    if not nb_exists:
        missing.append("Naive Bayes")
    
    return (svm_exists and nb_exists), missing

# ---------- State untuk Dashboard ----------
@dataclass
class AppState:
    n_train: int = 0
    n_test:  int = 0
    train_counts: Dict[str, int] = field(default_factory=lambda: {"positif": 0, "negatif": 0, "netral": 0})
    test_counts:  Dict[str, int] = field(default_factory=lambda: {"positif": 0, "negatif": 0, "netral": 0})
    test_counts_svm: Dict[str, int] = field(default_factory=lambda: {"positif": 0, "negatif": 0, "netral": 0})
    test_counts_nb: Dict[str, int] = field(default_factory=lambda: {"positif": 0, "negatif": 0, "netral": 0})
    last_train_acc: Optional[float] = None
    last_train_report: Optional[str] = None
    last_preprocessed_path: Optional[str] = None
    last_test_path: Optional[str] = None
    last_train_val_path: Optional[str] = None
    last_preprocess_duration_ms: Optional[int] = None
    last_preprocess_used_cache: bool = False

    weekly: Dict[str, Dict[str, list]] = field(
        default_factory=lambda: {
            "train": {'weeks': [], 'positif': [], 'negatif': [], 'netral': []},
            "test" : {'weeks': [], 'positif': [], 'negatif': [], 'netral': []},
            "train_month": {'months': [], 'positif': [], 'negatif': [], 'netral': []},
            "test_month" : {'months': [], 'positif': [], 'negatif': [], 'netral': []},
            # ====== TAMBAHAN: per-minggu dipisah per-bulan ======
            "train_month_weeks": {},   # { 'Agustus': {weeks, positif, ...}, 'September': {...} }
            "test_month_weeks" : {},
        }
    )

    def set_train(self, counts: Dict[str, int], total: int, path: str):
        for k in self.train_counts.keys():
            self.train_counts[k] = int(counts.get(k, 0))
        self.n_train = int(total)
        self.last_preprocessed_path = path

    def set_test(self, counts: Dict[str, int], total: int, path: str):
        for k in self.test_counts.keys():
            self.test_counts[k] = int(counts.get(k, 0))
        self.n_test = int(total)
        self.last_test_path = path

    def set_test_svm(self, counts: Dict[str, int]):
        for k in self.test_counts_svm.keys():
            self.test_counts_svm[k] = int(counts.get(k, 0))

    def set_test_nb(self, counts: Dict[str, int]):
        for k in self.test_counts_nb.keys():
            self.test_counts_nb[k] = int(counts.get(k, 0))

    def set_weekly_train(self, d: Dict[str, list]):
        self.weekly["train"] = d or {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}

    def set_weekly_test(self, d: Dict[str, list]):
        self.weekly["test"] = d or {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}

    def set_monthly_train(self, d: Dict[str, list]):
        self.weekly["train_month"] = d or {'months': [], 'positif': [], 'negatif': [], 'netral': []}

    def set_monthly_test(self, d: Dict[str, list]):
        self.weekly["test_month"] = d or {'months': [], 'positif': [], 'negatif': [], 'netral': []}

    # ====== TAMBAHAN: setter per-minggu dipisah per-bulan ======
    def set_month_weeks_train(self, d: Dict[str, Dict[str, list]]):
        self.weekly["train_month_weeks"] = d or {}

    def set_month_weeks_test(self, d: Dict[str, Dict[str, list]]):
        self.weekly["test_month_weeks"] = d or {}

STATE = AppState()

# (masih boleh ada; tidak dipakai langsung ketika pakai selector algo)
model_service = ModelService(Config.MODELS_DIR / "nb_tfidf_pipeline.joblib")

def _model_params_for_registry(algo: str) -> dict:
    if algo == "svm":
        return {
            "algo": "svm",
            "max_features": 20000,
            "ngram_range": [1, 2],
            "svm_params": {"epochs": 8, "lr": 0.1, "reg": 1e-4},
        }
    return {  # nb
        "algo": "nb",
        "max_features": 20000,
        "ngram_range": [1, 2],
        "alpha": 1.0,
    }

# ---------- routes ----------
def register_routes(app):
    app.config["SECRET_KEY"] = Config.SECRET_KEY

    @app.route("/")
    @app.route("/index")
    @app.route("/index.html")
    @login_required
    def index():
        ds_id = _get_active_ds_id()
        my_train_ds = (Dataset.query
                       .filter_by(user_id=current_user.id, kind="train")
                       .order_by(Dataset.created_at.desc())
                       .all())
        return render_template("index.html", state=STATE, ds_id=ds_id, my_train_ds=my_train_ds)

    @app.route("/upload", methods=["GET", "POST"])
    @login_required
    def upload():
        preview_html = None
        upload_state = None
        dataset_info = None

        if request.method == "POST":
            f = request.files.get("file")
            if not f or f.filename == "":
                flash("Pilih file CSV terlebih dahulu.", "warning")
                return redirect(url_for("upload"))
            if not allowed_file(f.filename):
                flash("Hanya mendukung file .csv", "danger")
                return redirect(url_for("upload"))

            tmp_dir  = Config.UPLOAD_DIR / f"_tmp_user_{current_user.id}"
            tmp_path = _save_upload_temp(f, tmp_dir)

            try:
                df = load_csv_flex(tmp_path)
                try:
                    df, tcol, lcol, wcol = normalize_columns(df)
                except Exception:
                    df, tcol, lcol = normalize_columns(df)
                    wcol = None

                if not tcol or not lcol:
                    flash("CSV harus punya kolom TEKS & LABEL (alias umum juga diterima).", "danger")
                    return redirect(url_for("upload"))

                df = df.dropna(subset=["teks", "label"])
                df["teks"] = df["teks"].astype(str).str.strip()
                df = df[df["teks"].str.len() > 0]

                chksum = _sha256_bytes(_canonical_bytes_for_hash(df))
                dup = Dataset.query.filter_by(user_id=current_user.id, checksum=chksum).first()
                if dup:
                    session["last_uploaded_ds_id"] = dup.id
                    session.modified = True
                    
                    # Save upload state to session
                    preview_data = df.head(10).to_dict(orient="records")
                    save_upload_state(dup.id, dup.name, len(df), len(df.columns), preview_data)
                    
                    flash("Dataset dengan isi yang sama sudah pernah diunggah. Menggunakan dataset lama. "
                          "Klik 'Lanjut Pre-Processing' untuk memproses.", "info")
                    return redirect(url_for("upload", ds_id=dup.id))

                user_dir   = Config.UPLOAD_DIR / f"user_{current_user.id}"
                final_path = _unique_dest_path(user_dir, f.filename)
                cols_to_save = (["weeks"] if "weeks" in df.columns else []) + ["teks", "label"]
                df[cols_to_save].to_csv(final_path, index=False, encoding="utf-8")

                kind = (request.form.get("kind") or "train").lower()
                if kind not in {"train", "test", "raw"}:
                    kind = "train"

                ds = Dataset(
                    user_id=current_user.id,
                    name=request.form.get("name") or f.filename,
                    storage_path=str(final_path),
                    checksum=chksum,
                    kind=kind,
                    n_rows=int(len(df)),
                    note=request.form.get("note") or "Upload dataset",
                )
                db.session.add(ds)
                db.session.commit()

                session["last_uploaded_ds_id"] = ds.id
                
                # Save upload state to session
                preview_data = df.head(10).to_dict(orient="records")
                save_upload_state(ds.id, ds.name, len(df), len(df.columns), preview_data)
                
                flash("Upload dataset berhasil.", "success")
                return redirect(url_for("upload", ds_id=ds.id))

            except Exception as e:
                db.session.rollback()
                flash(f"Gagal memproses upload: {e}", "danger")
                return redirect(url_for("upload"))
            finally:
                try:
                    tmp_path.unlink(missing_ok=True)
                except Exception:
                    pass

        # GET request: Load state from session or database
        upload_state = get_upload_state()
        
        ds_id = request.args.get("ds_id", type=int)
        if not ds_id and upload_state:
            ds_id = upload_state.get("ds_id")
            
        if ds_id:
            ds = Dataset.query.get(ds_id)
            if ds and (ds.user_id == current_user.id or getattr(current_user, "role", "user") == "admin"):
                # Prepare dataset info for template
                dataset_info = {
                    "id": ds.id,
                    "name": ds.name,
                    "n_rows": ds.n_rows,
                    "created_at": ds.created_at
                }
                
                # Load preview from session or database
                if upload_state and upload_state.get("ds_id") == ds_id:
                    preview_data = upload_state.get("preview_data", [])
                else:
                    # Load from database
                    try:
                        df = load_csv_flex(Path(ds.storage_path))
                        df, *_ = normalize_columns(df)
                        preview_data = df.head(10).to_dict(orient="records")
                        # Save to session for next time
                        save_upload_state(ds.id, ds.name, len(df), len(df.columns), preview_data)
                    except Exception:
                        preview_data = []
                
                # Generate HTML preview
                if preview_data:
                    import pandas as pd
                    preview_df = pd.DataFrame(preview_data)
                    preview_html = html_preview(preview_df)
                
                dataset_info["n_cols"] = len(preview_data[0].keys()) if preview_data else 0

        return render_template("upload.html", 
                             preview_html=preview_html, 
                             dataset_info=dataset_info,
                             upload_state=upload_state)


    @app.route("/preprocess", methods=["GET", "POST"])
    @login_required
    def preprocess():
        # Prerequisite check: Harus ada dataset yang di-upload
        if not check_prerequisite_dataset():
            flash("Silakan upload dataset terlebih dahulu sebelum melakukan preprocessing.", "warning")
            return redirect(url_for("upload"))
        
        ds_id = (
            request.args.get("ds_id", type=int)
            or request.form.get("ds_id", type=int)
            or session.get("last_uploaded_ds_id")
        )

        active_ds = None
        if ds_id:
            cand = Dataset.query.get(ds_id)
            if cand and (cand.user_id == current_user.id or getattr(current_user, "role", "user") == "admin"):
                active_ds = cand
        if not active_ds:
            active_ds = (Dataset.query
                        .filter_by(user_id=current_user.id, kind="train")
                        .order_by(Dataset.created_at.desc())
                        .first())

        # ---------- GET ----------
        if request.method == "GET":
            cached = None
            tmpl_ctx = {"active_ds": active_ds, "cached": None}
            
            # Try to load from session first
            preprocess_state = get_preprocess_state()
            
            if active_ds:
                cached = (PreprocessResult.query
                        .filter_by(dataset_id=active_ds.id, pipeline_version=PIPE_VERSION)
                        .first())
                if cached:
                    STATE.last_preprocessed_path = cached.path_xlsx
                    session["last_preproc_id"] = cached.id
                    sample_rows = _xlsx_preview(Path(cached.path_xlsx), 20)

                    # ====== Tambahan: isi state agregasi (minggu, bulan, dan per-bulan-per-minggu)
                    try:
                        df_cached = pd.read_excel(Path(cached.path_xlsx))
                        if "month" not in df_cached.columns and "weeks" in df_cached.columns:
                            # >>> PATCH: normal infer + fallback siklus
                            month1 = df_cached["weeks"].apply(infer_month_from_weeks)
                            if month1.isna().any():
                                month2 = infer_month_by_cycle(df_cached, "weeks")
                                if month2 is not None:
                                    month1 = month1.fillna(month2)
                            df_cached["month"] = month1
                        weekly_train   = build_weekly_counts(df_cached, week_col="weeks", label_col="label")
                        monthly_train  = build_monthly_counts(df_cached, month_col="month", label_col="label")
                        month_wk_train = build_weekly_by_month(df_cached)
                    except Exception:
                        weekly_train   = {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
                        monthly_train  = {'months': [], 'positif': [], 'negatif': [], 'netral': []}
                        month_wk_train = {}
                    STATE.set_weekly_train(weekly_train)
                    STATE.set_monthly_train(monthly_train)
                    STATE.set_month_weeks_train(month_wk_train)

                    # Save to session
                    save_preprocess_state(cached.id, sample_rows, cached.seconds or 0.0, cached.n_rows or 0)

                    tmpl_ctx["cached"] = type("CachedView", (), {
                        "id": cached.id,
                        "seconds": cached.seconds,
                        "sample_rows": sample_rows
                    })
            return render_template("preprocess.html", **tmpl_ctx)

        # ---------- POST (AJAX) ----------
        is_fetch = request.headers.get("X-Requested-With") == "fetch"
        if not active_ds:
            return (jsonify(ok=False, error="Tidak ada dataset aktif."), 400) if is_fetch else redirect(url_for("upload"))

        force = (request.form.get("force") == "1")
        cached = (PreprocessResult.query
                .filter_by(dataset_id=active_ds.id, pipeline_version=PIPE_VERSION)
                .first())

        # CACHE-HIT
        if cached and not force:
            STATE.last_preprocessed_path = cached.path_xlsx
            try:
                counts = json.loads(cached.counts_json or "{}")
            except Exception:
                counts = {}
            STATE.set_train(counts, cached.n_rows or 0, cached.path_xlsx)
            session["last_preproc_id"] = cached.id

            try:
                df_cached = pd.read_excel(Path(cached.path_xlsx))
                if "month" not in df_cached.columns and "weeks" in df_cached.columns:
                    # >>> PATCH: normal infer + fallback siklus
                    month1 = df_cached["weeks"].apply(infer_month_from_weeks)
                    if month1.isna().any():
                        month2 = infer_month_by_cycle(df_cached, "weeks")
                        if month2 is not None:
                            month1 = month1.fillna(month2)
                    df_cached["month"] = month1
                weekly_train   = build_weekly_counts(df_cached, week_col="weeks", label_col="label")
                monthly_train  = build_monthly_counts(df_cached, month_col="month", label_col="label")
                month_wk_train = build_weekly_by_month(df_cached)
            except Exception:
                weekly_train   = {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
                monthly_train  = {'months': [], 'positif': [], 'negatif': [], 'netral': []}
                month_wk_train = {}
            STATE.set_weekly_train(weekly_train)
            STATE.set_monthly_train(monthly_train)
            STATE.set_month_weeks_train(month_wk_train)

            preview_rows = _xlsx_preview(Path(cached.path_xlsx), 20)
            
            # Save to session
            save_preprocess_state(cached.id, preview_rows, float(cached.seconds or 0.0), cached.n_rows or 0)

            return jsonify(
                ok=True,
                from_cache=True,
                elapsed=max(0.02, float(cached.seconds or 0.0)),
                download_url=url_for("download_preprocessed", preproc_id=cached.id),
                preview=preview_rows,
                next_url=url_for("train", ds_id=active_ds.id)
            )

        # PROSES BARU
        src_path = Path(active_ds.storage_path)
        if not src_path.exists():
            return (jsonify(ok=False, error="File dataset tidak ditemukan di server."), 404) if is_fetch else redirect(url_for("upload"))

        try:
            df = load_csv_flex(src_path)
            df, tcol, lcol, *rest = normalize_columns(df)
        except Exception as e:
            return (jsonify(ok=False, error=f"Gagal baca/normalisasi CSV: {e}"), 400) if is_fetch else redirect(url_for("upload"))

        if not tcol or not lcol:
            return (jsonify(ok=False, error="Kolom 'teks' & 'label' tidak valid."), 400) if is_fetch else redirect(url_for("upload"))

        df = df.dropna(subset=["teks", "label"])
        df["teks"] = df["teks"].astype(str).str.strip()
        df = df[df["teks"].str.len() > 0]

        t0 = perf_counter()

        try:
            df["clean"] = clean_series(df["teks"])
            df = finalize_dataframe(df)
        except Exception as e:
            return (jsonify(ok=False, error=f"Gagal melakukan pembersihan teks: {e}"), 400) if is_fetch else redirect(url_for("upload"))

        if df.empty:
            return (jsonify(ok=False, error="Hasil pre-processing kosong. Cek konten dataset Anda."), 400) if is_fetch else redirect(url_for("upload"))

        if "weeks" in df.columns:
            # >>> PATCH: normal infer + fallback siklus
            month1 = df["weeks"].apply(infer_month_from_weeks)
            if month1.isna().any():
                month2 = infer_month_by_cycle(df, "weeks")
                if month2 is not None:
                    month1 = month1.fillna(month2)
            df["month"] = month1

        cols_save = (["weeks"] if "weeks" in df.columns else []) \
                  + (["month"] if "month" in df.columns else []) \
                  + ["teks", "clean", "label"]
        out = df[cols_save].copy()

        out_name = f"preprocessed_ds{active_ds.id}_{datetime.now():%Y%m%d_%H%M%S}.xlsx"
        out_path = Config.OUTPUTS_DIR / out_name
        out.to_excel(out_path, index=False)
        elapsed = perf_counter() - t0

        counts = out["label"].astype(str).str.lower().value_counts().to_dict()

        if cached:
            cached.path_xlsx   = str(out_path)
            cached.n_rows      = int(len(out))
            cached.counts_json = json.dumps(counts)
            cached.seconds     = float(elapsed)
        else:
            cached = PreprocessResult(
                dataset_id=active_ds.id,
                pipeline_version=PIPE_VERSION,
                path_xlsx=str(out_path),
                n_rows=int(len(out)),
                counts_json=json.dumps(counts),
                seconds=float(elapsed),
            )
            db.session.add(cached)
        db.session.commit()

        STATE.set_train(counts, len(out), str(out_path))
        session["last_preproc_id"] = cached.id

        try:
            weekly_train   = build_weekly_counts(out, week_col="weeks", label_col="label") if "weeks" in out.columns else {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
            monthly_train  = build_monthly_counts(out, month_col="month", label_col="label") if "month" in out.columns else {'months': [], 'positif': [], 'negatif': [], 'netral': []}
            month_wk_train = build_weekly_by_month(out) if "weeks" in out.columns else {}
        except Exception:
            weekly_train   = {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
            monthly_train  = {'months': [], 'positif': [], 'negatif': [], 'netral': []}
            month_wk_train = {}

        STATE.set_weekly_train(weekly_train)
        STATE.set_monthly_train(monthly_train)
        STATE.set_month_weeks_train(month_wk_train)

        preview_rows = out[[c for c in ["teks", "clean"] if c in out.columns]].head(20).to_dict(orient="records")

        # Save to session
        save_preprocess_state(cached.id, preview_rows, float(elapsed), len(out))

        return jsonify(
            ok=True,
            from_cache=False,
            elapsed=float(elapsed),
            download_url=url_for("download_preprocessed", preproc_id=cached.id),
            preview=preview_rows,
            next_url=url_for("train", ds_id=active_ds.id)
        )

    @app.route("/download/preprocessed")
    @login_required
    def download_preprocessed():
        preproc_id = request.args.get("preproc_id", type=int)
        if not preproc_id:
            flash("Parameter unduhan tidak valid.", "warning")
            return redirect(url_for("preprocess"))

        pr = PreprocessResult.query.get(preproc_id)
        if not pr:
            flash("Data pre-processing tidak ditemukan.", "warning")
            return redirect(url_for("preprocess"))

        ds = Dataset.query.get(pr.dataset_id)
        if not ds or not (ds.user_id == current_user.id or getattr(current_user, "role", "user") == "admin"):
            flash("Anda tidak memiliki akses ke berkas ini.", "danger")
            return redirect(url_for("preprocess"))

        p = Path(pr.path_xlsx)
        if not p.exists():
            flash("Berkas hasil pre-processing tidak ditemukan di server.", "warning")
            return redirect(url_for("preprocess", ds_id=ds.id))

        return send_file(p, as_attachment=True)
    
    @app.route("/train_algo")
    @login_required
    def train_algo():
        algo = request.args.get("algo", "nb")
        return redirect(url_for("train", algo=algo, ds_id=_get_active_ds_id()))

    @app.route("/test_algo")
    @login_required
    def test_algo():
        algo = request.args.get("algo", "nb")
        return redirect(url_for("test_page", algo=algo, ds_id=_get_active_ds_id()))

    @app.route("/train", methods=["GET", "POST"])
    @login_required
    def train():
        # Prerequisite check: Harus ada preprocessing yang sudah dijalankan
        if not check_prerequisite_preprocess():
            flash("Silakan jalankan preprocessing terlebih dahulu sebelum training.", "warning")
            return redirect(url_for("preprocess"))
        
        ds_id = _get_active_ds_id()  # — ambil ds yang sedang dipilih

        path = None
        preproc_id = session.get("last_preproc_id")

        # gunakan preproc_id hanya jika tidak ada ds_id spesifik
        if preproc_id and not ds_id:
            pr = PreprocessResult.query.get(preproc_id)
            if pr:
                path = pr.path_xlsx

        if not path:
            q = (PreprocessResult.query
                 .join(Dataset, PreprocessResult.dataset_id == Dataset.id)
                 .filter(Dataset.user_id == current_user.id,
                         PreprocessResult.pipeline_version == PIPE_VERSION))
            if ds_id:
                q = q.filter(PreprocessResult.dataset_id == ds_id)
            rec = q.order_by(PreprocessResult.id.desc()).first()
            if rec and Path(rec.path_xlsx).exists():
                path = rec.path_xlsx
                STATE.last_preprocessed_path = path
                session["last_preproc_id"] = rec.id

        if not path or not Path(path).exists():
            flash("Jalankan preprocessing terlebih dahulu (pastikan memilih dataset yang benar).", "warning")
            return redirect(url_for("preprocess", ds_id=ds_id) if ds_id else url_for("preprocess"))

        df = pd.read_excel(path)
        df["label"] = df["label"].astype(str).str.lower()

        metrics = None
        conf_rows = None
        rows_preview = None

        selected_algo = _selected_algo()
        session["last_algo"] = selected_algo
        svc = _make_model_service(selected_algo)
        
        # Load from session if GET request
        if request.method == "GET":
            train_state = get_train_state(selected_algo)
            if train_state:
                metrics = train_state.get("metrics")
                conf_rows = train_state.get("conf_rows")
                rows_preview = train_state.get("rows_preview")

        if request.method == "POST":
            split_ratio = float(request.form.get("split_ratio", "0.8"))

            details = svc.train_with_details(
                X_clean=df["clean"].astype(str),
                y=df["label"].astype(str),
                raw_text=df["teks"].astype(str),
                split_ratio=split_ratio,
            )

            conf_rows = []
            for i, actual in enumerate(details.label_order):
                conf_rows.append({
                    "actual": actual.capitalize(),
                    "negatif": int(details.cm[i][0]),
                    "netral":  int(details.cm[i][1]),
                    "positif": int(details.cm[i][2]),
                })

            preview_df = details.val_df.head(50)
            rows_preview = []
            for i, row in enumerate(preview_df.itertuples(index=False), start=1):
                rows_preview.append({
                    "no": i,
                    "teks": row.teks_clean,
                    "label": row.label,
                    "pred": row.pred,
                })

            STATE.last_train_acc = round(details.accuracy, 4)
            STATE.last_train_report = details.report

            out_path = Config.OUTPUTS_DIR / f"train_validation_{datetime.now():%Y%m%d_%H%M%S}.xlsx"
            details.val_df.to_excel(out_path, index=False)
            STATE.last_train_val_path = str(out_path)

            # Hitung persentase dengan round untuk menghindari floating point error
            train_pct = round(split_ratio * 100)
            test_pct = round((1.0 - split_ratio) * 100)
            
            metrics = {
                "split_text": f"{train_pct}:{test_pct}",
                "n_train": details.n_train,
                "n_val": details.n_val,
                "accuracy_pct": f"{details.accuracy*100:.2f}%",
                "report": details.report,
            }

            algo_label = "SVM" if selected_algo == "svm" else "Naive Bayes"
            flash(f"Training {algo_label} selesai. Akurasi: {details.accuracy*100:.2f}%", "success")

            # Save to session
            save_train_state(selected_algo, metrics, conf_rows, rows_preview)
            
            try:
                tr = TrainRun(
                    user_id=getattr(current_user, "id", None),
                    algo=selected_algo,
                    split_ratio=split_ratio,
                    n_train=int(details.n_train),
                    n_val=int(details.n_val),
                    accuracy=float(details.accuracy),
                    report=str(details.report),
                    val_path=str(out_path)
                )
                db.session.add(tr)

                ModelsRegistry.query.filter_by(algo=selected_algo, is_active=True).update({"is_active": False})
                mr = ModelsRegistry(
                    user_id=getattr(current_user, "id", None),
                    algo=selected_algo,
                    model_path=str(svc.model_path),
                    params_json=json.dumps(_model_params_for_registry(selected_algo)),
                    is_active=True
                )
                db.session.add(mr)
                db.session.commit()
            except Exception as e:
                db.session.rollback()
                flash(f"Catat riwayat training gagal: {e}", "warning")

        return render_template(
            "train.html",
            n_samples=len(df),
            metrics=metrics,
            conf_rows=conf_rows,
            rows_preview=rows_preview,
            state=STATE,
            selected_algo=selected_algo,
            algo=selected_algo, 
        )

    @app.route("/test", methods=["GET", "POST"])
    @login_required
    def test_page():
        ds_id = _get_active_ds_id()  # untuk navigasi balik saja
        selected_algo = _selected_algo()
        session["last_algo"] = selected_algo
        svc = _make_model_service(selected_algo)

        # ====== Pengecekan: Kedua model (SVM & NB) harus sudah dilatih ======
        svc_svm = _make_model_service("svm")
        svc_nb = _make_model_service("nb")
        
        svm_exists = svc_svm.model_path.exists()
        nb_exists = svc_nb.model_path.exists()
        
        if not svm_exists or not nb_exists:
            missing_models = []
            if not svm_exists:
                missing_models.append("SVM")
            if not nb_exists:
                missing_models.append("Naive Bayes")
            
            missing_text = " dan ".join(missing_models)
            flash(f"Model {missing_text} belum dilatih. Silakan training KEDUA model terlebih dahulu sebelum melakukan testing.", "warning")
            return redirect(url_for("train", algo="svm", ds_id=ds_id) if ds_id else url_for("train", algo="svm"))

        preview_html = None
        
        # Load from session if GET request
        if request.method == "GET":
            test_state = get_test_state()
            if test_state:
                preview_html = test_state.get("preview_html")

        if request.method == "POST":
            f = request.files.get("file")
            if not f or f.filename == "":
                flash("Pilih file CSV testing (minimal punya kolom TEKS).", "warning")
                return redirect(url_for("test_page", algo=selected_algo, ds_id=ds_id) if ds_id else url_for("test_page", algo=selected_algo))
            if not allowed_file(f.filename):
                flash("Hanya mendukung file .csv", "danger")
                return redirect(url_for("test_page", algo=selected_algo, ds_id=ds_id) if ds_id else url_for("test_page", algo=selected_algo))

            test_path = Config.UPLOAD_DIR / "test.csv"
            f.save(test_path)

            try:
                df = load_csv_flex(test_path)
                df, tcol, *rest = normalize_columns(df)
                if not tcol:
                    raise ValueError("Kolom teks tidak ditemukan.")
            except Exception as e:
                flash(f"Gagal membaca CSV: {e}", "danger")
                return redirect(url_for("test_page", algo=selected_algo, ds_id=ds_id) if ds_id else url_for("test_page", algo=selected_algo))

            model = svc.load()
            df = df.dropna(subset=["teks"])
            df["teks"] = df["teks"].astype(str).str.strip()
            df = df[df["teks"].str.len() > 0]
            if df.empty:
                flash("CSV kosong setelah dibersihkan.", "warning")
                return redirect(url_for("test_page", algo=selected_algo, ds_id=ds_id) if ds_id else url_for("test_page", algo=selected_algo))

            df["clean"] = df["teks"].astype(str).apply(normalizer.clean)
            df["pred"]  = svc.predict(model, df["clean"])

            counts = df["pred"].value_counts().to_dict()
            out_path = Config.OUTPUTS_DIR / f"testing_pred_{datetime.now():%Y%m%d_%H%M%S}.xlsx"

            # ====== TAMBAHAN: Hitung distribusi untuk SVM dan Naive Bayes ======
            svc_svm = _make_model_service("svm")
            svc_nb = _make_model_service("nb")
            
            df_svm = df.copy()
            df_nb = df.copy()
            
            # Prediksi dengan SVM jika model sudah ada
            if svc_svm.model_path.exists():
                try:
                    model_svm = svc_svm.load()
                    df_svm["pred_svm"] = svc_svm.predict(model_svm, df_svm["clean"])
                    counts_svm = df_svm["pred_svm"].value_counts().to_dict()
                    STATE.set_test_svm(counts_svm)
                except Exception:
                    STATE.set_test_svm({})
            
            # Prediksi dengan Naive Bayes jika model sudah ada
            if svc_nb.model_path.exists():
                try:
                    model_nb = svc_nb.load()
                    df_nb["pred_nb"] = svc_nb.predict(model_nb, df_nb["clean"])
                    counts_nb = df_nb["pred_nb"].value_counts().to_dict()
                    STATE.set_test_nb(counts_nb)
                except Exception:
                    STATE.set_test_nb({})

            has_weeks = "weeks" in df.columns
            if has_weeks and "month" not in df.columns:
                # >>> PATCH: normal infer + fallback siklus
                month1 = df["weeks"].apply(infer_month_from_weeks)
                if month1.isna().any():
                    month2 = infer_month_by_cycle(df, "weeks")
                    if month2 is not None:
                        month1 = month1.fillna(month2)
                df["month"] = month1

            cols_save = (["weeks"] if has_weeks else []) \
                      + (["month"] if "month" in df.columns else []) \
                      + ["teks", "pred"]
            df[cols_save].to_excel(out_path, index=False)

            if has_weeks:
                try:
                    weekly_test = build_weekly_counts(df.rename(columns={"pred": "label"}),
                                                      week_col="weeks", label_col="label")
                except Exception:
                    weekly_test = {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
            else:
                weekly_test = {'weeks': [], 'positif': [], 'negatif': [], 'netral': []}
            STATE.set_weekly_test(weekly_test)

            if "month" in df.columns:
                test_month = build_monthly_counts(df.rename(columns={"pred": "label"}), month_col="month", label_col="label")
                test_month_weeks = build_weekly_by_month(df.rename(columns={"pred": "label"}))
            else:
                test_month = {'months': [], 'positif': [], 'negatif': [], 'netral': []}
                test_month_weeks = {}
            STATE.set_monthly_test(test_month)
            STATE.set_month_weeks_test(test_month_weeks)

            STATE.set_test(counts, len(df), str(out_path))

            try:
                tr = TestRun(
                    user_id=getattr(current_user, "id", None),
                    algo=selected_algo,
                    n_rows=int(len(df)),
                    dist_json=json.dumps(counts),
                    out_path=str(out_path),
                    weeks_json=json.dumps(weekly_test)
                )
                db.session.add(tr)
                db.session.commit()
            except Exception as e:
                db.session.rollback()
                flash(f"Catat riwayat testing gagal: {e}", "warning")

            flash("Testing selesai. Anda dapat mengunduh hasil prediksi.", "success")
            df_preview = df.head(15).copy()
            if 'teks' in df_preview.columns:
                df_preview['teks'] = df_preview['teks'].str.replace('_', ' ', regex=False)
            preview_html = df_preview.to_html(
                classes="table table-striped table-hover table-bordered",
                table_id="previewTable",
                index=False,
                border=0,
                escape=False
            )
            
            # Save to session
            save_test_state(preview_html, len(df), counts)


        return render_template(
            "test.html",
            preview_html=preview_html,
            state=STATE,
            selected_algo=selected_algo,
            algo=selected_algo,
        )

    @app.route("/download/testing")
    @login_required
    def download_testing():
        p = STATE.last_test_path
        if not p or not Path(p).exists():
            flash("Belum ada hasil testing untuk diunduh.", "warning")
            return redirect(url_for("test_page", ds_id=_get_active_ds_id()))
        return send_file(p, as_attachment=True)

    @app.route("/reset_project")
    @login_required
    def reset_project():
        """Reset semua state session untuk memulai project baru"""
        clear_session_state()
        flash("Project telah direset. Silakan mulai dengan upload dataset baru.", "success")
        return redirect(url_for("upload"))
