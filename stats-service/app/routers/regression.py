from fastapi import APIRouter

router = APIRouter()


@router.post("/logistic")
async def run_logistic_regression():
    return {"message": "Not implemented yet"}
