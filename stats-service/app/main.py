from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.routers import regression, predict, clustering, anomaly

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="Statistical & ML microservice for RiskGuard Dosen",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(regression.router, prefix="/analyze", tags=["regression"])
app.include_router(predict.router, prefix="/predict", tags=["predict"])
app.include_router(clustering.router, prefix="/cluster", tags=["clustering"])
app.include_router(anomaly.router, prefix="/anomaly-detect", tags=["anomaly"])


@app.get("/health")
async def health_check():
    return {"status": "ok", "service": settings.PROJECT_NAME, "version": settings.VERSION}
