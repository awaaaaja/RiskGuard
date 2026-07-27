from fastapi import APIRouter

router = APIRouter()


@router.post("/")
async def predict_risk():
    return {"message": "Not implemented yet"}
