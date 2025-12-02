# preprocess.py
from __future__ import annotations
import re
from pathlib import Path
from typing import Set, Tuple, Optional, Dict
import pandas as pd
from unidecode import unidecode
from Sastrawi.Stemmer.StemmerFactory import StemmerFactory
from Sastrawi.StopWordRemover.StopWordRemoverFactory import StopWordRemoverFactory

# ===== Kolom alias =====
TEXT_COL_ALIASES: Set[str] = {
    "teks","text","full_text","clean_text","text_clean","tweet","tweets","post",
    "status","message","konten","isi","isi_tweet","kalimat","ulasan","review",
    "caption","berita","deskripsi","content","body"
}
LABEL_COL_ALIASES: Set[str] = {
    "label","labels","labeling","sentimen","sentiment","polaritas","polarity",
    "kategori","category","kelas","class","target"
}
WEEK_COL_ALIASES: Set[str] = {"week","weeks","minggu","pekan"}

# ===== CSV utils =====
def load_csv_flex(path: Path) -> pd.DataFrame:
    # METHOD: load_csv_flex — baca CSV dengan beberapa encoding/delimiter fallback
    """Baca CSV dengan beberapa encoding & delimiter umum agar robust."""
    for enc in ("utf-8","utf-8-sig","cp1252","latin1"):
        for sep in (",",";","\t","|"):
            try:
                df = pd.read_csv(path, encoding=enc, sep=sep)
                if df.shape[1] >= 1:
                    return df
            except Exception:
                continue
    return pd.read_csv(path)  # fallback default

def _find_col(df: pd.DataFrame, aliases: Set[str]) -> Optional[str]:
    # METHOD: _find_col — cari kolom berdasarkan alias (case-insensitive & relaxed)
    lower_map = {str(c).lower().strip(): c for c in df.columns}
    for a in aliases:
        if a.lower() in lower_map:
            return lower_map[a.lower()]
    # hilangkan spasi/underscore untuk pencocokan longgar
    norm = {re.sub(r"[\s_]+","",str(c).lower()): c for c in df.columns}
    for a in aliases:
        key = re.sub(r"[\s_]+","",a.lower())
        if key in norm:
            return norm[key]
    return None

def normalize_columns(df: pd.DataFrame) -> Tuple[pd.DataFrame, Optional[str], Optional[str], Optional[str]]:
    # METHOD: normalize_columns — rename kolom alias menjadi standar 'teks','label','weeks'
    """
    Rename alias menjadi standar: 'teks', 'label', opsional 'weeks'.
    Return nama asli yang terdeteksi (t, l, w).
    """
    df.columns = [str(c).strip() for c in df.columns]
    t = _find_col(df, TEXT_COL_ALIASES)
    l = _find_col(df, LABEL_COL_ALIASES)
    w = _find_col(df, WEEK_COL_ALIASES)

    if t and t != "teks":   df.rename(columns={t: "teks"}, inplace=True)
    if l and l != "label":  df.rename(columns={l: "label"}, inplace=True)
    if w and w != "weeks":  df.rename(columns={w: "weeks"}, inplace=True)
    return df, t, l, w

def html_preview(df: pd.DataFrame, limit: int = 100) -> str:
    # METHOD: html_preview — buat preview HTML untuk tampilan upload
    """Preview HTML kecil untuk tabel—dipakai di halaman Upload."""
    cols = [c for c in ["weeks","teks","label"] if c in df.columns]
    dfp = df[cols].head(limit) if cols else df.head(limit)
    return dfp.to_html(
        classes="table table-striped table-hover table-bordered",
        table_id="previewTable",
        index=False,
        border=0,
        escape=False
    )

# ===== Stopword & label helpers =====
# Tambahan stopword (domain medsos) — TIDAK MENGHAPUS kata negasi kunci
EXTRA_STOPS = {
    "nih","sih","dong","deh","nya","nyaa","yg","aja","ajaah","pls","please",
    "rt","via","amp","ttps","https","http","co","t","com","org","id","dll",
    "wkwk","wkwkwk","xixixi","hehe","haha","lol","lmao"
}
# negasi yang TIDAK BOLEH dihapus
NEGATION_WORDS = {"tidak","bukan","belum","jangan","tak"}

# Pemetaan label supaya konsisten
LABEL_NORMALIZE_MAP: Dict[str, str] = {
    "pos": "positif", "positive": "positif", "positif": "positif", "1": "positif", "good": "positif",
    "neg": "negatif", "negative": "negatif", "negatif": "negatif", "-1": "negatif", "bad": "negatif",
    "neu": "netral", "neutral": "netral", "netral": "netral", "0": "netral"
}

def standardize_labels(s: pd.Series) -> pd.Series:
    # METHOD: standardize_labels — normalisasi label ke kata baku (positif/negatif/netral)
    def _m(x: str) -> str:
        y = str(x).strip().lower()
        return LABEL_NORMALIZE_MAP.get(y, y)
    return s.map(_m)

# ===== Text Normalizer (Bahasa Indonesia) =====
class TextNormalizer:
    # CLASS METHOD GROUP: TextNormalizer — serangkaian metode pembersihan & normalisasi teks
    """Cleaning → normalisasi (frasa→slang→domain) → binding negasi → angka/uang/tanggal → stopword → stemming."""
    # --- Regex utama ---
    URL_RE      = re.compile(r"(?:https?://|www\.)\S+")
    MENTION_RE  = re.compile(r"@\w+")
    # hashtag: simpan katanya, buang '#'
    HASHTAG_RE  = re.compile(r"#(\w+)")
    # emoji range umum
    EMOJI_RE    = re.compile(r"[\U0001F600-\U0001F64F\U0001F300-\U0001F5FF\U0001F680-\U0001F6FF\U0001F1E0-\U0001F1FF]", flags=re.UNICODE)
    # angka/uang/tanggal
    MONEY_RE    = re.compile(r"(rp\.?\s*|idr\s*)?\d{1,3}(?:[.,]\d{3})*(?:[.,]\d+)?\s*(?:ribu|jt|juta|m|milyar|miliar)?", re.IGNORECASE)
    PERCENT_RE  = re.compile(r"\d+(?:[.,]\d+)?\s*%")
    DATE_RE     = re.compile(r"\b\d{1,2}[-/]\d{1,2}[-/]\d{2,4}\b")
    NUM_RE      = re.compile(r"\b\d+(?:[.,]\d+)?\b")
    # pengulangan karakter panjang bangeeet → maksimalkan 2
    REPEAT_RE   = re.compile(r"(.)\1{2,}")
    MULTISPACE  = re.compile(r"\s+")
    NON_ALNUM   = re.compile(r"[^0-9a-zA-Z\s]")

    # frasa & slang & domain
    PHRASE_MAP = {
        r"\b(gak|ga|nggak|ngga|tidak)\s+usah\b": "tidak perlu",
        r"\b(gak|ga|nggak|ngga|tidak)\s+mau\b": "tidak mau",
        r"\b(gak|ga|nggak|ngga|tidak)\s+bisa\b": "tidak bisa",
        r"\b(gak|ga|nggak|ngga|tidak)\s+ada\b": "tidak ada",
        r"\b(jangan|ga usah|gak usah)\s+pilih\b": "jangan pilih",
        r"\bnaik\s+gaji\b": "kenaikan gaji",
        r"\bgaji\s+naik\b": "kenaikan gaji",
        r"\b(naikin|naikkin)\s+gaji\b": "kenaikan gaji",
        r"\btidak\s+setuju\b": "tidak setuju",
    }
    SLANG_MAP = {
        r"\bga?k?\b": "tidak", r"\bngg?ak\b": "tidak", r"\bengga\b": "tidak",
        r"\bgk\b": "tidak", r"\bt?dk\b": "tidak", r"\bgada\b": "tidak ada",
        r"\bgpp\b": "tidak apa", r"\bblm\b": "belum", r"\bsdh\b": "sudah",
        r"\budh\b": "sudah", r"\buda\b": "sudah", r"\bjd[i]?\b": "jadi",
        r"\bjg\b": "juga", r"\bttp\b": "tetap", r"\btp|tpi\b": "tapi",
        r"\bkrn\b": "karena", r"\bkrna\b": "karena", r"\bklo\b": "kalau",
        r"\bklu\b": "kalau", r"\bkl\b": "kalau", r"\butk\b": "untuk",
        r"\bbuat\b": "untuk", r"\bdg(n)?\b": "dengan", r"\bdr\b": "dari",
        r"\bdlm\b": "dalam", r"\bsm\b": "sama", r"\bsma\b": "sama",
        r"\bsmua\b": "semua", r"\bbkn\b": "bukan", r"\bbgt\b": "banget",
        r"\bsgt\b": "sangat", r"\bmsh\b": "masih", r"\bdoang\b": "saja",
        r"\baja\b": "saja", r"\baj\b": "saja", r"\bcmn\b": "cuma",
        r"\bmn\b": "mana", r"\bdmn\b": "dimana", r"\bpd\b": "pada",
        r"\bsbg\b": "sebagai", r"\btrs\b": "terus", r"\bspy\b": "supaya",
        r"\bspt\b": "seperti", r"\byg\b": "yang", r"\bdpt\b": "dapat",
        r"\bkrg\b": "kurang", r"\bbbrp\b": "beberapa",
        r"\bmakasih|mksh|thx|thanks\b": "terima kasih",
        r"\bgua\b|\bgw\b": "saya", r"\bsy\b": "saya", r"\bkm\b": "kamu",
        r"\blu|loe\b": "kamu", r"\bkte\b": "kita", r"\bmrk\b": "mereka",
        # Jawa populer:
        r"\bora\b": "tidak", r"\bwes|wis\b": "sudah", r"\bopo\b": "apa", r"\bjo\b": "jangan",
        r"\bsepiro\b": "seberapa", r"\bmugo\b": "semoga", r"\bngene\b": "begini",
        r"\bsengsoro\b": "sengsara", r"\brekoso\b": "susah", r"\bngapusi\b": "bohong",
        r"\braimu\b": "wajahmu",
        # kata tertawa → satu token
        r"\bw?k?w?k+w*\b": "haha", r"\bxixi+\b": "haha", r"\bhehe+\b": "haha", r"\bhaha+\b": "haha",
        # bentuk lisan ke baku
        r"\bbubarin\b": "bubarkan", r"\bpecatin\b": "pecat", r"\bnaikin\b": "naikkan",
        r"\bngabisin\b": "menghabiskan", r"\bngurusin\b": "mengurus",
    }
    DOMAIN_MAP = {
        r"\bdewan perwakilan rakyat\b": "dpr",
        r"\banggota dpr(ri)?\b": "dpr",
        r"\banggota dewan\b": "dpr",
        r"\bwakil rakyat\b": "dpr",
        r"\bparlemen\b": "dpr",
        r"\bsenayan\b": "dpr",
        r"\btukin(n)?\b": "tunjangan",
        r"\btunjangan kinerja\b": "tunjangan",
        r"\bkenaikan\s+gaji\b": "kenaikan gaji",
        r"\bnaik gaji\b": "kenaikan gaji",
        r"\bkorupsi(an)?\b": "korupsi",
        r"\bmerampok|rampok\b": "rampok",
        r"\buang negara\b": "apbn",
        r"\bpajak\b": "pajak",
    }

    # emoji sederhana → token sentimen (minimal)
    EMOJI_POS = re.compile(r"[😃😄😁🙂😊😍❤️👍🥳✨⚡️⭐️🎉]", re.UNICODE)
    EMOJI_NEG = re.compile(r"[😡🤬😠😞😢😭👎💢🤮]", re.UNICODE)

    def __init__(self):
        # METHOD: TextNormalizer.__init__ — inisialisasi stemmer dan stopword set
        self.stemmer = StemmerFactory().create_stemmer()
        base_stop = set(StopWordRemoverFactory().get_stop_words())
        # hapus negasi dari stopword bawaan agar tidak terhapus
        base_stop = {w for w in base_stop if w not in NEGATION_WORDS}
        self.stopwords = base_stop | EXTRA_STOPS

    @staticmethod
    def _apply_map(text: str, mapping: dict) -> str:
        # METHOD: _apply_map — terapkan mapping regex→pengganti (frasa/slang/domain)
        for pat, rep in mapping.items():
            text = re.sub(pat, rep, text, flags=re.IGNORECASE)
        return text

    def _strip_noise(self, t: str) -> str:
        # METHOD: _strip_noise — hapus URL/mention, ganti emoji/angka/uang/tanggal dengan token
        # simpan hashtag word
        t = self.HASHTAG_RE.sub(r"\1", t)
        t = self.URL_RE.sub(" ", t)
        t = self.MENTION_RE.sub(" ", t)
        # emoji → token sentimen
        t = self.EMOJI_POS.sub(" emoji_pos ", t)
        t = self.EMOJI_NEG.sub(" emoji_neg ", t)
        # angka/uang/tanggal
        t = self.MONEY_RE.sub(" <uang> ", t)
        t = self.PERCENT_RE.sub(" <persen> ", t)
        t = self.DATE_RE.sub(" <tanggal> ", t)
        t = self.NUM_RE.sub(" <angka> ", t)
        return t

    def _negation_binding(self, t: str) -> str:
        # METHOD: _negation_binding — gabungkan token negasi dengan kata setelahnya
        """
        Gabungkan negasi dengan kata sesudahnya: 'tidak setuju' → 'tidak_setuju'.
        Dilakukan sebelum stopword removal & stemming agar konteks terjaga.
        """
        tokens = t.split()
        out = []
        i = 0
        while i < len(tokens):
            w = tokens[i]
            if w in NEGATION_WORDS and i + 1 < len(tokens):
                nxt = tokens[i+1]
                out.append(f"{w}_{nxt}")
                i += 2
            else:
                out.append(w)
                i += 1
        return " ".join(out)

    def _remove_stopwords(self, t: str) -> str:
        # METHOD: _remove_stopwords — hapus stopword kecuali negasi yang dipertahankan
        return " ".join([w for w in t.split() if w not in self.stopwords])

    def clean(self, text: str) -> str:
        # METHOD: clean — pipeline pembersihan lengkap yang menggabungkan semua langkah
        if not isinstance(text, str):
            return ""
        # 1) normalisasi dasar
        t = unidecode(text).lower().strip()
        # 2) buang noise (url/mention/emoji/angka/uang/tanggal)
        t = self._strip_noise(t)
        # 3) reduce panjang karakter: lammaaa → lammaa
        t = self.REPEAT_RE.sub(r"\1\1", t)
        # 4) hilangkan simbol non-alfanum kecuali spasi
        t = self.NON_ALNUM.sub(" ", t)
        # 5) frasa → slang → domain
        t = self._apply_map(t, self.PHRASE_MAP)
        t = self._apply_map(t, self.SLANG_MAP)
        t = self._apply_map(t, self.DOMAIN_MAP)
        # 6) binding negasi (sebelum stopword & stemming)
        t = self._negation_binding(t)
        # 7) rapikan spasi
        t = self.MULTISPACE.sub(" ", t).strip()
        # 8) stopword removal (custom, negasi dipertahankan)
        t = self._remove_stopwords(t)
        # 9) stemming (akan ikut stem 'tidak_setuju' → 'tidak_setuju' tetap aman)
        #    Agar token dengan underscore tidak kacau, stem per sub-token:
        stemmed_tokens = []
        for tok in t.split():
            if "_" in tok:
                parts = tok.split("_")
                parts = [self.stemmer.stem(p) for p in parts]
                stemmed_tokens.append("_".join(parts))
            else:
                stemmed_tokens.append(self.stemmer.stem(tok))
        t = " ".join(stemmed_tokens)
        # 10) rapikan final
        t = self.MULTISPACE.sub(" ", t).strip()
        return t

# instance global sesuai import di routes.py
normalizer = TextNormalizer()

# ====== Helper untuk pipeline (opsional, tapi sangat berguna) ======
def clean_series(s: pd.Series) -> pd.Series:
    # METHOD: clean_series — vektorisasi pemanggilan `normalizer.clean` ke Series
    """Vectorized cleaning untuk kolom teks."""
    return s.astype(str).fillna("").map(normalizer.clean)

def finalize_dataframe(df: pd.DataFrame) -> pd.DataFrame:
    # METHOD: finalize_dataframe — finalisasi dataframe sebelum training (filtering, label normalisasi, dedup)
    """
    Langkah aman sebelum training:
    - keep kolom: weeks (jika ada), teks, clean, label
    - buang NA/kosong/duplikat
    - normalisasi label ke {positif, negatif, netral}
    - buang baris terlalu pendek (<=1 token)
    """
    cols_exist = set(df.columns)
    keep = (["weeks"] if "weeks" in cols_exist else []) + ["teks","clean","label"]
    out = df[keep].copy()

    # trimming dasar
    out["teks"]  = out["teks"].astype(str).str.strip()
    out["clean"] = out["clean"].astype(str).str.strip()
    out["label"] = out["label"].astype(str).str.strip().str.lower()

    # standardisasi label
    out["label"] = standardize_labels(out["label"])

    # drop kosong
    out = out.dropna(subset=["teks","clean","label"])
    out = out[(out["teks"].str.len() > 0) & (out["clean"].str.len() > 0)]

    # buang baris super-pendek yang tidak informatif (<= 1 token)
    out = out[out["clean"].str.split().map(len) > 1]

    # deduplikasi berdasarkan TULISAN mentah (opsi kuat, supaya tidak overfit)
    out = out.drop_duplicates(subset=["teks"]).reset_index(drop=True)
    return out
