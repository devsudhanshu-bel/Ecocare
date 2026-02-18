import os
import io
import requests
import tkinter as tk
from tkinter import filedialog
from PIL import Image
from dotenv import load_dotenv
from pymongo import MongoClient
from datetime import datetime, timezone

load_dotenv()

IMGBB_API_KEY = os.getenv("IMGBB_API_KEY")
MONGO_URI = os.getenv("MONGO_URI")
IMGBB_ENDPOINT = "https://api.imgbb.com/1/upload"


# ---------------- Pick Image ----------------
def pick_image():
    root = tk.Tk()
    root.withdraw()
    return filedialog.askopenfilename(
        title="Select image",
        filetypes=[("Images", "*.jpg *.jpeg *.png *.webp")]
    )


# ---------------- Upload to ImgBB ----------------
def upload_image(path):
    img = Image.open(path).convert("RGB")
    img.thumbnail((1280, 1280))

    buffer = io.BytesIO()
    img.save(buffer, format="JPEG", quality=80)
    buffer.seek(0)

    response = requests.post(
        IMGBB_ENDPOINT,
        data={"key": IMGBB_API_KEY},
        files={"image": buffer},
        timeout=50
    )
    response.raise_for_status()

    return response.json()["data"]["url"]


# ---------------- Save URL to MongoDB (images collection) ----------------
def save_to_mongo(public_url):
    client = MongoClient(MONGO_URI)
    db = client["device_analysis"]

    db["images"].insert_one({
        "image_url": public_url,
        "uploaded_at": datetime.now(timezone.utc)
    })


# ---------------- Main ----------------
if __name__ == "__main__":
    try:
        image_path = pick_image()
        public_url = upload_image(image_path)
        save_to_mongo(public_url)

        print("✅ Image URL saved to MongoDB (images collection)")
        print("URL:", public_url)

    except Exception as e:
        print("❌ Error:", str(e))
