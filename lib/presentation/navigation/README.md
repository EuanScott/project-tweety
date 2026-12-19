# App navigation

This folder holds the parts of navigation that belong to Project Tweety. The
shared parts, such as the tab shell and the router factory, are in the
[`navigation` package](../../../packages/navigation/README.md).

## Who owns what

The app owns these, in `lib/presentation/navigation/`:

- the route names and paths, in `app_routes.constants.dart`
- the `AppTab` enum
- the translated tab labels and the icons, in
  `tabs/app_tab_configs.constants.dart`
- the page builders and the nested route trees, in `app.router.dart`
- the helpers that features call, in `navigation.extension.dart`
- the analytics tracker and the navigator observers, in `analytics/`
- the route error page, in `lib/presentation/pages/route_error/`

The package owns these, in `packages/navigation/`:

- the tab shell and the navigation controls that adapt to screen size
- the navigator keys for each tab
- the tab reselect behaviour
- `createNavigationRouter<TTab>()`

The package must not import app pages, app translations, app route constants,
or `AnalyticsFacade`.

## How routing works

`app.router.dart` puts the router together:

1. The app creates the analytics objects.
2. The app defines a `NavigationBranch<AppTab>` for each tab, with its
   `GoRoute` tree and page builders.
3. The app passes `appTabConfigs`, the branches, the root redirect, the
   observers, and the error builder to `createNavigationRouter<AppTab>()`.
4. The package builds the `GoRouter`, the `StatefulShellRoute.indexedStack`,
   the navigator for each tab, and the adaptive shell.

A location that no route matches redirects to `/home/not-found`. That is the
app's not-found page, shown over Home. The error builder shows the same page
for the one case the redirect does not cover.

With this split, you can read the whole route tree in one file. The repeated
shell code stays in the package.

## Deep links

`go_router` uses the incoming location as the source of truth. So a person can
open a route such as `/settings/app-preferences` or `/logs/:entryId` directly.

### Links from outside the app

Android and iOS open the app for links of this form:

```text
projecttweety://app/<route>
projecttweety://app/logs/abc       → /logs/abc
projecttweety://app/settings       → /settings
```

The Android and iOS engines send the whole link to the router, with the scheme
and the host. The router's first decision,
`RouteAccessPolicy.locationAccessDecision`, turns the link into an in-app
location: the path, the query, and the fragment. It drops the scheme and the
host. So the host is always `app`, and the route comes after it. In
`projecttweety://logs/abc`, `logs` is the host, so the route is `/abc`, and the
not-found page shows.

After that first decision, the link is a normal location. It goes through the
launch gate. A person who is signed out sees sign-in first, then the linked
page.

The link scheme is registered in two files:

- `android/app/src/main/AndroidManifest.xml`, as an intent filter on
  `MainActivity`
- `ios/Runner/Info.plist`, as an entry in `CFBundleURLTypes`, beside the
  Google sign-in scheme

Flutter deep linking is on by default, so you do not need a Flutter setting.

### Limitations

**There are no `https://` links, and there will not be.** Verified web links
(Android App Links and iOS Universal Links) need a web domain that the project
owns. The domain hosts a file that proves the app may open its links. This is
a playground project with no domain, so these links are out of scope. The
custom `projecttweety://` link is the only link from outside the app. This has
three results:

- **Many apps do not make the link tappable.** Gmail, most chat apps, and many
  web pages make only `https://` links tappable. In those apps, a
  `projecttweety://` link shows as plain text. Do not expect a link in an email
  or a chat message to open the app.
- **A device without the app does nothing with the link.** There is no web
  page to fall back to.
- **Any app can claim the same scheme.** The operating system does not check
  who owns `projecttweety://`. If another app on the device claims it, the
  link can open that app instead. So a link must never carry a secret, such as
  a token or a one-time code. The launch gate and the Firestore rules still
  protect the data, because each link is only a location.

The link works well from places that open it directly: notifications, QR
codes, and the test commands in
[navigation testing](../../../docs/testing/navigation.md#links-from-outside-the-app).

After a sign-out, the gate carries no location to the next sign-in (see
[Launch gate](#launch-gate)). This includes a link opened before the person
signs in again. Sign-in then goes to Home, not to the link.

Widget tests send links in two ways. `MyApp(initialLocation: ...)` tests a
cold start. The system navigation channel tests an app that is already
running.

## Launch gate

A person who is signed out cannot reach the app. The gate is the router's
top-level redirect. It is not a widget above the router, and it is not a set of
guards on each route.

- `RouteAccessPolicy.sessionAccessDecision` uses the Session and the requested
  location to decide whether to allow the location or redirect.
- When the person is signed out, the gate sends every location to
  `/sign-in?from=<location>`.
- When the person is signed in, the gate sends `/sign-in` to the carried
  location. If there is no carried location, or it is not an in-app path, the
  gate sends `/sign-in` to Home.
- After a sign-out, the gate sends every location to `/sign-in` and carries
  nothing. The next sign-in can be a different Account, so it goes to Home, not
  to the last page of the Session that ended.
- `SessionNotifier` gives the redirect the current Session, and whether that
  Session started after a sign-out. It runs the redirect again each time the
  Session changes, through `refreshListenable`. `MyApp` owns the notifier and
  disposes it with the router.
- `/sign-in` sits beside the tab shell, so it shows without tabs.

The sign-in page never navigates. A sign-in changes the Session, and the gate
then moves the person on.

## Route guards

Route guards are in `app.router.dart`, on the `GoRoute` definitions. A page
does not decide whether it can show. The router decides whether a location can
show before it builds the guarded page.

A temporary manual guard protects Settings. Turn it on with:

```sh
flutter run --dart-define=CAN_ACCESS_SETTINGS=false
```

When `CAN_ACCESS_SETTINGS` is `false`, these routes redirect to
`/access-denied`:

- `/settings`
- `/settings/app-preferences`

`/access-denied` explains an authorization failure. It is the last choice for a
failed guard. When the person can fix the blocked condition, send them to the
page that fixes it:

| Condition                     | Where to send the person                                                                       |
|-------------------------------|------------------------------------------------------------------------------------------------|
| Signed out                    | Sign-in, keeping the intended route. The launch gate does this.                                 |
| Profile not complete          | Profile completion, keeping the intended route.                                                 |
| Missing role or entitlement   | Access denied, a request-access page, or an upgrade page.                                       |
| Sign-in state not known yet   | A loading page. Check again when the state is known.                                            |

The testing notes are in [`docs/testing/navigation.md`](../../../docs/testing/navigation.md).

## Adaptive shell

The package chooses the bottom bar, rail, drawer, or sidebar. Its
[adaptive shell section](../../../packages/navigation/README.md#adaptive-shell)
lists the breakpoints.

Each page still decides its own content layout. For example, Logs uses
`/logs/:entryId` as a nested route. A compact screen shows the log entry
details as a separate page. A wider screen can show the list and the selected
details side by side.

## Add a nested route

1. Add the route name and path to `AppRoutes`.
2. Add the `GoRoute` as a child route under the correct branch in
   `app.router.dart`. Build its page with `pageBuilder` and `platformPage`. The
   router rejects `builder`.
3. If feature code needs to open the route, add a helper to
   `navigation.extension.dart`.
4. Call the helper from the page. Do not hard-code route names.

The route has this shape:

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

## Add a top-level tab

1. Add a value to `AppTab`.
2. Add a `NavigationTabConfig<AppTab>` to `tabs/app_tab_configs.constants.dart`.
3. Add a matching `NavigationBranch<AppTab>` to `app.router.dart`.
4. Keep `AppTab`, `appTabConfigs`, and the branches in the same order.
5. Add or update the navigation widget tests for how the tabs show and switch.

The package checks that every tab has a branch. Keeping the order readable is
the app's job.

## Tab reselect

A root tab page can run an action when the person taps its tab again. The
[package README](../../../packages/navigation/README.md#tab-reselect) shows how
to register it. Logs uses it to scroll to the top.

## Analytics

The app still owns analytics, on purpose. `app.router.dart` creates the current
tracker and observers, and passes callbacks to the package:

```dart
onTabRouteSelected: analyticsTracker?.trackScreenName,
```

When the analytics design is stable, you can move it to its own package.
`packages/navigation` must still not depend on Project Tweety.
