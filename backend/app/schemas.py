"""Validated request and response models."""

import re

from pydantic import BaseModel, ConfigDict, Field, field_validator


def validate_email(value: str) -> str:
    normalized = value.strip().lower()
    if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", normalized):
        raise ValueError("Inserisci un indirizzo email valido.")
    return normalized


class CompanyRegister(BaseModel):
    company_name: str = Field(min_length=2, max_length=120)
    email: str = Field(max_length=254)
    password: str = Field(min_length=10, max_length=128)

    @field_validator("email")
    @classmethod
    def email_is_valid(cls, value: str) -> str:
        return validate_email(value)

    @field_validator("company_name")
    @classmethod
    def company_name_is_trimmed(cls, value: str) -> str:
        trimmed = value.strip()
        if len(trimmed) < 2:
            raise ValueError("Il nome dell'azienda deve contenere almeno 2 caratteri.")
        return trimmed


class CompanyLogin(BaseModel):
    email: str
    password: str

    @field_validator("email")
    @classmethod
    def email_is_valid(cls, value: str) -> str:
        return validate_email(value)


class CompanyOut(BaseModel):
    id: int
    company_name: str
    email: str
    created_at: str
    model_config = ConfigDict(from_attributes=True)


class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"


class JobCreate(BaseModel):
    title: str = Field(min_length=3, max_length=160)
    description: str = Field(min_length=10, max_length=12000)

    @field_validator("title", "description")
    @classmethod
    def text_is_trimmed(cls, value: str) -> str:
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Questo campo è obbligatorio.")
        return trimmed


class JobOut(BaseModel):
    id: int
    company_id: int
    company_name: str
    title: str
    description: str
    created_at: str


class ApplicationOut(BaseModel):
    id: int
    job_id: int
    first_name: str
    last_name: str
    email: str
    cv_filename: str
    created_at: str
