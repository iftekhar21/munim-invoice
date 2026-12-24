# Go-live checklist (in order)
1. Meta WhatsApp Business: create app, add WhatsApp, get Phone Number ID + permanent token, set webhook to https://YOUR_DOMAIN/webhooks/whatsapp with WHATSAPP_VERIFY_TOKEN, subscribe to messages. Vendors send invoice PDF/photo to this number.
2. Email: create invoices@yourdomain.com -> SES Inbound / Mailgun / SendGrid Inbound Parse -> POST /webhooks/email with x-ingest-secret header. Or poll IMAP every minute as fallback.
3. OCR: Google Document AI Invoice Parser (asia-south1) OR AWS Textract AnalyzeExpense (ap-south-1). Test on 50 real vendor invoices, tune normalize() mapping, set confidence threshold 0.85.
4. PO sync: nightly import POs + GRN from Tally/Zoho/ERP into purchase_orders table (CSV/API). Without this, matching cannot work.
5. Accounting: Zoho Books OAuth (refresh token) OR Tally: enable Tally Gateway port 9000 on office PC + small on-prem agent polling approved invoices (Tally has no cloud API).
6. Auth: add OTP/Google login + roles (uploader, approver, admin) before external rollout; approver != uploader for high value.
7. Deploy: backend on any VPS/cloud (Docker), HTTPS via Caddy/Nginx, daily DB backup, object storage (S3) instead of local disk.
8. Android release: flutter build appbundle, Play Console internal testing first.
Cost estimate (low volume, ~1,000 invoices/mo): OCR ₹1,500-4,000 + server ₹1,000-2,500 + WhatsApp conversations mostly free within 24h service window.
