# Program Check-in Mini App

A standalone Flutter app for a fictional user enrolled in a generic personal program. It includes a dashboard, weekly check-in flow, progress history, English/German locale switching, local-only session handling, secure/plain storage boundaries, structured observability, privacy redaction, and tests for the main behavior.

## Screenshots

| Login Screen | Program Dashboard | Weekly Check-in |
| :---: | :---: | :---: |
| ![Login Screen](screenshot/login.jpg) | ![Program Dashboard](screenshot/dashboard.jpg) | ![Weekly Check-in](screenshot/checkin.jpg) |

| Progress History | German Localization |
| :---: | :---: |
| ![Progress History](screenshot/progress%20history.jpg) | ![German Localization](screenshot/change%20lanaguage.jpg) |

## Setup

This project includes an FVM SDK at `.fvm/flutter_sdk`. Use either your local Flutter installation or the bundled FVM SDK.

```bash
flutter pub get
flutter run
```

Windows/FVM equivalent:

```bash
.\.fvm\flutter_sdk\bin\flutter.bat pub get
.\.fvm\flutter_sdk\bin\flutter.bat run
```

## Verification

Expected local checks:

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
rg "print\(|debugPrint\(|log\(" lib test
rg -i "secret|token|password|email|phone|authorization" lib test
```

Verified in this workspace with the bundled FVM SDK:

```text
.\.fvm\flutter_sdk\bin\flutter.bat analyze
No issues found.

.\.fvm\flutter_sdk\bin\flutter.bat test
All tests passed.
```

The `rg "print|debugPrint|log"` review aid intentionally matches `lib/core/utils/logger.dart`, where the app centralizes local developer logging behind one helper. The sensitive-word review aid intentionally matches auth UI labels, fake test fixtures, redaction tests, generated localization strings, and `StoragePolicy`/redaction code.

## Product Scope

- Dashboard shows user first name, region, active program, current week, next due date, pending/completed task state, loading/empty/error/retry states, and refresh behavior that preserves usable cached state.
- Check-in flow collects progress, adherence, wellbeing, optional note, support interstitial, summary, and submit.
- History shows fixture entries plus newly submitted check-ins, sorted newest-first, with locale-aware date/number formatting and missing progress handling.
- Locale control toggles English and German from the dashboard.
- Fake session state models authenticated/unauthenticated behavior without a real provider or backend.

## Architecture

The app uses a feature-first structure with Clean Architecture boundaries:

```text
lib/
  core/                 app config, routing, services, theme, i18n, utilities
  features/
    auth/               fake auth/session slice
    checkin/            dashboard, flow, history, repositories, domain models
    observability/      local logs, spans, metrics, breadcrumbs, redaction
  shared/               reusable controls, wrappers, helpers
```

Stateful business behavior is handled with BLoC:

- `DashboardBloc` models loading, loaded, empty/error UI, cached refresh failures, and delayed stale-load protection.
- `CheckInFlowBloc` owns draft changes, validation, support interstitial navigation, submitting, success, retryable failure, and double-submit prevention.
- `SessionBloc` owns authenticated/unauthenticated session transitions.
- `LocaleCubit` owns active locale switching.

Repositories and services are injected through `StateWrapper`: `ProgramRepository`, `AuthRepository`, `SecureStore`, `PlainPreferences`, `Clock`, `MockApiClient`, and `ObservabilityService`.

## Routing

`GoRouter` defines three named routes:

- `dashboard` at `/`
- `check-in` at `/check-in`
- `history` at `/history`

The current routes do not require external route arguments. Invalid navigation is recoverable because each screen resolves its state from injected blocs/repositories and displays loading/error states instead of relying on raw route data.

## Reliability

`MockApiClient` models success, timeout, offline, malformed JSON, `401` unauthorized, and `429` rate-limited responses. Expected failures return explicit `Failure`/`ApiFailure` values instead of crashing.

Retryable submit failures preserve the in-memory draft and expose an explicit retry. Non-idempotent submit is not automatically retried. Double-tapping submit is guarded in `CheckInFlowBloc`, and `DashboardBloc` ignores delayed stale loads so older responses cannot overwrite newer successful state.

## Observability

Observability is local-only and in-memory. There are no hosted analytics, crash, tracing, or logging services.

Event names:

- `dashboard_loaded`
- `dashboard_load_failed`
- `checkin_submit_attempted`
- `checkin_submitted`
- `checkin_failed`

Span names:

- `dashboard.load`
- `checkin.submit`
- `repository.submit_checkin`
- `history.refresh`

Metrics:

- `checkin.submit_attempts`
- `checkin.submit_failures`
- `checkin.submit_duration_ms`

Correlation strategy: each submission carries a correlation ID used as the trace ID for submit spans and as a safe attribute on submit logs. In a production app these records would map to structured logs, traces, analytics counters, breadcrumbs, and crash/error records after passing through the same redaction path.

Expected repository failures record safe logs/metrics but do not call crash reporting. Unexpected exceptions are captured once through `ObservabilityService.reportException` with sanitized context.

## Security And Privacy

All telemetry attributes pass through `RedactorBuilder.redactMap` or `RedactorBuilder.redactString`.

Data classification:

- Secure store: access tokens, refresh tokens, passcodes, notes, names, emails, phone numbers, and user identifiers.
- Plain preferences: locale, theme, region/market style settings.
- Memory only: transient UI state, in-progress check-in draft, fake active session model.
- Nowhere: raw request bodies, response bodies, authorization headers, URL query values, file paths, and raw telemetry payloads.

`StoragePolicy` makes these rules visible in production code and tests. A logout or `401` clears sensitive session state by returning the user to the unauthenticated flow. Fixture data is fake and uses placeholder domains only.

## Tests

Tests under `test/` cover:

- Mixed numeric parsing and locale formatting.
- Check-in validation and draft-to-submission mapping.
- Secure-store vs plain-preference storage classification.
- Redaction/allowlist behavior.
- Successful submit, invalid input, retryable timeout/offline failure, and double-tap prevention.
- `401`/refresh behavior and stale delayed dashboard-load protection.
- Locale date formatting.
- Successful and failed submit observability lifecycle.
- Expected failure vs unexpected crash boundary behavior.
- Widget rendering, small viewport behavior, and custom selection semantics.

## Assumptions

- The domain remains intentionally generic; no health, finance, legal, or domain-specific advice is displayed.
- The fake auth/login screen exists only to demonstrate session transitions.
- Check-in drafts are preserved for the same app run through `CheckInFlowBloc`; they are not persisted across restarts.
- The local mock client stands in for a backend but never calls a hosted service.

## Trade-offs

- Observability is intentionally small and in-memory so it stays easy to test locally.
- The history trend is a simple average and list visualization rather than a charting package.
- Session/token modeling is local-only and avoids real credentials or external identity providers.
- Some generated localization files naturally include auth terms such as email/password because they back the fake login UI.

## Time Spent

Approximately 4 hours of implementation and 30 minutes of README/verification work.

## With Another Day

- Add screenshots or a short screen recording for the final submission package.
- Add a debug-only observability viewer screen.
- Add more route error-state tests if future routes accept typed arguments.
- Add golden tests for the dashboard/check-in/history responsive layouts.
