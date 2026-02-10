# EcoCare

[![License](https://img.shields.io/badge/license-Proprietary-red.svg)](docs/LICENSE)

EcoCare is a professional-grade full-stack solution for **e-waste management and recyclability analysis**. It provides a comprehensive ecosystem to track, analyze, and visualize electronic device detections in real-time, helping facilities gain visibility into their throughput and material yield.

## 🚀 Key Features

- **Real-Time Dashboard**: Instant updates on detection statistics using WebSockets (Socket.IO).
- **Material Analysis**: Deep insights into material composition, including metals, semiconductors, and battery components.
- **Automated Ingestion**: Streamlined data ingestion pipeline for logging new device detections.
- **Cross-Platform Support**: Responsive web dashboard and a mobile application companion.
- **Historical Tracking**: Searchable and filterable history of all past detections.

## 🛠 Tech Stack

### Backend (Dedicated)

- **Runtime**: [Node.js](https://nodejs.org/)
- **Framework**: [Express.js](https://expressjs.com/)
- **Database**: [MongoDB](https://www.mongodb.com/) (via Mongoose)
- **Real-Time**: [Socket.IO](https://socket.io/)
- **Storage**: [Cloudinary](https://cloudinary.com/) for image hosting

### Web Dashboard

- **Framework**: [Next.js 15](https://nextjs.org/) (App Router)
- **Styling**: [Tailwind CSS](https://tailwindcss.com/)
- **Animations**: [Framer Motion](https://www.framer.com/motion/)

### Mobile App

- **Framework**: [Flutter](https://flutter.dev/)

### Hardware & AI (Edge)

- **Edge Computer**: [Raspberry Pi](https://www.raspberrypi.com/) (Object Detection)
- **Hardware Controller**: [ESP32](https://www.espressif.com/en/products/socs/esp32) / Arduino
- **AI Models**: TensorFlow Lite / ONNX (Optimized for Edge)

## 📂 Project Structure

```bash
EcoCare/
├── apps/               # Client applications
│   ├── web/            # Next.js 15 Web Dashboard
│   └── mobile/         # Flutter mobile application
├── backend/            # Dedicated Express.js API server
│   ├── controllers/    # Business logic
│   ├── models/         # Database schemas
│   └── routes/         # API endpoints
├── ai/                 # Edge AI Detection Engine (Raspberry Pi)
│   ├── models/         # Pre-trained detection models
│   └── src/            # Inference and processing scripts
├── firmware/           # Hardware Controller Code (ESP32/Arduino)
│   └── esp32/          # Firmware for sensor integration
├── infra/              # Docker and orchestration (docker-compose.yml)
├── docs/               # Project documentation and licenses
└── public/             # Shared brand assets (logos, tokens)
```

## ⚙️ Development Setup

### Prerequisites

- Node.js (v18+)
- MongoDB instance
- Cloudinary Account
- Flutter SDK (for mobile development)

### Environment Configuration

Create a `.env` file in the `backend` directory with the following variables:

```env
MONGO_URI=your_mongodb_connection_string
PORT=5000
JWT_SECRET=your_jwt_secret
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

### Installation

1. **Clone the repository**:

   ```bash
   git clone <repository-url>
   cd EcoCare
   ```

2. **Setup Backend**:

   ```bash
   cd backend
   npm install
   npm run dev
   ```

3. **Setup Mobile App**:
   ```bash
   cd apps/mobile
   flutter pub get
   flutter run
   ```

## 📄 License

This project is proprietary and confidential. Activity and use are strictly limited to the **EcoCare Team**. See the [LICENSE](docs/LICENSE) file for more details.

---

© 2026 EcoCare Team. All rights reserved.
