"""Candidate submissions and private company application review routes."""

import sqlite3
from pathlib import Path
from typing import Annotated
from urllib.parse import quote

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from fastapi.responses import Response

from app.config import MAX_CV_SIZE_BYTES, MAX_CV_SIZE_MB
from app.database import get_db
from app.schemas import ApplicationOut, validate_email
from app.security import CurrentCompany

router = APIRouter(tags=["Candidature"])
Db = Annotated[sqlite3.Connection, Depends(get_db)]


@router.post("/jobs/{job_id}/applications", status_code=status.HTTP_201_CREATED)
async def submit_application(
    job_id: int,
    first_name: Annotated[str, Form(min_length=1, max_length=100)],
    last_name: Annotated[str, Form(min_length=1, max_length=100)],
    email: Annotated[str, Form(max_length=254)],
    cv: Annotated[UploadFile, File()],
    db: Db,
) -> dict[str, int | str]:
    job = db.execute("SELECT id FROM jobs WHERE id = ?", (job_id,)).fetchone()
    if job is None:
        raise HTTPException(status_code=404, detail="Annuncio non trovato.")
    try:
        email = validate_email(email)
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from None
    first_name = first_name.strip()
    last_name = last_name.strip()
    if not first_name or not last_name:
        raise HTTPException(status_code=422, detail="Nome e cognome sono obbligatori.")
    filename = Path(cv.filename or "curriculum.pdf").name
    if Path(filename).suffix.lower() != ".pdf" or cv.content_type != "application/pdf":
        raise HTTPException(status_code=415, detail="Carica un file PDF.")
    content = await cv.read(MAX_CV_SIZE_BYTES + 1)
    if len(content) > MAX_CV_SIZE_BYTES:
        raise HTTPException(
            status_code=413,
            detail=f"Il curriculum supera il limite di {MAX_CV_SIZE_MB} MB.",
        )
    if not content.startswith(b"%PDF-"):
        raise HTTPException(status_code=415, detail="Il file selezionato non sembra un PDF valido.")
    cursor = db.execute(
        """INSERT INTO applications
           (job_id, first_name, last_name, email, cv_filename, cv_mime_type, cv_data)
           VALUES (?, ?, ?, ?, ?, 'application/pdf', ?)""",
        (job_id, first_name, last_name, email, filename, content),
    )
    db.commit()
    return {"id": cursor.lastrowid, "message": "Candidatura inviata con successo."}


@router.get("/jobs/{job_id}/applications", response_model=list[ApplicationOut])
def list_applications(job_id: int, company_id: CurrentCompany, db: Db) -> list[ApplicationOut]:
    owns_job = db.execute(
        "SELECT id FROM jobs WHERE id = ? AND company_id = ?", (job_id, company_id)
    ).fetchone()
    if owns_job is None:
        raise HTTPException(status_code=404, detail="Annuncio non trovato.")
    rows = db.execute(
        """SELECT id, job_id, first_name, last_name, email, cv_filename, created_at
           FROM applications WHERE job_id = ? ORDER BY created_at DESC, id DESC""",
        (job_id,),
    ).fetchall()
    return [ApplicationOut(**dict(row)) for row in rows]


@router.get("/applications/{application_id}/cv")
def download_cv(application_id: int, company_id: CurrentCompany, db: Db) -> Response:
    row = db.execute(
        """SELECT applications.cv_data, applications.cv_filename
           FROM applications JOIN jobs ON jobs.id = applications.job_id
           WHERE applications.id = ? AND jobs.company_id = ?""",
        (application_id, company_id),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Curriculum non trovato.")
    safe_filename = quote(Path(row["cv_filename"]).name)
    return Response(
        content=row["cv_data"],
        media_type="application/pdf",
        headers={"Content-Disposition": f"attachment; filename*=UTF-8''{safe_filename}"},
    )
