# auth.py
from __future__ import annotations
from urllib.parse import urlparse, urljoin

from flask import Blueprint, render_template, request, redirect, url_for, flash
from flask_login import (
    LoginManager, login_user, logout_user, login_required,
    current_user, UserMixin
)
from db_models import db, User

# === LoginManager ===
login_manager = LoginManager()
# view tujuan ketika user belum login
login_manager.login_view = "auth.login"
# MATIKAN pesan default "Please log in to access this page."
login_manager.login_message = None
# (opsional) kategori jika kamu ingin tetap menampilkan pesan custom sendiri
login_manager.login_message_category = "warning"

# kompatibel dgn flask-login (opsional, tak dipakai langsung)
class UserAdapter(UserMixin):
    pass

@login_manager.user_loader
def load_user(user_id: str):
    # METHOD: load_user — loader untuk flask-login, kembalikan User berdasarkan id
    return db.session.get(User, int(user_id))


# === Blueprint Auth ===
# Tidak perlu template_folder di sini; kita pakai folder template global app
bp = Blueprint("auth", __name__)

def _is_safe_url(target: str) -> bool:
    # METHOD: _is_safe_url — validasi URL tujuan agar tidak open-redirect
    """Cegah open-redirect; hanya izinkan redirect ke host yang sama."""
    if not target:
        return False
    ref_url = urlparse(request.host_url)
    test_url = urlparse(urljoin(request.host_url, target))
    return (test_url.scheme in ("http", "https")) and (ref_url.netloc == test_url.netloc)


@bp.route("/register", methods=["GET", "POST"])
def register():
    # METHOD: register — handler registrasi user (route)
    if current_user.is_authenticated:
        # User sudah login → bawa ke dashboard
        return redirect(url_for("index"))

    if request.method == "POST":
        name = request.form.get("name", "").strip()
        email = request.form.get("email", "").strip().lower()
        password = request.form.get("password", "")
        password2 = request.form.get("password2", "")  # boleh kosong jika form-mu tidak pakai konfirmasi

        if not name or not email or not password:
            flash("Nama, email, dan password wajib diisi.", "danger")
            return redirect(url_for("auth.register"))
        if password2 and (password != password2):
            flash("Konfirmasi password tidak cocok.", "danger")
            return redirect(url_for("auth.register"))
        if db.session.query(User).filter_by(email=email).first():
            flash("Email sudah terdaftar.", "danger")
            return redirect(url_for("auth.register"))

        u = User(name=name, email=email)
        u.set_password(password)
        db.session.add(u)
        db.session.commit()

        login_user(u)
        flash("Registrasi sukses. Anda sudah login.", "success")

        next_url = request.args.get("next") or request.form.get("next")
        if not _is_safe_url(next_url):
            next_url = None
        return redirect(next_url or url_for("index"))

    # TAMPILKAN HALAMAN AUTH KHUSUS (tanpa sidebar)
    return render_template("auth/register.html")


@bp.route("/login", methods=["GET", "POST"])
def login():
    # METHOD: login — handler login (route)
    if current_user.is_authenticated:
        return redirect(url_for("index"))

    if request.method == "POST":
        email = request.form.get("email", "").strip().lower()
        password = request.form.get("password", "")
        remember = bool(request.form.get("remember"))

        user = db.session.query(User).filter_by(email=email).first()
        if not user or not user.check_password(password) or not user.is_active:
            flash("Email atau password salah.", "danger")
            return redirect(url_for("auth.login", next=request.args.get("next")))

        login_user(user, remember=remember)
        flash("Login berhasil.", "success")

        next_url = request.args.get("next") or request.form.get("next")
        if not _is_safe_url(next_url):
            next_url = None
        return redirect(next_url or url_for("index"))

    return render_template("auth/login.html")


@bp.route("/logout")
@login_required
def logout():
    # METHOD: logout — handler logout (route)
    logout_user()
    flash("Anda telah logout.", "info")
    return redirect(url_for("auth.login"))


def init_auth(app):
    # METHOD: init_auth — inisialisasi LoginManager dan register blueprint
    """Inisialisasi komponen auth dan register blueprint."""
    login_manager.init_app(app)
    # kalau ingin centralize di sini juga tidak masalah (redundan aman):
    login_manager.login_view = "auth.login"
    login_manager.login_message = None
    login_manager.login_message_category = "warning"

    app.register_blueprint(bp)
