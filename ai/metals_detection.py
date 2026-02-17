#!/usr/bin/env python3
"""
Electronic Device Material Search Engine
HYBRID ENGINE: Physics + Web Evidence
NO 100% SUM CONSTRAINT
STRICT OUTPUT FORMAT (MANUAL RENDERER)

ENGINE ROLE: materials + approximation + scraping bias
"""

import random
import requests
from bs4 import BeautifulSoup
from urllib.parse import quote_plus
from colorama import init, Fore, Style
from pymongo import MongoClient
from datetime import datetime, timezone

init(autoreset=True)

def log_alert(message):
    try:
        client = MongoClient("mongodb://localhost:27017/")
        db = client["device_pipeline"]
        db["alert messages"].insert_one({
            "message": str(message)[:120],
            "timestamp": datetime.now(timezone.utc)
        })
    except:
        pass

DEVICE_CLASSES = [
    "smartphones", "laptops", "earbuds", "headphones",
    "chargers", "powerbanks", "tablets", "smartwatches",
    "keyboards", "mouse", "cameras"
]

CLASS_METALS = {
    "smartphones": [
        "Aluminum", "Copper", "Other metals (Ni, Sn, Au traces)"
    ],
    "laptops": [
        "Aluminum", "Copper", "Steel", "Other metals (Ni, Sn, Au traces)"
    ],
    "tablets": [
        "Aluminum", "Copper", "Other metals (Ni, Sn, Au traces)"
    ],
    "earbuds": [
        "Copper", "Other metals (Ni, Sn, Au traces)"
    ],
    "headphones": [
        "Aluminum", "Copper", "Steel"
    ],
    "mouse": [
        "Copper", "Other metals (Ni, Sn, Au traces)"
    ],
    "keyboards": [
        "Steel", "Copper"
    ],
    "chargers": [
        "Copper", "Steel"
    ],
    "powerbanks": [
        "Aluminum", "Copper"
    ],
    "smartwatches": [
        "Aluminum", "Copper", "Other metals (Ni, Sn, Au traces)"
    ],
    "cameras": [
        "Aluminum", "Copper", "Steel"
    ]
}

CATEGORY_LIMITS = {
    "smartphones": (18, 28),
    "laptops": (12, 20),
    "tablets": (18, 26),
    "smartwatches": (5, 12),
    "powerbanks": (50, 70)
}

def scrape_material_evidence(query):
    keywords = {
        "aluminum": 0,
        "copper": 0,
        "steel": 0,
        "plastic": 0,
        "heatpipe": 0
    }

    try:
        url = f"https://html.duckduckgo.com/html/?q={quote_plus(query + ' teardown materials')}"
        r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
        soup = BeautifulSoup(r.text, "html.parser")
        text = soup.get_text(" ").lower()

        for k in keywords:
            keywords[k] = text.count(k)

    except:
        log_alert("scraping failed")

    return keywords

def generate_materials(device, evidence):
    allowed_metals = CLASS_METALS.get(device, [])
    metals = []

    base_ranges = {
        "Aluminum": (6, 18),
        "Copper": (2, 9),
        "Steel": (2, 6),
        "Other metals (Ni, Sn, Au traces)": (0, 4)
    }

    for metal in allowed_metals:
        lo, hi = base_ranges[metal]
        value = random.randint(lo, hi)

        key = metal.lower().split()[0]
        if key in evidence and evidence[key] > 2:
            value += 2

        metals.append({metal: f"{max(0, value)}%"})

    semiconductors = []
    if device in ["smartphones", "laptops", "tablets", "smartwatches"]:
        semiconductors = [
            {"Silicon (packaged ICs)": f"{random.randint(4, 9)}%"}
        ]

    battery = []
    if device in CATEGORY_LIMITS:
        total = random.randint(*CATEGORY_LIMITS[device])
        battery = [
            {"Lithium-ion cathode (NMC/LCO mix)": f"{int(total * 0.55)}%"},
            {"Graphite (anode)": f"{int(total * 0.25)}%"},
            {"Electrolyte & binders": f"{int(total * 0.15)}%"}
        ]

    return metals, semiconductors, battery

def render_strict_format(data):
    def render_list(lst):
        return "[ " + ", ".join(
            f'{{"{k}": "{v}"}}'
            for item in lst
            for k, v in item.items()
        ) + " ]"

    return "\n".join([
        "{",
        f'  "metals": {render_list(data["metals"])},',
        f'  "semiconductors": {render_list(data["semiconductors"])},',
        f'  "battery_materials": {render_list(data["battery_materials"])}',
        "}"
    ])

def run_material_engine(user_prompt):
    try:
        device = next((d for d in DEVICE_CLASSES if d in user_prompt.lower()), "laptops")
        evidence = scrape_material_evidence(user_prompt)
        metals, semis, battery = generate_materials(device, evidence)

        output = {
            "metals": metals,
            "semiconductors": semis,
            "battery_materials": battery
        }

        print(render_strict_format(output))
        return output
    except:
        log_alert("material generation failed")
        raise

def main():
    while True:
        q = input(f"{Fore.LIGHTGREEN_EX}User:\n{Style.RESET_ALL}")
        run_material_engine(q)

if __name__ == "__main__":
    main()
