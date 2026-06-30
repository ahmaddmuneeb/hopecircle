# HopeCircle — AI-Powered Donation Management System

> Connecting Hearts, Changing Lives — Pakistan's First AI-Verified Donation Platform

---

## What Makes HopeCircle Unique?

Traditional donation platforms rely on WhatsApp/email to confirm delivery. HopeCircle uses **AI at three stages**:

1. **Document Verification** — Claude AI reads uploaded documents and scores each case by credibility, urgency, and fraud risk before a human admin even sees it
2. **Case Priority Scoring** — Most urgent cases rise to the top automatically
3. **Guaranteed Receipt Confirmation** — Recipients confirm via OTP + selfie; Claude Vision matches the selfie to their profile photo — creating a tamper-proof, fully automated delivery audit trail

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile App | Flutter (Android + iOS) |
| State Management | Riverpod 2.x |
| Navigation | GoRouter |
| Database | Firebase Firestore |
| Auth | Firebase Authentication |
| File Storage | Firebase Storage |
| AI | Anthropic Claude (claude-haiku-4-5) |
| Backend | Python FastAPI |
| SMS OTP | Twilio |
| Payment | Bank Transfer / EasyPaisa / JazzCash |

---

## Project Structure

```
hopecircle/
├── hopecircle_app/      # Flutter mobile application
├── hopecircle_backend/  # Python FastAPI backend + AI
└── docs/                # Technical docs, API docs, User manual
```

---

## Quick Start

### Backend
```bash
cd hopecircle_backend
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # Fill in your API keys
python main.py         # Runs at http://localhost:8000
```

### Flutter App
```bash
cd hopecircle_app
flutter pub get
flutter run
```

> See [docs/TECHNICAL_DOCUMENTATION.md](docs/TECHNICAL_DOCUMENTATION.md) for full setup.

---

## Three Portals

### Admin Portal
- Dashboard with real-time stats
- AI-assisted case review (approve/reject)
- User management

### Donor Portal
- Browse AI-verified cases
- Filter by category / urgency
- Donate via bank transfer, EasyPaisa, or JazzCash
- Track donation delivery status

### Recipient Portal
- Submit donation request with supporting documents
- Track case through AI → Admin → Verified → Funded stages
- Confirm receipt via OTP + selfie (AI face matching)

---

## Documentation
- [Technical Documentation](docs/TECHNICAL_DOCUMENTATION.md)
- [API Documentation](docs/API_DOCUMENTATION.md)
- [User Manual](docs/USER_MANUAL.md)
