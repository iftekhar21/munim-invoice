# Import POs from Excel/CSV exported from Tally/Zoho/Excel.
# Usage: python -m app.po_import samples/purchase_orders.csv
import csv, sys, os
from decimal import Decimal
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from .models import Base, PurchaseOrder
S=sessionmaker(bind=create_engine(os.environ["DATABASE_URL"]))
def import_csv(path):
    s=S(); groups={}
    for row in csv.DictReader(open(path)):
        g=groups.setdefault(row["po_number"], {"po_number":row["po_number"],"vendor_gstin":row["vendor_gstin"],"total":Decimal(row["total"]),"line_items":[],"received_qty":{}})
        g["line_items"].append({"description":row["description"],"qty":float(row["qty"]),"rate":float(row["rate"])})
        g["received_qty"][row["description"]]=float(row.get("received_qty") or row["qty"])
    for g in groups.values():
        po=s.query(PurchaseOrder).filter_by(po_number=g["po_number"]).first() or PurchaseOrder(po_number=g["po_number"])
        po.vendor_gstin,po.total,po.line_items,po.received_qty=g["vendor_gstin"],g["total"],g["line_items"],g["received_qty"]; s.add(po)
    s.commit(); print(f"Imported {len(groups)} POs")
if __name__=="__main__": import_csv(sys.argv[1])
