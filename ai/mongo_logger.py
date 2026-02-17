import os
from pymongo import MongoClient
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
from dotenv import load_dotenv

load_dotenv()

# ================= HELPERS =================
def flatten_materials(arr):
    flat = {}
    for item in arr:
        if isinstance(item, dict):
            flat.update(item)
    return flat

# ================= LOGGER =================
def log_to_mongodb(final_output, material_output):
    try:
        MONGO_URI = os.getenv("MONGO_URI")

        client = MongoClient(MONGO_URI)
        db = client["device_analysis"]
        collection = db["detections"]

        now_utc = datetime.now(timezone.utc)
        now_ist = datetime.now(ZoneInfo("Asia/Kolkata"))

        doc = {
            "product_type": final_output.get("product"),
            "brand": final_output.get("brand"),
            "model_or_series": final_output.get("model_or_series"),

            "image": final_output.get("image_url"),

            "metals": flatten_materials(material_output.get("metals", [])),
            "semiconductors": flatten_materials(material_output.get("semiconductors", [])),
            "battery_materials": flatten_materials(material_output.get("battery_materials", [])),

            "confidence": final_output.get("confidence", 0),

            "createdAt": now_utc,
            "createdAtIST": now_ist.strftime("%Y-%m-%d %H:%M:%S"),
            "timezone": "Asia/Kolkata",

            "__v": 0
        }

        result = collection.insert_one(doc)
        print("✅ MongoDB inserted:", result.inserted_id)

    except:
        print("⚠ ALERT: MongoDB not reachable")
