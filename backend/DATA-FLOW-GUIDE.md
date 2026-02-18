# 🔄 EcoCare Backend - Data Flow Architecture

## 1️⃣ SIGNUP DATA FLOW (Pushing Data to MongoDB)

```
┌─────────────────────────────────────────────────────────────────┐
│                      CLIENT (Your Terminal)                      │
│                                                                   │
│  POST Request with JSON:                                         │
│  {                                                               │
│    name: "TestUser"                                              │
│    email: "test@example.com"                                     │
│    password: "SecurePass@123"                                    │
│    confirmPassword: "SecurePass@123"                             │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │ HTTP POST to /api/auth/signup
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              EXPRESS SERVER (Port 5000)                          │
│                                                                   │
│  1. Receives POST request                                        │
│  2. Extracts JSON body (name, email, password, confirmPassword) │
│  3. Routes to authController.js → registerUser()                │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              VALIDATION MIDDLEWARE                               │
│                                                                   │
│  ✓ Check all fields exist                                        │
│  ✓ Validate email format (@, domain)                            │
│  ✓ Check password strength (min 8 chars)                         │
│  ✓ Confirm passwords match                                       │
│  ✓ Email must be lowercase                                       │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              authController.registerUser()                       │
│                                                                   │
│  Step 1: Extract data from req.body                             │
│    const { name, email, password } = req.body                   │
│                                                                   │
│  Step 2: Check if user already exists in MongoDB               │
│    const userExists = await User.findOne({ email })            │
│    Return 400 if user exists                                    │
│                                                                   │
│  Step 3: Create new user document                               │
│    const user = await User.create({                             │
│      name,                                                       │
│      email,                                                      │
│      password,  ← Will be HASHED before saving                 │
│      role: "Operator",  ← Default role                         │
│    })                                                            │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              USER MODEL (User.js)                                │
│                                                                   │
│  Schema Fields:                                                  │
│  • name (String, required)                                       │
│  • email (String, required, unique, lowercase)                  │
│  • password (String, required)                                   │
│  • image (String, default: empty)                               │
│  • role (String: "Operator" or "Admin", default: "Operator")   │
│  • resetPasswordOTP (optional)                                   │
│  • resetPasswordExpires (optional)                              │
│  • timestamps (createdAt, updatedAt - automatic)               │
│                                                                   │
│  BEFORE SAVE Hook (Middleware):                                 │
│  1. Check if password is modified                               │
│  2. Generate salt using bcrypt (10 rounds)                      │
│  3. Hash password with salt                                     │
│  4. Replace plaintext password with hash                        │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              MONGODB ATLAS DATABASE                              │
│                                                                   │
│  Cluster: cluster0.wrwk0kk.mongodb.net                          │
│  Database: ecocare (or default)                                 │
│  Collection: users                                               │
│                                                                   │
│  Document stored:                                                │
│  {                                                               │
│    _id: ObjectId("..."),  ← Unique identifier                  │
│    name: "TestUser",                                            │
│    email: "test@example.com",                                   │
│    password: "$2a$10$...", ← HASHED with bcrypt               │
│    image: "",                                                    │
│    role: "Operator",                                            │
│    resetPasswordOTP: null,                                       │
│    resetPasswordExpires: null,                                   │
│    createdAt: ISODate("2026-02-17T..."),                        │
│    updatedAt: ISODate("2026-02-17T..."),                        │
│    __v: 0                                                        │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              authController Response                             │
│                                                                   │
│  Generate JWT Token:                                            │
│    token = jwt.sign({ id: user._id }, JWT_SECRET, ...)        │
│                                                                   │
│  Send 201 Response:                                              │
│  {                                                               │
│    token: "eyJhbGciOiJIUzI1...",  ← For future requests       │
│    user: {                                                       │
│      _id: "...",                                                │
│      name: "TestUser",                                          │
│      email: "test@example.com",                                 │
│      image: "",                                                  │
│      role: "Operator"                                           │
│    }                                                             │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │ HTTP 201 Created
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    CLIENT RECEIVES RESPONSE                      │
│                                                                   │
│  ✅ StatusCode: 201                                             │
│  ✅ User data stored in MongoDB                                 │
│  ✅ JWT token generated for authentication                      │
│  ✅ Ready for login                                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2️⃣ LOGIN DATA FLOW (Getting Data from MongoDB)

```
┌─────────────────────────────────────────────────────────────────┐
│                      CLIENT (Your Terminal)                      │
│                                                                   │
│  POST Request with JSON:                                         │
│  {                                                               │
│    email: "test@example.com"                                    │
│    password: "SecurePass@123"                                    │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │ HTTP POST to /api/auth/login
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              EXPRESS SERVER (Port 5000)                          │
│                                                                   │
│  1. Receives POST request                                        │
│  2. Routes to authController.js → loginUser()                   │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              authController.loginUser()                          │
│                                                                   │
│  Step 1: Extract credentials                                    │
│    const { email, password } = req.body                         │
│                                                                   │
│  Step 2: QUERY MongoDB for user by email                        │
│    const user = await User.findOne({ email })                  │
│                                                                   │
│  Step 3: If user found, compare passwords                       │
│    await user.matchPassword(password)                           │
│      ↓                                                            │
│    Uses bcrypt.compare(enteredPassword, hashedPassword)         │
│      ↓                                                            │
│    Returns true if passwords match, false otherwise             │
│                                                                   │
│  Step 4: If match → send 200 with token                         │
│          If no match → send 401 "Invalid email or password"    │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              MONGODB ATLAS DATABASE - QUERY                      │
│                                                                   │
│  Operation: db.users.findOne({ email: "test@example.com" })    │
│                                                                   │
│  Result: Returns complete document with hashed password         │
│  {                                                               │
│    _id: ObjectId("..."),                                        │
│    name: "TestUser",                                            │
│    email: "test@example.com",                                   │
│    password: "$2a$10$...",  ← Hashed - never exposed           │
│    role: "Operator",                                            │
│    createdAt: ISODate("..."),                                   │
│    updatedAt: ISODate("..."),                                   │
│    ...                                                           │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │ Document returned to server
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              PASSWORD VERIFICATION (bcrypt)                      │
│                                                                   │
│  User entered: "SecurePass@123" (plaintext)                     │
│  Stored: "$2a$10$..." (hashed)                                  │
│                                                                   │
│  bcrypt.compare does NOT decrypt the hash                       │
│  Instead: It hashes the entered password with the same salt     │
│           and compares the two hashes                           │
│                                                                   │
│  If hashes match → Password is correct ✅                       │
│  If hashes don't match → Wrong password ❌                      │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│              authController Response                             │
│                                                                   │
│  Generate JWT Token:                                            │
│    token = jwt.sign({ id: user._id }, JWT_SECRET, ...)        │
│                                                                   │
│  Send 200 Response:                                              │
│  {                                                               │
│    token: "eyJhbGciOiJIUzI1...",  ← New token for session     │
│    user: {                                                       │
│      _id: "...",                                                │
│      name: "TestUser",                                          │
│      email: "test@example.com",                                 │
│      image: "",                                                  │
│      role: "Operator"                                           │
│    }                                                             │
│  }                                                               │
└────────────┬────────────────────────────────────────────────────┘
             │ HTTP 200 OK
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    CLIENT RECEIVES RESPONSE                      │
│                                                                   │
│  ✅ StatusCode: 200                                             │
│  ✅ User authenticated successfully                             │
│  ✅ JWT token received - now logged in                          │
│  ✅ Can use token for future API requests                       │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3️⃣ KEY SECURITY FEATURES

### ✅ **Password Encryption (One-way)**
```javascript
// On Signup:
password: "SecurePass@123" → Hashed → "$2a$10$k4h..."
     ↓
Stored in MongoDB: "$2a$10$k4h..."
     ↓
Never stored as plaintext

// On Login:
User enters: "SecurePass@123"
     ↓
bcrypt.compare with stored hash: "$2a$10$k4h..."
     ↓
Match? → Login successful
```

### ✅ **Email Uniqueness**
```javascript
Email Field: { unique: true }
     ↓
MongoDB enforces unique constraint
     ↓
Prevents duplicate registrations
```

### ✅ **JWT Token**
```javascript
Token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: "30d" })
     ↓
Identifies user for 30 days
     ↓
Used in Authorization header for protected routes
```

---

## 4️⃣ VALIDATION FLOW (From Your Tests)

```
TEST INPUT → VALIDATION → DATABASE OPERATION → RESPONSE

✅ GOOD CASE:
  Input: { name, valid email, strong password, matching confirm }
    ↓
  Validation: ✅ All checks pass
    ↓
  MongoDB: User.create() → Document inserted
    ↓
  Response: 201 Created + User data + Token

❌ BAD CASE:
  Input: { invalid email, weak password, etc. }
    ↓
  Validation: ❌ Check fails
    ↓
  MongoDB: No operation (failed validation = no DB call)
    ↓
  Response: 400 Bad Request + Error message
```

---

## 5️⃣ ACTUAL TEST PROOF

When you ran:
```powershell
# SIGNUP
$body = @{
    name = "ValidUser"
    email = "valid$(Get-Random)@example.com"
    password = "SecurePass@123"
    confirmPassword = "SecurePass@123"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:5000/api/auth/signup" -Method POST ...
✅ Result: StatusCode 201 → USER SAVED IN MONGODB
```

What happened behind the scenes:
1. ✅ Input validation passed
2. ✅ Email check → Unique (not in DB yet)
3. ✅ User.create() executed
4. ✅ Password hashed with bcrypt before saving
5. ✅ Document inserted into MongoDB
6. ✅ JWT token generated
7. ✅ 201 response sent to client

---

## 6️⃣ DATA PERSISTENCE IN MONGODB

```javascript
// Your MongoDB Atlas Database
// Cluster: cluster0.wrwk0kk.mongodb.net
// URI: mongodb+srv://sonu:sonu123@cluster0...

Database Structure:
└── ecocare (database)
    └── users (collection)
        ├── Document 1: { name: "ValidUser", email: "valid12345...", ... }
        ├── Document 2: { name: "TestUser", email: "test...", ... }
        ├── Document 3: ...
        └── ...

All data is PERSISTENT:
• Stored on MongoDB Atlas servers
• Survives server restarts
• Accessible from anywhere
• Backed up by MongoDB
```

---

## 7️⃣ QUICK REFERENCE TABLE

| Operation | Flow | Result |
|-----------|------|--------|
| **SIGNUP** | Client → Express → Validate → MongoDB (INSERT) | 201 Created |
| **LOGIN** | Client → Express → MongoDB (FIND) → Password Check | 200 OK |
| **Duplicate Email** | Client → Express → MongoDB (FIND) → 400 (Already Exists) | 400 Bad Request |
| **Wrong Password** | Client → Express → MongoDB (FIND) → bcrypt.compare fails | 401 Unauthorized |
| **Invalid Email** | Client → Express → Validation fails → No DB call | 400 Bad Request |
| **Weak Password** | Client → Express → Validation fails → No DB call | 400 Bad Request |

---

## ✅ SUMMARY

**Your backend implements complete data flow:**

1. **WRITE (Signup)**: Client → Validation ✅ → Crypto ✅ → MongoDB ✅
2. **READ (Login)**: Client → MongoDB ✅ → Password Verify ✅ → Response ✅
3. **SECURITY**: Passwords hashed ✅, Emails unique ✅, JWT tokens ✅
4. **VALIDATION**: Input checked ✅, Format verified ✅, Duplicates prevented ✅
5. **PERSISTENCE**: Data stored permanently in MongoDB ✅

**Everything is working perfectly!** 🎉
