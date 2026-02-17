# EcoCare Project Roadmap

**Last Updated:** February 17, 2026  
**Total Teams:** Backend (Node.js/Express/MongoDB), Mobile (Flutter), AI/ML (Python/TensorFlow)

---

## Executive Summary

EcoCare is a waste management and material recognition platform. The project includes:
- **Backend:** REST API with real-time WebSocket support, authentication, role-based access, material detection tracking
- **Mobile App:** Flutter cross-platform app (iOS, Android, Web, Desktop)
- **AI Component:** Detection engine with pre-trained models for material recognition

**Current Status:** Phase 2 completion (UX & Consistency) with Phase 3 (Analytics) underway

---

## Phase 1: ✅ Core Foundations & Security — COMPLETED

Focus: Securing user access, establishing basic controls, backend/mobile foundations.

### 1.1 Authentication & Session Management ✅
- [x] User registration with name, email, password
- [x] User login with JWT token generation (30-day expiry)
- [x] **Password Reset Flow (Complete)**
  - [x] `/api/auth/forgot-password` — Generate & store OTP (10-min expiry)
  - [x] `/api/auth/verify-otp` — Validate OTP
  - [x] `/api/auth/reset-password` — Update password with OTP verification
  - [ ] **IMPROVEMENT:** Send OTP via email (currently logs to console)
  - [ ] **IMPROVEMENT:** Add rate limiting for OTP requests

### 1.2 User Model & Profile ✅
- [x] User model with fields: `name`, `email`, `password`, `image`, `role`, `resetPasswordOTP`, `resetPasswordExpires`
- [x] Profile screen (view user profile)
- [x] Profile edit screen with avatar upload to Cloudinary
- [x] `/api/user/profile` GET — Retrieve logged-in user profile
- [x] `/api/user/profile` PUT — Update profile (name, email, image, password)
- [x] Cloudinary integration for avatar storage & deletion
- [ ] **TODO:** Add `/api/user/change-password` endpoint (separate from reset flow)
- [ ] **TODO:** Add logout endpoint (invalidate token if using token blacklist)
- [ ] **TODO:** Add delete account feature (cascading deletion of user's detections & data)

### 1.3 Role-Based Access Control (RBAC) ✅
- [x] User model with `role` enum: `["Operator", "Admin"]`
- [x] Auth middleware protecting routes with `protect` middleware
- [x] Admin-only route protection (e.g., delete detection endpoint hints at role checking)
- [ ] **IMPROVEMENT:** Explicit role-checking middleware (`requireRole("Admin")`)
- [ ] **IMPROVEMENT:** Document which endpoints require Admin vs. Operator role

### 1.4 Detection & Material Yield ✅
- [x] Detection model with: `product_type`, `brand`, `model_or_series`, `metals`, `semiconductors`, `battery_materials`, `structural_materials`, `image`, `confidence`, `total_weight`, `yield_data`
- [x] Yield calculation logic: `calculateYield(product_type, weight)` utility function
- [x] `/api/dashboard/detection` POST — Add new detection with auto-calculated yields
- [x] Material yields broken down: metals, semiconductors, battery, structural

---

## Phase 2: ✅ User Experience & Consistency — COMPLETED

Focus: Polished look, consistent UI, improved engagement.

### 2.1 Global Theme & Styling ✅
- [x] Centralized `AppTheme` in `apps/lib/core/theme/`
- [x] Color palette defined and used across screens
- [x] Dark mode support
- [x] Text styles (headline, body, caption)
- [x] Button and input components with theme tokens
- [x] Removed hard-coded colors from all screens

### 2.2 Navigation & Routing ✅
- [x] App router with named routes:
  - [x] `/login`, `/signup`, `/forgot-password, `/verify-otp`, `/reset-password`
  - [x] `/dashboard`, `/history`, `/notifications`, `/profile`, `/settings`
  - [x] `/welcome` (onboarding)
- [x] Route guards (auth checks)
- [x] Smooth transitions & animations

### 2.3 Screens & UI Components ✅
- [x] **Authentication Screens:**
  - [x] Login Screen (email, password)
  - [x] Signup Screen (name, email, password)
  - [x] Forgot Password Screen (email input, OTP request)
  - [x] Verify OTP Screen (6-digit OTP input)
  - [x] Reset Password Screen (new password, confirm password)
- [x] **Main Screens:**
  - [x] Dashboard Screen (stats, recent detections, quick actions)
  - [x] History Screen (paginated detection list, filters, search)
  - [x] Notification Screen (in-app notifications, mark as read)
  - [x] Profile Screen (view & edit profile, avatar upload)
  - [x] Settings Screen (preferences, logout, theme toggle)
  - [x] Welcome Screen (onboarding intro)

### 2.4 In-App Notifications ✅
- [x] Notification model with: `userId`, `title`, `message`, `type` (info|success|warning|alert), `isRead`, `metadata`
- [x] `/api/notifications` GET — List notifications with pagination
- [x] `/api/notifications/:id/read` PUT — Mark as read
- [x] `/api/notifications/read-all` PUT — Mark all as read
- [x] `/api/notifications/:id` DELETE — Remove notification
- [x] Notification screen UI with read/unread states
- [ ] **TODO:** Real-time notification delivery via Socket.IO (currently just CRUD)

### 2.5 Localization (i18n) ✅
- [x] Multi-language support (English, Hindi)
- [x] `l10n/` directory with translation files
- [x] Language switcher in settings
- [ ] **IMPROVEMENT:** Add more languages (Spanish, French, etc.)
- [ ] **IMPROVEMENT:** RTL support for Arabic, Hebrew

### 2.6 Connectivity & Offline Support ✅
- [x] Connectivity provider to detect online/offline status
- [x] UI feedback for offline mode
- [ ] **TODO:** Full offline-first caching strategy (local DB)
- [ ] **TODO:** Sync queue for operations performed offline

---

## Phase 3: 🔄 Advanced Analytics & History — IN PROGRESS

Focus: Deep insights into detection data, historical trends, real-time updates.

### 3.1 Detection Dashboard (Advanced UI) ✅
- [x] Dashboard screen showing:
  - [x] Total detections count
  - [x] Material yields breakdown (metals, semiconductors, battery, structure)
  - [x] Recent detections list (last 5)
  - [x] Quick action buttons (add detection, view history)
- [x] `/api/dashboard/stats?range=today|week|month|year|lifetime` — Get aggregated stats with trend comparison
- [x] Real-time updates via Socket.IO when new detections added
- [ ] **TODO:** Advanced charts (line graph for trends, pie chart for material breakdown)
- [ ] **TODO:** Compare current period vs. previous period metrics
- [ ] **TODO:** Customizable dashboard widgets

### 3.2 History & Advanced Search ✅
- [x] History screen listing all detections
- [x] `/api/dashboard/history?page=1&limit=10` — Paginated detection list
- [x] Sorting by date, material type, confidence
- [x] Filters:
  - [x] By product type/category
  - [x] By material (metals, semiconductors, etc.)
  - [x] By confidence range
  - [x] By date range
- [x] Full-text search by brand/model
- [ ] **TODO:** Save search filters as presets
- [ ] **TODO:** Export filtered results as CSV/PDF

### 3.3 Material Analytics ✅
- [x] `/api/dashboard/materials` — Materials aggregation (total yield per material type)
- [x] View breakdown: metals (gold, copper, silver), semiconductors, battery, structural
- [ ] **TODO:** Per-material trend analysis
- [ ] **TODO:** Sustainability impact metrics (CO2 saved, energy recovered)

### 3.4 Detection Alerts & Insights 🔄
- [x] `/api/dashboard/alerts` — Low confidence alerts, duplicate detections
- [x] `/api/dashboard/accuracy` — Detection accuracy metrics
- [ ] **IMPROVEMENT:** Anomaly detection (unusual patterns)
- [ ] **IMPROVEMENT:** Recommendation engine (optimize detection process)

### 3.5 User Activity & Engagement ❌
- [ ] Track login streaks
- [ ] Track feature usage patterns (screens visited, detections added frequency)
- [ ] Leaderboard (if multi-user: top contributors)
- [ ] Achievement badges & gamification
- [ ] Activity wall/timeline

---

## Phase 4: 🔄 Reports & Data Portability — IN PROGRESS

### 4.1 Detection Reports ✅
- [x] `/api/reports/csv` — Download all detections as CSV
- [x] CSV fields: Date, Category, Brand, Model, Confidence, Weight, Yields (each type)
- [x] Mobile button to download/share monthly reports
- [ ] **TODO:** PDF report generation (formatted, branded)
- [ ] **TODO:** Scheduled email reports (daily/weekly/monthly digest)

### 4.2 Data Export & GDPR Compliance ❌
- [ ] `/api/user/export` — User data export (JSON/CSV): all detections, profile, activity
- [ ] `/api/user/delete-account` — Full account deletion (cascading)
- [ ] Data export scheduling (background job)
- [ ] GDPR compliance documentation

### 4.3 Share & Collaboration ✅
- [x] Generate shareable links for detection reports
- [x] Share detection details (image, materials, yields)
- [ ] **TODO:** Team/organization feature (multi-user workspace)
- [ ] **TODO:** Share detection analysis with others
- [ ] **TODO:** Comments/notes on detections

---

## Phase 5: ⏳ Production Excellence — PLANNED

Focus: Scaling, reliability, monitoring, deployment.

### 5.1 Push Notifications (FCM) ❌
- [ ] Firebase Cloud Messaging setup
- [ ] Device token management
- [ ] Push notification triggers (new detections, alerts, system messages)
- [ ] Notification templates & scheduling

### 5.2 Backend Infrastructure ❌
- [ ] Email service (nodemailer or SendGrid) for:
  - OTP delivery for password reset
  - Scheduled reports
  - Alert notifications
- [ ] Background job queue (Bull/Agenda) for:
  - Report generation
  - Email delivery
  - Data cleanup
  - Image optimization
- [ ] Caching layer (Redis) for:
  - Session management
  - Rate limiting
  - Aggregation queries
- [ ] Database indexing optimization
  - Index on `user`, `createdAt` for faster queries
  - Index on `product_type` for filtering

### 5.3 Testing Suite ❌
- [ ] **Backend:**
  - [ ] Unit tests for controllers (auth, user, dashboard)
  - [ ] Integration tests for API endpoints
  - [ ] Database seeding for test data
  - [ ] Target: 70%+ code coverage
- [ ] **Mobile:**
  - [ ] Widget tests for UI components
  - [ ] Integration tests for screens
  - [ ] Bloc/Provider tests
  - [ ] Target: 50%+ code coverage

### 5.4 CI/CD Pipeline ❌
- [ ] GitHub Actions workflows:
  - [ ] Lint on PR (ESLint backend, Dart analyzer mobile)
  - [ ] Run tests on PR
  - [ ] Build checks (Node.js build, Flutter build)
  - [ ] Deploy to staging on merge to `develop`
  - [ ] Deploy to production on release tags
- [ ] Pre-commit hooks (husky) for local checks

### 5.5 Production Monitoring & Observability ❌
- [ ] Sentry integration for error tracking
- [ ] Logging service (Logstash/ELK or Firebase Crashlytics)
- [ ] Performance monitoring (response times, database queries)
- [ ] Uptime monitoring (ping service)
- [ ] Analytics (page views, feature usage)

### 5.6 API Documentation ❌
- [ ] Swagger/OpenAPI spec for backend API
- [ ] Interactive API testing (Swagger UI)
- [ ] Postman collection for common flows
- [ ] API change log & versioning strategy

### 5.7 Security Hardening ❌
- [ ] API key rotation mechanism
- [ ] HTTPS enforcement
- [ ] CORS configuration review
- [ ] SQL injection prevention (already using Mongoose)
- [ ] XSS prevention
- [ ] CSRF tokens (if needed)
- [ ] Security headers (Helmet is already configured)
- [ ] Dependency vulnerability scanning (npm audit, Dependabot)

---

## Phase 6: ⏳ AI Integration & Advanced Features — PLANNED

### 6.1 AI Detection Engine 🔄
- [ ] Populate `ai/models/` with pre-trained weights
- [ ] Inference logic (model prediction pipeline)
- [ ] Data transmission bridge (API ↔ AI service)
- [ ] Confidence scoring & uncertainty quantification
- [ ] Model retraining/fine-tuning pipeline

### 6.2 Camera Integration 📱
- [ ] Real-time camera feed
- [ ] Live detection preview (on-device inference)
- [ ] Bounding boxes for detected materials
- [ ] Image capture & crop selection

### 6.3 Advanced ML Features ❌
- [ ] Material composition prediction
- [ ] Damage/degradation assessment
- [ ] Environmental impact scoring
- [ ] Similar product recommendations

---

## Infrastructure & DevOps

### Deployment Environments
- **Development:** Local with `docker-compose`
- **Staging:** Cloud VM (GCP/AWS/Azure)
- **Production:** Same stack (TBD)

### Docker & Containerization ✅
- [x] `docker-compose.yml` with backend service
- [ ] **TODO:** Mobile app Docker support (for CI/CD builds)
- [ ] **TODO:** AI service containerization

### Environment Configuration ✅
- [x] `.env` file for secret management
- [x] Helmet for security headers
- [x] Rate limiting (100 req/15min per IP)
- [ ] **TODO:** Environment-specific configs (dev, staging, prod)

---

## Known Issues & Improvements

### Backend
1. **Password Reset:** OTP sent to console, not email. Implement real email service.
2. **Notifications:** CRUD working but Socket.IO real-time push not fully implemented.
3. **Error Messages:** Need standardized error response format with error codes.
4. **Validation:** Add comprehensive input validation & sanitization.
5. **Pagination:** Implement cursor-based pagination for better performance.

### Mobile
1. **Offline Mode:** No local caching; full offline support pending.
2. **Image Caching:** Network images not cached locally; consider image_cache_manager.
3. **Error Handling:** Toast messages present but need consistent error UI.
4. **Performance:** Large lists (history) may lag; implement virtualization.
5. **Accessibility:** WCAG 2.1 AA compliance not fully verified.

### General
1. **API Documentation:** No Swagger docs; need OpenAPI spec.
2. **Testing:** No automated tests; urgent need for test suite.
3. **Logging:** Basic console logging; need structured logging for production.
4. **Secrets Management:** .env files in repo (⚠️ security risk); use secret manager.

---

## Team Assignments & Dependencies

### Backend Team
- [ ] Implement email service for OTP & notifications
- [ ] Add change-password & delete-account endpoints
- [ ] Implement real-time Socket.IO notifications
- [ ] Add Swagger documentation
- [ ] Write unit & integration tests

### Mobile Team
- [ ] Implement offline-first caching
- [ ] Add push notifications (FCM)
- [ ] Performance optimization (list virtualization, image caching)
- [ ] Accessibility improvements
- [ ] Widget & integration tests

### AI Team
- [ ] Complete inference logic
- [ ] Create API bridge for mobile/backend
- [ ] Model deployment & versioning

### DevOps/QA
- [ ] Set up CI/CD GitHub Actions
- [ ] Configure production monitoring (Sentry, logging)
- [ ] Security audit & hardening
- [ ] Load testing & performance profiling

---

## Success Metrics & Milestones

**By Feb 28, 2026:**
- [ ] Phase 3 (Analytics) 100% complete
- [ ] Phase 4 (Reports) 90% complete
- [ ] Core testing suite 50%+ implemented
- [ ] Production monitoring configured
- [ ] Zero critical security vulnerabilities

**By March 31, 2026:**
- [ ] Phase 5 (Production Excellence) 80% complete
- [ ] CI/CD pipeline live
- [ ] Phase 6 (AI Integration) 50% complete
- [ ] App ready for beta testing

---

## Appendix: File Structure

```
backend/
  controllers/     authController, userController, dashboardController, 
                   notificationController, reportController
  routes/          authRoutes, userRoutes, dashboardRoutes, 
                   notificationRoutes, reportRoutes
  middleware/      authMiddleware, errorMiddleware, validationMiddleware
  models/          User, Detection, Notification
  config/          db.js, cloudinary.js
  utils/           cloudinary.js, materialCalculator.js
  server.js

apps/
  lib/
    main.dart
    core/          theme/, constants/, network/, router/
    data/          models/, providers/, repositories/
    domain/        entities/, repositories/
    presentation/  screens/, widgets/, blocs/, providers/
    l10n/          translations (i18n)
  pubspec.yaml     (dependencies)

ai/
  models/          (pre-trained weights TBD)
  inference/       (logic TBD)

docs/
  TODO.md          (this file)
  backend_integration_specs.md
  Others
```

---

**Next Review Date:** March 3, 2026
