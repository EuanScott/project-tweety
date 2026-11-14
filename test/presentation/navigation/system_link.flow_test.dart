import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tweety/data/repositories/auth/session.model.dart';
import 'package:project_tweety/presentation/navigation/app_routes.constants.dart';
import 'package:project_tweety/presentation/pages/sign_in/sign_in.page.dart';

import '../../support/app_harness.dart';

const appPreferencesLink =
    'projecttweety://app${AppRoutes.settingsAppPreferencesFullPath}';

void main() {
  group('A link from outside the app', () {
    useAppHarness();

    // The Android and iOS engines send the whole link, scheme and host
    // included, on this channel to a running app.
    Future<void> openSystemLink(WidgetTester tester, String location) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.navigation.name,
        SystemChannels.navigation.codec.encodeMethodCall(
          MethodCall('pushRouteInformation', {
            'location': location,
            'state': null,
          }),
        ),
        (_) {},
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a link that starts the app while signed out shows sign-in, '
        'and signing in lands on the linked page', (tester) async {
      // A cold start: the Android engine sends the whole link as the
      // app's first location.
      await pumpApp(
        tester,
        session: const Session.signedOut(),
        initialLocation: appPreferencesLink,
      );

      expect(currentRoutePath(tester), AppRoutes.signInPath);

      await tester.tap(find.byType(AppGoogleSignInButton));
      await tester.pumpAndSettle();

      expect(
        currentRoutePath(tester),
        AppRoutes.settingsAppPreferencesFullPath,
      );
    });

    testWidgets('signed in: opens the linked page', (tester) async {
      await pumpApp(tester);

      await openSystemLink(tester, appPreferencesLink);

      expect(
        currentRoutePath(tester),
        AppRoutes.settingsAppPreferencesFullPath,
      );
    });

    testWidgets('signed out: shows sign-in, and signing in lands on the '
        'linked page', (tester) async {
      await pumpApp(tester, session: const Session.signedOut());

      await openSystemLink(tester, appPreferencesLink);

      expect(find.byType(SignInPage), findsOneWidget);
      expect(currentRoutePath(tester), AppRoutes.signInPath);

      await tester.tap(find.byType(AppGoogleSignInButton));
      await tester.pumpAndSettle();

      expect(
        currentRoutePath(tester),
        AppRoutes.settingsAppPreferencesFullPath,
      );
    });
  });
}
