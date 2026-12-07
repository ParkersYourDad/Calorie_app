import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final isDark = ref.watch(appSettingsProvider).isDarkMode;
    final foreground = isDark ? AppColors.darkInk : AppColors.ink;
    final background = isDark ? AppColors.darkSurface : AppColors.surface;
    final labels = [
      strings.home,
      strings.progress,
      strings.coach,
      strings.profile,
    ];
    final icons = [
      CupertinoIcons.house,
      CupertinoIcons.chart_bar,
      CupertinoIcons.lightbulb,
      CupertinoIcons.person_crop_circle,
    ];

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(bottom: false, child: navigationShell),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.07),
                      blurRadius: 22,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  child: Row(
                    textDirection: Directionality.of(context),
                    children: List.generate(4, (index) {
                      final selected = navigationShell.currentIndex == index;
                      return Expanded(
                        child: CupertinoButton(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          onPressed: () => navigationShell.goBranch(
                            index,
                            initialLocation:
                                index == navigationShell.currentIndex,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icons[index],
                                size: 19,
                                color: foreground.withValues(
                                  alpha: selected ? 1 : 0.55,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labels[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: foreground.withValues(
                                    alpha: selected ? 1 : 0.55,
                                  ),
                                  fontSize: 10,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
          // The FAB is intentionally anchored to the physical right in RTL too.
          Positioned(
            right: 22,
            bottom: 92,
            child: SafeArea(
              top: false,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _showQuickActions(context, strings, isDark),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: foreground,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    CupertinoIcons.add,
                    semanticLabel: strings.quickActions,
                    color: background,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showQuickActions(
    BuildContext context,
    AppLocalizations strings,
    bool isDark,
  ) {
    final foreground = isDark ? AppColors.darkInk : AppColors.ink;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final actions = [
      (strings.logFood, CupertinoIcons.camera, 'food'),
      (strings.logWorkout, CupertinoIcons.bolt, 'workout'),
      (strings.activity, CupertinoIcons.chart_bar, 'activity'),
      (strings.foodDatabase, CupertinoIcons.book, 'database'),
    ];

    showCupertinoModalPopup<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.quickActions,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    minimumSize: const Size(34, 34),
                    padding: const EdgeInsets.all(6),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Icon(
                      CupertinoIcons.xmark,
                      size: 17,
                      color: foreground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: actions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.65,
                ),
                itemBuilder: (context, index) {
                  final action = actions[index];
                  return CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      if (action.$3 == 'food' || action.$3 == 'database') {
                        context.push('/food-search');
                      } else {
                        _showComingSoon(context, strings, action.$1);
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF252522)
                            : const Color(0xFFF4F4F1),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: border),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(action.$2, color: foreground, size: 21),
                          Text(
                            action.$1,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(
    BuildContext context,
    AppLocalizations strings,
    String action,
  ) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(action),
        content: Text(strings.comingSoon),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.close),
          ),
        ],
      ),
    );
  }
}
