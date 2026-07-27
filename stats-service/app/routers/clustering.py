from fastapi import APIRouter

router = APIRouter()


@router.post("/")
async def run_clustering():
    return {"message": "Not implemented yet"}
