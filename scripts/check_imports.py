"""Small script to verify numerical libs import successfully with limited threads.

Run this if you see OpenBLAS/blas_thread_init failures during app startup.
It sets the common thread-limiting environment variables and tries to import
numpy, scipy and sklearn; any errors will be printed to help debugging.
"""
import os
import sys

# match what we set in app.py — ensure these are in effect for this test
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_SET_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("NUMEXPR_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")

def try_import(name):
    try:
        module = __import__(name)
        print(f"OK: imported {name} (version: {getattr(module, '__version__', 'unknown')})")
        return True
    except Exception as exc:  # noqa: BLE001 - we want to show the exception
        print(f"FAILED: import {name} -> {exc!r}")
        return False

def main():
    names = ["numpy", "scipy", "sklearn"]
    success = True
    for n in names:
        if not try_import(n):
            success = False

    if not success:
        print("\nOne or more imports failed. Check system thread/process limits or reduce thread env vars further.")
        sys.exit(2)

    print("\nAll verified — numerical libraries imported without creating too many threads.")

if __name__ == '__main__':
    main()
