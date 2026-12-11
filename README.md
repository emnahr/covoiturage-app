# Wassalni Mobile

Native Flutter application for the ride-booking app migration. It includes Supabase authentication/profile synchronization code, ride discovery and publishing, reservations/driver decisions/boarding, notifications, and responsive navigation.

## Requirements

- Flutter stable 3.47.6 (Dart 3.13.5) or a compatible newer stable release
- Android or iOS development target configured

## Run

From `mobile_app/`:

```powershell
flutter pub get
flutter run
```

The app starts at Login, restores the Supabase session, and opens the dashboard only when authenticated. `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` can be overridden at run/build time:

To initialize Supabase in a local run, use a project URL and its public/publishable client key:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://pkccgbiqoomvjxompfto.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-public-publishable-key
```

The project URL and publishable client key have compile-time defaults and can be overridden using `--dart-define`. The publishable key is client-visible by design and is not a service-role key or secret; keep Supabase RLS enabled. Never pass a service-role key or other secret to a client build.

## Validate

```powershell
flutter analyze
flutter test
```

## Structure and status

Feature modules use `data/`, `domain/`, and `presentation/` boundaries. See [ARCHITECTURE.md](ARCHITECTURE.md) for dependency decisions, backend safeguards, and module inventory.

Current status: app bootstrap, Riverpod, GoRouter, design system, Auth, dashboard, ride search/details, trip publishing, booking/reservation flow, driver decisions and boarding verification, activity/history, profile viewing, and notification list/read states have client implementations. The Auth UI is new because React has no auth flow. The provided SQL migrations have not been applied to Supabase, so these backend flows are not yet live-verified.

The `/auth` route provides Login, Sign Up, and password reset. The router redirects authenticated sessions to `/` and unauthenticated or expired sessions to `/auth`; `/account` provides the signed-in session and sign-out view. The ride workflow uses the exact RPC names supplied by the owner. Apply and verify `../supabase/migrations/20261210213000_auth_profile_sync.sql`, `20261210220000_authenticated_ride_discovery.sql`, and `20261211100000_ride_reservation_workflows.sql` before using the features against live data. Never use a service-role key in the app.

The database migration adds the reservation fields and notifications table required by the supplied flow, protects them with RLS, and makes transactional writes through authenticated RPCs. Activity/history is derived from the current user's reservations and published trips, not a fabricated event table. See [MIGRATION.md](MIGRATION.md) for what is implemented and how to verify it. Messaging has no supplied database contract; QR generation/scanning is not included. Editing/deleting published rides and passenger-initiated booking cancellation also lack approved RPC contracts.

## Design system

The shared light theme and reusable UI primitives are in `lib/core/theme/` and `lib/core/widgets/`. The palette, spacing, and radii are based on the React design tokens; DM Sans and Bricolage Grotesque variable fonts are bundled locally with their OFL licenses. Reusable buttons, cards, text fields, modals, responsive content layouts, logo mark, and adaptive navigation are available. The React prototype defines no dark palette, so only a light theme is configured. See [ARCHITECTURE.md](ARCHITECTURE.md#design-system) and [MIGRATION.md](MIGRATION.md) for details.
