import 'package:flutter/cupertino.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String get appName => 'Nourish';
  String get home => isArabic ? 'الرئيسية' : 'Home';
  String get progress => isArabic ? 'التقدم' : 'Progress';
  String get coach => isArabic ? 'المساعد' : 'AI Coach';
  String get profile => isArabic ? 'الملف الشخصي' : 'Profile';
  String get welcome => isArabic ? 'أهلاً بك في Nourish' : 'Welcome to Nourish';
  String get foundation => isArabic
      ? 'مساحة هادئة لعادات صحية تدوم.'
      : 'A calmer space for habits that last.';
  String get language => isArabic ? 'English' : 'العربية';
  String get phaseLabel => isArabic ? 'الأساس جاهز للبناء' : 'A thoughtful foundation';
  String get streak => isArabic ? 'أيام الاستمرار' : 'Day streak';
  String get week => isArabic ? 'هذا الأسبوع' : 'This week';
  String get logFood => isArabic ? 'تسجيل طعام' : 'Log food';
  String get logWorkout => isArabic ? 'تسجيل تمرين' : 'Log workout';
  String get activity => isArabic ? 'النشاط' : 'Activity';
  String get foodDatabase => isArabic ? 'قاعدة الطعام' : 'Food database';
  String get quickActions => isArabic ? 'إجراءات سريعة' : 'Quick actions';
  String get comingSoon => isArabic ? 'قريباً' : 'Coming soon';
  String get close => isArabic ? 'إغلاق' : 'Close';
  String get monday => isArabic ? 'ن' : 'M';
  String get tuesday => isArabic ? 'ث' : 'T';
  String get wednesday => isArabic ? 'ر' : 'W';
  String get thursday => isArabic ? 'خ' : 'T';
  String get friday => isArabic ? 'ج' : 'F';
  String get saturday => isArabic ? 'س' : 'S';
  String get sunday => isArabic ? 'ح' : 'S';
  String get homeSubtitle => isArabic
      ? 'رحلتك اليومية تبدأ بخطوة بسيطة.'
      : 'Your everyday wellbeing, one small step at a time.';

  static AppLocalizations of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return AppLocalizations(locale);
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ar';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
