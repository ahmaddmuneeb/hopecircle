# HopeCircle — API Documentation
**Base URL:** `http://localhost:8000/api` | **Interactive Docs:** `/docs`

---

## AI Endpoints

### POST `/api/ai/analyze-case`
Analyzes case documents and description using Claude AI.

**Request:**
```json
{
  "case_id": "abc123",
  "document_urls": ["https://storage.googleapis.com/..."],
  "description": "My mother needs kidney dialysis...",
  "category": "Medical Emergency",
  "recipient_name": "Fatima Bibi",
  "amount_needed": 50000
}
```

**Response:**
```json
{
  "case_id": "abc123",
  "analysis": {
    "fraud_score": 0.05,
    "urgency_score": 0.92,
    "credibility_score": 0.88,
    "summary": "Fatima's mother requires urgent kidney dialysis...",
    "flags": [],
    "recommendation": "APPROVE",
    "is_duplicate": false
  },
  "summary": "A devoted daughter is fighting to save her ailing mother...",
  "success": true
}
```

---

### POST `/api/ai/generate-summary`
Generates an empathetic donor-facing case summary.

**Request:**
```json
{
  "case_id": "abc123",
  "title": "Medical Emergency for My Mother",
  "description": "...",
  "category": "Medical Emergency",
  "amount_needed": 50000,
  "recipient_name": "Fatima Bibi"
}
```

**Response:**
```json
{
  "case_id": "abc123",
  "summary": "Fatima's mother has been suffering from kidney failure for 3 months..."
}
```

---

### POST `/api/ai/verify-face`
Compares profile photo with a live selfie for receipt confirmation.

**Request:** `multipart/form-data`
- `profile_photo_url` (string): Firebase Storage URL of profile photo
- `selfie` (file): Live selfie image file

**Response:**
```json
{
  "match_score": 0.87,
  "is_match": true,
  "confidence": "high",
  "success": true
}
```

---

### POST `/api/ai/check-duplicate`
Checks if a case with same CNIC already exists.

**Request:**
```json
{
  "cnic": "35201-1234567-1",
  "description": "..."
}
```

**Response:**
```json
{
  "is_duplicate": false
}
```

---

## Donation Endpoints

### POST `/api/donations/send-otp`
Generates and sends OTP to recipient via SMS.

**Request:**
```json
{
  "donation_id": "donation123",
  "phone": "03001234567"
}
```

**Response:**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "otp": "783421"
}
```
> Note: `otp` field is only returned when `DEBUG=True`

---

### POST `/api/donations/verify-otp`
Verifies the OTP entered by the recipient.

**Request:**
```json
{
  "donation_id": "donation123",
  "otp": "783421"
}
```

**Response:**
```json
{
  "verified": true,
  "message": "OTP verified successfully"
}
```

---

## Admin Endpoints

### GET `/api/admin/dashboard-stats`
Returns aggregate statistics for the admin dashboard.

**Response:**
```json
{
  "total_cases": 48,
  "pending_cases": 5,
  "verified_cases": 32,
  "completed_cases": 11,
  "total_donations": 1250000.0,
  "total_donation_count": 87,
  "total_users": 120,
  "total_donors": 95,
  "total_recipients": 25
}
```

---

## Error Responses

All endpoints return standard HTTP errors:

```json
{
  "detail": "Error message here"
}
```

| Status | Meaning |
|---|---|
| 200 | Success |
| 400 | Bad Request |
| 401 | Unauthorized |
| 404 | Not Found |
| 500 | Internal Server Error |
