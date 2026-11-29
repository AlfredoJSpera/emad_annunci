# Bacheca annunci di lavoro Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver an end-to-end local job board with FastAPI/SQLite and a Flutter Android client, plus root README instructions for development on a physical Android phone.

**Architecture:** One FastAPI process owns a small SQLite database containing company accounts, job postings, applications, and CV bytes. Flutter uses a configurable HTTP API client, secure local token storage, file picker and platform PDF opener; public candidate screens and authenticated company screens share the app shell.

**Tech Stack:** Python, FastAPI, Pydantic, SQLite, password hashing, JWT, Flutter/Dart, Material widgets, Android Studio.

**Spec:** `docs/superpowers/specs/2026-11-29-bacheca-lavoro-design.md`

## Global Constraints

- Backend is Python with FastAPI and Pydantic; persistence is SQLite.
- Frontend is Flutter and uses the widgets described in `flutter.txt`.
- Candidates do not register or log in.
- Companies register, log in and log out; company-only endpoints require authentication.
- A company can only read applications and CVs for its own jobs.
- Applications require first name, last name, email and a PDF CV; maximum PDF size is 10 MB.
- Persist PDF bytes in SQLite; no Firebase, Supabase, or other managed backend.
- README at repository root must give development steps for backend and for running on a physical Android phone using Android Studio.

## Review Focus

- Invalid or oversized CV uploads: reject before committing application data (Backend task).
- Cross-company application or CV access: return not found/forbidden without exposing the file (Backend task).
- Phone cannot reach a server bound only to localhost: bind to LAN and explain API URL configuration (README and Flutter tasks).
- Android blocks local HTTP traffic: allow it for this development app and clearly document it as development-only (Flutter and README tasks).
- Expired or malformed token: reject protected requests and return the client to a recoverable login state (Backend and Flutter tasks).

---

### Task 1: Backend project and persistent API

**Files:**
- Create: `backend/requirements.txt`
- Create: `backend/.env.example`
- Create: `backend/app/__init__.py`
- Create: `backend/app/config.py`
- Create: `backend/app/database.py`
- Create: `backend/app/schemas.py`
- Create: `backend/app/security.py`
- Create: `backend/app/main.py`
- Create: `backend/app/routes/__init__.py`
- Create: `backend/app/routes/auth.py`
- Create: `backend/app/routes/jobs.py`
- Create: `backend/app/routes/applications.py`
- Create: `backend/.gitignore`

**Interfaces:**
- `get_db() -> sqlite3.Connection` yields a configured connection with foreign keys enabled.
- `create_access_token(company_id: int) -> str` and `get_current_company(...) -> int` implement bearer JWT authentication.
- `POST /auth/register` accepts `{company_name, email, password}` and returns a company profile.
- `POST /auth/login` accepts `{email, password}` and returns `{access_token, token_type}`.
- `GET /jobs` and `GET /jobs/{job_id}` are public.
- `POST /jobs` and `GET /companies/me/jobs` require a bearer token.
- `POST /jobs/{job_id}/applications` accepts multipart `first_name`, `last_name`, `email`, and `cv` PDF.
- `GET /jobs/{job_id}/applications` and `GET /applications/{application_id}/cv` require ownership of the related job.

- [x] Create dependency and configuration files. Default database path is `backend/data/jobs.sqlite3`; secret is read from `JWT_SECRET_KEY`, with a safe development fallback only for local use.
- [x] Implement SQLite initialization for `companies`, `jobs`, and `applications`, including uniqueness, foreign keys, timestamps, CV BLOB, filename and MIME metadata.
- [x] Implement Pydantic request/response schemas and Argon2 password hashing with a JWT expiring token.
- [x] Implement public and company-only routes, parameterized SQL, ownership checks and useful HTTP errors.
- [x] Validate PDF extension, MIME, signature and 10 MB limit before inserting an application; return downloaded CV as `application/pdf` with a safe filename.
- [x] Run `python -m compileall app` from `backend/` and start the API; confirm `/docs` opens and SQLite initializes.

### Task 2: Flutter Android client

**Files:**
- Create: `flutter_app/` Flutter project (Android target)
- Create: `flutter_app/lib/main.dart`
- Create: `flutter_app/lib/models/`
- Create: `flutter_app/lib/services/api_client.dart`
- Create: `flutter_app/lib/services/session_store.dart`
- Create: `flutter_app/lib/screens/`
- Create: `flutter_app/lib/widgets/`
- Modify: `flutter_app/android/app/src/main/AndroidManifest.xml`
- Modify: `flutter_app/pubspec.yaml`

**Interfaces:**
- `ApiClient` uses `String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000')` for API base URL.
- Public API methods: `fetchJobs()`, `fetchJob(id)`, `submitApplication(jobId, candidate, pdfBytes, filename)`.
- Company API methods: `registerCompany(...)`, `login(...)`, `createJob(...)`, `fetchMyJobs()`, `fetchApplications(jobId)`, `downloadCv(applicationId)`.
- `SessionStore` persists and clears the JWT securely on-device.

- [x] Generate the Flutter Android project and add compatible `http`, `flutter_secure_storage`, `file_picker`, `path_provider`, and `open_filex` dependencies.
- [x] Implement API models, `ApiClient`, configurable base URL and secure token storage; send PDF bytes with multipart upload and handle binary download.
- [x] Implement public job board and detail using `MaterialApp`, `Scaffold`, `AppBar`, `FutureBuilder`, `ListView`, `Card`, `Padding` and adaptive layout widgets.
- [x] Implement candidate application form, PDF selection, validation, upload progress and confirmation.
- [x] Implement company registration/login, protected home, job creation, owned jobs, applications list and CV download/open, with logout clearing token and returning to public board.
- [x] Add visible loading, empty, error, and success states; handle expired token by clearing session and showing login.
- [x] Enable local cleartext HTTP only for this development Android app; run `flutter pub get`, `flutter analyze`, and `flutter build apk --debug`.

### Task 3: Root README development guide

**Files:**
- Create: `README.md`

**Interfaces:**
- Backend commands refer to `backend/`, Python venv, dependency installation and Uvicorn reload on `0.0.0.0:8000`.
- Flutter commands refer to `flutter_app/`, Android Studio and physical-device `flutter run`.
- `API_BASE_URL` is passed via `--dart-define`; on a physical phone it uses the development computer's LAN IP.

- [x] Document prerequisites: Python, Flutter SDK, Android Studio with Android SDK/platform tools, USB debugging or wireless debugging, and phone/computer on same LAN.
- [x] Document backend setup, environment variables, first run, automatic reload, docs endpoint, and persistent SQLite path.
- [x] Document opening `flutter_app/` in Android Studio, selecting the phone, running from the IDE, and equivalent CLI commands.
- [x] Explain finding the development computer's LAN IP, using it in `API_BASE_URL`, binding backend to all interfaces, and allowing port 8000 through the local firewall.
- [x] Explain emulator URL as a separate alternative and troubleshooting for USB authorization, Wi-Fi isolation and Android cleartext traffic.
- [x] Read through every command in the README against the created directory names and run the safe local setup commands available in the environment.

### Task 4: End-to-end development handoff

**Files:**
- Modify: `README.md`
- Modify: any backend/frontend files required by manual integration findings

- [x] Start backend and confirm OpenAPI lists all routes.
- [ ] Use a physical Android phone to verify the app launches and completes its screen flows.
- [x] Walk through S1, S2 and S3 through the backend API; the physical-device UI pass remains unavailable in this environment.
- [x] Confirm persistence by restarting the backend and retrieving created records.
- [x] Confirm company ownership checks and PDF validation behavior through the API.
- [x] Update README with development-only HTTP and the device connection steps.

**Device limitation:** `flutter doctor -v` reports Linux and Chrome only, and ADB cannot access a connected phone in this environment. The debug APK builds successfully; launching and tapping through the app on a physical handset remains the one manual step for the developer.
