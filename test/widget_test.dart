import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nourish/core/localization/app_localizations.dart';

void main() {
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
}
