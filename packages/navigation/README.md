# Navigation package

`navigation` is a local Flutter package for tab-based navigation. It builds
the tab shell and the router. It knows nothing about a specific app. The app
gives it the route names, paths, page builders, translated labels, and
analytics callbacks.

## What the package owns

- `createNavigationRouter<TTab>()` builds a `GoRouter` with a tab shell.
- `NavigationShell<TTab>` shows the active tab and the navigation controls that
  fit the screen size. See [Adaptive shell](#adaptive-shell).
- `NavigationTabConfig<TTab>` describes one tab.
- `NavigationBranch<TTab>` holds the route tree that the app gives for one tab.
- `NavigationNavigatorKeys<TTab>` creates the root navigator key and one key
  for each tab.
- `TabReselectController<TTab>`, `TabReselectScope<TTab>`, and
  `TabReselectHandler<TTab>` run a callback when a person taps the tab that is
  already selected.

## What the app owns

The app keeps these outside the package:

- the route constants and route names
- the `GoRoute` trees and their page builders
- the tab enum
- the translated tab labels
- the route error page, which the app passes as `errorBuilder`
- the app's navigation extensions
- the analytics facades, trackers, and observers

Because of this split, the package has no dependency on any one app.

## Basic usage

```dart
final router = createNavigationRouter<AppTab>(
  initialLocation: AppRoutes.rootPath,
  rootPath: AppRoutes.rootPath,
  rootRedirectPath: AppRoutes.homePath,
  tabs: appTabConfigs,
  branches: [
    NavigationBranch<AppTab>(
      tab: AppTab.home,
      routes: [
        GoRoute(
          path: AppRoutes.homePath,
          name: AppRoutes.homeName,
          pageBuilder: (context, state) =>
              platformPage(context, state, const Home()),
        ),
      ],
    ),
  ],
  // The app owns this page. See "The route error page" below.
  errorBuilder: (context, error) => const MyErrorPage(),
);
```

The app can pass observers and analytics callbacks. The package does not know
how the app implements analytics:

```dart
createNavigationRouter<AppTab>(
  // ...
  observers: _navigationObservers(analyticsTracker),
  onTabRouteSelected: analyticsTracker?.trackScreenName,
);
```

A route that must show without tabs, such as a sign-in page, goes in `routes`.
These routes sit beside the tab shell. A top-level `redirect` decides where
each location goes. `refreshListenable` runs that redirect again when the app's
state changes. The package does not know what that state means:

```dart
createNavigationRouter<AppTab>(
  // ...
  routes: [signInRoute],
  redirect: (context, state) => accessPolicy.decide(state.uri),
  refreshListenable: sessionListenable,
);
```

## The route error page

The router shows this page when no route matches a location. The package has
no default page, because it has no text or theme of its own. `errorBuilder` is
required, so an app without an error page does not compile.

The smallest useful version needs no separate page class. Give the person a way
out, and use the app's own text and theme:

```dart
errorBuilder: (context, error) => Scaffold(
  body: Center(
    child: FilledButton(
      onPressed: () => context.goNamed(AppRoutes.homeName),
      child: const Text('Page not found. Go home'),
    ),
  ),
),
```

## Adaptive shell

`NavigationShell<TTab>` picks its navigation controls from the space it has.

On Android and other non-iOS platforms, the shell width decides:

- below `600dp`: a bottom `NavigationBar`
- `600dp` to `1199dp`: a `NavigationRail` with labels under the icons
- `1200dp` and wider: a permanent `NavigationDrawer`

On iOS, the shortest side of the window decides, so an iPhone keeps its tab
bar in landscape:

- below `600dp`: a bottom `CupertinoTabBar`
- `600dp` and wider: a sidebar. The sidebar shows icons only in portrait and
  shows labels too in landscape. The person can toggle it. The toggle lasts
  until the orientation changes.

The package adapts only the shared navigation controls. Each app keeps its
route definitions and its page layouts, including list-detail layouts.

## Tab configuration

The app owns the tab configuration, because the labels, icons, route names,
and tab IDs are app decisions.

```dart
const appTabConfigs = [
  NavigationTabConfig<AppTab>(
    tab: AppTab.home,
    rootPath: AppRoutes.homePath,
    routeName: AppRoutes.homeName,
    icon: Icons.home,
    labelBuilder: _homeTabLabel,
  ),
];
```

`labelBuilder` gets a `BuildContext`. The app uses it to look up the
translated label, so the package never sees the app's translation types.

## Pages

Every `GoRoute` must use `pageBuilder` with `platformPage`. On iOS and macOS,
`platformPage` gives a `CupertinoPage`, which slides in and closes with the
edge swipe. Other platforms get a `MaterialPage`.

`createNavigationRouter` throws an `ArgumentError` for a `GoRoute` that uses
`builder`. The reason: `go_router` cannot detect the `material_ui` app, so a
`builder` route gets a page with no transition and no back gesture. The router
also shows the `errorBuilder` widget on a platform page. See
[ADR-0015](../../docs/decisions/0015-native-pages-for-every-route.md).

## Branches

Each `NavigationBranch<TTab>` must match one tab config. The router factory
throws an error when the tab list is empty, the counts differ, a tab appears
twice, a tab has no branch, or a branch has no tab.

```dart
NavigationBranch<AppTab>(
  tab: AppTab.settings,
  restorationScopeId: 'settings_branch',
  observers: _navigationObservers(analyticsTracker),
  routes: [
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
    ),
  ],
)
```

## Tab reselect

A root tab page can register a callback for a tap on the tab that is already
selected:

```dart
TabReselectHandler<AppTab>(
  tab: AppTab.logs,
  onReselect: _scrollToTop,
  child: PageScaffold(...),
)
```

A tap on a tab does one of three things:

- A tap on a different tab switches to that tab.
- A tap on the active tab, from a nested route, returns that tab to its root
  route.
- A tap on the active tab, on its root route, runs the registered callback.

Use the callback for actions inside the page, such as a scroll to the top or
focus on a search field.

## Package rules

- Import this package through `package:navigation/navigation.dart`.
- Do not import from `lib/src/` in an app.
- Keep the package APIs generic over `TTab extends Object`.
- Do not add app route constants, translations, analytics, pages, or business
  rules.
- Add focused package tests when public behaviour changes.
