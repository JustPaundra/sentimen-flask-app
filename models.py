# models.py
from __future__ import annotations
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple, Union
import math
import random
import pickle
import pandas as pd

# =========================
# Util & Metrik
# =========================

def train_val_split_idx(n: int, val_ratio: float, seed: int = 42) -> Tuple[List[int], List[int]]:
    # METHOD: train_val_split_idx — buat indeks train/val deterministik (shuffle dengan seed)
    """Return (train_idx, val_idx) dengan urutan deterministik."""
    idx = list(range(n))
    rnd = random.Random(seed)
    rnd.shuffle(idx)
    n_val = max(1, int(n * val_ratio)) if n > 0 else 0
    return idx[n_val:], idx[:n_val]

def accuracy_score(y_true: List[str], y_pred: List[str]) -> float:
    # METHOD: accuracy_score — hitung akurasi (proporsi prediksi benar)
    return (sum(1 for a, b in zip(y_true, y_pred) if a == b) / len(y_true)) if y_true else 0.0

def confusion_matrix(y_true: List[str], y_pred: List[str], labels: List[str]) -> List[List[int]]:
    # METHOD: confusion_matrix — matriks kebingungan (counts actual x predicted)
    m = [[0 for _ in labels] for _ in labels]
    mp = {l: i for i, l in enumerate(labels)}
    for t, p in zip(y_true, y_pred):
        if t in mp and p in mp:
            m[mp[t]][mp[p]] += 1
    return m

def classification_report(y_true: List[str], y_pred: List[str], labels: List[str]) -> str:
    # METHOD: classification_report — buat teks laporan precision/recall/f1 per kelas (macro avg)
    cm = confusion_matrix(y_true, y_pred, labels)
    lines = []
    header = f"{'label':<12} {'prec':>7} {'rec':>7} {'f1':>7} {'support':>8}"
    lines.append(header)
    lines.append("-" * len(header))
    total = 0
    sp = sr = sf = 0.0
    for i, l in enumerate(labels):
        tp = cm[i][i]
        fp = sum(cm[r][i] for r in range(len(labels))) - tp
        fn = sum(cm[i][c] for c in range(len(labels))) - tp
        supp = tp + fn
        total += supp
        prec = tp / (tp + fp) if (tp + fp) > 0 else 0.0
        rec = tp / (tp + fn) if (tp + fn) > 0 else 0.0
        f1 = (2 * prec * rec) / (prec + rec) if (prec + rec) > 0 else 0.0
        sp += prec
        sr += rec
        sf += f1
        lines.append(f"{l:<12} {prec:7.2f} {rec:7.2f} {f1:7.2f} {supp:8d}")
    k = max(1, len(labels))
    lines.append("-" * len(header))
    lines.append(f"{'macro avg':<12} {sp/k:7.2f} {sr/k:7.2f} {sf/k:7.2f} {total:8d}")
    return "\n".join(lines)

# =========================
# Vectorizer Lite (untuk NB)
# =========================

def _tokenize(text: str) -> List[str]:
    # METHOD: _tokenize — token sederhana split spasi, lowercase
    return [t for t in str(text).strip().lower().split() if t]

def _make_ngrams(tokens: List[str], ngram_range=(1, 1)) -> List[str]:
    # METHOD: _make_ngrams — buat n-gram (join token dengan underscore untuk n>1)
    lo, hi = ngram_range
    feats: List[str] = []
    for n in range(lo, hi + 1):
        if n == 1:
            feats.extend(tokens)
        else:
            for i in range(len(tokens) - n + 1):
                feats.append("_".join(tokens[i:i+n]))
    return feats

class TfidfVectorizerLite:
    """
    Dipakai hanya untuk NB (tanpa sklearn).
    Output: list of {index: count}
    """
    def __init__(self,
                 max_features=30000,
                 ngram_range=(1, 2),
                 use_idf=False,
                 smooth_idf=False,
                 sublinear_tf=False,
                 norm: Optional[str] = None,
                 min_df: int = 1,
                 max_df_ratio: float = 1.0):
        self.max_features = max_features
        self.ngram_range = ngram_range
        self.use_idf = use_idf
        self.smooth_idf = smooth_idf
        self.sublinear_tf = sublinear_tf
        self.norm = norm
        self.min_df = max(1, int(min_df))
        self.max_df_ratio = max_df_ratio
        self.vocab_: Dict[str, int] = {}
        self.idf_by_index_: Dict[int, float] = {}
        self._N = 0

    def fit(self, corpus: List[str]):
        # METHOD: TfidfVectorizerLite.fit — hitung tf, df, pilih vocab top-k
        tf: Dict[str, int] = {}
        df: Dict[str, int] = {}
        N = 0
        for text in corpus:
            N += 1
            feats = _make_ngrams(_tokenize(text), self.ngram_range)
            for w in feats:
                tf[w] = tf.get(w, 0) + 1
            for w in set(feats):
                df[w] = df.get(w, 0) + 1
        max_df_abs = int(self.max_df_ratio * N)
        cand = [(t, c) for t, c in tf.items() if self.min_df <= df.get(t, 0) <= max_df_abs]
        # deterministik
        cand.sort(key=lambda kv: (-kv[1], kv[0]))
        sel = cand[: self.max_features]
        self.vocab_ = {t: i for i, (t, _) in enumerate(sel)}
        self._N = N
        self.idf_by_index_.clear()
        for term, j in self.vocab_.items():
            self.idf_by_index_[j] = 1.0
        return self

    def transform(self, corpus: List[str]) -> List[Dict[int, float]]:
        # METHOD: TfidfVectorizerLite.transform — ubah teks menjadi sparse count dict per dokumen
        if not self.vocab_:
            raise RuntimeError("Vectorizer belum di-fit.")
        X: List[Dict[int, float]] = []
        for text in corpus:
            feats = _make_ngrams(_tokenize(text), self.ngram_range)
            counts: Dict[int, int] = {}
            for w in feats:
                j = self.vocab_.get(w)
                if j is not None:
                    counts[j] = counts.get(j, 0) + 1
            vec = {j: float(cnt) for j, cnt in counts.items()}
            X.append(vec)
        return X

# =========================
# Naive Bayes 
# =========================

class MultinomialNBLite:
    def __init__(self, alpha: float = 1.0):
        self.alpha = alpha
        self.classes_: List[str] = []
        self.class_log_prior_: Dict[str, float] = {}
        self.feature_log_prob_: Dict[str, Dict[int, float]] = {}
        self._unk_logprob_: Dict[str, float] = {}

    def fit(self, X: List[Dict[int, float]], y: List[str], vocab_size: int):
        # METHOD: MultinomialNBLite.fit — hitung prior kelas & log-probabilitas fitur dengan smoothing
        n = len(y)
        cnt: Dict[str, int] = {}
        for lab in y:
            cnt[lab] = cnt.get(lab, 0) + 1
        self.classes_ = sorted(cnt.keys())
        self.class_log_prior_ = {c: math.log(cnt[c] / n) for c in self.classes_}

        sum_feat = {c: 0.0 for c in self.classes_}
        feat_cnt = {c: {} for c in self.classes_}
        for xi, lab in zip(X, y):
            for j, val in xi.items():
                feat_cnt[lab][j] = feat_cnt[lab].get(j, 0.0) + float(val)
                sum_feat[lab] += float(val)

        self.feature_log_prob_ = {c: {} for c in self.classes_}
        for c in self.classes_:
            denom = sum_feat[c] + self.alpha * vocab_size
            self._unk_logprob_[c] = math.log(self.alpha / denom) if denom > 0 else -1e9
            for j, ct in feat_cnt[c].items():
                self.feature_log_prob_[c][j] = math.log((ct + self.alpha) / denom) if denom > 0 else -1e9
        return self

    def _log_joint(self, x: Dict[int, float], c: str) -> float:
        # METHOD: MultinomialNBLite._log_joint — hitung log joint probability untuk class c
        s = self.class_log_prior_[c]
        flp = self.feature_log_prob_[c]
        unk = self._unk_logprob_[c]
        for j, cnt in x.items():
            s += cnt * flp.get(j, unk)
        return s

    def predict(self, X: List[Dict[int, float]]) -> List[str]:
        # METHOD: MultinomialNBLite.predict — pilih kelas dengan skor log joint terbesar
        out: List[str] = []
        for x in X:
            best = max(self.classes_, key=lambda c: self._log_joint(x, c))
            out.append(best)
        return out

# ======================================
# SVM TUNGGAL – scikit-learn
# ======================================
# NOTE: scikit-learn / scipy import may trigger OpenBLAS or other BLAS
# libraries to initialize thread pools on import. On constrained hosting
# environments that limit process/thread counts, that can cause "pthread_create"
# failures like the OpenBLAS errors seen in logs. The application sets
# environment variables early (in app.py) to limit the number of threads used
# by BLAS engines (OPENBLAS_NUM_THREADS, MKL_NUM_THREADS, OMP_NUM_THREADS, ...)
# which prevents import-time thread exhaustion.

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.svm import LinearSVC
from sklearn.pipeline import Pipeline

# =======================
# Training & Prediksi API
# =======================

@dataclass
class TrainDetails:
    accuracy: float
    report: str
    label_order: List[str]
    cm: List[List[int]]
    val_df: pd.DataFrame
    n_train: int
    n_val: int

class ModelService:
    """
    algo:
      - "nb"  : NB buatan sendiri
      - "svm" : SVM tunggal (LinearSVC + TfidfVectorizer)
    NOTE: ada argumen 'svm_params' supaya kompatibel dengan routes.py lama.
    """
    def __init__(self,
                 model_path: Path,
                 algo: str = "nb",
                 max_features: int = 50000,
                 ngram_range=(1, 2),
                 alpha: float = 1.0,
                 min_df: int = 2,
                 max_df_ratio: float = 0.95,
                 svm_C: float = 1.0,
                 svm_max_iter: int = 4000,
                 split_seed: int = 42,
                 svm_params: Optional[Dict[str, float]] = None,   # <---- supaya tidak error
                 **kwargs):
        self.model_path = model_path
        self.algo = algo.lower()
        self.max_features = max_features
        self.ngram_range = ngram_range
        self.alpha = alpha
        self.min_df = min_df
        self.max_df_ratio = max_df_ratio
        self.split_seed = split_seed

        # kalau routes.py kirim svm_params, kita ambil C dan max_iter dari situ
        svm_params = svm_params or {}
        self.svm_C = svm_params.get("C", svm_C)
        self.svm_max_iter = svm_params.get("max_iter", svm_max_iter)

    # ---- persist ----
    def _save(self, obj) -> None:
        # METHOD: ModelService._save — simpan objek model ke disk (pickle)
        self.model_path.parent.mkdir(parents=True, exist_ok=True)
        with open(self.model_path, "wb") as f:
            pickle.dump(obj, f)

    def load(self):
        # METHOD: ModelService.load — muat model dari file (pickle)
        with open(self.model_path, "rb") as f:
            return pickle.load(f)

    # ---- train singkat ----
    def train(self, X: pd.Series, y: pd.Series, split_ratio: float = 0.8) -> Tuple[float, str]:
        # METHOD: ModelService.train — wrapper singkat memanggil train_with_details
        details = self.train_with_details(X_clean=X, y=y, split_ratio=split_ratio)
        return details.accuracy, details.report

    # ---- train lengkap ----
    def train_with_details(self,
                           X_clean: pd.Series,
                           y: pd.Series,
                           raw_text: Optional[pd.Series] = None,
                           split_ratio: float = 0.8,
                           label_order: Optional[List[str]] = None) -> TrainDetails:
        # METHOD: ModelService.train_with_details — proses training lengkap (split, fit, eval, simpan)
        if label_order is None:
            label_order = ["negatif", "netral", "positif"]

        X_clean = X_clean.reset_index(drop=True)
        y = y.reset_index(drop=True)

        texts = [str(t) for t in X_clean.tolist()]
        labels = [str(l).lower() for l in y.tolist()]
        n = len(texts)
        if n == 0:
            raise ValueError("Tidak ada data untuk training.")

        val_ratio = 1.0 - float(split_ratio)
        tr_idx, va_idx = train_val_split_idx(n, val_ratio=val_ratio, seed=self.split_seed)
        X_tr = [texts[i] for i in tr_idx]; y_tr = [labels[i] for i in tr_idx]
        X_va = [texts[i] for i in va_idx]; y_va = [labels[i] for i in va_idx]

        if self.algo == "svm":
            pipe = Pipeline([
                ("tfidf", TfidfVectorizer(
                    max_features=self.max_features,
                    ngram_range=self.ngram_range,
                    lowercase=True,
                    sublinear_tf=True,
                    norm="l2",
                    min_df=self.min_df,
                    max_df=self.max_df_ratio
                )),
                ("svm", LinearSVC(
                    C=self.svm_C,
                    class_weight="balanced",
                    max_iter=self.svm_max_iter,
                    tol=1e-4
                ))
            ])
            pipe.fit(X_tr, y_tr)
            preds = pipe.predict(X_va)
            model_obj = {
                "algo": "svm",
                "pipeline": pipe,
                "labels": sorted(set(labels)),
            }
        else:
            vect = TfidfVectorizerLite(
                max_features=self.max_features,
                ngram_range=self.ngram_range,
                use_idf=False,
                smooth_idf=False,
                sublinear_tf=False,
                norm=None,
                min_df=self.min_df,
                max_df_ratio=self.max_df_ratio
            )
            vect.fit(X_tr)
            Xtr = vect.transform(X_tr)
            Xva = vect.transform(X_va)
            clf = MultinomialNBLite(alpha=self.alpha)
            clf.fit(Xtr, y_tr, vocab_size=len(vect.vocab_))
            preds = clf.predict(Xva)
            model_obj = {
                "algo": "nb",
                "vectorizer": vect,
                "clf": clf,
                "labels": sorted(set(labels)),
            }

        # simpan model
        self._save(model_obj)

        # metrik
        acc = accuracy_score(y_va, preds)
        rep = classification_report(y_va, preds, labels=label_order)
        cm = confusion_matrix(y_va, preds, labels=label_order)

        teks_raw = [X_va[i] for i in range(len(X_va))] if raw_text is None else [str(raw_text.iloc[i]) for i in va_idx]
        val_df = pd.DataFrame({
            "teks_raw": teks_raw,
            "teks_clean": X_va,
            "label": y_va,
            "pred": preds,
        })

        return TrainDetails(
            accuracy=float(acc),
            report=rep,
            label_order=label_order,
            cm=cm,
            val_df=val_df,
            n_train=len(X_tr),
            n_val=len(X_va),
        )

    # ---- predict ----
    def predict(self, model, texts: Union[str, pd.Series, List[str]]) -> pd.Series:
        # METHOD: ModelService.predict — prediksi menggunakan model yang dimuat (svm or nb)
        if isinstance(texts, str):
            docs = [texts]
        elif isinstance(texts, pd.Series):
            docs = [str(x) for x in texts.tolist()]
        else:
            docs = [str(x) for x in texts]

        if model.get("algo") == "svm":
            preds = model["pipeline"].predict(docs)
        else:
            vect = model["vectorizer"]
            clf = model["clf"]
            X_vec = vect.transform(docs)
            preds = clf.predict(X_vec)
        return pd.Series(preds)
