# AegisVault Online Banking System (Sandbox MVP)

A security-focused online banking MVP built with **React (Vite + TypeScript)**, **Python (FastAPI)**, and **SQLite** using an immutable double-entry ledger, AES-256-GCM at-rest field encryption, Argon2id password hashing, TOTP multi-factor authentication, and swappable hexagonal ports for core ledger and payment rails.

> **Disclaimer:** Uses mock/sandbox account, ledger, and payment-rails data only. No real banking backend or live funds are connected.

## Architecture & Swappable Backend Ports

- `backend/app/ports/ledger.py` (`LedgerPort`) &rarr; implemented by `backend/app/adapters/mock_ledger.py` (`SqliteDoubleEntryLedgerAdapter`).
- `backend/app/ports/payments.py` (`PaymentRailsPort`) &rarr; implemented by `backend/app/adapters/mock_payments.py` (`MockPaymentRailsAdapter`).
- Replace these adapters in `backend/app/api/deps.py`, `backend/app/api/transfers.py`, and `backend/app/api/billpay.py` to integrate a real core banking ledger or ACH/FedNow payment processor without changing API contracts or UI code.

## Security Controls Implemented

- **At-Rest Encryption:** HKDF-SHA256 subkeys + AES-256-GCM (`v1:` envelope) with Associated Authenticated Data (`table:column`) for PII (`email`, `full_name`, `phone`, `address`), TOTP secrets, bank account/routing numbers, external transfer recipients, and bill payees; HMAC-SHA256 blind indexes for deterministic lookups.
- **In-Transit Encryption & Hardening:** Security headers (`CSP`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, optional `HSTS`), plus `backend/scripts/gen_dev_cert.py` to serve Uvicorn over HTTPS locally.
- **Authentication & Session Management:** Argon2id password hashing, 5-attempt account lockout, TOTP MFA (RFC 6238 QR + recovery codes), HttpOnly `SameSite=Lax` server-side sessions with idle & absolute expiration, per-session CSRF tokens rotated on MFA elevation, and device revocation.
- **Double-Entry Ledger & Audit Trail:** Integer-cent accounting with `SUM(DEBIT) == SUM(CREDIT)` enforcement, idempotency keys, `BEGIN IMMEDIATE` transaction locking, and SQLite triggers preventing `UPDATE`/`DELETE` on `ledger_journals`, `ledger_entries`, and hash-chained `audit_logs`.

## Running Locally

### 1. Backend (FastAPI + SQLite)

```powershell
cd backend
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --port 8000
```

*(Optional HTTPS in transit)*:
```powershell
.\.venv\Scripts\python.exe scripts\gen_dev_cert.py
.\.venv\Scripts\python.exe -m uvicorn app.main:app --port 8000 --ssl-keyfile .dev_certs\localhost.key --ssl-certfile .dev_certs\localhost.crt
```

### 2. Frontend (React + Vite)

```powershell
cd frontend
npm run dev
```

Open `http://localhost:5173`. On the login page, click **Fill Demo Credentials** (and **Autofill** on the dev sandbox TOTP helper) or register a new sandbox user with your own authenticator app.

## Running Tests

```powershell
cd backend
.\.venv\Scripts\python.exe -m pytest -v
```
