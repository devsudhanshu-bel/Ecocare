# EcoCare Backend - Complete Technical Details

## 1. Environment Configuration

### `.env` File Contents
```dotenv
PORT=5000
MONGO_URI=mongodb+srv://sonu:sonu123@cluster0.wrwk0kk.mongodb.net/?appName=Cluster0
CLOUDINARY_CLOUD_NAME=dqlaczfwi
CLOUDINARY_API_KEY=535435769368867
CLOUDINARY_API_SECRET=IRtF0yag7V2acZoXX4dKzh0945E
```

### JWT Configuration
- **Secret**: `process.env.JWT_SECRET` or fallback `"default_secret"`
- **Token Expiry**: 30 days (`30d`)
- **Algorithm**: Default HS256

---

## 2. MongoDB Details

### Connection
- **Atlas URI**: `mongodb+srv://sonu:sonu123@cluster0.wrwk0kk.mongodb.net/?appName=Cluster0`
- **Username**: `sonu`
- **Password**: `sonu123`
- **Cluster**: `cluster0.wrwk0kk.mongodb.net`

### Collections & Schemas

#### Collection: `users`
```javascript
{
  _id: ObjectId,
  email: String (required, unique, lowercase),
  password: String (required, bcrypt hashed),
  name: String (default: "User"),
  image: String (default: ""),
  createdAt: Date (default: now)
}
```

#### Collection: `detections`
```javascript
{
  _id: ObjectId,
  product_type: String (required, indexed),
  brand: String (required),
  model_or_series: String (required),
  image: String (default: ""),
  metals: [String] (default: []),
  semiconductors: [String] (default: []),
  battery_materials: [String] (default: []),
  structural_materials: [String] (default: []),
  confidence: Number (default: 100, range: 0-100),
  createdAt: Date (default: now, indexed)
}
```

**⚠️ CRITICAL**: Detection schema has NO `userId` field - all detections are global, not user-scoped.

---

## 3. API Endpoints - Full Details

### Base URL
```
http://localhost:5000/api
```

### 3.1 Authentication Endpoints

#### `POST /api/auth/signup`
**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```
**Response (201):**
```json
{
  "_id": "MongoDB ObjectId",
  "email": "user@example.com",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```
**⚠️ Missing**: No `name` field in request, no `user` wrapper in response

---

#### `POST /api/auth/login`
**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```
**Response (200):**
```json
{
  "_id": "MongoDB ObjectId",
  "email": "user@example.com",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```
**⚠️ Missing**: No `name`, `image`, no `user` wrapper

---

### 3.2 User Endpoints (Protected - Requires JWT)

**Header Required**: `Authorization: Bearer {token}`

#### `GET /api/user/profile`
**Response (200):**
```json
{
  "_id": "...",
  "email": "user@example.com",
  "name": "User",
  "image": "",
  "createdAt": "2024-01-15T..."
}
```

#### `PUT /api/user/profile`
**Content-Type**: `multipart/form-data`
**Body:**
- `name`: String
- `email`: String
- `image`: File (jpg/png/jpeg)

**Response (200):** Updated user object

---

### 3.3 Dashboard Endpoints (NOT Protected ⚠️)

#### `GET /api/dashboard/stats?range={today|month|year|lifetime}`
**Response (200):**
```json
{
  "detectionRate": { "value": "85%" },
  "totalItems": { "value": 432 },
  "errorItems": { "value": 7 }
}
```
**⚠️ Mismatch**: Flutter expects flat values like `{ "totalItems": 432 }`, not nested `{ "totalItems": { "value": 432 } }`

---

#### `GET /api/dashboard/history?type={DeviceType}&search={query}`
**Response (200):**
```json
[
  {
    "_id": "...",
    "product_type": "Smartphone",
    "brand": "Apple",
    "model_or_series": "iPhone 13",
    "image": "https://res.cloudinary.com/...",
    "metals": ["Gold", "Copper"],
    "semiconductors": ["Silicon"],
    "battery_materials": ["Lithium"],
    "structural_materials": ["Aluminum"],
    "confidence": 98,
    "createdAt": "2024-01-15T..."
  }
]
```

**Field Mapping to Flutter**:
| Backend Field | Flutter Expects | Status |
|--------------|----------------|--------|
| `product_type` | `category` | ❌ Mismatch |
| `model_or_series` | `model` | ❌ Mismatch |
| `battery_materials` | `battery` | ❌ Mismatch |
| `structural_materials` | `structure` | ❌ Mismatch |
| `specs` | `specs` | ❌ Missing |

---

#### `POST /api/dashboard/add`
**Request:**
```json
{
  "product_type": "Smartphone",
  "brand": "Apple",
  "model_or_series": "iPhone 14",
  "metals": ["Gold"],
  "semiconductors": ["Silicon"],
  "battery_materials": ["Lithium"],
  "image": "url or base64",
  "confidence": 95
}
```
**Response (201):** Detection object

**Socket Emission:**
```javascript
io.emit("detection:new", {
  id: detection._id,
  product_type: detection.product_type,
  brand: detection.brand,
  model_or_series: detection.model_or_series,
  confidence: detection.confidence,
  createdAt: detection.createdAt
})
```

---

#### `GET /api/dashboard/recent?range={today|month|year|lifetime}`
Returns last 10 detections within date range.

#### `GET /api/dashboard/materials?range={...}`
Returns aggregated product type counts.

#### `GET /api/dashboard/alerts?range={...}`
**Response:**
```json
{
  "unknown": 5,
  "lowConfidence": 12,
  "repeatedScan": 3
}
```

#### `GET /api/dashboard/accuracy?range={...}`
Returns accuracy trend data for charts.

#### `GET /api/dashboard/timeline?range={...}`
Returns timeline statistics.

---

## 4. Socket.IO Configuration

### Server Setup
```javascript
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
})
```

### Events
| Event | Direction | Payload |
|-------|-----------|---------|
| `connection` | Client→Server | - |
| `disconnect` | Client→Server | - |
| `detection:new` | Server→Client | Detection snippet |

---

## 5. Cloudinary Configuration

- **Cloud Name**: `dqlaczfwi`
- **API Key**: `535435769368867`
- **API Secret**: `IRtF0yag7V2acZoXX4dKzh0945E`
- **Upload Folder**: `ecocare_profiles`
- **Allowed Formats**: jpg, png, jpeg

---

## 6. JWT Middleware (from user.routes.js)

```javascript
const protect = (req, res, next) => {
  let token;
  if (req.headers.authorization?.startsWith("Bearer")) {
    try {
      token = req.headers.authorization.split(" ")[1];
      const decoded = jwt.verify(token, process.env.JWT_SECRET || "default_secret");
      req.user = decoded; // Contains { id: userId }
      next();
    } catch (error) {
      res.status(401).json({ message: "Not authorized, token failed" });
    }
  } else {
    res.status(401).json({ message: "Not authorized, no token" });
  }
};
```

---

## 7. Required Fixes for Flutter Integration

### Issue 1: Add `/api/auth/register` Route
Flutter calls `/register`, backend only has `/signup`.

### Issue 2: Auth Response Structure
**Current:**
```json
{ "_id": "", "email": "", "token": "" }
```
**Flutter Expects:**
```json
{
  "token": "...",
  "user": { "_id": "", "name": "", "email": "", "image": "" }
}
```

### Issue 3: Add `name` to Signup Request
Backend doesn't accept `name` during registration.

### Issue 4: User-Scope Detections
Add `userId` field to Detection model and filter queries by user.

### Issue 5: Protect Dashboard Routes
Dashboard endpoints lack JWT protection.

### Issue 6: Flatten Stats Response
Change from `{ "totalItems": { "value": 432 } }` to `{ "totalItems": 432 }`.

### Issue 7: Field Name Aliases
Map backend fields to Flutter-expected names in history response.

---

## 8. Flutter Configuration Required

Update in your Flutter project's `lib/core/constants/api_constants.dart`:
```dart
static const String baseUrl = 'http://YOUR_SERVER_IP:5000/api';
static const String socketUrl = 'http://YOUR_SERVER_IP:5000';
```

For Android Emulator testing with localhost:
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
static const String socketUrl = 'http://10.0.2.2:5000';
```

---

## 9. Dependencies (package.json)

```json
{
  "axios": "^1.13.4",
  "bcryptjs": "^3.0.3",
  "cloudinary": "^1.41.3",
  "cors": "^2.8.6",
  "dotenv": "^17.2.3",
  "express": "^5.2.1",
  "jsonwebtoken": "^9.0.3",
  "mongodb": "^7.0.0",
  "mongoose": "^9.1.5",
  "multer": "^2.0.2",
  "multer-storage-cloudinary": "^4.0.0",
  "socket.io": "^4.8.3"
}
```

---

## 10. Running the Backend

### Start Development Server
```bash
cd backend
npm install
npm run dev
```

### Start Production Server
```bash
npm start
```

Server runs on `http://localhost:5000`
