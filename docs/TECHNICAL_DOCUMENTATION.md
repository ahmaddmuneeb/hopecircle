# HopeCircle — Technical Documentation
**Version:** 1.0.0 | **Date:** June 2026 | **Stack:** Flutter + Python FastAPI + Firebase + Claude AI

---

## 1. System Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                        MOBILE APPLICATION                        │
│                      Flutter (Android/iOS)                       │
│                                                                  │
│   ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│   │ Auth Portal  │  │ Donor Portal │  │  Recipient Portal    │  │
│   └──────┬───────┘  └──────┬───────┘  └──────────┬───────────┘  │
│          │                 │                       │              │
│   ┌──────▼─────────────────▼───────────────────────▼──────────┐  │
│   │              Riverpod State Management                     │  │
│   └──────────────────────────┬─────────────────────────────────┘  │
│                              │                                   │
│   ┌──────────────────────────▼─────────────────────────────────┐  │
│   │                  Data Layer (Services)                     │  │
│   │   FirebaseService            ApiService (Dio HTTP)        │  │
│   └────────┬─────────────────────────────────┬────────────────┘  │
└────────────┼─────────────────────────────────┼────────────────────┘
             │                                 │
    ┌────────▼──────────────────┐    ┌─────────▼────────────────┐
    │   Firebase Platform       │    │   FastAPI Backend         │
    │                           │    │   (Python 3.11+)          │
    │  ┌─────────────────────┐  │    │                          │
    │  │ Firebase Auth       │  │    │  ┌────────────────────┐  │
    │  ├─────────────────────┤  │    │  │  AI Routes         │  │
    │  │ Cloud Firestore     │  │    │  │  /api/ai/*         │  │
    │  ├─────────────────────┤  │    │  ├────────────────────┤  │
    │  │ Firebase Storage    │  │    │  │  Donation Routes   │  │
    │  └─────────────────────┘  │    │  │  /api/donations/*  │  │
    └───────────────────────────┘    │  ├────────────────────┤  │
                                     │  │  Admin Routes      │  │
                                     │  │  /api/admin/*      │  │
                                     │  └────────┬───────────┘  │
                                     └───────────┼──────────────┘
                                                 │
                                     ┌───────────▼──────────────┐
                                     │    External Services      │
                                     │                           │
                                     │  ┌─────────────────────┐  │
                                     │  │  Anthropic Claude   │  │
                                     │  │  (claude-haiku-4-5) │  │
                                     │  ├─────────────────────┤  │
                                     │  │  Twilio (SMS OTP)   │  │
                                     │  └─────────────────────┘  │
                                     └───────────────────────────┘
```

---

## 2. Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| Mobile App | Flutter 3.x | Cross-platform Android/iOS |
| State Management | Riverpod 2.x | Reactive state, dependency injection |
| Navigation | GoRouter 13.x | Declarative routing with guards |
| Authentication | Firebase Auth | Email/password auth |
| Database | Cloud Firestore | Real-time NoSQL database |
| File Storage | Firebase Storage | Documents, photos, selfies |
| HTTP Client | Dio | REST API calls to FastAPI backend |
| Backend | Python FastAPI | AI processing, OTP, admin stats |
| AI Model | Claude Haiku 4.5 | Document analysis, face matching |
| SMS | Twilio | OTP delivery to recipients |

---

## 3. Project Structure

```
hopecircle/
├── hopecircle_app/                   # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart                 # App entry point
│   │   ├── app.dart                  # MaterialApp.router + theme
│   │   ├── firebase_options.dart     # Firebase configuration
│   │   ├── core/
│   │   │   ├── constants/
│   │   │   │   ├── app_colors.dart   # Color palette
│   │   │   │   ├── app_strings.dart  # All string literals
│   │   │   │   └── app_routes.dart   # GoRouter configuration
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart    # Material 3 theme
│   │   │   └── utils/
│   │   │       ├── validators.dart   # Form validators
│   │   │       └── helpers.dart      # Utility functions
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── user_model.dart
│   │   │   │   ├── case_model.dart
│   │   │   │   └── donation_model.dart
│   │   │   └── services/
│   │   │       ├── firebase_service.dart
│   │   │       └── api_service.dart
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   ├── case_provider.dart
│   │   │   └── donation_provider.dart
│   │   └── presentation/
│   │       ├── auth/                 # Login, Register, RoleSelection, Splash
│   │       ├── admin/                # Dashboard, Cases, Users
│   │       ├── donor/                # Home, Browse, CaseDetail, Donate, History
│   │       ├── recipient/            # Home, Submit, Status, Confirm
│   │       └── shared/widgets/       # Reusable UI components
│   └── pubspec.yaml
│
├── hopecircle_backend/                # Python FastAPI backend
│   ├── main.py                        # FastAPI app, CORS, lifespan
│   ├── requirements.txt
│   ├── .env.example
│   ├── firestore.rules                # Security rules
│   ├── models/
│   │   └── schemas.py                 # Pydantic request/response models
│   ├── routes/
│   │   ├── ai_routes.py               # Claude AI endpoints
│   │   ├── donation_routes.py         # OTP send/verify
│   │   └── admin_routes.py            # Dashboard stats
│   └── services/
│       ├── ai_service.py              # Claude API integration
│       └── sms_service.py             # Twilio SMS
│
└── docs/
    ├── TECHNICAL_DOCUMENTATION.md    # This file
    ├── API_DOCUMENTATION.md
    └── USER_MANUAL.md
```

---

## 4. Database Schema (Firestore Collections)

### Collection: `users`
```json
{
  "id": "firebase_uid",
  "fullName": "Ahmed Ali",
  "email": "ahmed@example.com",
  "phone": "03001234567",
  "cnic": "35201-1234567-1",
  "role": "donor | recipient | admin",
  "profilePhotoUrl": "https://...",
  "isVerified": false,
  "isActive": true,
  "createdAt": "Timestamp"
}
```

### Collection: `cases`
```json
{
  "id": "auto_generated",
  "recipientId": "user_uid",
  "recipientName": "Fatima Bibi",
  "recipientPhotoUrl": "https://...",
  "title": "Medical Emergency for My Mother",
  "description": "...",
  "category": "Medical Emergency",
  "amountNeeded": 50000,
  "amountReceived": 15000,
  "status": "pending | aiReview | adminReview | verified | funded | completed | rejected",
  "documentUrls": ["https://...", "https://..."],
  "aiAnalysis": {
    "fraudScore": 0.1,
    "urgencyScore": 0.9,
    "credibilityScore": 0.85,
    "summary": "...",
    "flags": [],
    "recommendation": "APPROVE",
    "analyzedAt": "Timestamp"
  },
  "aiGeneratedSummary": "Fatima's mother needs urgent surgery...",
  "adminNote": null,
  "rejectionReason": null,
  "createdAt": "Timestamp",
  "verifiedAt": null,
  "fundedAt": null
}
```

### Collection: `donations`
```json
{
  "id": "auto_generated",
  "donorId": "user_uid",
  "donorName": "Ali Khan",
  "caseId": "case_id",
  "caseTitle": "Medical Emergency...",
  "recipientId": "user_uid",
  "recipientName": "Fatima Bibi",
  "amount": 5000,
  "paymentMethod": "bankTransfer | easypaisa | jazzcash",
  "transactionId": "TXN123456",
  "status": "pending | confirmed | delivered | failed",
  "receiptConfirmation": {
    "otpCode": "783421",
    "otpVerified": true,
    "selfieUrl": "https://...",
    "faceMatchScore": 0.87,
    "faceVerified": true,
    "confirmedAt": "Timestamp"
  },
  "donatedAt": "Timestamp",
  "deliveredAt": "Timestamp"
}
```

---

## 5. AI Feature Pipeline

### 5.1 Case Submission Flow (AI Verification)
```
Recipient submits case
        │
        ▼
Flutter uploads documents → Firebase Storage
        │
        ▼
Case created in Firestore (status: "pending")
        │
        ▼
Flutter calls POST /api/ai/analyze-case
        │
        ▼
FastAPI sends documents + description → Claude Haiku
        │
        ▼
Claude returns JSON:
  - fraudScore (0–1)
  - urgencyScore (0–1)
  - credibilityScore (0–1)
  - flags []
  - recommendation: APPROVE/REVIEW/REJECT
        │
        ▼
FastAPI calls Claude again for donor summary
(empathetic 2–3 sentence story for donors)
        │
        ▼
Firestore updated: status → "adminReview" + aiAnalysis saved
        │
        ▼
Admin reviews AI report + approves/rejects manually
        │
        ▼
If approved: status → "verified" (case visible to donors)
```

### 5.2 Receipt Confirmation Flow (Guaranteed Delivery)
```
Donor makes donation (bank transfer + transaction ID)
        │
        ▼
Flutter calls POST /api/donations/send-otp
        │
        ▼
FastAPI generates 6-digit OTP
        │
        ▼
Twilio sends SMS to recipient's phone
        │
        ▼
Recipient opens app → Confirm Receipt screen
        │
        ▼
Step 1: Enter OTP → POST /api/donations/verify-otp
        │ (OTP verified ✓)
        ▼
Step 2: Take selfie with front camera
        │
        ▼
Flutter calls POST /api/ai/verify-face
  - Profile photo (from Firebase Storage)
  - Live selfie (uploaded fresh)
        │
        ▼
FastAPI sends both images → Claude Vision
        │
        ▼
Claude compares faces → returns match_score (0–1)
        │
        ▼
If match_score ≥ 0.7: donation marked "delivered"
  - selfieUrl saved in Firestore
  - faceMatchScore saved
  - confirmedAt timestamp saved
        │
        ▼
Donor sees: "Delivered ✓ Face verified (87% match)"
```

---

## 6. Security

| Concern | Solution |
|---|---|
| Auth | Firebase Auth (email/password) + JWT tokens |
| Role enforcement | Firestore Security Rules (admin/donor/recipient) |
| Data isolation | Users can only read/write their own data |
| API security | Bearer token validation on all FastAPI endpoints |
| File access | Firebase Storage rules match Firestore rules |
| OTP security | Single-use, stored in memory, deleted after verify |
| No sensitive data in app | CNIC stored encrypted, masked in UI |

---

## 7. Setup Instructions

### Backend Setup
```bash
cd hopecircle_backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env with your API keys
python main.py
# API runs at http://localhost:8000
# Docs at http://localhost:8000/docs
```

### Flutter Setup
```bash
# 1. Install Flutter: https://flutter.dev/docs/get-started/install
# 2. Install FlutterFire CLI
dart pub global activate flutterfire_cli

# 3. Create Firebase project at console.firebase.google.com
# 4. Configure Firebase
cd hopecircle_app
flutterfire configure

# 5. Install dependencies
flutter pub get

# 6. Run app
flutter run
```

### Firebase Setup
1. Create project at [Firebase Console](https://console.firebase.google.com)
2. Enable **Authentication** → Email/Password
3. Enable **Cloud Firestore** → Start in test mode → Switch to production rules
4. Enable **Firebase Storage**
5. Copy `firestore.rules` content to Firestore Rules editor
6. Run `flutterfire configure` to generate `firebase_options.dart`

---

## 8. Environment Variables

| Variable | Description |
|---|---|
| `ANTHROPIC_API_KEY` | Claude API key from console.anthropic.com |
| `FIREBASE_SERVICE_ACCOUNT_PATH` | Path to Firebase service account JSON |
| `TWILIO_ACCOUNT_SID` | Twilio account SID |
| `TWILIO_AUTH_TOKEN` | Twilio auth token |
| `TWILIO_PHONE_NUMBER` | Twilio phone number |
| `DEBUG` | Set to `True` in development (OTP returned in API response) |
