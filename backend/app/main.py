import os, hashlib, hmac, shutil
from decimal import Decimal
from fastapi import FastAPI, UploadFile, Request, HTTPException, Depends
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, Session
from .models import Base, Invoice, Audit
from . import engine as eng
db_engine=create_engine(os.environ["DATABASE_URL"]); Base.metadata.create_all(db_engine)
SessionLocal=sessionmaker(bind=db_engine)
app=FastAPI(title="Invoice Automation")
def db():
    s=SessionLocal()
    try: yield s
    finally: s.close()
def save(channel, filename, data:bytes, source_ref=None):
    os.makedirs(os.getenv("STORAGE_DIR","/tmp/uploads"), exist_ok=True)
    path=os.path.join(os.getenv("STORAGE_DIR","/tmp/uploads"), f"{hashlib.sha256(data).hexdigest()[:16]}_{filename}")
    open(path,"wb").write(data); return path
def enqueue(invoice_id):
    import redis, json; redis.from_url(os.environ["REDIS_URL"]).lpush("invoice_jobs", json.dumps({"invoice_id":invoice_id}))
@app.post("/invoices/upload")
async def upload(file:UploadFile, s:Session=Depends(db)):
    data=await file.read(); inv=Invoice(channel="upload", file_path=save("upload",file.filename,data)); s.add(inv); s.commit(); enqueue(inv.id)
    return {"id":inv.id,"status":inv.status}
@app.post("/webhooks/email")
async def email_webhook(req:Request, s:Session=Depends(db)):
    # Point SES inbound / Mailgun / SendGrid Inbound Parse here; verify shared secret.
    if req.headers.get("x-ingest-secret")!=os.getenv("EMAIL_INGEST_SECRET"): raise HTTPException(401)
    form=await req.form(); out=[]
    for k,v in form.items():
        if hasattr(v,"read"):
            data=await v.read(); inv=Invoice(channel="email", source_ref=f"{form.get('Message-Id')}:{v.filename}", file_path=save("email",v.filename,data)); s.add(inv); s.commit(); enqueue(inv.id); out.append(inv.id)
    return {"invoice_ids":out}
@app.get("/webhooks/whatsapp")
def wa_verify(req:Request):
    p=req.query_params
    if p.get("hub.verify_token")==os.getenv("WHATSAPP_VERIFY_TOKEN"): return int(p["hub.challenge"])
    raise HTTPException(403)
@app.post("/webhooks/whatsapp")
async def wa_webhook(req:Request, s:Session=Depends(db)):
    body=await req.body(); sig=req.headers.get("x-hub-signature-256","")
    expected="sha256="+hmac.new(os.getenv("WHATSAPP_APP_SECRET","").encode(), body, hashlib.sha256).hexdigest()
    if os.getenv("WHATSAPP_APP_SECRET") and not hmac.compare_digest(sig,expected): raise HTTPException(401)
    payload=await req.json()
    # Extract media id -> GET graph.facebook.com/v21.0/{media_id} -> download with WHATSAPP_ACCESS_TOKEN -> save -> enqueue
    # (implemented in worker helper; keep webhook fast, ack immediately)
    import redis, json; redis.from_url(os.environ["REDIS_URL"]).lpush("whatsapp_events", json.dumps(payload))
    return {"ok":True}
@app.get("/invoices")
def list_invoices(status:str|None=None, s:Session=Depends(db)):
    q=s.query(Invoice); 
    if status: q=q.filter_by(status=status)
    return [{"id":i.id,"channel":i.channel,"status":i.status,"vendor":i.vendor_name,"invoice_no":i.invoice_no,"total":str(i.total) if i.total else None,"exceptions":i.exceptions} for i in q.order_by(Invoice.id.desc()).limit(100)]
@app.get("/invoices/{id}")
def get_invoice(id:int, s:Session=Depends(db)):
    i=s.get(Invoice,id) or (_ for _ in ()).throw(HTTPException(404))
    return {"id":i.id,"status":i.status,"vendor":i.vendor_name,"gstin":i.gstin,"invoice_no":i.invoice_no,"po_number":i.po_number,"total":str(i.total),"line_items":i.line_items,"confidence":i.confidence,"exceptions":i.exceptions,"journal":eng.journal(i) if i.subtotal else []}
@app.post("/invoices/{id}/approve")
def approve(id:int, s:Session=Depends(db)):
    i=s.get(Invoice,id); i.status="approved"; s.add(Audit(invoice_id=id,action="approved",actor="approver")); s.commit(); enqueue(id); return {"status":i.status}
@app.post("/invoices/{id}/reject")
def reject(id:int, s:Session=Depends(db)):
    i=s.get(Invoice,id); i.status="rejected"; s.add(Audit(invoice_id=id,action="rejected",actor="approver")); s.commit(); return {"status":i.status}
