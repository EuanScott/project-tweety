import 'package:flutter_test/flutter_test.dart';
import 'package:project_tweety/presentation/pages/home/home.page.dart';
import 'package:project_tweety/presentation/widgets/account/account_avatar.widget.dart';
import 'package:project_tweety/presentation/widgets/account/account_modal.widget.dart';

import '../../../support/app_harness.dart';

void main() {
  useAppHarness();

  Finder inHome(Finder finder) =>
      find.descendant(of: find.byType(Home), matching: finder);

  group('Home', () {
    testWidgets('shows its title', (tester) async {
      await pumpApp(tester);

      expect(inHome(find.text('Home')), findsOneWidget);
    });

    testWidgets('the account avatar opens the account modal', (tester) async {
      await pumpApp(tester);
      expect(find.byType(AccountModal), findsNothing);

      await tester.tap(inHome(find.byType(AccountAvatar)));
      await tester.pumpAndSettle();

      expect(find.byType(AccountModal), findsOneWidget);
    });
  });
}
