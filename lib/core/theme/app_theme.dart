import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const CupertinoThemeData light = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.ink,
    scaffoldBackgroundColor: AppColors.paper,
    barBackgroundColor: AppColors.paper,
    textTheme: CupertinoTextThemeData(
      primaryColor: AppColors.ink,
      textStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 16,
        height: 1.4,
      ),
    ),
  );

  static const CupertinoThemeData dark = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.darkInk,
    scaffoldBackgroundColor: AppColors.darkPaper,
    barBackgroundColor: AppColors.darkPaper,
    textTheme: CupertinoTextThemeData(
      primaryColor: AppColors.darkInk,
      textStyle: TextStyle(
        color: AppColors.darkInk,
        fontSize: 16,
        height: 1.4,
      ),
    ),
  );
}
