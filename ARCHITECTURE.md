# Flutter Application Architecture

## Status and scope

The foundation, Supabase integration layer, design system, email/password Auth experience, and dashboard presentation are implemented. The dashboard now has a read-only `trajets` repository for upcoming available rides; live access is blocked until its RLS migration is applied. The React audit found no authentication flow to migrate; the Auth UI is explicitly a new feature using the already-established Supabase primitives, not a recreation of existing React behavior. The original React application is unchanged. Search filters, publishing, booking, QR, messaging, and other data-backed feature workflows have not been implemented.

The React audit found a UI prototype with local/static data and no confirmed Supabase schema or authentication. The Flutter foundation now includes schema-independent Supabase Auth primitives, but no feature routes or workflows. It therefore does not encode inferred tables, fields, endpoints, policies, or workflows.

## Runtime and dependencies

Validated toolchain at scaffold time:

- Flutter stable 3.47.6
- Dart 3.13.5

Direct dependencies are declared in `pubspec.yaml`; `pubspec.lock` records the resolved versions:

| Package | Constraint | Resolved | Purpose |
|---|---:|---:|---|
| `flutter_riverpod` | `^3.5.0` | 3.5.0 | Dependency injection and application state |
| `go_router` | `^18.2.0` | 18.2.0 | Declarative navigation |
| `supabase_flutter` | `^2.18.4` | 2.18.4 | Supabase client integration |
| `flutter_lints` | `^6.0.0` | 6.0.0 | Static analysis rules |
| `cupertino_icons` | `^1.0.9` | 1.0.9 | Flutter starter icon font |

### Deliberately not added

- `freezed` / `json_serializable`: no confirmed domain or API models exist. Add code generation only when backend contracts are established and generated immutable/serialization models provide value.
- `dio`: no external HTTP API was found. Supabase Flutter provides the required client for a confirmed Supabase integration.
- QR or camera packages: generation/scanning was absent in the audit and the payload/confirmation rules are unknown. Choose packages only after that workflow is approved.
- dotenv package: compile-time `--dart-define` configuration avoids bundling an environment file in the application.

## Dependency direction

Feature modules follow Clean Architecture:

```text
presentation -> domain <- data
```

- `domain/` owns feature contracts and business rules; it must not import Flutter widgets, Supabase SDKs, or concrete data sources.
- `data/` implements domain contracts and maps confirmed external data contracts into domain types.
- `presentation/` contains widgets and Riverpod controllers/providers; it depends on domain contracts rather than concrete backend details.
- `core/` contains cross-cutting infrastructure and must not depend on feature implementations.
- `shared/` contains types/services only when they are genuinely used across more than one feature. Feature-owned types stay in their feature.

Repositories are the feature boundary for data access. Supabase queries belong in data implementations, never in widgets or domain types. RLS and server-side authorization remain authoritative.

## Module layout

```text
lib/
  main.dart
  app.dart
  core/
    config/       Compile-time application configuration
    constants/    App-wide constants
    errors/       Shared exception representation
    network/      Supabase client provider; no feature queries
    router/       GoRouter configuration
    theme/        Material 3 theme
    utils/        Logging and cross-cutting utilities
    widgets/      Loading, error, and empty states
  features/
    activity/
    auth/
    bookings/
    dashboard/
    messaging/
    notifications/
    profile/
    qr_generation/
    qr_scanning/
    ride_search/
    rides/
    trip_publishing/
      data/
      domain/
      presentation/
  shared/
    models/
    services/
```

Each feature has `data/`, `domain/`, and `presentation/` folders. Empty feature folders are intentional scaffolding, not claims that a feature exists or is complete. Dashboard contains its presentation and navigation placeholders; it has no ride or activity data source.

The modules reflect audited UI/workflows and the requested candidate feature list. `rides/` now contains the verified ride model/repository for dashboard discovery. Messaging and QR modules are reserved because those capabilities were specifically audited; the React source does not implement them.

## Bootstrap and configuration

`main.dart` initializes Flutter bindings, registers framework/platform error logging, validates Supabase configuration, initializes Supabase when a publishable key is supplied, and starts Riverpod's `ProviderScope`. `SUPABASE_URL` defaults to the existing project URL. `SUPABASE_PUBLISHABLE_KEY` defaults to the supplied client-visible publishable key; both values can be overridden at run/build time.

The application can launch without a publishable key, but Supabase-backed providers fail with a typed `BackendConfigurationException` instead of behaving like a signed-out user. If a key is supplied without a URL, startup fails explicitly. The URL is checked and Supabase initialization errors are not swallowed.

Provide values at build/run time:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://pkccgbiqoomvjxompfto.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-public-publishable-key
```

The publishable key is designed to be client-visible; it is not a service-role key or secret. Never pass a service-role key or other secret to a client build. `--dart-define` values are compile-time application configuration, not secure secret storage; client-visible publishable keys must rely on correctly configured Supabase RLS.

`supabaseClientProvider` returns `null` when configuration is absent; Auth and ride providers surface an explicit configuration error instead of silently treating missing configuration as empty data.

## Authentication and session boundary

- `SupabaseAuthService` wraps Supabase Auth email/password sign-in, sign-up, password reset email, sign-out, and auth-state events.
- `AuthRepository` defines the app-facing auth operations; `SupabaseAuthRepository` translates SDK values into domain types.
- `AuthSession` intentionally excludes access/refresh tokens. Supabase Flutter retains and refreshes the session using its SDK-managed local storage.
- `authSessionProvider` streams session snapshots from Supabase auth state events; `currentAuthSessionProvider` reads the SDK's current session snapshot.
- Sign-up may return a user without a session when email confirmation is required; `AuthResult.sessionEstablished` represents that difference without assuming the project's confirmation settings.
- `/auth` provides email/password sign-in, sign-up, and password-reset email. `/account` displays the current session and supports sign-out. No profile metadata or password-strength rule is invented.
- The public Auth settings endpoint reports email authentication enabled, sign-up enabled, and email auto-confirm enabled. Redirect URLs and a real sign-in/sign-up/password-reset round trip have not been verified. The UI handles the repository's `sessionEstablished` outcome without assuming confirmation behavior.

## State and routing

- Riverpod is the composition and state-management mechanism. `ProviderScope` is installed at the root.
- The `GoRouter` instance is provided from `appRouterProvider` and disposed with its provider.
- `/auth` is the initial location. The router refreshes on `authSessionProvider` changes and keeps the login screen in a session-check state until restoration completes.
- Unauthenticated users are redirected to `/auth` from `/` and `/account`. Authenticated users are redirected from `/auth` to `/`; `/account` remains available for account and sign-out actions.
- Supabase auth-state events, including a cleared or expired session, redirect dashboard access back to `/auth`.
- Missing configuration or a session-check error does not unlock the dashboard; the login screen displays the error and remains available.

## Design system

The Flutter design system is based on `src/styles.css` and the dashboard components. React's OKLCH colors are converted to approximate sRGB tokens in `AppColors`; `AppSpacing` and `AppRadii` centralize the repeated spacing and corner-radius scale. The theme is Material 3 and light-only because the React prototype has no defined dark token palette. A CSS dark-mode variant hook is not evidence of a complete dark theme.

DM Sans is used for body text and Bricolage Grotesque for display/headline text. Their variable TTFs and OFL licenses are bundled under `assets/fonts/`, avoiding runtime font downloads. React's Lucide icons are represented with close Material icon equivalents in `AppIcons`; the inline brand SVG is recreated as `AppLogoMark`. No original raster asset set was found.

Reusable primitives in `core/widgets/`:

- `AppButton`: primary/secondary/outline/text styles, disabled handling, and pressed-state animation.
- `AppCard`: common card surface, border, radius, and shadow.
- `AppTextField`: shared input decoration and label styling.
- `AppModal` / `showAppModal`: responsive dialog on wider screens and bottom sheet on compact screens.
- `AppResponsiveContent` / `AppResponsiveColumns`: centered max-width content and responsive column layout.
- `AppNavigationShell`: bottom navigation below 768 logical pixels, compact side rail from 768, and expanded sidebar from 1024; `AppBottomNavigationBar` and `AppSideNavigation` are also available individually.
- `AppLogoMark`: custom-painted adaptation of the inline React logo.
- `AppLoadingState`, `AppErrorState`, and `AppEmptyState`: reusable status states.

The React UI uses 4px hard button shadows, soft card shadows, 16px base rounding, and a raised center mobile-navigation action; Flutter approximates these patterns with shared tokens and Material widgets. The inline hero route illustration has not been migrated as a feature asset.

Error states take explicit user-facing messages; retry is optional and must be wired by the caller. The app has no localization setup yet. French is present in the React prototype, but locale requirements (including Arabic/RTL) need product confirmation before selecting localization behavior.

## Logging and error handling

- `AppLogger` uses `dart:developer`; it does not print credentials.
- Flutter framework errors are presented and logged.
- Uncaught platform errors are logged and allowed to continue through the platform's default error handling.
- GoRouter displays an application error state for route failures.
- `AppException` subclasses represent configuration, authentication, database, network, and unexpected backend failures.
- `SupabaseErrorMapper` preserves auth codes/status and PostgREST error code/details/hint. RLS-denied PostgREST errors are surfaced; there is no fallback or policy bypass.
- Do not add broad catches, empty success fallbacks, or log request secrets. Catch errors only where the layer can meaningfully translate or recover.

## Testing strategy

- `test/app_test.dart` verifies login-first startup, session-restoration loading, authenticated dashboard startup, and unauthenticated route redirection.
- `test/design_system_test.dart` covers theme identity, button interaction, input entry, and bottom-navigation selection.
- `test/auth_feature_test.dart` covers Auth errors, email-confirmation signup, sign-in/sign-out navigation, session-expiration redirection, password-reset feedback, form validation, and missing configuration.
- Add focused unit tests for feature domain rules and repository mapping as real behavior is introduced.
- Add widget tests for loading/empty/error/success presentation and navigation.
- Integration tests that contact Supabase require an explicitly configured test project and safe test data; never point them at production by default.

## Database and security boundary

The project URL and client publishable key are configured. The owner supplied a five-table schema; the Flutter app uses only verified `trajets` columns for the dashboard preview and `utilisateurs` for profile synchronization. Local migrations define profile and read-only ride access but are not applied. Other data access remains blocked until its RLS/business contract is defined. Never copy React mock fields into database models or claim live access without testing against Supabase.
