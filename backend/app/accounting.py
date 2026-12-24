import os, httpx
async def post_zoho(inv, lines):
    # OAuth refresh -> create bill. Docs: zoho.com/books/api/v3/bills
    async with httpx.AsyncClient(timeout=30) as c:
        tok=await c.post("https://accounts.zoho.in/oauth/v2/token", data={"refresh_token":os.environ["ZOHO_REFRESH_TOKEN"],"client_id":os.environ["ZOHO_CLIENT_ID"],"client_secret":os.environ["ZOHO_CLIENT_SECRET"],"grant_type":"refresh_token"})
        token=tok.json()["access_token"]
        payload={"vendor_name":inv.vendor_name,"bill_number":inv.invoice_no,"date":str(inv.invoice_date),"line_items":[{"name":i.get("description"),"quantity":i.get("qty"),"rate":i.get("rate")} for i in inv.line_items]}
        r=await c.post(f"https://www.zohoapis.in/books/v3/bills?organization_id={os.environ['ZOHO_ORGANIZATION_ID']}", json=payload, headers={"Authorization":f"Zoho-oauthtoken {token}"})
        r.raise_for_status(); return r.json()
def tally_xml(inv, lines):
    entries="".join(f"<ALLLEDGERENTRIES.LIST><LEDGERNAME>{l['account']}</LEDGERNAME><ISDEEMEDPOSITIVE>{'Yes' if float(l['debit']) else 'No'}</ISDEEMEDPOSITIVE><AMOUNT>{-float(l['debit']) if float(l['debit']) else float(l['credit'])}</AMOUNT></ALLLEDGERENTRIES.LIST>" for l in lines)
    return f"<ENVELOPE><HEADER><TALLYREQUEST>Import Data</TALLYREQUEST></HEADER><BODY><IMPORTDATA><REQUESTDESC><REPORTNAME>Vouchers</REPORTNAME></REQUESTDESC><REQUESTDATA><TALLYMESSAGE><VOUCHER VCHTYPE='Purchase'><DATE>{inv.invoice_date:%Y%m%d}</DATE><VOUCHERNUMBER>{inv.invoice_no}</VOUCHERNUMBER>{entries}</VOUCHER></TALLYMESSAGE></REQUESTDATA></IMPORTDATA></BODY></ENVELOPE>"
async def post_tally(inv, lines):
    async with httpx.AsyncClient(timeout=30) as c:
        r=await c.post(os.environ["TALLY_GATEWAY_URL"], content=tally_xml(inv,lines), headers={"Content-Type":"text/xml"})
        r.raise_for_status(); return r.text
