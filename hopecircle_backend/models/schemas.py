from pydantic import BaseModel, Field
from typing import Optional, List
from enum import Enum


class AnalyzeCaseRequest(BaseModel):
    case_id: str
    document_urls: List[str]
    description: str
    category: str
    recipient_name: Optional[str] = None
    amount_needed: Optional[float] = None


class GenerateSummaryRequest(BaseModel):
    case_id: str
    title: str
    description: str
    category: str
    amount_needed: float
    recipient_name: str


class CheckDuplicateRequest(BaseModel):
    cnic: str
    description: str


class SendOtpRequest(BaseModel):
    donation_id: str
    phone: str


class VerifyOtpRequest(BaseModel):
    donation_id: str
    otp: str


class AiAnalysisResult(BaseModel):
    fraud_score: float = Field(ge=0, le=1)
    urgency_score: float = Field(ge=0, le=1)
    credibility_score: float = Field(ge=0, le=1)
    summary: str
    flags: List[str] = []
    recommendation: str
    is_duplicate: bool = False


class AnalyzeCaseResponse(BaseModel):
    case_id: str
    analysis: AiAnalysisResult
    summary: str
    success: bool = True


class FaceMatchResponse(BaseModel):
    match_score: float
    is_match: bool
    confidence: str
    success: bool = True


class OtpResponse(BaseModel):
    success: bool
    message: str
    otp: Optional[str] = None


class VerifyOtpResponse(BaseModel):
    verified: bool
    message: str


class DashboardStats(BaseModel):
    total_cases: int
    pending_cases: int
    verified_cases: int
    completed_cases: int
    total_donations: float
    total_donation_count: int
    total_users: int
    total_donors: int
    total_recipients: int
