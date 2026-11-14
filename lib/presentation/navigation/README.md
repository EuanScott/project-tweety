# Project Tweety Navigation

This folder owns the app-specific side of navigation. Reusable mechanics live in the local `navigation` package at `packages/navigation`.

## Ownership Split

App-owned in `lib/presentation/navigation`:

- route names and paths in `app_routes.constants.dart`
- the `AppTab` enum
- localized tab labels and icons in `tabs/app_tab_configs.constants.dart`
- page builders and nested route trees in `app.router.dart`
- feature-facing helpers in `navigation.extension.dart`
- analytics tracker and navigator observers in `analytics/`
- the route error page, in `lib/presentation/pages/route_error/`

Package-owned in `packages/navigation`:

- tab shell rendering
- adaptive bottom navigation and navigation rail behavior
- branch navigator key creation
- generic tab reselect lifecycle
- `createNavigationRouter<TTab>()`

The package must not import app pages, app localization, app route constants, or `AnalyticsFacade`.

## How Routing Works

`app.router.dart` is the composition point:

1. The app creates analytics wiring.
2. The app defines `NavigationBranch<AppTab>` values with `GoRoute` trees and page builders.
3. The app passes `appTabConfigs`, branches, root redirect data, observers, and the error builder into `createNavigationRouter<AppTab>()`.
   A location that no route matches redirects to `/home/not-found`, the app's not-found page shown over Home. The error builder shows the same page as a fallback, for the one case the redirect does not cover.
4. The package builds the `GoRouter`, `StatefulShellRoute.indexedStack`, branch navigators, and adaptive navigation shell.

This keeps the route graph easy to scan while moving repeated shell logic out of the app.

## Deep Links

`go_router` treats the incoming location as the source of truth, so routes such
as `/settings/app-preferences` and `/logs/:entryId` can be opened directly.

### Links from outside the app

Android and iOS open the app for links of this form:

```text
projecttweety://app/<route>
projecttweety://app/logs/abc       → /logs/abc
projecttweety://app/settings       → /settings
```

The Android and iOS engines send the whole link to the router, with the
scheme and the host. The router's first decision,
`RouteAccessPolicy.locationAccessDecision`, sends a link to its in-app
location: the path, the query and the fragment. It drops the scheme and the
host. So the host is always `app`, and the route follows it. In
`projecttweety://logs/abc`, `logs` is the host, so the route is `/abc`, and
the not-found page shows.

After that first decision, the link is a normal location. It goes through
the launch gate. A signed-out person sees sign-in first, then the linked
page.

The registration is in `android/app/src/main/AndroidManifest.xml` (an intent
filter on `MainActivity`) and `ios/Runner/Info.plist` (an entry in
`CFBundleURLTypes`, beside the Google sign-in scheme). Flutter deep linking
is on by default, so no Flutter setting is needed.

### Limitations

**There are no `https://` links, and there will not be.** Verified web links
(Android App Links and iOS Universal Links) need a web domain that the
project owns. The domain hosts a file that proves the app may open its links.
This is a playground project, and it has no domain, so these links are out of
scope. The custom `projecttweety://` link is the only link from outside the
app. This has these results:

- **Many apps do not make the link tappable.** Gmail, most chat apps and many
  web pages make only `https://` links tappable. In those apps, a
  `projecttweety://` link shows as plain text. Do not expect a link in an
  email or a chat message to open the app.
- **A device without the app does nothing with the link.** There is no web
  page to fall back to.
- **Any app can claim the same scheme.** The operating system does not check
  who owns `projecttweety://`. If another app on the device claims it, the
  link can open that app instead. So a link must never carry a secret, such
  as a token or a one-time code. The launch gate and the Firestore rules
  still protect the data, because each link is only a location.

The link works well from places that open it directly: notifications, QR
codes, and the test commands in
[navigation testing](../../../docs/testing/navigation.md#links-from-outside-the-app).

After a sign-out, the gate carries no location to the next sign-in (see
[Launch Gate](#launch-gate)). This includes a link opened before the person
signs in again: sign-in then goes Home, not to the link.

Widget tests send links with `MyApp(initialLocation: ...)` for a cold start,
and through the system navigation channel for a running app.

## Launch Gate

A person who is signed out cannot reach the app. The gate is the router's
top-level redirect, not a widget above the router and not per-route guards:

- `RouteAccessPolicy.sessionAccessDecision` decides, from the Session and the
  requested location, whether to allow it or redirect.
- Signed out, the gate sends every location to `/sign-in?from=<location>`.
  Signed in, it sends `/sign-in` to the carried location, or Home when there
  is none or it is not an in-app path.
- After a sign-out, the gate sends every location to `/sign-in` and carries
  nothing. The next sign-in can be a different Account, so it goes Home, not
  to the page of the Session that ended.
- `SessionNotifier` gives the redirect the current Session, and whether that
  Session followed a sign-out. It re-runs the redirect each time the Session
  changes, through `refreshListenable`. `MyApp` owns it and disposes it with
  the router.
- `/sign-in` sits beside the tab shell, so it renders without tabs.

The sign-in page never navigates. Signing in changes the Session, and the gate
moves the person on.

## Route Guards

Route guards live in `app.router.dart` on the `GoRoute` definitions. Pages should
not decide whether they are allowed to render. The router decides whether a
location can be displayed before the guarded page is built.

The temporary manual guard for Settings is controlled by:

```sh
flutter run --dart-define=CAN_ACCESS_SETTINGS=false
```

When `CAN_ACCESS_SETTINGS` is `false`, these routes redirect to
`/access-denied`:

- `/settings`
- `/settings/app-preferences`

`/access-denied` is a fallback explanation route for authorization failures.
It is not the right destination for every guard failure. When a user can resolve
the blocked condition, redirect them to the journey that resolves it instead:

- signed out user: redirect to sign-in and preserve the intended route (the
  launch gate above does this)
- incomplete profile: redirect to profile completion and preserve the intended route
- missing role or entitlement: show access denied, request access, or upgrade flow
- unknown auth state: show a loading/splash gate, then re-evaluate

Testing notes live in [`docs/testing/navigation.md`](../../../docs/testing/navigation.md).

## Adaptive Shell

The shared shell switches navigation chrome from the available width:

- compact width below `600dp`: bottom `NavigationBar`
- medium width from `600dp`: compact `NavigationRail` with labels under icons
- tablet width from `1200dp`: permanent `NavigationDrawer`

Feature pages should still decide their own content layout. For example, the Logs branch uses `/logs/:entryId` as a nested route: compact widths show details as a page, while wider widths can keep the list and selected details visible together.

## Adding a Nested Route

1. Add the route name/path to `AppRoutes`.
2. Add the `GoRoute` as a child route under the correct branch in `app.router.dart`. Build its page with `pageBuilder` and `platformPage`; the router rejects `builder`.
3. Add a helper to `navigation.extension.dart` if feature code needs to open it.
4. Use the helper from the page instead of hard-coding route names.

Example shape:

```dart
GoRoute(
  path: AppRoutes.settingsPath,
  name: AppRoutes.settingsName,
  pageBuilder: (context, state) =>
      platformPage(context, state, const Settings()),
  routes: [
    GoRoute(
      path: AppRoutes.settingsAppPreferencesPath,
      name: AppRoutes.settingsAppPreferencesName,
      pageBuilder: (context, state) =>
      platformPage(context, state, const AppPreferencesPage()),
    ),
  ],
)
```

## Adding a Top-Level Tab

1. Add a value to `AppTab`.
2. Add a `NavigationTabConfig<AppTab>` to `tabs/app_tab_configs.constants.dart`.
3. Add a matching `NavigationBranch<AppTab>` to `app.router.dart`.
4. Keep `AppTab`, `appTabConfigs`, and branch order aligned.
5. Add or update navigation widget coverage for tab rendering and branch switching.

The package validates that every tab has a branch, but readable ordering is still the app's responsibility.

## Tab Reselect

Root tab pages can register active-tab behavior with:

```dart
TabReselectHandler<AppTab>(
  tab: AppTab.logs,
  onReselect: _scrollToTop,
  child: PageScaffold(...),
)
```

Use this for UI-local actions such as scrolling to the top or focusing a search field. Nested routes do not run custom reselect behavior; tapping the active tab from a nested route returns that branch to its root.

## Analytics

Analytics is intentionally still app-owned. `app.router.dart` creates the current tracker/observers and passes callbacks into package APIs:

```dart
onTabRouteSelected: analyticsTracker?.trackScreenName,
```

When analytics stabilizes, it can be split into a separate package without making `packages/navigation` depend on Project Tweety.
