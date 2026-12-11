# Wassalni Mobile

Native Flutter application for the ride-booking app migration. It includes the authentication entry flow and dashboard presentation; ride and account data features remain unmigrated.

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

Current status: app bootstrap, Riverpod, GoRouter, theme, logging/error handling, state widgets, Supabase initialization, email/password Auth services/UI, auth-aware navigation, and the dashboard presentation are implemented. The Auth UI is a new feature, not a React migration: the original React app has no authentication flow. The dashboard's ride, booking, activity, profile, and notification panels are placeholders; there are no database-table repositories or confirmed schema mappings.

The `/auth` route provides Login, Sign Up, and password reset. The router redirects authenticated sessions to `/` and unauthenticated or expired sessions to `/auth`; `/account` provides the signed-in session and sign-out view. SDK integration is present, but live Supabase Auth behavior still requires verification against the project.

## Design system

The shared light theme and reusable UI primitives are in `lib/core/theme/` and `lib/core/widgets/`. The palette, spacing, and radii are based on the React design tokens; DM Sans and Bricolage Grotesque variable fonts are bundled locally with their OFL licenses. Reusable buttons, cards, text fields, modals, responsive content layouts, logo mark, and adaptive navigation are available. The React prototype defines no dark palette, so only a light theme is configured. See [ARCHITECTURE.md](ARCHITECTURE.md#design-system) and [MIGRATION.md](MIGRATION.md) for details.
