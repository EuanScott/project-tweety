# Core

`lib/core/` holds the app-wide services that features use but do not own. Core
does not import pages, BLoCs, repositories, or DTOs.

Each folder below is one service area.

| Folder             | What it does                                                                                                                                                           |
|--------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `analytics/`       | `AnalyticsFacade` sends each event and screen view to every registered `AnalyticsService`. The current service writes to the debug log only.                           |
| `di/`              | Dependency injection with `injectable`. `DiInitService` starts the app-level services in a fixed order. Do not edit `dependency_injection.config.dart`. Regenerate it. |
| `error_reporting/` | `ErrorReportingFacade` sends each error to every registered `ErrorReportingService`.                                                                                   |
| `feature_flags/`   | `FeatureFlagService` and the flag keys. The Firebase Remote Config connection is commented out, so the service is a stub.                                              |
| `firebase/`        | The Firebase options and the injection modules for Firebase Auth and Firestore.                                                                                        |
| `networking/`      | `HttpService`, a general HTTP client. No code in `lib/` uses it.                                                                                                       |
| `platform/`        | Device services: compass heading, device tilt, home screen shortcuts, the orientation policy, and the system text settings.                                            |
| `storage/`         | The SQLite database for log entries and the store for small preferences. Read the [storage guide](storage/README.md) before you change either one.                     |

The startup sequence is in [`lib/dart_init.dart`](../dart_init.dart).
