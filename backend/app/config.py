"""Runtime configuration for the local development server."""

import os
from pathlib import Path

from dotenv import load_dotenv

BACKEND_DIR = Path(__file__).resolve().parents[1]
load_dotenv(BACKEND_DIR / ".env")
DATABASE_PATH = Path(os.getenv("DATABASE_PATH", str(BACKEND_DIR / "data" / "jobs.sqlite3")))
if not DATABASE_PATH.is_absolute():
    DATABASE_PATH = BACKEND_DIR / DATABASE_PATH

JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY", "local-development-secret-change-before-sharing")
ACCESS_TOKEN_MINUTES = int(os.getenv("ACCESS_TOKEN_MINUTES", "60"))
MAX_CV_SIZE_MB = max(1, int(os.getenv("MAX_CV_SIZE_MB", "10")))
MAX_CV_SIZE_BYTES = MAX_CV_SIZE_MB * 1024 * 1024
CORS_ORIGINS = [
    origin.strip()
    for origin in os.getenv("CORS_ORIGINS", "*").split(",")
    if origin.strip()
]
