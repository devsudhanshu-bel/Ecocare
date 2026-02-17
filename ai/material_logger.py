import csv
import os
from pymongo import MongoClient
from datetime import datetime, timezone
from dotenv import load_dotenv

load_dotenv()

CSV_FILE = "materials_log.csv"

def log_alert(message):
    try:
        MONGO_URI = os.getenv("MONGO_URI")
        client = MongoClient(MONGO_URI)

        db = client["device_analysis"]   # 🔥 same DB
        db["alerts"].insert_one({        # 🔥 alerts collection
            "message": str(message)[:120],
            "timestamp": datetime.now(timezone.utc)
        })
    except:
        pass


def format_multiline(items):
    lines = []
    for item in items:
        for k, v in item.items():
            lines.append(f"{k}: {v}")
    return "\n".join(lines)

def log_material_output(data):
    try:
        file_exists = os.path.isfile(CSV_FILE)

        with open(CSV_FILE, "a", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)

            if not file_exists:
                writer.writerow([
                    "Product Type",
                    "Brand",
                    "Model",
                    "Metals",
                    "Semiconductors",
                    "Battery Materials"
                ])

            writer.writerow([
                data.get("product_type", ""),
                data.get("brand", ""),
                data.get("model", ""),
                format_multiline(data.get("metals", [])),
                format_multiline(data.get("semiconductors", [])),
                format_multiline(data.get("battery_materials", []))
            ])
    except:
        log_alert("csv logging failed")
