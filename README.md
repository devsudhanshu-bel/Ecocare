# EcoCare

[![License](https://img.shields.io/badge/license-Proprietary-red.svg)](LICENSE)

EcoCare is a professional-grade full-stack solution for **e-waste management and recyclability analysis**. It provides a comprehensive ecosystem to track, analyze, and visualize electronic device detections in real-time, helping facilities gain visibility into their throughput and material yield.

## 🚀 Key Features

- **Real-Time Dashboard**: Instant updates on detection statistics using WebSockets (Socket.IO).
- **Material Analysis**: Deep insights into material composition, including metals, semiconductors, and battery components.
- **Automated Ingestion**: Streamlined data ingestion pipeline for logging new device detections.
- **Cross-Platform Support**: Responsive web dashboard built with Next.js and a mobile application companion built with Flutter.
- **Historical Tracking**: Searchable and filterable history of all past detections.

## 🛠 Tech Stack

### Frontend

- **Framework**: [Next.js](https://nextjs.org/) (React 19)
- **Styling**: [Tailwind CSS](https://tailwindcss.com/)
- **Charts**: [Recharts](https://recharts.org/)
- **Communication**: [Axios](https://axios-http.com/) & [Socket.IO-client](https://socket.io/)

### Backend

- **Runtime**: [Node.js](https://nodejs.org/)
- **Framework**: [Express.js](https://expressjs.com/)
- **Database**: [MongoDB](https://www.mongodb.com/) (via Mongoose)
- **Real-Time**: [Socket.IO](https://socket.io/)
- **Storage**: [Cloudinary](https://cloudinary.com/) for image hosting

### Mobile

- **Framework**: [Flutter](https://flutter.dev/)

## 📂 Project Structure

```bash
EcoCare/
├── backend/          # Express.js server and API
│   ├── config/       # Database and upload configurations
│   ├── controllers/  # Business logic
│   ├── models/       # Mongoose schemas
│   └── routes/       # API endpoints
├── frontend/         # Next.js web application
│   ├── src/components/ # Reusable UI blocks
│   └── src/pages/      # Dashboard and history pages
└── flutter_app/      # Flutter mobile companion
```

## ⚙️ Development Setup

### Prerequisites

- Node.js (v18+)
- MongoDB instance
- Cloudinary Account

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

3. **Setup Frontend**:
   ```bash
   cd ../frontend
   npm install
   npm run dev
   ```

## 📄 License

This project is proprietary and confidential. Activity and use are strictly limited to the **EcoCare Team**. See the [LICENSE](LICENSE) file for more details.

---

© 2026 EcoCare Team. All rights reserved.
