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
