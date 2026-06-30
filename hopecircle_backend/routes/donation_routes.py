from fastapi import APIRouter, HTTPException
from models.schemas import SendOtpRequest, OtpResponse, VerifyOtpRequest, VerifyOtpResponse
from services.sms_service import generate_otp, send_otp_sms
import os

router = APIRouter(prefix="/donations", tags=["Donations"])

# In-memory OTP store — in production use Redis or Firestore with TTL
_otp_store: dict[str, str] = {}


@router.post("/send-otp", response_model=OtpResponse)
async def send_otp(req: SendOtpRequest):
    """
    Generates a 6-digit OTP and sends it to the recipient via SMS.
    Called when a donor confirms a donation.
    """
    try:
        otp = generate_otp()
        _otp_store[req.donation_id] = otp

        if req.phone:
            sent = send_otp_sms(
                phone=req.phone,
                otp=otp,
                donor_name="a generous donor",
                amount=0,
            )
            if not sent:
                # Return OTP in response for development (remove in production)
                return OtpResponse(
                    success=True,
                    message="OTP generated (SMS failed - development mode)",
                    otp=otp if os.getenv("DEBUG", "False").lower() == "true" else None,
                )

        return OtpResponse(
            success=True,
            message="OTP sent successfully",
            otp=otp if os.getenv("DEBUG", "False").lower() == "true" else None,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/verify-otp", response_model=VerifyOtpResponse)
async def verify_otp(req: VerifyOtpRequest):
    """
    Verifies the OTP entered by the recipient.
    Returns verified=True if OTP matches.
    """
    stored_otp = _otp_store.get(req.donation_id)

    if stored_otp is None:
        return VerifyOtpResponse(verified=False, message="OTP not found or expired")

    if stored_otp != req.otp:
        return VerifyOtpResponse(verified=False, message="Invalid OTP")

    # OTP is single-use — remove after verification
    del _otp_store[req.donation_id]

    return VerifyOtpResponse(verified=True, message="OTP verified successfully")
