"""
AI Service - Integrates Claude (Anthropic) for:
1. Document analysis & case verification
2. Fraud detection
3. AI-generated donor-facing case summaries
4. Face matching for receipt confirmation
"""
import json
import os
import re
import base64
import httpx
from typing import Optional
import anthropic
from models.schemas import AiAnalysisResult


client = anthropic.Anthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))


async def analyze_case_documents(
    case_id: str,
    document_urls: list[str],
    description: str,
    category: str,
    recipient_name: Optional[str] = None,
    amount_needed: Optional[float] = None,
) -> AiAnalysisResult:
    """
    Uses Claude to analyze uploaded documents and case description.
    Returns fraud score, urgency score, credibility score, flags, and recommendation.
    """

    # Prepare document content for Claude
    document_context = ""
    images_content = []

    async with httpx.AsyncClient(timeout=30) as http_client:
        for i, url in enumerate(document_urls[:3], 1):  # Limit to 3 docs
            try:
                if url.lower().endswith(('.jpg', '.jpeg', '.png', '.webp')):
                    resp = await http_client.get(url)
                    if resp.status_code == 200:
                        content_type = resp.headers.get("content-type", "image/jpeg")
                        image_data = base64.standard_b64encode(resp.content).decode("utf-8")
                        images_content.append({
                            "type": "image",
                            "source": {
                                "type": "base64",
                                "media_type": content_type,
                                "data": image_data,
                            },
                        })
                        document_context += f"\nDocument {i}: [Image attached above]\n"
                else:
                    document_context += f"\nDocument {i}: [PDF/File at {url}]\n"
            except Exception:
                document_context += f"\nDocument {i}: [Could not load]\n"

    prompt = f"""You are an AI verification system for HopeCircle, a Pakistan-based charitable donation platform.
Your task is to verify donation request cases and detect fraudulent applications.

CASE DETAILS:
- Case ID: {case_id}
- Category: {category}
- Recipient Name: {recipient_name or 'Not provided'}
- Amount Requested: PKR {amount_needed or 'Not specified'}
- Description: {description}
- Supporting Documents: {document_context or 'No documents provided'}

Please analyze this case and provide a JSON response with the following structure:
{{
    "fraud_score": <float 0-1, where 0=definitely legitimate, 1=definitely fraudulent>,
    "urgency_score": <float 0-1, where 1=most urgent, life-threatening>,
    "credibility_score": <float 0-1, where 1=highly credible with strong documentation>,
    "summary": "<2-3 sentence factual summary of the case>",
    "flags": ["<list of any red flags or concerns, empty if none>"],
    "recommendation": "<APPROVE or REVIEW or REJECT with brief reason>",
    "is_duplicate": <boolean>
}}

Analysis guidelines:
- Medical emergencies with hospital documents → high urgency, high credibility
- Vague descriptions with no documents → lower credibility, higher fraud risk
- Multiple requests from same person → flag as potential duplicate
- Extremely high amounts without justification → flag for review
- Look for consistency between description and documents
- For Pakistan context: consider utility bills, medical reports, CNIC, school/college fee challans as valid docs

Respond ONLY with the JSON object, no additional text."""

    messages = [{"role": "user", "content": [*images_content, {"type": "text", "text": prompt}]}]

    response = client.messages.create(
        model="claude-haiku-4-5-20251001",
        max_tokens=1024,
        messages=messages,
    )

    raw = response.content[0].text.strip()

    # Extract JSON if wrapped in code blocks
    json_match = re.search(r'\{.*\}', raw, re.DOTALL)
    if json_match:
        raw = json_match.group(0)

    data = json.loads(raw)

    return AiAnalysisResult(
        fraud_score=float(data.get("fraud_score", 0.3)),
        urgency_score=float(data.get("urgency_score", 0.5)),
        credibility_score=float(data.get("credibility_score", 0.5)),
        summary=data.get("summary", "Case submitted for review."),
        flags=data.get("flags", []),
        recommendation=data.get("recommendation", "REVIEW"),
        is_duplicate=data.get("is_duplicate", False),
    )


async def generate_donor_summary(
    title: str,
    description: str,
    category: str,
    amount_needed: float,
    recipient_name: str,
) -> str:
    """
    Generates a compelling, empathetic donor-facing summary of the case.
    This is shown to donors on the browse screen.
    """

    prompt = f"""You are a compassionate writer for HopeCircle, a Pakistan-based donation platform.

Write a SHORT, heartfelt case summary (2-3 sentences) for donors to read.
The summary should be empathetic, clear, and motivate people to help — but must remain factual.

Case Title: {title}
Category: {category}
Recipient: {recipient_name}
Amount Needed: PKR {amount_needed:,.0f}
Raw Description: {description}

Write ONLY the 2-3 sentence summary in English. No extra text, no headings."""

    response = client.messages.create(
        model="claude-haiku-4-5-20251001",
        max_tokens=200,
        messages=[{"role": "user", "content": prompt}],
    )

    return response.content[0].text.strip()


async def check_duplicate_case(cnic: str, description: str) -> bool:
    """
    Heuristic check for duplicate submissions using Claude.
    In production, you would also query Firestore for same CNIC within time window.
    """
    return False  # Placeholder — actual dup check is done via Firestore CNIC query


async def verify_face_match(profile_photo_bytes: bytes, selfie_bytes: bytes) -> dict:
    """
    Uses Claude Vision to compare profile photo and selfie.
    Returns match score and whether they appear to be the same person.
    """

    profile_b64 = base64.standard_b64encode(profile_photo_bytes).decode("utf-8")
    selfie_b64 = base64.standard_b64encode(selfie_bytes).decode("utf-8")

    prompt = """You are a biometric verification assistant. Compare these two photos:
- Photo 1: The user's registered profile photo
- Photo 2: A selfie taken to confirm receipt of a donation

Determine if these two photos show the SAME person.

Respond with JSON only:
{
    "same_person": <true/false>,
    "confidence": "<high/medium/low>",
    "match_score": <float 0.0 to 1.0>,
    "reason": "<brief reason>"
}"""

    response = client.messages.create(
        model="claude-haiku-4-5-20251001",
        max_tokens=200,
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {"type": "base64", "media_type": "image/jpeg", "data": profile_b64},
                    },
                    {
                        "type": "image",
                        "source": {"type": "base64", "media_type": "image/jpeg", "data": selfie_b64},
                    },
                    {"type": "text", "text": prompt},
                ],
            }
        ],
    )

    raw = response.content[0].text.strip()
    json_match = re.search(r'\{.*\}', raw, re.DOTALL)
    if json_match:
        data = json.loads(json_match.group(0))
    else:
        data = {"same_person": False, "match_score": 0.0, "confidence": "low"}

    return {
        "match_score": float(data.get("match_score", 0.0)),
        "is_match": bool(data.get("same_person", False)),
        "confidence": data.get("confidence", "low"),
    }
