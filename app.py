# app.py
from __future__ import annotations
import os
from pathlib import Path
from flask import Flask

# IMPORTANT: limit BLAS/threadpool threads before importing any heavy
# numerical libraries (sklearn/scipy/numpy) — these start internal thread
# pools during import which can fail on hosts with low process/thread limits
# (see OpenBLAS errors about pthread_create / RLIMIT_NPROC).
#
# We set a conservative 1-thread limit for commonly used thread pools so the
# web app will not crash during module import on constrained hosts.
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_SET_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("NUMEXPR_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")

from routes import register_routes, ensure_dirs
from auth import init_auth
from db_models import db

os.environ

def create_app() -> Flask:
    # METHOD: create_app — buat objek Flask, konfigurasi DB, inisialisasi extension
    ensure_dirs()
    app = Flask(__name__)
    app.config["SECRET_KEY"] = "dev-secret-key-change-this"

    # --- KONFIG MYSQL LARAGON ---
    MYSQL_USER = os.getenv("MYSQL_USER", "root")
    MYSQL_PASS = os.getenv("MYSQL_PASSWORD", "")
    MYSQL_HOST = os.getenv("MYSQL_HOST", "127.0.0.1")
    MYSQL_PORT = os.getenv("MYSQL_PORT", "3306")
    MYSQL_DB   = os.getenv("MYSQL_DB", "sentimen_app")

    app.config["SQLALCHEMY_DATABASE_URI"] = (
        f"mysql+pymysql://{MYSQL_USER}:{MYSQL_PASS}@{MYSQL_HOST}:{MYSQL_PORT}/{MYSQL_DB}?charset=utf8mb4"
    )
    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
    app.config["SQLALCHEMY_ECHO"] = True

    # init extensions
    db.init_app(app)
    init_auth(app)          # inisialisasi auth (login_manager + blueprint)
    register_routes(app)    # route aplikasi utama

    with app.app_context():
        db.create_all()

    return app

if __name__ == "__main__":
    app = create_app()
    print("DB URL:", app.config["SQLALCHEMY_DATABASE_URI"])
    app.run(debug=True)
    # METHOD: __main__ guard — jalankan aplikasi jika file ini dieksekusi langsung
