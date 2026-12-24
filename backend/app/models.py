from sqlalchemy import String, Numeric, Date, JSON, ForeignKey, DateTime
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from datetime import datetime, date
from decimal import Decimal
class Base(DeclarativeBase): pass
class Invoice(Base):
    __tablename__="invoices"
    id:Mapped[int]=mapped_column(primary_key=True)
    channel:Mapped[str]=mapped_column(String(20)) # email|whatsapp|upload
    source_ref:Mapped[str|None]=mapped_column(String(255), unique=True)
    file_path:Mapped[str]=mapped_column(String(500))
    status:Mapped[str]=mapped_column(String(30), default="received") # received|extracted|duplicate|exception|approved|posted|rejected
    vendor_name:Mapped[str|None]=mapped_column(String(255))
    gstin:Mapped[str|None]=mapped_column(String(15), index=True)
    invoice_no:Mapped[str|None]=mapped_column(String(100), index=True)
    invoice_date:Mapped[date|None]=mapped_column(Date)
    po_number:Mapped[str|None]=mapped_column(String(100), index=True)
    subtotal:Mapped[Decimal|None]=mapped_column(Numeric(14,2))
    cgst:Mapped[Decimal]=mapped_column(Numeric(14,2), default=0)
    sgst:Mapped[Decimal]=mapped_column(Numeric(14,2), default=0)
    igst:Mapped[Decimal]=mapped_column(Numeric(14,2), default=0)
    total:Mapped[Decimal|None]=mapped_column(Numeric(14,2))
    line_items:Mapped[dict]=mapped_column(JSON, default=list)
    confidence:Mapped[dict]=mapped_column(JSON, default=dict)
    exceptions:Mapped[dict]=mapped_column(JSON, default=list)
    fingerprint:Mapped[str|None]=mapped_column(String(64), index=True)
    created_at:Mapped[datetime]=mapped_column(DateTime, default=datetime.utcnow)
class PurchaseOrder(Base):
    __tablename__="purchase_orders"
    id:Mapped[int]=mapped_column(primary_key=True)
    po_number:Mapped[str]=mapped_column(String(100), unique=True)
    vendor_gstin:Mapped[str]=mapped_column(String(15))
    total:Mapped[Decimal]=mapped_column(Numeric(14,2))
    line_items:Mapped[dict]=mapped_column(JSON, default=list) # [{sku,description,qty,rate}]
    received_qty:Mapped[dict]=mapped_column(JSON, default=dict)
class Audit(Base):
    __tablename__="audit_log"
    id:Mapped[int]=mapped_column(primary_key=True)
    invoice_id:Mapped[int]=mapped_column(ForeignKey("invoices.id"))
    action:Mapped[str]=mapped_column(String(100)); actor:Mapped[str]=mapped_column(String(100), default="system")
    detail:Mapped[dict]=mapped_column(JSON, default=dict); created_at:Mapped[datetime]=mapped_column(DateTime, default=datetime.utcnow)
