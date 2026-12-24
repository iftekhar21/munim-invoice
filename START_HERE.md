# Start here — you only do 4 things
1. Open backend/.env.example, copy to backend/.env, paste your WhatsApp number where it says WHATSAPP_NUMBER=91XXXXXXXXXX
2. Create Meta app (developers.facebook.com) -> WhatsApp -> copy Phone Number ID, token, app secret into .env. Set webhook URL: https://YOUR_DOMAIN/webhooks/whatsapp , verify token: invoice-verify-123
3. Google Cloud -> Document AI -> create Invoice Parser processor -> paste project + processor ID into .env, put service-account key at secrets/gcp.json
4. Zoho Books -> Settings -> Developer -> create OAuth client -> paste 4 Zoho values into .env
Everything else is already decided (see DECISIONS.md).
Run: docker compose up --build   then import POs: docker compose exec api python -m app.po_import /samples/purchase_orders.csv
Test without any keys: upload flow + duplicate/PO/journal logic work once OCR key is added; before that use the prototype app to see the full flow.
