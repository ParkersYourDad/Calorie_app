import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization/app_localizations.dart';
import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class NourishApp extends ConsumerWidget {
  const NourishApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    return CupertinoApp.router(
      title: 'Nourish',
      debugShowCheckedModeBanner: false,
      theme: settings.isDarkMode ? AppTheme.dark : AppTheme.light,
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
