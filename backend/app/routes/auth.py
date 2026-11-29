"""Company registration and login routes."""

import sqlite3
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status

from app.database import get_db
from app.schemas import CompanyLogin, CompanyOut, CompanyRegister, TokenOut
from app.security import create_access_token, hash_password, verify_password

router = APIRouter(prefix="/auth", tags=["Autenticazione azienda"])
Db = Annotated[sqlite3.Connection, Depends(get_db)]


@router.post("/register", response_model=CompanyOut, status_code=status.HTTP_201_CREATED)
def register_company(payload: CompanyRegister, db: Db) -> CompanyOut:
    try:
        cursor = db.execute(
            "INSERT INTO companies (company_name, email, password_hash) VALUES (?, ?, ?)",
            (payload.company_name, payload.email, hash_password(payload.password)),
        )
        db.commit()
    except sqlite3.IntegrityError:
        raise HTTPException(status_code=409, detail="Esiste già un account con questa email.") from None
    row = db.execute(
        "SELECT id, company_name, email, created_at FROM companies WHERE id = ?", (cursor.lastrowid,)
    ).fetchone()
    return CompanyOut(**dict(row))


@router.post("/login", response_model=TokenOut)
def login_company(payload: CompanyLogin, db: Db) -> TokenOut:
    company = db.execute(
        "SELECT id, password_hash FROM companies WHERE email = ? COLLATE NOCASE", (payload.email,)
    ).fetchone()
    if company is None or not verify_password(payload.password, company["password_hash"]):
        raise HTTPException(status_code=401, detail="Email o password non corretti.")
    return TokenOut(access_token=create_access_token(company["id"]))
