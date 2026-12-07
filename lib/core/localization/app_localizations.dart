import 'package:cupertino_ui/cupertino_ui.dart';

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
  String get phaseLabel =>
      isArabic ? 'الأساس جاهز للبناء' : 'A thoughtful foundation';
  String get streak => isArabic ? 'أيام الاستمرار' : 'Day streak';
  String get week => isArabic ? 'هذا الأسبوع' : 'This week';
  String get logFood => isArabic ? 'تسجيل طعام' : 'Log food';
  String get logWorkout => isArabic ? 'تسجيل تمرين' : 'Log workout';
  String get activity => isArabic ? 'النشاط' : 'Activity';
  String get foodDatabase => isArabic ? 'قاعدة الطعام' : 'Food database';
  String get quickActions => isArabic ? 'إجراءات سريعة' : 'Quick actions';
  String get comingSoon => isArabic ? 'قريباً' : 'Coming soon';
  String get close => isArabic ? 'إغلاق' : 'Close';
  String get signIn => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get createAccount => isArabic ? 'إنشاء حساب' : 'Create account';
  String get email => isArabic ? 'البريد الإلكتروني' : 'Email address';
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get switchToSignUp => isArabic
      ? 'ليس لديك حساب؟ أنشئ حساباً'
      : "Don't have an account? Create one";
  String get switchToSignIn => isArabic
      ? 'لديك حساب بالفعل؟ سجل الدخول'
      : 'Already have an account? Sign in';
  String get signOut => isArabic ? 'تسجيل الخروج' : 'Sign out';
  String get signedInAs =>
      isArabic ? 'تم تسجيل الدخول باستخدام' : 'Signed in as';
  String get authNotConfigured =>
      isArabic ? 'تسجيل الدخول غير مُعدّ بعد' : 'Sign-in is not configured yet';
  String get authConfigHint => isArabic
      ? 'أضف رابط مشروع Supabase ومفتاحه العام عند تشغيل التطبيق '
            'لتفعيل الحسابات.'
      : 'Provide your Supabase project URL and publishable key at '
            'launch to enable accounts.';
  String get authSuccess => isArabic
      ? 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيده.'
      : 'Account created. Check your email to confirm your address.';
  String get authFailure => isArabic
      ? 'تعذر إكمال العملية. تحقق من البيانات وحاول مرة أخرى.'
      : 'Could not complete that request. Check your details and try again.';
  String get emailRequired => isArabic
      ? 'أدخل عنوان بريد إلكتروني صحيحاً.'
      : 'Enter a valid email address.';
  String get passwordTooShort => isArabic
      ? 'يجب ألا تقل كلمة المرور عن 8 أحرف.'
      : 'Password must be at least 8 characters.';
  String get monday => isArabic ? 'إ' : 'M';
  String get tuesday => isArabic ? 'ث' : 'T';
  String get wednesday => isArabic ? 'ر' : 'W';
  String get thursday => isArabic ? 'خ' : 'T';
  String get friday => isArabic ? 'ج' : 'F';
  String get saturday => isArabic ? 'س' : 'S';
  String get sunday => isArabic ? 'ح' : 'S';
  String get homeSubtitle => isArabic
      ? 'رحلتك اليومية تبدأ بخطوة بسيطة.'
      : 'Your everyday wellbeing, one small step at a time.';

  String get nutritionSummary =>
      isArabic ? 'القيم الغذائية' : 'Nutrition facts';
  String get week => isArabic ? 'هذا الأسبوع' : 'This week';
  String get streak => isArabic ? 'التتابع' : 'Streak';
  String get monday => isArabic ? 'ن' : 'M';
  String get tuesday => isArabic ? 'ث' : 'T';
  String get wednesday => isArabic ? 'ر' : 'W';
  String get thursday => isArabic ? 'خ' : 'T';
  String get friday => isArabic ? 'ج' : 'F';
  String get saturday => isArabic ? 'س' : 'S';
  String get sunday => isArabic ? 'ح' : 'S';

  String get foodSearch => isArabic ? 'البحث عن الطعام' : 'Find food';
  String get searchFoods =>
      isArabic ? 'ابحث عن طعام أو علامة تجارية' : 'Search foods or brands';
  String get addFood => isArabic ? 'إضافة طعام' : 'Add food';
  String get foodName => isArabic ? 'اسم الطعام' : 'Food name';
  String get brand => isArabic ? 'العلامة التجارية' : 'Brand';
  String get servingDescription =>
      isArabic ? 'حجم الحصة' : 'Serving description';
  String get servingGrams => isArabic ? 'وزن الحصة (جم)' : 'Serving weight (g)';
  String get calories => isArabic ? 'السعرات (كيلو كالوري)' : 'Calories (kcal)';
  String get protein => isArabic ? 'البروتين (جم)' : 'Protein (g)';
  String get carbohydrates => isArabic ? 'الكربوهيدرات (جم)' : 'Carbs (g)';
  String get fat => isArabic ? 'الدهون (جم)' : 'Fat (g)';
  String get fiber => isArabic ? 'الألياف (جم)' : 'Fiber (g)';
  String get sugar => isArabic ? 'السكر (جم)' : 'Sugar (g)';
  String get sodium => isArabic ? 'الصوديوم (ملجم)' : 'Sodium (mg)';
  String get quantity => isArabic ? 'الكمية' : 'Quantity';
  String get mealType => isArabic ? 'الوجبة' : 'Meal';
  String get breakfast => isArabic ? 'الفطار' : 'Breakfast';
  String get lunch => isArabic ? 'الغداء' : 'Lunch';
  String get dinner => isArabic ? 'العشاء' : 'Dinner';
  String get snack => isArabic ? 'وجبة خفيفة' : 'Snack';
  String get logMeal => isArabic ? 'تسجيل الوجبة' : 'Log meal';
  String get saveGoal => isArabic ? 'حفظ الهدف' : 'Save goal';
  String get saveFood => isArabic ? 'حفظ الطعام' : 'Save food';
  String get noFoodsYet =>
      isArabic ? 'لا توجد أطعمة محفوظة بعد' : 'No foods saved yet';
  String get noSearchResults =>
      isArabic ? 'لم نعثر على نتائج' : 'No matching foods';
  String get addYourFirstFood => isArabic
      ? 'أضف أول طعام لك مع بياناته الغذائية.'
      : 'Add a food with its nutrition details to get started.';
  String get today => isArabic ? 'اليوم' : 'Today';
  String get consumed => isArabic ? 'تم تناوله' : 'Consumed';
  String get dailyGoal => isArabic ? 'الهدف اليومي' : 'Daily goal';
  String get setGoal => isArabic ? 'تحديد الهدف' : 'Set a goal';
  String get meals => isArabic ? 'الوجبات' : 'Meals';
  String get noMealsYet =>
      isArabic ? 'لم تسجل أي وجبات اليوم' : 'No meals logged today';
  String get mealLogged => isArabic ? 'تم تسجيل الوجبة' : 'Meal logged';
  String get foodSaved => isArabic ? 'تم حفظ الطعام' : 'Food saved';
  String get localPreview => isArabic ? 'وضع محلي تجريبي' : 'Local preview';
  String get localPreviewHint => isArabic
      ? 'البيانات محفوظة على هذا الجهاز فقط حتى يتم ربط الحساب.'
      : 'Data is stored on this device until an account is connected.';
  String get edit => isArabic ? 'تعديل' : 'Edit';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get confirmDeleteItem => isArabic ? 'هل تريد حذف هذا العنصر من الوجبة؟' : 'Remove this item from the meal?';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';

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
