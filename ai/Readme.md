# Device Intelligence Pipeline  
### AI-Powered Electronic Device Detection & Material Analysis Engine

---

## 🌍 What This Is

The **Device Intelligence Pipeline** is an AI-powered system that identifies electronic devices from images and estimates their internal material composition using a hybrid AI + physics approach.

It combines:

- Visual Search Intelligence (Google Lens via SERPAPI)
- Local LLM Reasoning (Ollama – llama3.1:8b)
- Hybrid Material Estimation Engine
- MongoDB Structured Logging
- CSV Audit Logging
- Intelligent Error & Alert Handling

This system is designed for:

- Smart E-waste Automation
- Recycling Intelligence Systems
- Material Recovery Analytics
- Sustainability Research
- Device Lifecycle Intelligence

---

# 🚀 Core Capabilities

### 1️⃣ Image-Based Device Identification
- Upload any device image
- Extract brand, model, and category
- Confidence-scored AI output

### 2️⃣ Structured AI Reasoning (Two-Pass LLM)
- Pass 1 → Summarizes noisy search results
- Pass 2 → Extracts strict JSON structure

### 3️⃣ Hybrid Material Estimation Engine
- Category-based physical modeling
- Web evidence scraping (DuckDuckGo)
- Probabilistic material generation
- No forced 100% sum constraint

### 4️⃣ Persistent Logging
- MongoDB structured device logs
- CSV material audit logs
- Alert monitoring system

---

# 🧠 System Architecture

```
User Image
    ↓
IMGBB Upload
    ↓
SERPAPI (Google Lens)
    ↓
Ollama (LLM – llama3.1:8b)
    ↓
Material Intelligence Engine
    ↓
MongoDB + CSV Logging
```

---

# 🏗 Project Structure

```
device_detection.py      # Main AI pipeline
metals_detection.py      # Hybrid material engine
material_logger.py       # CSV material logger
mongo_logger.py          # MongoDB structured logger
.env                     # Environment variables
requirements.txt         # Python dependencies
```

---

# ⚙️ Installation Guide

## 1️⃣ Python Version

```
Python 3.9+
```

Required due to:
- zoneinfo module
- modern dependency compatibility

---

## 2️⃣ Install Dependencies

Create `requirements.txt`:

```
requests
pillow
ollama
pymongo
python-dotenv
beautifulsoup4
colorama
```

Install:

```
pip install -r requirements.txt
```

---

## 3️⃣ Install MongoDB

Option A: Local Installation  
Option B: MongoDB Atlas (Cloud)

Default local URI:

```
mongodb://localhost:27017/
```

---

## 4️⃣ Install Ollama (Local LLM)

Download:
```
https://ollama.com
```

Pull model:

```
ollama pull llama3.1:8b
```

Run server:

```
ollama serve
```

---

## 5️⃣ Configure Environment Variables

Create `.env` file:

```
MONGO_URI=mongodb://localhost:27017/
SERPAPI_KEY=your_serpapi_key
IMGBB_API_KEY=your_imgbb_key
```

---

# ▶ Running the Application

### Step 1 – Activate Virtual Environment

Mac/Linux:
```
python -m venv venv
source venv/bin/activate
```

Windows:
```
python -m venv venv
venv\Scripts\activate
```

### Step 2 – Start Ollama

```
ollama serve
```

### Step 3 – Run Pipeline

```
python device_detection.py
```

---

# 📊 Example Output

## Device Detection Output

```json
{
  "product": "smartphones",
  "brand": "Apple",
  "model_or_series": "iPhone 14 Series",
  "confidence": 82,
  "image_url": "https://..."
}
```

## Material Engine Output

```json
{
  "metals": [
    {"Aluminum": "14%"},
    {"Copper": "6%"}
  ],
  "semiconductors": [
    {"Silicon (packaged ICs)": "7%"}
  ],
  "battery_materials": [
    {"Lithium-ion cathode (NMC/LCO mix)": "18%"},
    {"Graphite (anode)": "8%"}
  ]
}
```

---

# 🧩 Material Intelligence Logic

The material engine:

- Detects device category
- Scrapes material-related keywords
- Applies physics-informed ranges
- Adjusts weights based on evidence frequency
- Generates realistic approximations

No artificial normalization to 100%.

This reflects real-world uncertainty in material composition.

---

# 🗄 MongoDB Schema

Each detection is stored as:

```json
{
  "product_type": "smartphones",
  "brand": "Apple",
  "model_or_series": "iPhone 14 Series",
  "image": "...",
  "metals": {...},
  "semiconductors": {...},
  "battery_materials": {...},
  "confidence": 82,
  "createdAt": "UTC timestamp",
  "createdAtIST": "IST formatted",
  "timezone": "Asia/Kolkata"
}
```

---

# 🛡 Error Handling

The system includes:

- SERPAPI rate limit detection
- Timeout handling
- JSON validation from LLM
- MongoDB failure alerts
- Internet failure detection
- Silent crash suppression for production

Alerts are logged into MongoDB.

---

# 🌱 Use Cases

- Smart conveyor-based e-waste systems
- Automated recycling classification
- ESG reporting
- Material recovery analytics
- Hardware sustainability research
- AI-driven circular economy tools

---

# 📈 Why This Matters

E-waste is one of the fastest-growing waste streams globally.

Most recycling systems:
- Identify device types
- Do not estimate internal composition
- Lack structured logging

This system bridges:

AI Vision  
+ LLM Reasoning  
+ Material Approximation  
+ Persistent Logging  

Into a unified intelligence pipeline.

---

# 🔮 Future Roadmap

- YOLOv8 real-time detection
- Conveyor automation integration
- Battery chemistry modeling
- Carbon footprint estimation
- Multi-model LLM ensemble
- REST API interface
- Docker containerization
- Cloud-native deployment

---

# ⚠ Production Notes

- Ollama must remain running
- MongoDB must be reachable
- Stable internet required
- Monitor SERPAPI usage limits

---

# 📜 License

Internal research and system development project.

---

# 👤 Author

Built as part of an advanced AI-driven device intelligence system focused on sustainable electronics and smart automation.

---

