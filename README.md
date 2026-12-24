# Invoice Automation — Production Scaffold
Android-first (Flutter) + FastAPI backend + Postgres + Redis queue.
Flow: Email / WhatsApp / Upload -> Object storage -> OCR (Document AI or Textract) -> Extraction normalizer -> Duplicate fingerprint -> PO 3-way match -> Rules engine -> Auto-post OR Human approval -> Tally / Zoho Books posting -> Audit log.

## Run backend
cp backend/.env.example backend/.env  # fill keys
docker compose up --build
API: http://localhost:8000/docs

## Run Flutter app
cd mobile && flutter pub get && flutter run --dart-define=API_BASE=http://10.0.2.2:8000

## What is real vs stub
Real: DB models, duplicate logic, PO matching, journal generation, approval state machine, webhook signature checks, OCR adapter interfaces + parsers, Zoho/Tally payload builders.
Needs your credentials: WhatsApp Business (Meta), Gmail/IMAP or SES inbound, Google Document AI / AWS Textract, Zoho OAuth, Tally Gateway (on-prem agent).
