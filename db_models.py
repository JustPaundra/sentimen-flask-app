# db_models.py
from datetime import datetime
from flask_sqlalchemy import SQLAlchemy
from flask_login import UserMixin
from werkzeug.security import generate_password_hash, check_password_hash
from sqlalchemy.dialects.mysql import INTEGER  # <-- penting

db = SQLAlchemy()

# ===================== Users =====================
class User(db.Model, UserMixin):
    __tablename__ = "users"
    id = db.Column(INTEGER(unsigned=True), primary_key=True, autoincrement=True)
    name = db.Column(db.String(120), nullable=False)
    email = db.Column(db.String(255), unique=True, index=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    role = db.Column(db.String(20), default="user", nullable=False)
    is_active = db.Column(db.Boolean, default=True, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    last_login_at = db.Column(db.DateTime, nullable=True)

    def set_password(self, raw: str) -> None:
        # METHOD: set_password — simpan hash password dengan werkzeug
        self.password_hash = generate_password_hash(raw)

    def check_password(self, raw: str) -> bool:
        # METHOD: check_password — verifikasi password dengan hash
        return check_password_hash(self.password_hash, raw)


# ===================== Datasets =====================
class Dataset(db.Model):
    __tablename__ = "datasets"
    id           = db.Column(db.Integer, primary_key=True)
    user_id      = db.Column(db.Integer, db.ForeignKey("users.id"), index=True)
    name         = db.Column(db.String(200), nullable=False)
    storage_path = db.Column(db.String(400), nullable=False)
    checksum     = db.Column(db.String(64), nullable=False, index=True)
    kind         = db.Column(db.String(20))  # train/test/raw
    n_rows       = db.Column(db.Integer)
    note         = db.Column(db.Text)
    created_at   = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)
    updated_at   = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)
    __table_args__ = (
        db.UniqueConstraint('user_id', 'checksum', name='uq_user_checksum'),
    )


# ===================== Preprocess Results =====================
class PreprocessResult(db.Model):
    __tablename__ = "preprocess_results"
    id = db.Column(db.Integer, primary_key=True)
    dataset_id = db.Column(db.Integer, db.ForeignKey("datasets.id", ondelete="CASCADE"),
                           nullable=False, index=True)
    pipeline_version = db.Column(db.String(32), nullable=False, default="pre-v1")
    path_xlsx = db.Column(db.String(400), nullable=False)
    n_rows = db.Column(db.Integer)
    counts_json = db.Column(db.Text)   # {'positif':..., 'negatif':..., 'netral':...}
    seconds = db.Column(db.Float)
    created_at = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)
    __table_args__ = (
        db.UniqueConstraint("dataset_id", "pipeline_version", name="uq_preproc_ds_ver"),
    )


# ===================== Models Registry (ARSIP MODEL) =====================
class ModelsRegistry(db.Model):
    __tablename__ = "models_registry"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), index=True, nullable=True)
    algo = db.Column(db.String(10), nullable=False)         # 'nb' atau 'svm'
    model_path = db.Column(db.String(400), nullable=False)  # contoh: models/nb_model_20251109.pkl
    params_json = db.Column(db.Text)                        # hyperparams/fitur (JSON string)
    is_active = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)


# ===================== Train Runs (LOG TRAINING) =====================
class TrainRun(db.Model):
    __tablename__ = "train_runs"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), index=True, nullable=True)
    algo = db.Column(db.String(10), nullable=False)              # 'nb' atau 'svm'
    split_ratio = db.Column(db.Float, nullable=False)            # misal 0.8
    n_train = db.Column(db.Integer)
    n_val = db.Column(db.Integer)
    accuracy = db.Column(db.Float)                               # 0..1
    report = db.Column(db.Text)                                  # classification report (teks)
    val_path = db.Column(db.String(400))                         # path file validasi (.xlsx)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)


# ===================== Test Runs (LOG TESTING) =====================
class TestRun(db.Model):
    __tablename__ = "test_runs"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), index=True, nullable=True)
    algo = db.Column(db.String(10), nullable=False)              # 'nb' atau 'svm'
    n_rows = db.Column(db.Integer)
    dist_json = db.Column(db.Text)                               # distribusi prediksi {'positif':.., 'netral':.., 'negatif':..}
    out_path = db.Column(db.String(400))                         # path file hasil (.xlsx)
    weeks_json = db.Column(db.Text)                              # opsional: untuk grafik mingguan {'weeks':[],'positif':[],'negatif':[],'netral':[]}
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
