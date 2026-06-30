"""
HopeCircle Backend — FastAPI Application
Integrates Claude AI for document verification, fraud detection, and receipt confirmation.
"""
import os
from contextlib import asynccontextmanager
import firebase_admin
from firebase_admin import credentials
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv

from routes.ai_routes import router as ai_router
from routes.donation_routes import router as donation_router
from routes.admin_routes import router as admin_router

load_dotenv()


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Initialize Firebase Admin SDK on startup
    if not firebase_admin._apps:
        service_account_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", "./firebase_service_account.json")
        if os.path.exists(service_account_path):
            cred = credentials.Certificate(service_account_path)
        else:
            cred = credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred)
    yield
    # Cleanup on shutdown


app = FastAPI(
    title="HopeCircle API",
    description="AI-Powered Donation Management System Backend",
    version="1.0.0",
    lifespan=lifespan,
)

# CORS
allowed_origins = os.getenv("ALLOWED_ORIGINS", "http://localhost:3000").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Restrict in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(ai_router, prefix="/api")
app.include_router(donation_router, prefix="/api")
app.include_router(admin_router, prefix="/api")


@app.get("/")
async def root():
    return {
        "app": "HopeCircle API",
        "version": "1.0.0",
        "status": "running",
        "docs": "/docs",
    }


@app.get("/health")
async def health():
    return {"status": "healthy"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
