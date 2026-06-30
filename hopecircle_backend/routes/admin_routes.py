from fastapi import APIRouter, HTTPException
import firebase_admin
from firebase_admin import firestore

router = APIRouter(prefix="/admin", tags=["Admin"])


@router.get("/dashboard-stats")
async def get_dashboard_stats():
    """Returns aggregate statistics for the admin dashboard."""
    try:
        db = firestore.client()

        cases_ref = db.collection("cases").stream()
        donations_ref = db.collection("donations").stream()
        users_ref = db.collection("users").stream()

        cases = [c.to_dict() for c in cases_ref]
        donations = [d.to_dict() for d in donations_ref]
        users = [u.to_dict() for u in users_ref]

        total_donations = sum(d.get("amount", 0) for d in donations)

        return {
            "total_cases": len(cases),
            "pending_cases": sum(1 for c in cases if c.get("status") in ["pending", "ai_review", "adminReview"]),
            "verified_cases": sum(1 for c in cases if c.get("status") == "verified"),
            "completed_cases": sum(1 for c in cases if c.get("status") == "completed"),
            "total_donations": total_donations,
            "total_donation_count": len(donations),
            "total_users": len(users),
            "total_donors": sum(1 for u in users if u.get("role") == "donor"),
            "total_recipients": sum(1 for u in users if u.get("role") == "recipient"),
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
