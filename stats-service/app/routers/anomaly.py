from fastapi import APIRouter

router = APIRouter()


@router.post("/")
async def detect_anomalies():
    return {"message": "Not implemented yet"}
