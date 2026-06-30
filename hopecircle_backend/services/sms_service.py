"""
SMS Service using Twilio to send OTP confirmation codes to recipients.
"""
import os
import random
import string
from twilio.rest import Client


def generate_otp(length: int = 6) -> str:
    return ''.join(random.choices(string.digits, k=length))


def send_otp_sms(phone: str, otp: str, donor_name: str, amount: float) -> bool:
    """
    Sends OTP via Twilio to the recipient's phone number.
    Returns True if sent successfully.
    """
    try:
        client = Client(
            os.getenv("TWILIO_ACCOUNT_SID"),
            os.getenv("TWILIO_AUTH_TOKEN"),
        )

        # Normalize Pakistan phone number
        phone = _normalize_pk_phone(phone)

        message = client.messages.create(
            body=(
                f"HopeCircle: You received a donation of PKR {amount:,.0f} from {donor_name}. "
                f"Your confirmation code is: {otp}. "
                f"Enter this code + take a selfie in the HopeCircle app to confirm receipt."
            ),
            from_=os.getenv("TWILIO_PHONE_NUMBER"),
            to=phone,
        )

        return message.sid is not None
    except Exception as e:
        print(f"SMS failed: {e}")
        return False


def _normalize_pk_phone(phone: str) -> str:
    """Convert Pakistani number to E.164 format."""
    cleaned = phone.replace(' ', '').replace('-', '')
    if cleaned.startswith('0'):
        return '+92' + cleaned[1:]
    if cleaned.startswith('92'):
        return '+' + cleaned
    if cleaned.startswith('+92'):
        return cleaned
    return cleaned
