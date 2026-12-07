import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nourish/app/nourish_app.dart';
import 'package:nourish/core/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppLocalizations', () {
    test('provides English strings for the English locale', () {
      const strings = AppLocalizations(Locale('en'));

      expect(strings.home, 'Home');
      expect(strings.welcome, 'Welcome to Nourish');
    });

    test('provides Arabic strings for the Arabic locale', () {
      const strings = AppLocalizations(Locale('ar'));

      expect(strings.home, 'الرئيسية');
      expect(strings.welcome, 'أهلاً بك في Nourish');
    });
  });

  testWidgets('starts on Home and switches to Arabic', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: NourishApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Nourish'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بك في Nourish'), findsOneWidget);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('أهلاً بك في Nourish'))),
      TextDirection.rtl,
    );
    final fabRect = tester.getRect(find.byIcon(CupertinoIcons.add));
    expect(fabRect.center.dx, greaterThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ));
  });

  testWidgets('navigates to the Progress destination', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: NourishApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress').first);
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsWidgets);
  });

  testWidgets('opens the four-item quick action sheet', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: NourishApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(CupertinoIcons.add));
    await tester.pumpAndSettle();

    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Log food'), findsOneWidget);
    expect(find.text('Log workout'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Food database'), findsOneWidget);
  });
}
