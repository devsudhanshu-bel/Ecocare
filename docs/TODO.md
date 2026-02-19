# EcoCare Project Roadmap

This document outlines the planned features and improvements for EcoCare, focused on **Backend and Mobile Application** development.

## Phase 1: Core Foundations & Security

- [x] Reset Password Flow
- [x] Profile & Settings Enhancement
- [x] Role-Based Access Control (RBAC)
- [x] Material Yield & Weight Logic

## Phase 2: User Experience & Consistency

- [x] Global Theme & Dark Mode
- [x] In-App Notifications
- [x] Enhanced Onboarding
- [x] Localization (i18n)

## Phase 3: Advanced Analytics & History

- [x] Detection Dashboard (Advanced UI)
- [x] History & Search (Advanced UI)
- [ ] User Activity Analytics

## Phase 4: Production Excellence

- [ ] Data Export & Import
- [x] Detection Reports (PDF/CSV)
- [ ] Push Notifications (FCM)
- [ ] Comprehensive Testing Suite
- [ ] CI/CD Infrastructure
- [ ] Production Monitoring
- [x] Share Functionality

## Phase 5: Production Hardening & Fail-Safes

- [x] Harden `ApiClient` with global error interceptors
- [x] Implement `ConnectivityProvider` and global offline banner
- [x] Add try-catch blocks to backend Cloudinary operations
- [x] Resolve all remaining lint errors and warnings
- [x] Implement global error boundary in Mobile UI

## Phase 6: Dashboard Interactivity & Search

- [x] Update backend `getRecent` to support search
- [x] Update `DashboardRepository` and implementation for search in `getRecent`
- [x] Implement search and range filter logic in `Dashboard` provider
- [x] Implement debounced search and connect Range Pills in `DashboardScreen`

## Phase 7: Comprehensive Dashboard Rework

- [/] Analyze current UI/UX and identify improvement areas
- [/] Design premium, modern dashboard mockup
- [/] Implement new dashboard layout with glassmorphism/modern aesthetics
- [ ] Refactor dashboard components for better maintainability
- [ ] Enhance interactivity and real-time data visualization
- [ ] Final verification and performance optimization

---

_Last Updated: February 18, 2026_
