"""
PrintKe API - Main Application Entry Point
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import os

# Create FastAPI application
app = FastAPI(
    title="PrintKe API",
    description="PrintKe Platform API for Document Printing Services",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS Configuration
origins = os.getenv("CORS_ORIGINS", "http://localhost:3000").split(",")

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Health Check Endpoint
@app.get("/health")
async def health_check():
    """Health check endpoint for monitoring"""
    return JSONResponse(
        content={
            "status": "healthy",
            "service": "printke-api",
            "version": "1.0.0"
        },
        status_code=200
    )

# Root Endpoint
@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "Welcome to PrintKe API",
        "version": "1.0.0",
        "docs": "/docs",
        "redoc": "/redoc"
    }

# API Routes will be added here
# from app.routers import users, documents, orders, payments
# app.include_router(users.router, prefix="/users", tags=["users"])
# app.include_router(documents.router, prefix="/documents", tags=["documents"])
# app.include_router(orders.router, prefix="/orders", tags=["orders"])
# app.include_router(payments.router, prefix="/payments", tags=["payments"])

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host=os.getenv("API_HOST", "0.0.0.0"),
        port=int(os.getenv("API_PORT", "8000")),
        reload=os.getenv("API_DEBUG", "false").lower() == "true"
    )
