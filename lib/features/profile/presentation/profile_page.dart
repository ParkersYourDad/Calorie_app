import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/application/auth_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? AppColors.darkInk : AppColors.ink;
    final muted = isDark ? const Color(0xFFAAA9A3) : AppColors.muted;
    final user = AppConfig.isSupabaseConfigured
        ? Supabase.instance.client.auth.currentUser
        : null;

    return CupertinoPageScaffold(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              strings.profile,
              style: TextStyle(
                color: foreground,
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 28),
            if (user != null) ...[
              Text(
                strings.signedInAs,
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                user.email ?? '',
                style: TextStyle(color: foreground, fontSize: 16),
              ),
              const SizedBox(height: 24),
              CupertinoButton(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                onPressed: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  if (context.mounted) context.go('/sign-in');
                },
                child: Text(
                  strings.signOut,
                  style: TextStyle(color: foreground),
                ),
              ),
            ] else
              Text(
                strings.authNotConfigured,
                style: TextStyle(color: muted),
              ),
          ],
        ),
      ),
    );
  }
}
