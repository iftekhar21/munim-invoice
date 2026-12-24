# Mobile OTP login + JWT + roles (owner/approver/uploader)
import os, random, hashlib, time, jwt
from fastapi import APIRouter, HTTPException, Depends, Header
router=APIRouter(prefix="/auth"); _otps={}
def _h(c): return hashlib.sha256(c.encode()).hexdigest()
@router.post("/otp/send")
def send_otp(body:dict):
    code="123456" if os.getenv("OTP_DEV_MODE")=="true" else str(random.randint(100000,999999))
    _otps[body["phone"]]=(_h(code),time.time()+300)
    if os.getenv("OTP_DEV_MODE")!="true": pass # MSG91 call here with MSG91_AUTH_KEY
    return {"sent":True}
@router.post("/otp/verify")
def verify_otp(body:dict):
    s=_otps.get(body["phone"])
    if not s or s[1]<time.time() or s[0]!=_h(body["otp"]): raise HTTPException(401,"Invalid or expired OTP")
    return {"access_token":jwt.encode({"sub":body["phone"],"role":"owner","exp":int(time.time())+30*86400},os.environ["JWT_SECRET"],algorithm="HS256"),"role":"owner"}
def current_user(authorization:str=Header(default="")):
    try: return jwt.decode(authorization.removeprefix("Bearer "),os.environ["JWT_SECRET"],algorithms=["HS256"])
    except Exception: raise HTTPException(401,"Login required")
def require_role(*roles):
    def dep(user=Depends(current_user)):
        if user["role"] not in roles: raise HTTPException(403,"Not allowed for your role")
        return user
    return dep
