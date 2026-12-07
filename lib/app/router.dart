import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../features/shell/presentation/app_shell.dart';

abstract final class AppRoutes {
  static const home = '/home';
  static const progress = '/progress';
  static const coach = '/coach';
  static const profile = '/profile';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        _branch(AppRoutes.home, 'home'),
        _branch(AppRoutes.progress, 'progress'),
        _branch(AppRoutes.coach, 'coach'),
        _branch(AppRoutes.profile, 'profile'),
      ],
    ),
  ],
);

StatefulShellBranch _branch(String path, String name) {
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
    return Center(child: Text(routeName));
  }
}
