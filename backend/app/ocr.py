# Adapter interface: return normalized dict. Implement one provider with your credentials.
import os, re
def extract(file_path:str)->dict:
    provider=os.getenv("OCR_PROVIDER","documentai")
    if provider=="documentai": return _document_ai(file_path)
    if provider=="textract": return _textract(file_path)
    raise RuntimeError("Set OCR_PROVIDER=documentai|textract")
def _document_ai(path):
    # pip: google-cloud-documentai ; processor type: Invoice Parser
    from google.cloud import documentai
    client=documentai.DocumentProcessorServiceClient()
    name=client.processor_path(os.environ["GOOGLE_CLOUD_PROJECT"],"asia-south1",os.environ["DOCUMENT_AI_PROCESSOR_ID"])
    doc=documentai.RawDocument(content=open(path,"rb").read(), mime_type="application/pdf" if path.endswith(".pdf") else "image/jpeg")
    result=client.process_document(request=documentai.ProcessRequest(name=name, raw_document=doc))
    return normalize({e.type_: (e.mention_text, e.confidence) for e in result.document.entities})
def _textract(path):
    import boto3
    client=boto3.client("textract", region_name=os.getenv("AWS_REGION","ap-south-1"))
    r=client.analyze_expense(Document={"Bytes":open(path,"rb").read()})
    fields={}
    for doc in r["ExpenseDocuments"]:
        for f in doc.get("SummaryFields",[]):
            fields[f["Type"]["Text"]]=(f.get("ValueDetection",{}).get("Text",""), f.get("ValueDetection",{}).get("Confidence",0)/100)
    return normalize(fields)
def normalize(f):
    # Map provider keys -> canonical schema; extend mapping per provider output in staging.
    def g(*keys):
        for k in keys:
            if k in f: return f[k]
        return ("",0)
    return {"vendor_name":g("supplier_name","VENDOR_NAME"),"gstin":g("supplier_tax_id"),"invoice_no":g("invoice_id","INVOICE_RECEIPT_ID"),
            "invoice_date":g("invoice_date","INVOICE_RECEIPT_DATE"),"po_number":g("purchase_order"),"total":g("total_amount","TOTAL"),
            "subtotal":g("net_amount","SUBTOTAL"),"line_items":[],"confidence":{k:v[1] for k,v in f.items()}}
