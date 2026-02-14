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

Next steps I can take for you:

- Implement the backend endpoints and controller scaffolding for reset password and profile.
- Scaffold the mobile screens and central `theme.dart` and wire navigation.
- Create unit/integration tests for the backend reset flow.

If you want me to implement any of these now, tell me which task to start with and I will begin (I can open PR-style commits and run tests where applicable).
