import os, json, redis, asyncio
from decimal import Decimal
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from .models import Invoice, Audit
from .ocr import extract
from . import engine as eng
from .accounting import post_zoho, post_tally
S=sessionmaker(bind=create_engine(os.environ["DATABASE_URL"]))
r=redis.from_url(os.environ["REDIS_URL"])
def process(invoice_id):
    s=S(); inv=s.get(Invoice, invoice_id)
    if inv.status=="approved": # posting stage
        lines=eng.journal(inv, tds_rate=Decimal(os.getenv("TDS_RATE_PCT","2")))
        # asyncio.run(post_zoho(inv, lines))  # enable one
        # asyncio.run(post_tally(inv, lines))
        inv.status="posted"; s.add(Audit(invoice_id=inv.id,action="posted",detail={"journal":lines})); s.commit(); return
    data=extract(inv.file_path)
    for k in ["vendor_name","gstin","invoice_no","po_number"]:
        setattr(inv,k,data[k][0] or None)
    inv.subtotal=Decimal(str(data["subtotal"][0]).replace(",","") or 0); inv.total=Decimal(str(data["total"][0]).replace(",","") or 0)
    inv.line_items=data["line_items"]; inv.confidence=data["confidence"]; inv.fingerprint=eng.fingerprint(inv); s.commit()
    kind,dup_id=eng.find_duplicate(s,inv); ex=[]
    if kind: ex.append(f"DUPLICATE_{kind.upper()}:{dup_id}")
    ex+=eng.match_po(s,inv,float(os.getenv("PRICE_VARIANCE_TOLERANCE_PCT","5")))
    inv.exceptions=ex; inv.status=eng.route(inv,ex,Decimal(os.getenv("AUTO_APPROVE_LIMIT_INR","50000")))
    s.add(Audit(invoice_id=inv.id,action="processed",detail={"exceptions":ex})); s.commit()
    if inv.status=="approved": process(inv.id)
if __name__=="__main__":
    while True:
        _,msg=r.brpop("invoice_jobs"); process(json.loads(msg)["invoice_id"])
