# EcoCare Project Roadmap

This document outlines the planned features and improvements for EcoCare, focused on **Backend and Mobile Application** development.

## Phase 1: Core Foundations & Security

_Focus: Securing user access, establishing basic controls, and finalizing backend/mobile foundations._

- [ ] **Reset Password Flow**
  - [ ] Backend: Add `/auth/request-reset`, `/auth/verify-reset`, and `/auth/reset-password` endpoints.
  - [ ] Mobile: Create request screen, OTP verification screen, and new password screen.
- [ ] **Profile & Settings Enhancement**
  - [x] Basic profile viewing.
  - [ ] Implement profile editing (Name, Email).
  - [ ] Add avatar upload to Cloudinary.
- [ ] **Role-Based Access Control (RBAC)**
  - [ ] Update `User` model with `role` field (Operator, Admin).
  - [ ] Protect specific routes/features based on roles (e.g., only Admin can delete detections).
- [ ] **Material Yield & Weight Logic**
  - [ ] Update `Detection` model to include weight/quantity for each material.
  - [ ] Implement backend calculations for total material yields (e.g., total Gold recovered this month).

## Phase 2: User Experience & Consistency

_Focus: Creating a polished, professional look and improving user engagement._

- [ ] **Global Theme & Dark Mode**
  - [ ] Centralize `AppTheme` in `apps/mobile/lib/core/theme.dart`.
  - [ ] Implement Dark Mode support.
  - [ ] Replace hard-coded colors with theme tokens across all screens.
- [ ] **In-App Notifications**
  - [ ] Backend: Notification model and CRUD endpoints.
  - [ ] Mobile: Notification service and dedicated notification center screen.
- [ ] **Enhanced Onboarding**
  - [ ] Context-aware interactive feature tour for new users.
  - [ ] Welcome screens and permission handling.
- [ ] **Localization (i18n)**
  - [ ] Implement multi-language support (English, etc.).

## Phase 3: Advanced Analytics & History

_Focus: Providing deep insights into detection data and historical trends._

- [ ] **Detection Dashboard (Advanced UI)**
  - [x] Basic dashboard shell.
  - [ ] Advanced aggregation (Day/Week/Month/Year/Lifetime).
  - [ ] Real-time updates via Socket.IO.
- [ ] **History & Search (Advanced UI)**
  - [x] Basic history list.
  - [ ] **Backend Pagination**: Implement `limit` and `page` for `/api/dashboard/history`.
  - [ ] Multi-criteria filters (Category, Material, Confidence).
  - [ ] Full-text search for brand/model (optimize with DB indexes).
- [ ] **User Activity Analytics**
  - [ ] Track login streaks and feature usage patterns.
  - [ ] Activity visualization dashboard.

## Phase 4: Production Excellence

_Focus: Scaling, reliability, and data portability._

- [ ] **Data Export & Import**
  - [ ] Backup/Restore functionality (JSON/CSV).
  - [ ] GDPR-compliant data portability.
- [ ] **Detection Reports (PDF/CSV)**
  - [ ] Backend: Logic to generate and download PDF/CSV summaries of detections.
  - [ ] Mobile: Button to download/share monthly performance reports.
- [ ] **Push Notifications (FCM)**
  - [ ] Integrate Firebase Cloud Messaging for real-time alerts when new detections occur (via bridge).
- [ ] **Comprehensive Testing Suite**
  - [ ] Backend: Unit tests for controllers, Integration tests for API.
  - [ ] Mobile: Widget tests and integration tests.
- [ ] **CI/CD Infrastructure**
  - [ ] GitHub Actions for automated linting, testing, and builds.
- [ ] **Production Monitoring**
  - [ ] Sentry integration for real-time error tracking.
- [ ] **Share Functionality**
  - [ ] Generate shareable reports/links for detections.

---

## External Tasks (Handled by AI Team)

_These tasks are managed by a separate team and are tracked here for integration context._

- [ ] **AI Detection Engine**
  - [ ] Populate `ai/models/` with pre-trained weights.
  - [ ] Develop inference logic.
  - [ ] Implement data transmission bridge.

---

_Last Updated: February 15, 2026_
