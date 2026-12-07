import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../core/localization/app_localizations.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/nutrition/domain/entities/food.dart';
import '../features/nutrition/presentation/food_entry_page.dart';
import '../features/nutrition/presentation/food_log_composer_page.dart';
import '../features/nutrition/presentation/food_search_page.dart';
import '../features/nutrition/presentation/nutrition_goal_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/shell/presentation/app_shell.dart';

abstract final class AppRoutes {
  static const signIn = '/sign-in';
  static const home = '/home';
  static const progress = '/progress';
  static const coach = '/coach';
  static const profile = '/profile';
  static const foodSearch = '/food-search';
  static const foodEntry = '/food-entry';
  static const foodLogComposer = '/food-log/compose';
  static const nutritionGoal = '/nutrition-goal';
}

String get _initialLocation {
  if (!AppConfig.isSupabaseConfigured) return AppRoutes.home;
  return Supabase.instance.client.auth.currentSession == null
      ? AppRoutes.signIn
      : AppRoutes.home;
}

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    if (AppConfig.isSupabaseConfigured) {
      _subscription = Supabase.instance.client.auth.onAuthStateChange.listen(
        (_) => notifyListeners(),
        onError: (Object error, StackTrace stackTrace) {},
      );
    }
  }

  StreamSubscription<AuthState>? _subscription;

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

final _authRefreshNotifier = _AuthRefreshNotifier();

final GoRouter appRouter = GoRouter(
  initialLocation: _initialLocation,
  refreshListenable: _authRefreshNotifier,
  redirect: (context, state) {
    if (!AppConfig.isSupabaseConfigured) return null;

    final isSignedIn = Supabase.instance.client.auth.currentSession != null;
    final isOnSignIn = state.matchedLocation == AppRoutes.signIn;

    if (!isSignedIn && !isOnSignIn) return AppRoutes.signIn;
    if (isSignedIn && isOnSignIn) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.signIn,
      name: 'sign-in',
      pageBuilder: (context, state) =>
          CupertinoPage<void>(key: state.pageKey, child: const AuthPage()),
    ),
    GoRoute(
      path: AppRoutes.foodSearch,
      name: 'food-search',
      pageBuilder: (context, state) => CupertinoPage<void>(
        key: state.pageKey,
        child: const FoodSearchPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.foodEntry,
      name: 'food-entry',
      pageBuilder: (context, state) => CupertinoPage<void>(
        key: state.pageKey,
        child: const FoodEntryPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.nutritionGoal,
      name: 'nutrition-goal',
      pageBuilder: (context, state) => CupertinoPage<void>(
        key: state.pageKey,
        child: const NutritionGoalPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.foodLogComposer,
      name: 'food-log-composer',
      pageBuilder: (context, state) => CupertinoPage<void>(
        key: state.pageKey,
        child: FoodLogComposerPage(food: state.extra! as Food),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              pageBuilder: (context, state) => CupertinoPage<void>(
                key: state.pageKey,
                child: const HomePage(),
              ),
            ),
          ],
        ),
        _placeholderBranch(AppRoutes.progress, 'progress'),
        _placeholderBranch(AppRoutes.coach, 'coach'),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: 'profile',
              pageBuilder: (context, state) => CupertinoPage<void>(
                key: state.pageKey,
                child: const ProfilePage(),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

StatefulShellBranch _placeholderBranch(String path, String name) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        name: name,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: PlaceholderPage(routeName: name),
        ),
      ),
    ],
  );
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.routeName, super.key});

  final String routeName;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = switch (routeName) {
      'progress' => strings.progress,
      'coach' => strings.coach,
      'profile' => strings.profile,
      _ => strings.home,
    };
    return Center(child: Text(title));
  }
}
