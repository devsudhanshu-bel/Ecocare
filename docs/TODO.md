Project TODOs — prioritized and mapped to repo structure

Features requested:

1. Reset password flow

- Goal: Implement end-to-end flow: request reset (email/phone), verify OTP/token, reset password.
- Backend work (minimal, file targets):
  - Add endpoints in [backend/routes/authRoutes.js](backend/routes/authRoutes.js):
    - `POST /auth/request-password-reset` (send OTP or token)
    - `POST /auth/verify-reset` (verify OTP/token)
    - `POST /auth/reset-password` (set new password)
  - Implement controller logic in [backend/controllers/authController.js](backend/controllers/authController.js): generate secure token or OTP, store hashed token and expiry on `User` (or a separate collection), send email via existing mail service (or add `nodemailer`).
  - Update [backend/models/User.js](backend/models/User.js) if needed to store `resetToken`, `resetExpires` (or add `PasswordReset` model).
  - Add validation in [backend/middleware/validationMiddleware.js](backend/middleware/validationMiddleware.js) and error handling in [backend/middleware/errorMiddleware.js](backend/middleware/errorMiddleware.js).

- Mobile app work (file targets):
  - Add screens under `apps/mobile/lib/presentation/`:
    - `request_reset_screen.dart` — request email/phone
    - `verify_reset_screen.dart` — OTP/token input
    - `reset_password_screen.dart` — set new password
  - Wire up routes/navigation and HTTP client calls to backend endpoints.
  - UX/security: show clear success/failure messages, rate-limit retries, hide passwords, validate strength.

Estimated complexity: medium. Security-sensitive — ensure tokens are time-limited and hashed.

2. Consistent page colors and UI

- Goal: Centralize and apply a theme so all pages use consistent colors/typography.
- Mobile work (file targets):
  - Create or update `apps/mobile/lib/core/theme.dart` (or equivalent) to expose a single `AppTheme` with color palette, text styles, and shared widgets.
  - Replace hard-coded colors across `apps/mobile/lib/presentation/` widgets to use theme tokens (e.g., `AppTheme.primary`, `AppTheme.surface`).
  - Audit common components (buttons, inputs) and standardize spacing and corner radii.

Estimated complexity: low-to-medium. Start by creating theme file then do incremental replacements.

3. Profile page and Settings page

- Goal: Add `Profile` and `Settings` screens in the mobile app and appropriate backend endpoints for profile retrieval/update.
- Backend work (file targets):
  - Add/ensure endpoints in [backend/routes/userRoutes.js](backend/routes/userRoutes.js):
    - `GET /user/profile` — return user profile
    - `PUT /user/profile` — update profile fields (name, avatar, preferences)
  - Implement in [backend/controllers/userController.js](backend/controllers/userController.js) using existing `User` model and Cloudinary config for avatar upload (`config/cloudinary.js`).
  - Protect endpoints with [backend/middleware/authMiddleware.js](backend/middleware/authMiddleware.js).

- Mobile work (file targets):
  - Add `profile_screen.dart` under `apps/mobile/lib/presentation/` to show editable profile info and avatar upload.
  - Add `settings_screen.dart` under same folder for preferences, app theme toggle, account actions (change password, logout, delete account if desired).
  - Hook profile and settings screens into app navigation and persist settings locally (e.g., `shared_preferences`).

Notes & recommendations (to keep features optimal and aligned with current structure):

- Follow existing conventions: controllers live in `backend/controllers/`, routes in `backend/routes/`, middleware in `backend/middleware/` and screens in `apps/mobile/lib/presentation/`.
- Reuse existing services: use `config/cloudinary.js` for avatars and existing auth patterns in `authController.js` for token handling.
- Security: never store reset tokens in plain text; hash tokens before storing, set short expiry (e.g., 1 hour), and invalidate on use. For OTP, use rate limits and short TTL.
- UI: implement a single theme file first, then apply to Profile/Settings and reset screens to make colors consistent quickly.

Priorities (recommended order):

- High: Reset password flow (security & user-impact).
- Medium: Profile endpoints + Profile screen.
- Medium: Settings page.
- Low: Full theme sweep — start with a theme file and convert high-impact screens first.

4. Dashboard for Detections

- Goal: Add a comprehensive analytics dashboard with graphs showing detection data across multiple time periods, accuracy metrics, and total detection counts.
- Backend work (file targets):
  - Add endpoints in [backend/routes/dashboardRoutes.js](backend/routes/dashboardRoutes.js):
    - `GET /dashboard/detections` — aggregate detections per day/week/month/year/lifetime with query params for time granularity
    - `GET /dashboard/accuracy` — return overall accuracy metrics
    - `GET /dashboard/totals` — return total detection counts for each time period
  - Implement controller logic in [backend/controllers/dashboardController.js](backend/controllers/dashboardController.js) to aggregate detection data from the database using MongoDB aggregation pipelines.
  - Update [backend/models/Product.js](backend/models/Product.js) or create analytics model if needed to efficiently query time-series data.

- Mobile work (file targets):
  - Add `detection_dashboard_screen.dart` under `apps/mobile/lib/presentation/` with:
    - Line/bar charts for detections per day, week, month, year, and lifetime using `fl_chart` or similar package
    - Text box/card displaying accuracy percentage
    - Total detections count for each graph/time period
  - Implement chart widgets in `apps/mobile/lib/presentation/widgets/` for reusability
  - Add time period selector (tabs or dropdown) to switch between day/week/month/year/lifetime views
  - Wire up HTTP client calls to backend endpoints and handle loading/error states

Estimated complexity: high. Requires data aggregation, charting library integration, and responsive UI design.

5. History Page with Filters and Search

- Goal: Create a comprehensive history page with product filters and advanced search capabilities.
- Backend work (file targets):
  - Add/enhance endpoints in [backend/routes/historyRoutes.js](backend/routes/historyRoutes.js):
    - `GET /history` — return detection history with query params for filters (product type, date range, etc.)
    - Support search functionality with query params for brand, type, and other product attributes
  - Implement controller logic in [backend/controllers/historyController.js](backend/controllers/historyController.js) with:
    - Filtering by product categories/types
    - Search using MongoDB text search or regex for brand, type, material, etc.
    - Pagination support for large datasets
  - Ensure [backend/models/Product.js](backend/models/Product.js) has indexed fields for efficient search (brand, type, category)

- Mobile work (file targets):
  - Add `history_screen.dart` under `apps/mobile/lib/presentation/` with:
    - List view of detection history items
    - Filter chips/buttons for product categories and types
    - Search bar with real-time search functionality
    - Date range picker for temporal filtering
  - Add filter and search widgets under `apps/mobile/lib/presentation/widgets/`
  - Implement state management (Provider, Bloc, or Riverpod) to handle filters and search state
  - Add pagination/infinite scroll for performance with large datasets

Estimated complexity: medium-to-high. Requires efficient search/filter implementation and good UX for multiple filter options.

6. Share Functionality

- Goal: Enable users to share detection data and results via multiple channels (email, WhatsApp, link, etc.).
- Backend work (file targets):
  - Add endpoints in [backend/routes/shareRoutes.js](backend/routes/shareRoutes.js):
    - `POST /share/generate-link` — create shareable link for detection data
    - `POST /share/email` — send detection data via email
  - Implement controller logic in [backend/controllers/shareController.js](backend/controllers/shareController.js):
    - Generate unique shareable URLs with expiry (store in database or use signed tokens)
    - Email service integration using existing mail config or nodemailer
    - Format data for sharing (PDF generation or HTML template)
  - Create [backend/models/SharedLink.js](backend/models/SharedLink.js) to store shareable links with metadata (creator, expiry, views count)

- Mobile work (file targets):
  - Add share button component in `apps/mobile/lib/presentation/widgets/share_button.dart`
  - Integrate Flutter's `share_plus` package for native sharing:
    - Share via WhatsApp, email, SMS, and other apps
    - Copy link to clipboard functionality
  - Add share dialog/bottom sheet with multiple sharing options:
    - Share raw data as text
    - Share formatted summary
    - Share as PDF report (if generating PDF)
    - Generate and share link
  - Implement in detection detail screens, history items, and dashboard

Estimated complexity: medium. Requires third-party package integration and backend link generation system.

Notes & recommendations (to keep features optimal and aligned with current structure):

- Dashboard: Use efficient MongoDB aggregation pipelines for time-series data; consider caching frequently accessed statistics. Implement lazy loading for charts to improve initial load time.
- History: Add database indexes on frequently filtered/searched fields (brand, type, timestamp) for performance. Implement debouncing for search to reduce API calls.
- Share: Use short-lived tokens or expiring links for security. For WhatsApp sharing, use deep links (`whatsapp://send?text=`). Consider analytics to track which sharing methods are most used.
- Consistency: Apply the centralized theme (from TODO item 2) to all new screens for uniform UI/UX.
- State Management: Use a consistent state management approach across new features (dashboard, history, share) to maintain code quality.

Additional Priorities:

- High: Dashboard for detections (user engagement & value).
- Medium: History page with filters and search (improves user experience).
- Medium: Share functionality (enables collaboration and data export).


7. In-App Notifications & Activity Log

**Usage:** Display real-time alerts for account activity (login attempts, profile updates, password changes), system status updates, and feature announcements.

**Backend work (file targets):**
  - Create new model [backend/models/Notification.js](backend/models/Notification.js):
    - Fields: `userId`, `type` (login, update, alert), `title`, `message`, `data` (JSON), `read` (boolean), `createdAt`, `expiresAt`
    - Indexes on `userId` and `createdAt` for efficient queries
  - Add endpoints in [backend/routes/notificationRoutes.js](backend/routes/notificationRoutes.js):
    - `GET /notifications` — fetch user's notifications (paginated, with filters)
    - `GET /notifications/:id` — get notification details
    - `PUT /notifications/:id/mark-read` — mark as read
    - `DELETE /notifications/:id` — delete single notification
    - `DELETE /notifications/clear-all` — clear all notifications
  - Implement controller logic in [backend/controllers/notificationController.js](backend/controllers/notificationController.js):
    - Fetch, filter, paginate notifications
    - Mark as read/unread
    - Handle deletion (soft-delete recommended)
  - Add notification trigger logic in [backend/controllers/authController.js](backend/controllers/authController.js) and [backend/controllers/userController.js](backend/controllers/userController.js):
    - Create notification on login
    - Create notification on profile/password update
    - Create notification on account actions
  - Protect all endpoints with [backend/middleware/authMiddleware.js](backend/middleware/authMiddleware.js)
  - Optional: Integrate WebSocket or Server-Sent Events (SSE) for real-time delivery (requires backend upgrade)

**Mobile app work (file targets):**
  - Create `apps/mobile/lib/core/services/notification_service.dart`:
    - Fetch notifications from backend
    - Manage local notification state (BLoC/Provider)
    - Format notification timestamps and display
  - Add `apps/mobile/lib/presentation/screens/notifications_screen.dart`:
    - List all notifications with type icons
    - Filter by type (login, update, alert)
    - Mark read/unread with swipe actions
    - Pull-to-refresh for latest notifications
    - Show "no notifications" state
  - Create `apps/mobile/lib/presentation/widgets/notification_badge.dart`:
    - Red badge showing unread count on navigation bar
    - Tap to navigate to notifications screen
  - Add notification listener in main app initialization to refresh badge count on app launch
  - Optional: Integrate `firebase_messaging` for push notifications (background + foreground handling)

**Action steps for developer:**
  1. Create Notification model schema and database indexes
  2. Build notification CRUD endpoints and controller logic
  3. Add notification creation triggers in auth/user controllers (on login, profile update, password change)
  4. Test backend endpoints with Postman (GET, POST, PUT, DELETE)
  5. Create Flutter notification service with API integration
  6. Build notifications screen with list, filters, and mark-as-read
  7. Add notification badge to bottom navigation bar
  8. Test end-to-end: trigger action in backend, verify notification appears in app
  9. (Optional) Integrate Firebase Cloud Messaging for push notifications

**Estimated complexity:** Medium. Standard CRUD + state management. Push notifications add complexity.

---

8. Dark Mode & Accessibility Enhancements

**Usage:** Provide users with dark mode theme and improve app accessibility for users with visual impairments (high contrast, text scaling, semantic labels).

**Mobile work (file targets):**
  - Expand `apps/mobile/lib/core/theme.dart` to support dual themes:
    - Create `AppThemeDark` class with dark-mode colors (background, surface, text)
    - Use Flutter's `ThemeData` with brightness: `Brightness.dark`
    - Define color palette for both light & dark:
      - Primary, secondary, accent colors
      - Background, surface, error colors
      - Text colors with proper contrast ratios (WCAG AA: 4.5:1 for body text)
  - Create `apps/mobile/lib/core/services/theme_service.dart`:
    - Detect system dark mode preference via `MediaQuery.platformBrightness`
    - Save user's theme choice to `shared_preferences` (light, dark, system)
    - Expose `getTheme()` method returning appropriate theme
  - Update all screens in `apps/mobile/lib/presentation/` to use theme values instead of hard-coded colors
  - Create `apps/mobile/lib/presentation/widgets/accessibility_widgets.dart`:
    - `A11yText` — Text widget with semantic labels and scaling
    - `A11yButton` — Button with enhanced touch targets (48dp minimum)
    - `A11yIconButton` — Icon button with labels and larger tap area
  - Add semantic labels to all interactive widgets:
    - `Semantics` wrapper for custom widgets
    - `tooltip` on icon buttons
    - `semanticLabel` on images
  - Create `apps/mobile/lib/presentation/screens/accessibility_settings_screen.dart` (optional):
    - Text size adjustment slider (80% to 200%)
    - High contrast toggle (if multiple contrast variants exist)
    - Reduce animations toggle (respects `MediaQuery.disableAnimations`)
  - Update `settings_screen.dart`:
    - Add theme mode selector (Light, Dark, System)
    - Show active color scheme preview
    - Link to accessibility settings

**Backend work (optional, file targets):**
  - Add user preferences to [backend/models/User.js](backend/models/User.js):
    - `themeMode` (light, dark, system)
    - `textScale` (0.8 to 2.0)
    - `highContrast` (boolean)
    - `reduceAnimations` (boolean)
  - Add endpoint in [backend/routes/userRoutes.js](backend/routes/userRoutes.js):
    - `PUT /user/accessibility-preferences` — save theme & a11y settings
  - Implement in [backend/controllers/userController.js](backend/controllers/userController.js) to persist preferences
  - Sync preferences on login so they apply across devices

**Action steps for developer:**
  1. Define light & dark color palettes in `theme.dart` (test contrast with WebAIM tool)
  2. Create theme service to handle theme switching and persistence
  3. Audit all screens and replace hard-coded colors with theme tokens
  4. Create accessibility widgets (A11yText, A11yButton, etc.) with proper semantics
  5. Add semantic labels to all interactive elements (buttons, images, inputs)
  6. Implement text scaling (80%-200%) in accessibility settings
  7. Add theme toggle to settings screen
  8. Test with Flutter's accessibility inspector and screen readers (TalkBack on Android, VoiceOver on iOS)
  9. (Optional) Add backend sync for preferences so settings carry across devices
  10. Test contrast ratios with tools like WebAIM or Stark for Figma

**Estimated complexity:** Medium-to-High. Theme system is straightforward, but comprehensive semantic labeling and testing takes time.

---

9. User Analytics & Activity Dashboard

**Usage:** Track and visualize user engagement metrics (daily activity, feature usage, profile completeness, login streaks) to provide insights into app usage patterns and encourage continued engagement.

**Backend work (file targets):**
  - Create new model [backend/models/Activity.js](backend/models/Activity.js):
    - Fields: `userId`, `action` (login, view_profile, update_profile, etc.), `resource` (screen name), `timestamp`, `metadata` (JSON, e.g., duration)
    - TTL index on `timestamp` to auto-delete old records (e.g., 90 days)
  - Add endpoints in [backend/routes/analyticsRoutes.js](backend/routes/analyticsRoutes.js):
    - `GET /analytics/summary` — return user's overall stats (login count, last login, profile completeness %)
    - `GET /analytics/daily-activity` — get activity for last 30 days (with date bucketing)
    - `GET /analytics/features` — breakdown of feature usage (which screens visited most)
    - `GET /analytics/streaks` — current login streak, longest streak
  - Implement controller logic in [backend/controllers/analyticsController.js](backend/controllers/analyticsController.js):
    - Aggregate activity data
    - Calculate stats (streaks, usage patterns)
    - Return formatted JSON for charts
  - Add activity logging middleware in [backend/middleware/activityLoggingMiddleware.js](backend/middleware/activityLoggingMiddleware.js):
    - Log user actions (login, API calls, screen visits from mobile)
    - Capture timestamps and resource names
    - Optional: log session duration
  - Add this middleware to key routes (auth, user, profile routes)
  - Protect all analytics endpoints with [backend/middleware/authMiddleware.js](backend/middleware/authMiddleware.js) (users can only view own data)

**Mobile app work (file targets):**
  - Create `apps/mobile/lib/core/services/analytics_service.dart`:
    - Fetch analytics summary and daily activity from backend
    - Cache locally (e.g., 1 hour TTL) to reduce API calls
    - Format data for chart rendering
  - Add `apps/mobile/lib/presentation/screens/analytics_screen.dart`:
    - Show summary cards: total logins, last login, profile completeness, current streak
    - Line chart: daily activity for last 30 days (using `fl_chart` or `charts_flutter`)
    - Bar chart: feature usage breakdown (screen visits)
    - Streak badge: visually highlight login streaks
    - "Empty state" if user just joined
  - Create `apps/mobile/lib/presentation/widgets/activity_widgets.dart`:
    - `AnalyticsSummaryCard` — display key metrics (logins, streak, completeness)
    - `ActivityChart` — reusable chart widget
    - `StreakBadge` — badge showing current/longest streak
  - Log screen views from within the app (optional but recommended):
    - Create `apps/mobile/lib/core/services/screen_tracking_service.dart`
    - Track screen navigation events
    - Send analytics events to backend periodically (batch or on logout)
  - Add analytics screen to main navigation (e.g., in settings or as tab in bottom nav)

**Action steps for developer:**
  1. Create Activity model to log user actions
  2. Add TTL index on Activity collection to auto-prune old data
  3. Build analytics CRUD endpoints (summary, daily, features, streaks)
  4. Implement activity logging middleware
  5. Test analytics endpoints with sample data in Postman
  6. Create Flutter analytics service with API integration and caching
  7. Build analytics screen with summary cards
  8. Add line chart for daily activity (install `fl_chart` package)
  9. Add bar chart for feature usage
  10. Implement screen tracking in the app (optional)
  11. Test: trigger activities, refresh analytics screen, verify data updates
  12. Consider data privacy: allow users to opt-out of activity logging

**Estimated complexity:** Medium. Chart integration and data aggregation are straightforward; optional screen tracking adds complexity.

---

10. Enhanced Onboarding & Feature Walkthrough

**Usage:** Guide new users through key app features on first launch with an interactive tour, improve user retention by highlighting important functionality, and allow returning users to skip or replay the tour.

**Mobile app work (file targets):**
  - Create `apps/mobile/lib/presentation/screens/onboarding/` directory structure:
    - `onboarding_screen.dart` — main container managing onboarding flow
    - `welcome_screen.dart` — introduction, app purpose, benefits
    - `login_onboarding_screen.dart` — explain login/registration (if not auto-redirecting)
    - `permissions_screen.dart` — request necessary permissions (camera, location, notifications)
    - `tour_screen.dart` — interactive feature tour with highlights and next/skip buttons
    - `completion_screen.dart` — congratulations, enter app, option to replay tour later
  - Create `apps/mobile/lib/core/models/onboarding_model.dart`:
    - `OnboardingStep` class: title, description, target widget/screen, highlight area
    - `OnboardingData` class: list of steps, current step index
  - Create `apps/mobile/lib/core/services/onboarding_service.dart`:
    - Determine if user is new (check `shared_preferences` flag: `hasCompletedOnboarding`)
    - Provide list of onboarding steps
    - Track step progress
    - Allow skipping and replaying
  - Create `apps/mobile/lib/presentation/widgets/tour_highlight_widget.dart`:
    - Draw spotlight/overlay around target UI elements
    - Show title, description, and next/skip buttons
    - Animate transitions between steps
  - Create `apps/mobile/lib/presentation/widgets/onboarding_navigation.dart`:
    - Next button (advance to next step)
    - Skip button (exit onboarding early)
    - Back button (go to previous step, optional)
  - Update main app file (`apps/mobile/lib/main.dart` or equivalent):
    - Check onboarding status on app launch
    - Route to onboarding flow if new user
    - After onboarding, set `hasCompletedOnboarding = true` in shared_preferences
  - Optional: Add "Help" or "Tour" button in settings to replay onboarding

**Backend work (optional, file targets):**
  - Add field to [backend/models/User.js](backend/models/User.js):
    - `hasCompletedOnboarding` (boolean, default: false)
    - `onboardingCompletedAt` (timestamp)
  - Add endpoint in [backend/routes/userRoutes.js](backend/routes/userRoutes.js):
    - `PUT /user/onboarding-status` — mark onboarding as completed
  - Implement in [backend/controllers/userController.js](backend/controllers/userController.js)
  - Sync status on app launch to ensure consistency across devices

**Action steps for developer:**
  1. Design onboarding flow: identify 4-6 key features to highlight
  2. Create OnboardingStep and OnboardingData models
  3. Build onboarding service with step management and persistence
  4. Create welcome screen with app intro
  5. Create permissions request screen (if needed)
  6. Build feature tour with spotlight/highlight widget
  7. Implement tour navigation (next, back, skip)
  8. Add onboarding flow to main app launch logic
  9. Persist onboarding completion flag in shared_preferences
  10. Create completion screen with "Enter App" button
  11. (Optional) Add replay tour button in settings
  12. Test: fresh install, verify onboarding displays; reinstall, verify onboarding skipped
  13. Gather feedback on step clarity and pacing

**Estimated complexity:** Medium. UI/UX work and state management are key; highlight widget animation adds some complexity.

---

11. User Data Export & Import (Backup & Restore)

**Usage:** Allow users to export their profile data, preferences, and activity history to JSON/CSV files for backup, portability, and GDPR compliance; enable re-import to restore data on new devices or after account recovery.

**Backend work (file targets):**
  - Add endpoint in [backend/routes/userRoutes.js](backend/routes/userRoutes.js):
    - `GET /user/export` — generate and return user data export (JSON or CSV)
    - `POST /user/import` — accept and validate imported user data, merge with existing account
  - Implement in [backend/controllers/userController.js](backend/controllers/userController.js):
    - **Export:** Fetch user profile, preferences, activity/analytics, notifications, aggregate into JSON/CSV
      - Export format (JSON recommended): `{ profile: {...}, preferences: {...}, activity: [...], settings: {...} }`
      - Include metadata: export date, schema version
      - Optional: Encrypt sensitive fields before sending (email, phone if PII protection needed)
    - **Import:** Validate import file format and schema version
      - Check for required fields
      - Reject if schema mismatch or corrupted
      - Merge data (don't overwrite critical fields like userId, createdAt)
      - Log import action for audit trail
  - Add validation in [backend/middleware/validationMiddleware.js](backend/middleware/validationMiddleware.js):
    - Validate import payload structure
    - Reject oversized files (e.g., max 50MB)
    - Reject invalid JSON/CSV format
  - Implement rate limiting on export/import to prevent abuse
  - Add audit logging in [backend/middleware/activityLoggingMiddleware.js](backend/middleware/activityLoggingMiddleware.js) for export/import events
  - Consider GDPR compliance: ensure user can request all their data, include in export, handle deletion requests

**Mobile app work (file targets):**
  - Create `apps/mobile/lib/core/services/data_export_service.dart`:
    - Call backend `GET /user/export` endpoint
    - Handle response (JSON/CSV)
    - Save to device file system (using `path_provider` and `permission_handler`)
    - Return file path for sharing/storage
  - Create `apps/mobile/lib/presentation/screens/export_screen.dart`:
    - Button to export data (with loading state)
    - Show export status/confirmation
    - Option to share file (email, cloud storage) via `share_plus` package
    - Show export history with timestamps
  - Create `apps/mobile/lib/presentation/screens/import_screen.dart`:
    - File picker to select import file (using `file_picker` package)
    - Validation: check file size, format
    - Preview import data before confirming
    - Submit import request to backend
    - Show success/error message
    - Confirm data merge (don't warn if non-destructive)
  - Add export/import options to `apps/mobile/lib/presentation/screens/settings_screen.dart`:
    - "Export My Data" button → opens export screen
    - "Import Data" button → opens import screen
    - Warnings: "Exports will overwrite existing preferences" (clarify merge behavior)
  - Create `apps/mobile/lib/core/models/export_model.dart`:
    - `ExportData` class to parse/structure exported JSON

**Action steps for developer:**
  1. Design export data schema (JSON structure with profile, preferences, activity, settings)
  2. Build backend export endpoint to aggregate user data
  3. Implement export controller to serialize data (JSON/CSV)
  4. Build backend import endpoint with validation
  5. Implement import controller to parse and merge data
  6. Add rate limiting to export/import endpoints (e.g., 1 export per hour, 1 import per 24 hours)
  7. Test export endpoint: call with test user, verify JSON/CSV output
  8. Test import endpoint: modify export file, re-import, verify data merged correctly
  9. Create Flutter export service with API integration
  10. Build export screen with download/share functionality (install `share_plus`, `path_provider`)
  11. Create Flutter import service with file picker (install `file_picker`)
  12. Build import screen with file validation and preview
  13. Add export/import buttons to settings screen
  14. Test end-to-end: export data, modify file, import, verify data persisted
  15. Document export format and ensure schema versioning for future changes
  16. (Recommended) Add GDPR disclaimer: "Your data is encrypted in transit and at rest"

**Estimated complexity:** Medium-to-High. File handling, validation, and merge logic require careful implementation. Testing is critical.

---

