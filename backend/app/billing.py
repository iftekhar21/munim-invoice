PLANS={"free":{"price":0,"invoices":30},"pro":{"price":699,"invoices":300},"business":{"price":1999,"invoices":1500}}
def can_process(plan,used): return used<PLANS[plan]["invoices"]  # check BEFORE OCR
