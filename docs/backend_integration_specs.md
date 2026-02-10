# EcoCare Flutter Mobile Application - Technical Documentation
## Backend Integration Specifications

### Document Purpose
This document provides a comprehensive overview of the EcoCare Flutter mobile application architecture and its backend API requirements. It is intended for the dashboard backend development team to ensure seamless integration between the mobile app and the existing MongoDB-backed web dashboard.

---

## 1. Executive Summary

**EcoCare Mobile** is a native Android/iOS application built with Flutter that serves as a companion app to the existing EcoCare web dashboard. The mobile app enables users to access e-waste detection data, view analytics, and manage their profiles on-the-go.

### Key Capabilities:
- **User Authentication**: Login and signup with JWT-based authentication
- **Real-time Dashboard**: Live statistics and detection updates via WebSockets
- **Detection History**: Browse and search past e-waste detections
- **Material Analytics**: View material composition breakdowns
- **User Profile Management**: Update account settings

---

## 2. Architecture Overview

### 2.1 Technology Stack
- **Framework**: Flutter (Dart)
- **State Management**: BLoC (Business Logic Component) Pattern
- **HTTP Client**: Dio (with interceptors for authentication)
- **Real-time Communication**: Socket.IO Client
- **Local Storage**: SharedPreferences (for token persistence)
- **Architecture**: Clean Architecture (Domain, Data, Presentation layers)

### 2.2 Project Structure
```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart          # API endpoints configuration
│   ├── network/
│   │   └── api_client.dart             # Dio HTTP client with JWT interceptor
│   ├── services/
│   │   └── socket_service.dart         # Socket.IO connection manager
│   └── di/
│       └── service_locator.dart        # Dependency injection setup
├── data/
│   ├── models/
│   │   ├── user_model.dart             # User data model
│   │   └── product_model.dart          # Detection/Product data model
│   └── repositories/
│       ├── auth_repository_impl.dart   # Authentication implementation
│       └── dashboard_repository_impl.dart # Dashboard data implementation
├── domain/
│   └── repositories/
│       ├── auth_repository.dart        # Auth contract
│       └── dashboard_repository.dart   # Dashboard contract
└── presentation/
    ├── blocs/                          # State management
    ├── screens/                        # UI screens
    └── widgets/                        # Reusable components
```

---

## 3. API Requirements

### 3.1 Base Configuration
**Current Configuration** (in `lib/core/constants/api_constants.dart`):
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
static const String socketUrl = 'http://10.0.2.2:5000';
```

> **ACTION REQUIRED**: Please provide the production/staging base URL to replace the localhost address.

### 3.2 Authentication Endpoints

#### POST `/api/auth/register`
**Request Body**:
```json
{
  "name": "string",
  "email": "string",
  "password": "string"
}
```

**Expected Response** (200):
```json
{
  "token": "JWT_TOKEN_STRING",
  "user": {
    "_id": "string",
    "name": "string",
    "email": "string",
    "image": "string (optional)"
  }
}
```

**Error Response** (400/409):
```json
{
  "message": "Error description"
}
```

---

#### POST `/api/auth/login`
**Request Body**:
```json
{
  "email": "string",
  "password": "string"
}
```

**Expected Response** (200):
```json
{
  "token": "JWT_TOKEN_STRING",
  "user": {
    "_id": "string",
    "name": "string",
    "email": "string",
    "image": "string (optional)"
  }
}
```

**Error Response** (401/404):
```json
{
  "message": "Error description"
}
```

---

### 3.3 User Profile Endpoints

#### GET `/api/user/profile`
**Headers Required**:
```
Authorization: Bearer {JWT_TOKEN}
```

**Expected Response** (200):
```json
{
  "_id": "string",
  "name": "string",
  "email": "string",
  "image": "string (optional)"
}
```

---

### 3.4 Dashboard Endpoints

#### GET `/api/dashboard/stats`
**Headers Required**:
```
Authorization: Bearer {JWT_TOKEN}
```

**Expected Response** (200):
```json
{
  "totalItems": 432,
  "detectionRate": "42%",
  "errorItems": 7
}
```

**Notes**:
- `totalItems`: Total count of detections for the authenticated user
- `detectionRate`: Percentage or rate string (e.g., "42%" or "5.2/day")
- `errorItems`: Count of failed/error detections

---

#### GET `/api/dashboard/history`
**Headers Required**:
```
Authorization: Bearer {JWT_TOKEN}
```

**Expected Response** (200):
```json
[
  {
    "_id": "string (MongoDB ObjectId)",
    "brand": "Apple",
    "model": "iPhone 13",
    "category": "Smartphone",
    "image": "https://cloudinary.com/...",
    "specs": {
      "Color": "Graphite",
      "Storage": "128GB"
    },
    "metals": ["Gold", "Copper"],
    "semiconductors": ["Silicon"],
    "battery": ["Lithium"],
    "structure": ["Aluminum"],
    "confidence": 0.98
  }
]
```

**Data Model Mapping**:
The Flutter app maps backend response fields as follows:
| Backend Field | Flutter Model Field | Type | Default |
|--------------|---------------------|------|---------|
| `_id` | `id` (hashed) | int | 0 |
| `brand` | `brand` | String | "Unknown" |
| `model` | `modelOrSeries` | String | "Unknown" |
| `category` | `deviceCategory` | String | "Unknown" |
| `image` | `image` | String | "assets/placeholder.png" |
| `specs` | `visibleSpecs` | Map<String, String> | {} |
| `metals` | `metals` | List<String> | [] |
| `semiconductors` | `semiconductors` | List<String> | [] |
| `battery` | `batteryMaterials` | List<String> | [] |
| `structure` | `structuralMaterials` | List<String> | [] |
| `confidence` | `confidence` | double | 0.0 |

---

#### POST `/api/dashboard/add`
**Headers Required**:
```
Authorization: Bearer {JWT_TOKEN}
```

**Request Body**:
```json
{
  "brand": "string",
  "model": "string",
  "category": "string",
  "image": "string (URL or base64)",
  "specs": {},
  "metals": [],
  "semiconductors": [],
  "battery": [],
  "structure": [],
  "confidence": 0.95
}
```

**Expected Response** (201):
```json
{
  "message": "Detection added successfully",
  "detection": { /* detection object */ }
}
```

---

## 4. Real-time WebSocket Events

### 4.1 Socket.IO Configuration
**Connection URL**: Same as `baseUrl` but protocol upgraded to WebSocket
```
ws://your-backend-url:5000
```

**Transport**: `websocket` (auto-upgrade from polling)

### 4.2 Events

#### Event: `detection:new`
**Direction**: Server → Client  
**Trigger**: When a new detection is added to the database (by any user/source)

**Payload**:
```json
{
  "_id": "string",
  "brand": "string",
  "model": "string",
  // ... other detection fields
}
```

**Client Behavior**:
1. Receives `detection:new` event
2. Increments `totalItems` counter in UI
3. Optionally: Fetches fresh stats from `/api/dashboard/stats`

**Implementation Requirements**:
- The backend should emit this event immediately after successfully saving a detection
- The event should be broadcast to all connected clients OR only to the user who owns the detection (user-scoped recommended)

---

## 5. Authentication Flow

### 5.1 JWT Token Management
The Flutter app implements an **HTTP Interceptor** pattern:

1. **Storage**: JWT tokens are persisted in `SharedPreferences` (local device storage)
2. **Injection**: Every API request automatically includes the header:
   ```
   Authorization: Bearer {stored_token}
   ```
3. **Token Lifespan**: The app does NOT currently implement token refresh logic

**Backend Requirements**:
- Issue long-lived JWT tokens (recommended: 30 days) OR implement a refresh token mechanism
- Return `401 Unauthorized` for expired/invalid tokens
- The app expects the token in the `"token"` field of login/register responses

### 5.2 User Session Flow
```mermaid
sequenceDiagram
    participant User
    participant FlutterApp
    participant Backend
    participant Database

    User->>FlutterApp: Opens app
    FlutterApp->>FlutterApp: Check for stored token
    alt Token exists
        FlutterApp->>Backend: GET /api/user/profile
        alt Valid token
            Backend->>Database: Fetch user
            Database-->>Backend: User data
            Backend-->>FlutterApp: User object
            FlutterApp->>FlutterApp: Navigate to Dashboard
        else Invalid/Expired token
            Backend-->>FlutterApp: 401 Unauthorized
            FlutterApp->>FlutterApp: Clear token & show Login
        end
    else No token
        FlutterApp->>FlutterApp: Show Login screen
    end

    User->>FlutterApp: Enter credentials
    FlutterApp->>Backend: POST /api/auth/login
    Backend->>Database: Verify credentials
    Database-->>Backend: User + Generate JWT
    Backend-->>FlutterApp: {token, user}
    FlutterApp->>FlutterApp: Store token locally
    FlutterApp->>FlutterApp: Navigate to Dashboard
```

---

## 6. Data Synchronization Requirements

### 6.1 Cross-Platform Consistency
**Critical Requirement**: Data MUST be user-scoped and consistent across platforms.

When a user signs in with the same credentials:
- **Web Dashboard** shows detections for `user_id: ABC123`
- **Mobile App** shows detections for `user_id: ABC123`

### 6.2 Expected Backend Behavior
All protected endpoints (`/api/dashboard/*`, `/api/user/*`) should:
1. Extract `user_id` from the JWT token in the `Authorization` header
2. Filter database queries by this `user_id`
3. Return ONLY data belonging to the authenticated user

**Example MongoDB Query**:
```javascript
// In dashboard.controller.js
const userId = req.user._id; // Extracted from JWT by auth middleware
const detections = await Detection.find({ userId: userId });
```

---

## 7. Current Implementation Status

### 7.1 What's Already Implemented ✅
- Complete UI/UX for all screens (Splash, Login, Signup, Dashboard, History, Settings)
- BLoC state management architecture
- Dio HTTP client with JWT interceptor
- Socket.IO client for real-time updates
- Data models parsing backend JSON responses
- Repository pattern for data access
- Mock data fallback (for offline testing)

### 7.2 What Needs Backend Configuration ⚠️
1. **API Base URL**: Update `ApiConstants.baseUrl` to production URL
2. **Socket URL**: Update `ApiConstants.socketUrl` to production URL
3. **CORS Configuration**: Backend must allow requests from mobile app origins
4. **JWT Secret Coordination**: Ensure tokens are compatible
5. **Image Hosting**: Confirm Cloudinary URLs are publicly accessible

### 7.3 Known Mock Data Points 🔧
Currently using mock data in:
- `DashboardBloc._onStarted()`: Hardcoded stats (lines 33-34)
- `DashboardRepositoryImpl.getHistory()`: Fallback mock products (lines 40-65)

**These will be removed once backend connectivity is confirmed.**

---

## 8. Testing & Verification Plan

### 8.1 Backend Verification Checklist
Before sharing the backend URL, please verify:

- [ ] `/api/auth/login` and `/api/auth/register` are functional
- [ ] JWT tokens are returned in the response under `"token"` key
- [ ] Protected endpoints require `Authorization: Bearer {token}` header
- [ ] `/api/dashboard/stats` returns `{totalItems, detectionRate, errorItems}`
- [ ] `/api/dashboard/history` returns an array of detection objects
- [ ] Socket.IO server emits `detection:new` event when detections are added
- [ ] CORS is configured to allow mobile app requests
- [ ] User data is scoped by `user_id` from JWT

### 8.2 Mobile App Testing Steps
Once backend URL is provided:

1. **Update Configuration**: Set `baseUrl` in `api_constants.dart`
2. **Test Registration**: Create a new account from mobile app
3. **Test Login**: Sign in with web dashboard credentials
4. **Verify Dashboard**: Confirm stats load correctly
5. **Verify History**: Confirm detection list matches web dashboard
6. **Test Real-time**: Add detection from web → should appear on mobile instantly
7. **Cross-platform Check**: Ensure same user sees same data on both platforms

---

## 9. Additional Notes

### 9.1 Network Requirements
- **Timeouts**: The app uses 10-second connect/receive timeouts
- **Content-Type**: All requests send `application/json`
- **HTTPS**: Production deployment should use HTTPS (update `baseUrl` to `https://`)

### 9.2 Error Handling
The app expects error responses in the format:
```json
{
  "message": "Human-readable error description"
}
```

This message is extracted and displayed to the user.

### 9.3 Image Handling
- The app expects image URLs (Cloudinary or similar)
- For detections without images, the app uses a local placeholder: `assets/placeholder.png`
- Images should be publicly accessible (no authentication required for image URLs)

---

## 10. Backend Developer Action Items

### Immediate Actions Required:
1. **Provide Production URL**: Share the base API URL (e.g., `https://api.ecocare.com/api`)
2. **Verify Endpoint Compatibility**: Confirm all endpoints listed in Section 3 are available
3. **Test User-Scoped Data**: Ensure `/api/dashboard/history` filters by authenticated user
4. **Confirm Socket Events**: Verify `detection:new` is emitted after adding detections
5. **CORS Configuration**: Allow requests from mobile app (may require allowing all origins for mobile)

### Recommended Enhancements:
- Implement pagination for `/api/dashboard/history` (for users with many detections)
- Add filtering/search endpoints for history (by date, brand, category)
- Consider implementing token refresh mechanism for better security
- Add endpoint for real-time stats updates (alternative to socket polling)

---

## Contact & Collaboration

**Mobile App Team**: Ready to integrate once backend URL is provided  
**Integration Timeline**: Estimated 1-2 hours for configuration + testing  
**Testing Support**: Can provide test credentials or create new users as needed  

Please coordinate with the mobile development team when backend changes are deployed to ensure smooth integration and data consistency across platforms.
