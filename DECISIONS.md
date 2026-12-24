# Decisions made for you (change later anytime)
| Area | Chosen | Why |
|---|---|---|
| OCR | Google Document AI Invoice Parser | Best on Indian GST invoices, PDFs + WhatsApp photos, per-field confidence |
| Accounting | Zoho Books (primary), Tally kept as optional | Zoho has a real cloud API, no office PC agent needed. Tally code stays if you switch |
| PO source | Excel/CSV import + add PO in app | Works day 1 without ERP integration. Import format in samples/purchase_orders.csv |
| Email | Dedicated inbox invoices@YOURDOMAIN -> webhook | Vendors just forward invoices, no app needed for them |
| WhatsApp | YOUR number, placeholder in config | You only paste number + token in ONE place: backend/.env |
| Auth | Mobile OTP later; roles uploader/approver/admin in DB now | Don't block launch on auth plumbing |
| Hosting | Single VPS + Docker + Caddy HTTPS | Cheapest reliable start, ~Rs 1,000-2,500/mo |
| Auto-approve | Up to Rs 50,000, price variance up to 5% | Safe starting limits, editable in .env |
