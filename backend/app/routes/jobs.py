"""Public job board and company job management routes."""

import sqlite3
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status

from app.database import get_db
from app.schemas import JobCreate, JobOut
from app.security import CurrentCompany

router = APIRouter(tags=["Annunci"])
Db = Annotated[sqlite3.Connection, Depends(get_db)]
JOB_SELECT = """
    SELECT jobs.id, jobs.company_id, companies.company_name, jobs.title, jobs.description, jobs.created_at
    FROM jobs JOIN companies ON companies.id = jobs.company_id
"""


@router.get("/jobs", response_model=list[JobOut])
def list_jobs(db: Db) -> list[JobOut]:
    rows = db.execute(JOB_SELECT + " ORDER BY jobs.created_at DESC, jobs.id DESC").fetchall()
    return [JobOut(**dict(row)) for row in rows]


@router.get("/jobs/{job_id}", response_model=JobOut)
def get_job(job_id: int, db: Db) -> JobOut:
    row = db.execute(JOB_SELECT + " WHERE jobs.id = ?", (job_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Annuncio non trovato.")
    return JobOut(**dict(row))


@router.post("/jobs", response_model=JobOut, status_code=status.HTTP_201_CREATED)
def create_job(payload: JobCreate, company_id: CurrentCompany, db: Db) -> JobOut:
    cursor = db.execute(
        "INSERT INTO jobs (company_id, title, description) VALUES (?, ?, ?)",
        (company_id, payload.title, payload.description),
    )
    db.commit()
    row = db.execute(JOB_SELECT + " WHERE jobs.id = ?", (cursor.lastrowid,)).fetchone()
    return JobOut(**dict(row))


@router.get("/companies/me/jobs", response_model=list[JobOut])
def list_company_jobs(company_id: CurrentCompany, db: Db) -> list[JobOut]:
    rows = db.execute(
        JOB_SELECT + " WHERE jobs.company_id = ? ORDER BY jobs.created_at DESC, jobs.id DESC",
        (company_id,),
    ).fetchall()
    return [JobOut(**dict(row)) for row in rows]
