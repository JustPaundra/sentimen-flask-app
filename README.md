# sentimen-flask-app — OpenBLAS / scikit-learn import fix

If you see messages like:

  OpenBLAS blas_thread_init: pthread_create failed for thread N of M: Resource temporarily unavailable

or the app hangs/throws during import from scikit-learn / scipy, the issue is usually that OpenBLAS (or other BLAS / MKL libs) tries to create many threads during import and the host restricts number of threads or processes.

Fix applied in this repository
----------------------------
- `app.py` now sets common environment variables early (before importing `routes` / `models`) to limit the number of threads used by OpenBLAS, MKL, OMP, NUMEXPR and macOS VECLIB to 1. This prevents import-time thread exhaustion on constrained hosts.
- A sanity-check script is added at `scripts/check_imports.py` which sets the same env vars and tries importing numpy/scipy/sklearn so you can reproduce or debug the issue locally.

How to use
----------
1. Run the check script locally from the repository root:

```powershell
python .\scripts\check_imports.py
```

2. If the imports succeed the script will print OK lines and exit 0. If not, it will print the import error and exit non-zero.

Tuning
------
- `OPENBLAS_NUM_THREADS`, `MKL_NUM_THREADS`, `OMP_NUM_THREADS`, `NUMEXPR_NUM_THREADS`, `VECLIB_MAXIMUM_THREADS` are commonly used variables. You can increase them from 1 to a higher number if your host has enough limits (but set them before importing numerical libraries).
- If you run under a WSGI server (Passenger, uWSGI, Gunicorn), prefer setting these environment variables in the service configuration or systemd unit so they apply before Python imports.

Further reading
---------------
- OpenBLAS pthread_create and thread limits — typically shows as pthread_create failed for thread ...: Resource temporarily unavailable.
- threadpool / OpenBLAS / MKL environment variable docs.
