from fastapi import APIRouter, HTTPException, UploadFile, File, Form
from models.schemas import (
    AnalyzeCaseRequest,
    AnalyzeCaseResponse,
    GenerateSummaryRequest,
    CheckDuplicateRequest,
    FaceMatchResponse,
)
from services import ai_service

router = APIRouter(prefix="/ai", tags=["AI"])


@router.post("/analyze-case", response_model=AnalyzeCaseResponse)
async def analyze_case(req: AnalyzeCaseRequest):
    """
    Analyzes uploaded documents + description using Claude AI.
    Returns credibility/urgency/fraud scores, flags, and recommendation.
    """
    try:
        analysis = await ai_service.analyze_case_documents(
            case_id=req.case_id,
            document_urls=req.document_urls,
            description=req.description,
            category=req.category,
            recipient_name=req.recipient_name,
            amount_needed=req.amount_needed,
        )

        summary = await ai_service.generate_donor_summary(
            title=req.case_id,
            description=req.description,
            category=req.category,
            amount_needed=req.amount_needed or 0,
            recipient_name=req.recipient_name or "A person in need",
        )

        return AnalyzeCaseResponse(
            case_id=req.case_id,
            analysis=analysis,
            summary=summary,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/generate-summary")
async def generate_summary(req: GenerateSummaryRequest):
    """Generates an empathetic AI-written summary for donors to read."""
    try:
        summary = await ai_service.generate_donor_summary(
            title=req.title,
            description=req.description,
            category=req.category,
            amount_needed=req.amount_needed,
            recipient_name=req.recipient_name,
        )
        return {"case_id": req.case_id, "summary": summary}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/verify-face", response_model=FaceMatchResponse)
async def verify_face(
    profile_photo_url: str = Form(...),
    selfie: UploadFile = File(...),
):
    """
    Compares the recipient's profile photo with a live selfie.
    Uses Claude Vision for face matching.
    """
    try:
        import httpx

        # Download profile photo
        async with httpx.AsyncClient(timeout=15) as client:
            resp = await client.get(profile_photo_url)
            if resp.status_code != 200:
                raise HTTPException(status_code=400, detail="Could not load profile photo")
            profile_bytes = resp.content

        selfie_bytes = await selfie.read()

        result = await ai_service.verify_face_match(profile_bytes, selfie_bytes)

        return FaceMatchResponse(
            match_score=result["match_score"],
            is_match=result["is_match"],
            confidence=result["confidence"],
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/check-duplicate")
async def check_duplicate(req: CheckDuplicateRequest):
    """Checks if a similar case already exists for this CNIC."""
    try:
        is_dup = await ai_service.check_duplicate_case(req.cnic, req.description)
        return {"is_duplicate": is_dup}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
