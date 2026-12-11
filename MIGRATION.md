# Flutter Migration Tracker

## Current checkpoint

**Client-side screens and repository/RPC integrations are implemented for the currently supported ride, reservation, profile-view, notification, and activity workflows.** The SQL migrations have not been applied to Supabase, so these backend flows remain unverified and will not work against the remote project until the matching contract is installed. Auth was absent from React, so its UX is new functionality rather than a migration of existing React behavior.

The original React application remains unchanged. The source audit found no Supabase client, auth flow, application API operations, QR workflow, or persistent ride/booking behavior. The project owner has since supplied the five-table Supabase schema and reported RLS disabled for those tables; this schema is documented below and in `docs/`, but live catalog metadata has not been independently inspected. The existing Supabase project URL and client-visible publishable key are configured as compile-time defaults.

## Completed

- Read root `AGENTS.md`, the root migration tracker, and all audit documents in `docs/`.
- Created the native Flutter Android/iOS project under `mobile_app/`.
- Added Riverpod, GoRouter, and Supabase Flutter dependencies.
- Added compile-time Supabase configuration; the supplied project defaults initialize Supabase, while missing configuration remains explicitly handled.
- Added app bootstrap, router, Material 3 theme, logging/error handlers, and shared loading/error/empty states.
- Created feature-first `data/`, `domain/`, and `presentation/` module directories based on audit evidence and requested candidates.
- Added architecture, setup, and migration documentation.
- Added dashboard startup and widget tests.
- Set Android and iOS launcher/display names to Wassalni.
- Configured the supplied Supabase URL and publishable client key as compile-time defaults, with `--dart-define` overrides.
- Confirmed the configured key is the public client publishable key; no service-role key or secret was added.
- Added Supabase Auth email/password service operations, session observation, domain models, repository contract/implementation, and Riverpod providers.
- Added a Supabase `DatabaseClient` abstraction without table-specific queries or repositories.
- Added typed configuration/auth/database/network/backend errors and Supabase error mapping.
- Added unit tests for Supabase configuration and error mapping.
- Reproduced the React visual system in reusable Flutter theme tokens and shared widgets; React sources remain unchanged.
- Bundled DM Sans and Bricolage Grotesque variable fonts with their OFL licenses.
- Added responsive adaptive navigation and design-system interaction/widget tests.
- Confirmed the React app has no Auth implementation; its account identity is hard-coded and logout is a toast-only placeholder.
- Added `/auth` UI for email/password sign-in, sign-up, password-reset email, session display, and sign-out using the existing Auth repository.
- Added form validation, loading/success/error feedback, email-confirmation handling based on `sessionEstablished`, missing-configuration messaging, and a dashboard entry point.
- The initial Auth scaffold did not send profile metadata or query application tables; see the Auth/profile synchronization task below for the current implementation.
- Replaced the home architecture placeholder with the dashboard composition, auth-aware greeting/account actions, notifications placeholder, branded hero, and feature-section placeholders.
- Added responsive mobile bottom navigation and desktop side navigation. Dashboard destinations remain explicit placeholders until their individual features are migrated.
- Reused the current auth session provider and show session loading/error states without hard-coded user identities.
- Excluded React prototype rides, reservations, notifications, profile values, and simulated search/booking actions. Dashboard data areas are labeled as not migrated and display no mock records.
- Updated auth navigation tests to open the Auth screen from the dashboard account menu.
- Made `/auth` the startup route; the Login form waits for session restoration, authenticated sessions go to `/`, and signed-out or expired sessions are redirected to Login.
- Added an authenticated `/account` route so existing account display and sign-out remain available without allowing signed-in users to land on Login.
- Corrected the configured Supabase project URL to the user-provided `.supabase.co` host.
- Documented the owner-supplied five-table schema, its reported relationships, and the distinction between supplied facts and unverified live metadata.
- Earlier audit checkpoint: signup called Supabase Auth only and did not collect the required `nom`. The subsequent Auth/profile task below adds name metadata, profile lookup/completion, and a local SQL migration.
- Earlier audit checkpoint: prepared RLS, booking-atomicity, profile synchronization, and backend-gap recommendations. No remote database changes have been applied; the later dashboard ride repository is code-local only.

## Files and scaffolding created

- Flutter-generated project and native platform scaffolding: `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, and `analysis_options.yaml`.
- App bootstrap/configuration: `lib/main.dart`, `lib/app.dart`, `lib/core/config/app_config.dart`, `lib/core/constants/app_constants.dart`.
- Shared infrastructure: `lib/core/errors/app_exception.dart`, `lib/core/network/supabase_client_provider.dart`, `lib/core/router/app_router.dart`, `lib/core/theme/app_theme.dart`, `lib/core/utils/app_logger.dart`.
- Shared presentation states: `lib/core/widgets/app_loading_state.dart`, `lib/core/widgets/app_error_state.dart`, `lib/core/widgets/app_empty_state.dart`.
- Dashboard: `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/features/dashboard/presentation/widgets/dashboard_hero.dart`, `dashboard_placeholders.dart`, and `dashboard_top_bar.dart`.
- Tests: `test/app_test.dart`, `test/dashboard_test.dart`, and `test/auth_feature_test.dart`.
- Feature boundaries: `lib/features/{auth,dashboard,rides,ride_search,bookings,qr_generation,qr_scanning,activity,profile,notifications,messaging,trip_publishing}/{data,domain,presentation}/`.
- Documentation: `README.md`, `ARCHITECTURE.md`, and `MIGRATION.md`.
- Supabase integration: `lib/core/network/database_client.dart`, `lib/core/errors/supabase_error_mapper.dart`, `lib/features/auth/domain/`, `lib/features/auth/data/`, `lib/features/auth/presentation/auth_providers.dart`, and `test/supabase_integration_test.dart`.
- Design system: `lib/core/theme/app_theme.dart`; `lib/core/widgets/app_button.dart`, `app_card.dart`, `app_text_field.dart`, `app_modal.dart`, `app_responsive_layout.dart`, `app_logo_mark.dart`, and `app_navigation.dart`.
- Font assets and licenses: `assets/fonts/dm_sans/` and `assets/fonts/bricolage_grotesque/`.
- Design-system tests: `test/design_system_test.dart`.
- Auth UI/controller: `lib/features/auth/presentation/auth_screen.dart` and `auth_action_controller.dart`.
- Auth workflow tests: `test/auth_feature_test.dart`.
- Dashboard navigation: `lib/core/widgets/app_navigation.dart`.

### Task 01 — Home dashboard

Created:
- `lib/features/dashboard/presentation/dashboard_screen.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_hero.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_placeholders.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_top_bar.dart`
- `test/dashboard_test.dart`

Modified:
- `lib/core/router/app_router.dart` — `/` now opens the dashboard; `/auth` remains available.
- `lib/core/widgets/app_navigation.dart` — supports a compact mobile destination list.
- `test/app_test.dart` — asserts dashboard startup and prototype data is absent.
- `test/auth_feature_test.dart` — reaches Auth via the dashboard account menu and checks return to dashboard.
- This migration tracker.

Removed:
- `lib/features/dashboard/presentation/dashboard_placeholder_screen.dart` — replaced by the dashboard screen.

At the initial dashboard checkpoint, it used only Supabase Auth session state. The follow-up dashboard data phase below adds an available-trip read; bookings, activity, profile editing, and notifications remain unimplemented.

### Master task phase 1 — Authentication entry flow

| Area | Status |
|---|---|
| Auth UI | IMPLEMENTED |
| Session and route business logic | IMPLEMENTED |
| Supabase Auth SDK integration | IMPLEMENTED; public settings inspected, real user round trip NOT VERIFIED |
| Tests | IMPLEMENTED and passing |

Created: none.

Modified:
- `lib/core/router/app_router.dart` — auth-state-driven redirects and session refresh.
- `lib/features/auth/presentation/auth_screen.dart` — session-check loading state, Login-first behavior, and account-only return navigation.
- `lib/features/dashboard/presentation/widgets/dashboard_top_bar.dart` — routes authenticated account action to `/account`.
- `lib/core/config/app_config.dart` — restores the specified `.supabase.co` project URL.
- `test/app_test.dart` — unauthenticated/authenticated startup, session restoration, and direct-route guard coverage.
- `test/auth_feature_test.dart` — session-emitting auth fake, logout, and expiry coverage.
- `test/dashboard_test.dart` — dashboard layout tests now provide an authenticated session.
- `ARCHITECTURE.md`, `README.md`, and this tracker.

Remaining auth dependency: validate sign-in, refresh-token expiry, and sign-out with a non-production account on the live Supabase project; confirm redirect behavior. The public `/auth/v1/settings` endpoint reports email as the enabled provider, sign-up allowed, email auto-confirm enabled, and phone auto-confirm disabled.

### Remaining feature status

| Feature | UI | Business logic | Backend | Tested |
|---|---|---|---|---|
| Dashboard | IMPLEMENTED | Real upcoming rides, reservation preview, and history entry point | Read/policy migrations pending; no live query verified | Widget-tested |
| Ride search/details | IMPLEMENTED | Route/date search, seat selection, atomic reservation request | `trajets` read and RPC migrations pending; driver profile is not exposed by the supplied safe read contract | Navigation and mapper tested |
| Publish a ride | IMPLEMENTED | Validated form invokes ownership-checked publish RPC | RPC migration pending; edit/delete RPCs were not supplied | Navigation and RPC contract tested |
| Bookings and reservations | IMPLEMENTED | Atomic seat allocation, duplicate guard, driver decision/cancellation, seat restoration, boarding attempt limit | RPC/RLS migration pending; passenger cancellation RPC not supplied | RPC contract unit-tested |
| Activity and history | IMPLEMENTED | Combines the signed-in passenger's reservations and driver's own trips, sorted by departure date | Depends on the unapplied reservation and ride-read migrations | Repository combination tested |
| Profile | PARTIAL (view and profile completion; profile editing unavailable) | Auth-UUID profile synchronization code | Profile migration pending; live sync not verified | Existing widget/mapper tests |
| Notifications | IMPLEMENTED (list, read marker, passenger boarding code) | Reservation RPC events and recipient-owned read state | Table/RLS/functions migration pending; no live query verified | RPC/client tests pending |
| Messaging | MISSING | NOT IMPLEMENTED | No conversation/message schema or API in the supplied contract | NOT TESTED |
| Reviews and reports | MISSING | NOT IMPLEMENTED | `avis` and `signalements` are mapped but have no approved policy/workflow contract | NOT TESTED |
| QR generation/scanning | EXCLUDED FROM THIS TASK | EXCLUDED FROM THIS TASK | NOT IMPLEMENTED | NOT TESTED |

The client uses typed repositories and the owner-specified RPC names. The local SQL migration defines the missing reservation fields, `notifications`, RPCs, grants, and RLS. These are code artifacts, not evidence that the remote database has changed. Its preflight requires `trajets.date_heure` to be `timestamptz` and refuses to proceed if an existing reservation status check conflicts. The earlier supplied schema described `date_heure` as `timestamp`; verify and explicitly resolve that type difference before applying the workflow migration.

Publishing supports creation only; the supplied RPC contract has no safe edit/delete operation. Driver details, passenger cancellation, payment, reviews, reports, profile editing, messaging, push/realtime notifications, and QR generation/scanning remain unavailable or out of scope. Do not treat these as working backend features.

### Auth task file changes

Created:
- `lib/features/auth/presentation/auth_screen.dart`
- `lib/features/auth/presentation/auth_action_controller.dart`
- `test/auth_feature_test.dart`

Modified:
- `lib/core/router/app_router.dart`
- `lib/features/auth/presentation/auth_providers.dart`
- `lib/features/dashboard/presentation/dashboard_placeholder_screen.dart`
- `lib/core/widgets/app_button.dart`
- `lib/core/widgets/app_text_field.dart`
- `README.md`, `ARCHITECTURE.md`, and this `MIGRATION.md`
- Root `MIGRATION.md`

No React source files were modified.

### Supabase connection configuration update

Modified:
- `lib/core/config/app_config.dart`
- `test/supabase_integration_test.dart`
- `README.md`, `ARCHITECTURE.md`, and this `MIGRATION.md`
- Root `MIGRATION.md`

The client publishable key is intentionally client-visible. Live authentication still requires a runtime check against Supabase.

## Validation

- `flutter analyze`: passed with no issues.
- `flutter test`: passed (7 tests: 1 widget test and 6 integration unit tests).
- `flutter build apk --debug`: passed; debug APK generated.
- Latest `flutter analyze`: passed with no issues.
- Latest `flutter test`: passed (7 tests total).
- Latest `flutter build apk --debug`: passed without a Supabase publishable key; backend initialization was not exercised.
- Latest validation: `dart format lib test`, `flutter analyze`, and full `flutter test` passed; 22 tests passed.
- Latest Android debug APK build passed with the configured Supabase client defaults, Auth screen, and bundled design assets.
- Task 01 final verification: `flutter analyze` passed with no issues; `flutter test` passed all 25 tests; `flutter build apk --debug` succeeded.
- Auth entry-flow verification: `flutter analyze` passed with no issues; full `flutter test` passed all 29 tests; `flutter build apk --debug` succeeded after routing, session-expiration, and project-URL updates.
- Dashboard widget tests cover mobile/desktop navigation, feature placeholders, session identity, and absence of sample ride values.
- Flutter reports Windows, Chrome, and Edge targets, but no Android device/emulator or iOS target was connected for on-device launch testing.
- `flutter doctor -v` reported the Android SDK XML compatibility warning during build; it did not prevent the APK build. Windows desktop tooling is not installed and is not required for this Android/iOS project.

## Decisions and constraints

- Do not infer schemas from mock React data.
- Do not add feature-specific Supabase calls until the live project schema, RLS, and auth are inspected.
- No Freezed/JSON code generation: no confirmed API/domain models yet.
- No Dio: no external HTTP API is present.
- No QR/camera dependencies: payload and booking workflow are unknown and QR is not in the React implementation.
- Public Supabase configuration may be supplied with `--dart-define`; never include service-role keys or client secrets.
- Supabase Flutter session persistence/refresh is used; app-level session snapshots intentionally do not expose JWT tokens.
- Email/password operations use existing Supabase SDK primitives. Provider enablement, redirects, and live behavior remain unverified.
- Auth is a new Flutter UX because React has no sign-in/sign-up/session flow. GoRouter guards the dashboard behind an authenticated session; backend data access still requires separately verified grants and RLS.

## Pending

1. Verify Auth against a non-production test account and confirm the project accepts the configured publishable client key.
2. Verify a non-production email/password sign-in, session refresh/expiry, sign-out, and redirect behavior against Supabase.
3. Apply and verify `supabase/migrations/20261210213000_auth_profile_sync.sql` before testing signup/profile synchronization against Supabase.
4. Verify Auth signup, existing-account login, persisted sessions, and logout with a non-production account after applying the migration; do not share passwords in chat.
5. Review and apply the Auth/profile migration, then the ride-discovery migration, then `20261211100000_ride_reservation_workflows.sql` in Supabase SQL Editor. The latter must pass its existing-policy preflight.
6. Smoke-test with two non-production accounts: publish, reserve multiple places, driver accepts, passenger receives code, driver validates code; test cancellation seat restoration and wrong-code lockout.
7. Test notification ownership/RLS with a third-party account and verify legacy status constraints and the `date_heure` type.
8. Messaging remains unavailable without an actual conversation/message schema. QR generation/scanning remains excluded.

## Outstanding issues

- Live Supabase Auth settings report email-only authentication, sign-up enabled, and auto-confirm enabled; an actual user sign-in/session-refresh/sign-out round trip remains unverified.
- Visual tokens use approximate sRGB conversions from the React OKLCH values; exact browser color management can differ slightly.
- Material icons are close native equivalents for the React Lucide set, not identical glyphs.
- Only a light theme is provided because the React application does not define a complete dark palette.
- The project owner supplied the five-table schema and reported RLS disabled on all five tables, then supplied the additional reservation/notification contract. Live grants, exact constraints, indexes, triggers, functions, and actual RLS policies have not been independently inspected. The UI and repositories are implemented, but all SQL migrations remain unapplied.
- Flutter signup now sends the required `nom` as Auth user metadata. A database trigger and authenticated profile-completion RPC are defined in the generated migration, but they are not active until that SQL is applied.
- Dashboard ride reads use verified trip columns, but the separate authenticated read RLS migration is not active until applied. Do not use the dashboard query against live data before applying it.
- Existing profile rows whose UUID does not match `auth.users.id` are not automatically remapped. The migration adds a `NOT VALID` FK to enforce future writes; legacy mismatches require owner review before validating the constraint.
- Booking quantity, statuses, driver decision authority, code/hash behavior, and atomic seat accounting are implemented according to the latest owner-provided contract in the pending SQL migration; they are not live verified.
- Messaging/conversations have no supplied table. The user-specified notifications contract is implemented locally but must be applied and RLS-tested.
- The project REST OpenAPI endpoint requires a secret API key; only the publishable client key is configured. Do not work around this restriction with a service-role key in the Flutter client.
- Supabase redirect URLs and real account behavior are not verified.
- The dashboard is inaccessible without an authenticated session; live Supabase session restoration and expiry behavior remain unverified against the remote project.
- Mobile emulator/simulator launch has not yet been verified.
- Read-only and transaction-sensitive features depend on local SQL migrations being reviewed and applied to the existing Supabase project.

## Auth and profile synchronization

Implemented in this task:
- Sign Up collects a non-empty name and sends it as `user_metadata.nom`.
- Added `utilisateurs` profile mapping/repository. The authenticated profile lookup is by the Auth UUID and selects only `id`, `nom`, `email`, and `telephone`.
- Added `/profile/setup` for authenticated legacy accounts whose matching profile is missing. Profile creation calls a narrowly scoped RPC; the database derives the user ID/email from `auth.uid()`/`auth.users`, not from a client-supplied ID.
- The router waits for the user's profile before opening the dashboard. Profile lookup errors remain visible and do not silently become empty data.
- Added SQL migration for the Auth trigger, matching-ID FK (not validated against legacy rows), self-only profile reads, least-privilege table grants, and authenticated profile completion. No SQL was applied to Supabase.
- Session persistence and sign-out continue to use Supabase Flutter's existing Auth SDK behavior.

Created:
- `lib/features/profile/domain/user_profile.dart`
- `lib/features/profile/domain/profile_repository.dart`
- `lib/features/profile/data/utilisateur_profile_mapper.dart`
- `lib/features/profile/data/supabase_profile_repository.dart`
- `lib/features/profile/presentation/profile_providers.dart`
- `lib/features/profile/presentation/profile_setup_screen.dart`
- `test/support/fake_profile_repository.dart`
- `test/profile_feature_test.dart`
- `../supabase/migrations/20261210213000_auth_profile_sync.sql`

Modified:
- `lib/core/network/database_client.dart` — added the Supabase RPC abstraction used for safe profile completion.
- Auth service/repository/controller and `lib/features/auth/presentation/auth_screen.dart` — pass and validate the signup name.
- `lib/core/router/app_router.dart` — route authenticated users with missing/error profiles to profile setup.
- `test/auth_feature_test.dart`, `test/app_test.dart`, and `test/dashboard_test.dart`.
- `MIGRATION.md`.

Validation:
- `dart format lib test`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 32 tests.

Live verification: a real Supabase sign-up/login/logout round trip was not performed. The SQL migration must be applied first, and a non-production account is needed to verify actual Supabase responses. Do not claim profile synchronization is live until this is tested.

To apply: open the existing Supabase project’s **SQL Editor**, review and run the complete `../supabase/migrations/20261210213000_auth_profile_sync.sql` file. It enables RLS only on `public.utilisateurs`; it does not change the other four tables. Then verify that a newly registered Auth user has a `utilisateurs.id` equal to `auth.users.id`. Existing orphan/mismatched profile rows are intentionally not rewritten; review them before validating the new foreign key.

## Dashboard ride discovery

Implemented in Flutter:
- Added a typed `AvailableRide` domain model, repository contract, Supabase implementation, and mapper using only the supplied `trajets` columns.
- The dashboard loads up to five future trips where `statut = 'actif'` and `places_restantes > 0`, ordered by `date_heure`.
- Loading, retryable error, empty, and result states are implemented. The preview does not invent driver identity, unsupported ride fields, currency labels, booking actions, or activity.
- Added a local SQL migration for authenticated read-only access to active trips with seats. It aborts if it finds an unreviewed existing `trajets` policy and revokes direct client writes.

Created:
- `lib/features/rides/domain/available_ride.dart`
- `lib/features/rides/domain/ride_repository.dart`
- `lib/features/rides/data/available_ride_mapper.dart`
- `lib/features/rides/data/supabase_ride_repository.dart`
- `lib/features/rides/presentation/ride_providers.dart`
- `lib/features/dashboard/presentation/dashboard_ride_provider.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_available_rides.dart`
- `test/available_ride_mapper_test.dart`
- `../supabase/migrations/20261210220000_authenticated_ride_discovery.sql`

Modified:
- `lib/features/dashboard/presentation/dashboard_screen.dart`
- `test/dashboard_test.dart`
- `MIGRATION.md`
- `ARCHITECTURE.md`
- Related schema/security status in `../docs/`.

Validation:
- `dart format lib test`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test --reporter=compact`: passed, 36 tests.
- `flutter build apk --debug`: passed.

Backend status: both local migrations are unapplied and live Auth/ride reads are unverified. Apply the Auth/profile migration first, inspect current ride policies/grants, then apply the ride migration in Supabase SQL Editor. No live ride query has been run.

## Search, publishing, reservations, boarding, profile, and notifications

Implemented in the Flutter client against the latest owner-provided schema/RPC contract:
- Search by departure and destination substrings, optional calendar date, future-only filtering, and result limit.
- Ride details show only supplied fields. Seat count selection is bounded by the displayed availability; the server RPC rechecks capacity atomically.
- Publishing validates route, future date/time, seats, and non-negative fee, then calls `wassalni_publier_trajet`.
- Passenger reservation calls `wassalni_reserver_trajet`. `Mes réservations` shows persisted state through `wassalni_mes_reservations`.
- `Mes trajets` loads driver-owned trips and requests. Drivers accept or cancel pending requests, cancel accepted reservations, and validate boarding codes; every write calls its owner-specified RPC.
- Notification list/read state uses recipient-scoped rows. The boarding secret is rendered only inside the recipient's notification payload.
- Profile view shows the authenticated user's synchronized `utilisateurs` data; editing remains unavailable because the supplied policy only allows profile read and completion.

Created:
- `lib/features/rides/domain/ride_repository.dart` (search/publish/owned-trip contract additions)
- `lib/features/rides/data/supabase_ride_repository.dart` (search, read, and publishing RPC)
- `lib/features/ride_search/presentation/ride_search_screen.dart`
- `lib/features/trip_publishing/presentation/publish_trip_screen.dart`
- `lib/features/bookings/domain/booking_repository.dart`
- `lib/features/bookings/domain/ride_reservation.dart`
- `lib/features/bookings/data/supabase_booking_repository.dart`
- `lib/features/bookings/presentation/booking_providers.dart`
- `lib/features/bookings/presentation/my_reservations_screen.dart`
- `lib/features/bookings/presentation/my_trips_screen.dart`
- `lib/features/activity/domain/activity_item.dart`
- `lib/features/activity/domain/activity_repository.dart`
- `lib/features/activity/data/composite_activity_repository.dart`
- `lib/features/activity/presentation/activity_providers.dart`
- `lib/features/activity/presentation/activity_screen.dart`
- `lib/features/notifications/domain/app_notification.dart`
- `lib/features/notifications/domain/notification_repository.dart`
- `lib/features/notifications/data/supabase_notification_repository.dart`
- `lib/features/notifications/presentation/notification_providers.dart`
- `lib/features/notifications/presentation/notifications_screen.dart`
- `lib/features/profile/presentation/profile_screen.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_reservations_preview.dart`
- `test/booking_repository_test.dart`
- `test/activity_repository_test.dart`
- `../supabase/migrations/20261211100000_ride_reservation_workflows.sql`

Modified:
- `lib/features/dashboard/presentation/dashboard_screen.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_placeholders.dart`
- `lib/features/rides/domain/available_ride.dart`
- `lib/features/rides/data/available_ride_mapper.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_top_bar.dart`
- `lib/features/dashboard/presentation/widgets/dashboard_placeholders.dart`
- `lib/features/rides/domain/available_ride.dart`
- `lib/features/rides/data/available_ride_mapper.dart`
- `lib/features/rides/presentation/ride_providers.dart`
- `test/dashboard_test.dart`
- `supabase/migrations/20261210213000_auth_profile_sync.sql` — use the requested `wassalni_sync_auth_user_profile` trigger/function name and keep it active for Auth insert/update.
- `README.md`, `ARCHITECTURE.md`, and this tracker.
- Related database mapping, security, and gap documentation.

The workflow migration adds reservation quantity/hash/attempt/boarding fields, notification storage, authenticated read policies, and these exact RPCs:
- `wassalni_publier_trajet(p_depart text, p_arrivee text, p_date_heure timestamptz, p_places_totales integer, p_frais numeric) returns text`
- `wassalni_reserver_trajet(p_trajet_id uuid, p_nombre_places integer) returns text`
- `wassalni_lister_demandes_conducteur() returns setof jsonb`
- `wassalni_decider_reservation(p_reservation_id uuid, p_decision text) returns void`
- `wassalni_verifier_embarquement(p_reservation_id uuid, p_code_secret text) returns boolean`
- App read projection: `wassalni_mes_reservations() returns setof jsonb`

The SQL enforces reservation creation under a trip row lock, checks available capacity and duplicate active requests, adjusts seats once per transition, checks driver ownership, stores only a boarding-code hash in `reservations`, and caps invalid attempts at five. The passenger receives the secret in their own notification payload. Table writes are not exposed to Flutter.

Validation:
- `dart format lib test`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test --reporter=compact`: passed, 40 tests.
- `flutter build apk --debug`: passed; `build/app/outputs/flutter-apk/app-debug.apk` generated.

Backend status: no SQL was applied and no live Supabase RPC or policy was tested. Review all three migrations in order, verify the existing status checks and `date_heure` type, apply in the existing SQL Editor, and run the two-account scenarios before relying on this flow. The workflow migration aborts if it finds unrelated existing policies on the affected tables.

## Supabase schema and security audit (documentation only)

At that audit checkpoint, the schema and security review used the owner-supplied SQL Editor schema as its source of truth and did not modify Flutter source or the remote database. A later Auth/profile task added a local migration; no remote schema, grants, RLS policies, triggers, or functions have been changed. Approval is required before applying database changes.

Created:
- `../docs/REQUIRED_DATABASE_SCHEMA.md` — current reported contract, required verification, and unimplemented contract decisions.
- `../docs/VERIFIED_DATABASE_MAPPING.md` — five-table mapping with evidence provenance and feature mapping.
- `../docs/AUTH_PROFILE_DIAGNOSTIC.md` — Auth/profile implementation state and unapplied synchronization migration.
- `../docs/BACKEND_GAPS.md` — per-feature backend status and missing notification/messaging/booking contracts.
- `../docs/RLS_SECURITY_PLAN.md` — unapplied access-control matrix and validation plan.

Modified:
- `../docs/DATABASE_MAPPING.md` — added the supplied schema and clarified React-vs-Flutter Supabase operation status.
- `MIGRATION.md` — updated schema provenance, feature readiness, auth/profile findings, blockers, and handoff.

Validation:
- Documentation-only changes; Flutter analyze and tests were not run because no Dart source changed.

At the time of this audit, feature work awaited security review. Current next step: review/apply the three local migrations and execute live two-user acceptance tests. Messaging remains unavailable without its own schema; QR remains out of scope.
