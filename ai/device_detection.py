import requests
import json
import time
import io
import re
from PIL import Image
import tkinter as tk
from tkinter import filedialog
from requests.exceptions import ReadTimeout
import ollama
from pymongo import MongoClient
from datetime import datetime, timezone
import os
from dotenv import load_dotenv
import sys

from metals_detection import run_material_engine
from material_logger import log_material_output
from mongo_logger import log_to_mongodb

load_dotenv()

# ================= ALERT LOGGER =================
def log_alert(message):
    try:
        clean_msg = str(message)[:120]
        print(f"⚠ ALERT: {clean_msg}")

        MONGO_URI = os.getenv("MONGO_URI")
        client = MongoClient(MONGO_URI)

        db = client["device_analysis"]
        db["alerts"].insert_one({
            "message": clean_msg,
            "timestamp": datetime.now(timezone.utc)
        })

    except:
        print("⚠ ALERT: alert logging failed")
        pass


# ================= CONFIG =================
SERPAPI_KEY = os.getenv("SERPAPI_KEY")
IMGBB_API_KEY = os.getenv("IMGBB_API_KEY")

SERPAPI_ENDPOINT = "https://serpapi.com/search.json"
IMGBB_ENDPOINT = "https://api.imgbb.com/1/upload"


# ================= FILE PICKER =================
def pick_image():
    try:
        root = tk.Tk()
        root.withdraw()
        return filedialog.askopenfilename(
            title="Select image",
            filetypes=[("Images", "*.jpg *.jpeg *.png *.webp")]
        )
    except:
        log_alert("file picker failed")
        raise


# ================= IMAGE UPLOAD =================
def upload_image(path):
    try:
        img = Image.open(path).convert("RGB")
        img.thumbnail((1280, 1280))

        buf = io.BytesIO()
        img.save(buf, format="JPEG", quality=80)
        buf.seek(0)

        r = requests.post(
            IMGBB_ENDPOINT,
            data={"key": IMGBB_API_KEY},
            files={"image": buf},
            timeout=50
        )
        r.raise_for_status()
        return r.json()["data"]["url"]

    except FileNotFoundError:
        log_alert("image file not found")
        raise
    except:
        log_alert("Not connected to Internet")
        raise


# ================= SERP GOOGLE LENS =================
def serp_lens_search(image_url):
    params = {
        "engine": "google_lens",
        "api_key": SERPAPI_KEY,
        "url": image_url
    }

    try:
        r = requests.get(SERPAPI_ENDPOINT, params=params, timeout=30)
        if r.status_code == 429:
            print("⚠ ALERT: SERPAPI rate limit exceeded")
            log_alert("SERPAPI rate limit exceeded")
            sys.exit(0)
            
        r.raise_for_status()
        
    except ReadTimeout:
        log_alert("serp read timeout")
        raise
    
    except requests.exceptions.HTTPError as e:
        log_alert("SERP API HTTP Error")
        sys.exit(0)
        
    except:
        log_alert("serp api failed")
        raise

    try:
        return r.json()
    except:
        log_alert("serp invalid json")
        raise


# ================= COLLECT SERP TEXT =================
def collect_serp_text(data):
    try:
        texts = []

        for v in data.get("visual_matches", []):
            if v.get("title"):
                texts.append(v["title"])
            if v.get("snippet"):
                texts.append(v["snippet"])

        for r in data.get("related_searches", []):
            if r.get("query"):
                texts.append(r["query"])

        return "\n".join(texts[:60])
    except:
        log_alert("serp text collection failed")
        raise


# ================= PRODUCT NORMALIZATION =================
def normalize_product_type(ptype):
    if not ptype:
        return "unknown"

    ptype = ptype.lower()

    # 🔥 Fix: check headphone first
    if "headphone" in ptype:
        return "headphones"

    if "phone" in ptype:
        return "smartphones"

    if "laptop" in ptype or "notebook" in ptype:
        return "laptops"

    if "tablet" in ptype:
        return "tablets"

    return ptype



def normalize_audio_product(ptype):
    if not ptype:
        return "unknown"

    p = ptype.lower()

    if any(k in p for k in [
        "earbud", "earbuds", "earphone", "earphones",
        "in ear", "in-ear", "tws", "true wireless"
    ]):
        return "earbuds"

    if any(k in p for k in [
        "headphone", "headphones",
        "over ear", "over-ear",
        "on ear", "on-ear"
    ]):
        return "headphones"

    return ptype


def contains_accessory_signals(text):
    t = text.lower()
    keywords = [
        "charger", "chargers",
        "power adapter", "power adapters",
        "ac adapter", "ac adapters",
        "power supply", "power supplies"
    ]

    if any(k in t for k in keywords):
        return True

    if re.search(r"\b\d{2,3}\s*w\b", t):
        return True

    return False


def normalize_slash_series(model, brand):
    if not model:
        return model

    if isinstance(model, list):
        model = model[0]

    if not re.search(r"/| and | & |,", model.lower()):
        return model

    first = re.split(r"/| and | & |,", model, flags=re.I)[0].strip()
    first = re.sub(r"\b(pro|max|ultra|plus|r|se)\b", "", first, flags=re.I).strip()

    base = re.sub(r"\d+", "", first).strip()

    if brand and brand.lower() not in base.lower():
        return f"{brand} {base} series".strip()

    return f"{base} series".strip()


# ================= OLLAMA PASS 1 =================
def ollama_summarize(raw_text):
    try:
        prompt = f"""
You are analyzing noisy search results related to an image.

Write ONE paragraph describing:
- product category
- brand names mentioned
- series or model families mentioned
- variants if any

TEXT:
{raw_text}
"""
        response = ollama.chat(
            model="llama3.1:8b",
            messages=[
                {"role": "system", "content": "Be careful and conservative."},
                {"role": "user", "content": prompt}
            ]
        )
        return response["message"]["content"].strip()
    except:
        log_alert("ollama summarize failed")
        raise


# ================= OLLAMA PASS 2 =================
def ollama_extract(paragraph):
    try:
        prompt = f"""
Extract structured product information from the paragraph.

Return STRICT JSON only.

Schema:
{{
  "product": string,
  "brand": string,
  "model_or_series": string,
  "confidence": number
}}

Rules:
- Choose ONE dominant brand only
- Choose ONE series only
- Never return arrays
- Never merge brands
- Never return multiple series

Paragraph:
{paragraph}
"""
        response = ollama.chat(
            model="llama3.1:8b",
            messages=[
                {"role": "system", "content": "Return valid JSON only."},
                {"role": "user", "content": prompt}
            ]
        )

        raw = response["message"]["content"].strip()

        match = re.search(r"\{[\s\S]*?\}", raw)
        if not match:
            raise ValueError("no json found")

        clean_json = match.group(0)
        data = json.loads(clean_json)

        # 🔥 ENFORCE SINGLE BRAND
        brand = data.get("brand", "unknown")

        if isinstance(brand, list):
            brand = brand[0] if brand else "unknown"

        if isinstance(brand, str) and "," in brand:
            brand = brand.split(",")[0].strip()

        data["brand"] = brand

        # 🔥 ENFORCE SINGLE SERIES
        model = data.get("model_or_series", "unknown")

        if isinstance(model, list):
            model = model[0] if model else "unknown"

        if isinstance(model, str) and "," in model:
            model = model.split(",")[0].strip()

        data["model_or_series"] = model

        # Product normalization (unchanged logic)
        raw_product = data.get("product", "unknown")
        raw_product = normalize_product_type(raw_product)
        data["product"] = normalize_audio_product(raw_product)

        if contains_accessory_signals(paragraph):
            data["product"] = "chargers"

        # Confidence normalization
        conf = data.get("confidence", 50)
        if not isinstance(conf, (int, float)):
            conf = 50

        data["confidence"] = max(30, min(int(conf), 95))

        return data

    except:
        log_alert("invalid json from llm")
        raise


# ================= MAIN =================
def main():
    start = time.perf_counter()

    img_path = pick_image()

    print("[1/5] Uploading image...")
    image_url = upload_image(img_path)

    print("[2/5] Running SERP Google Lens...")
    serp_data = serp_lens_search(image_url)

    print("[3/5] Collecting SERP signals...")
    serp_text = collect_serp_text(serp_data)

    print("[4/5] Ollama pass 1...")
    paragraph = ollama_summarize(serp_text)

    print("[5/5] Ollama pass 2...")
    final = ollama_extract(paragraph)
    final["image_url"] = image_url

    print("\n===== FINAL OUTPUT =====")
    print(json.dumps(final, indent=2))

    print("\n===== MATERIAL ENGINE OUTPUT =====")
    material_output = run_material_engine(
        f"{final['brand']} {final['model_or_series']} {final['product']} teardown materials"
    )

    material_output["product_type"] = final["product"]
    material_output["brand"] = final["brand"]
    material_output["model"] = final["model_or_series"]

    log_material_output(material_output)
    log_to_mongodb(final, material_output)

    print(f"\n⏱ Completed in {time.perf_counter() - start:.2f}s")

if __name__ == "__main__":
    try:
        main()
    except Exception:
        # First exception already logged inside function
        # Suppress traceback and stop execution
        pass

