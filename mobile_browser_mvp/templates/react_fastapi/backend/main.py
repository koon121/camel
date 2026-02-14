from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List

app = FastAPI(title="Template Backend API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# In-memory storage
items_db = []


class Item(BaseModel):
    name: str
    description: str


@app.get("/")
async def root():
    return {"message": "Backend API is running!"}


@app.get("/items")
async def get_items():
    return items_db


@app.post("/items")
async def create_item(item: Item):
    items_db.append(item.dict())
    return item


@app.delete("/items/{item_id}")
async def delete_item(item_id: int):
    if 0 <= item_id < len(items_db):
        deleted_item = items_db.pop(item_id)
        return {"message": "Item deleted", "item": deleted_item}
    return {"error": "Item not found"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)
