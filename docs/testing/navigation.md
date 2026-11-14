# Navigation Testing

Use this guide to check deep links and the temporary Settings route guard.

## Quick Checks

Run the navigation widget tests:

```sh
flutter test test/widget_test.dart
```

Run only the Settings guard test:

```sh
flutter test test/widget_test.dart --plain-name "explains denied settings deep links"
```

## Manual Guard Test

Settings is accessible by default:

```sh
flutter run
```

Disable Settings access:

```sh
flutter run --dart-define=CAN_ACCESS_SETTINGS=false
```

Expected result when disabled:

- `/settings` redirects to `/access-denied`
- `/settings/app-preferences` redirects to `/access-denied`
- the access-denied page explains the block and offers Go home

## Web Deep-Link Test

Flutter web is the easiest manual path test because the browser URL drives
`go_router` directly.

```sh
flutter run -d chrome
```

Try:

```text
http://localhost:<port>/#/settings/app-preferences
http://localhost:<port>/#/logs/card-1
http://localhost:<port>/#/missing
```

With the guard disabled:

```sh
flutter run -d chrome --dart-define=CAN_ACCESS_SETTINGS=false
```

Open:

```text
http://localhost:<port>/#/settings/app-preferences
```

Expected result: Access denied.

## Current Routes

- `/` redirects to `/home`
- `/home`
- `/home/not-found`, above the tab shell
- `/access-denied`
- `/logs`
- `/logs/:entryId`
- `/settings`
- `/settings/app-preferences`

## Unknown Locations

A location that no route matches redirects to `/home/not-found`. The page
shows over Home, above the tab bar, so "Go home", the iOS swipe-back and the
Android back button all go back to Home.

One case skips that redirect. A signed-out person with a bad link goes to
sign-in first, which carries the bad location. After sign-in, go_router does
not redirect that carried location again. It shows its error page instead.
That page is the same not-found page, alone, and "Go home" goes to Home.

`test/presentation/navigation/route_error_navigation.flow_test.dart` covers both
cases, the swipe-back, and the Settings preview row, which opens the page over
Settings. `route_access.policy_test.dart` covers the redirect target.

## Links from outside the app

The app opens `projecttweety://app/<route>` links. There are no `https://`
links, because the project has no domain. The
[navigation README](../../lib/presentation/navigation/README.md#limitations)
explains why, and what does not work as a result.

`test/presentation/navigation/system_link.flow_test.dart` sends the whole
`projecttweety://app/...` link, as the Android and iOS engines do. It sends
the link at a cold start and to a running app. It checks that the link goes
through the launch gate. `route_access.policy_test.dart` covers how a link
becomes its in-app location.

A host test cannot check the platform registration: that Android and iOS
open this app for the link. Check that on a device.

Start the app signed in, so the linked page shows:

```sh
flutter run -t lib/main_dev.dart
```

Then open a link.

Android emulator or device:

```sh
adb shell am start -a android.intent.action.VIEW \
  -d "projecttweety://app/settings/app-preferences"
```

iOS simulator:

```sh
xcrun simctl openurl booted "projecttweety://app/settings/app-preferences"
```

Expected result: the App preferences page. Try it with the app closed and
with the app open.

To check the launch gate, use `flutter run` and sign out. Then close the
app fully and open the link. The link shows sign-in, and signing in opens App
preferences.

Close the app before you open the link. After a sign-out in the same run, the
gate carries no location. Sign-in then goes Home.

## Launch Gate

`test/presentation/navigation/sign_in_gate.flow_test.dart` drives `MyApp`
through the gate: signed out at launch, a deep link to each route family
carried through sign-in, a blocked Settings link that asks for sign-in before
it shows Access denied, Home after signing in from the root, back to sign-in
after signing out, and Home after signing in again.
`route_access.policy_test.dart` covers every row of the decision, including a
carried location that is not an in-app path.

The harness registers a signed-in `FakeAuthRepository`, so other `MyApp` tests
start inside the app. Pass `session: const Session.signedOut()` to `pumpApp` to
start at the gate, or register your own fake with `replaceAuthRepository` and
call `emit` to change the Session mid-test.

## Guard Rule Of Thumb

Redirect users to the route that helps them recover:

- signed out: login
- incomplete profile: profile completion
- missing role or entitlement: access denied, request access, or upgrade
- unknown auth state: loading or splash gate

Preserve the original route when the user should return after completing a
journey.
