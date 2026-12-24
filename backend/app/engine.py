import hashlib, re
from decimal import Decimal
def fingerprint(inv): 
    raw=f"{(inv.gstin or '').upper()}|{re.sub(r'[^A-Z0-9]','',(inv.invoice_no or '').upper())}|{inv.total}|{inv.invoice_date}"
    return hashlib.sha256(raw.encode()).hexdigest()
def find_duplicate(db, inv):
    from .models import Invoice
    exact=db.query(Invoice).filter(Invoice.fingerprint==inv.fingerprint, Invoice.id!=inv.id).first()
    if exact: return ("exact", exact.id)
    near=db.query(Invoice).filter(Invoice.gstin==inv.gstin, Invoice.total==inv.total, Invoice.invoice_date==inv.invoice_date, Invoice.id!=inv.id).first()
    return ("near", near.id) if near else (None, None)
def match_po(db, inv, tolerance_pct=5):
    from .models import PurchaseOrder
    if not inv.po_number: return ["NO_PO"]
    po=db.query(PurchaseOrder).filter_by(po_number=inv.po_number).first()
    if not po: return ["PO_NOT_FOUND"]
    ex=[]
    if po.vendor_gstin != inv.gstin: ex.append("GSTIN_MISMATCH")
    if inv.total and po.total and inv.total > po.total*Decimal("1.001"): ex.append("AMOUNT_EXCEEDS_PO")
    po_items={i["description"].lower():i for i in po.line_items}
    for li in inv.line_items or []:
        p=po_items.get(str(li.get("description","")).lower())
        if not p: ex.append(f"ITEM_NOT_IN_PO:{li.get('description')}"); continue
        if p["rate"] and abs(Decimal(str(li["rate"]))-Decimal(str(p["rate"])))/Decimal(str(p["rate"]))*100 > tolerance_pct:
            ex.append(f"PRICE_VARIANCE:{li.get('description')}")
        if Decimal(str(li["qty"])) > Decimal(str(po.received_qty.get(li.get("description"), p["qty"]))):
            ex.append(f"QTY_EXCEEDS_GRN:{li.get('description')}")
    return ex
def journal(inv, expense_head="Purchases", tds_rate=Decimal("2")):
    tds=(inv.subtotal or 0)*tds_rate/100
    lines=[{"account":expense_head,"debit":str(inv.subtotal or 0),"credit":"0"}]
    for name,amt in [("Input CGST",inv.cgst),("Input SGST",inv.sgst),("Input IGST",inv.igst)]:
        if amt: lines.append({"account":name,"debit":str(amt),"credit":"0"})
    if tds: lines.append({"account":"TDS Payable","debit":"0","credit":str(tds)})
    lines.append({"account":f"{inv.vendor_name} (Payable)","debit":"0","credit":str((inv.total or 0)-tds)})
    return lines
def route(inv, exceptions, auto_limit):
    low=[k for k,v in (inv.confidence or {}).items() if float(v)<0.85]
    if low: exceptions.append("LOW_OCR_CONFIDENCE:"+",".join(low))
    if inv.total and inv.total>auto_limit: exceptions.append("HIGH_VALUE")
    return "exception" if exceptions else "approved"
