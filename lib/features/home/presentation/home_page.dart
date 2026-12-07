import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../nutrition/domain/entities/food_log.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final isDark = settings.isDarkMode;
    final textColor = isDark ? AppColors.darkInk : AppColors.ink;
    final muted = isDark ? const Color(0xFFAAA9A3) : AppColors.muted;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final selectedDate = ref.watch(selectedNutritionDateProvider);
    final selectedDay = _localDate(selectedDate);
    final isToday = _sameDay(selectedDate, DateTime.now());
    final summary = ref.watch(nutritionSummaryForDateProvider(selectedDay));
    final logs = ref.watch(foodLogsForDateProvider(selectedDay));
    final goal = ref.watch(nutritionGoalProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 150),
        children: [
          Row(
            children: [
              Text(
                strings.appName,
                style: TextStyle(
                  color: textColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const Spacer(),
              Icon(CupertinoIcons.flame, color: muted, size: 18),
              const SizedBox(width: 5),
              Text('—', style: TextStyle(color: textColor, fontSize: 14)),
              const SizedBox(width: 12),
              CupertinoButton(
                padding: const EdgeInsets.all(8),
                minimumSize: const Size(36, 36),
                onPressed: () =>
                    ref.read(appSettingsProvider.notifier).toggleTheme(),
                child: Icon(CupertinoIcons.moon, color: textColor, size: 19),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(36, 36),
                onPressed: () =>
                    ref.read(appSettingsProvider.notifier).toggleLocale(),
                child: Text(
                  strings.language,
                  style: TextStyle(color: textColor, fontSize: 12),
                ),
              ),
            ],
          ),
          if (!AppConfig.isSupabaseConfigured) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: border),
              ),
              child: Text(
                strings.localPreviewHint,
                style: TextStyle(color: muted, fontSize: 11, height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: 22),
          _WeekStrip(
            strings: strings,
            selectedDate: selectedDate,
            surface: surface,
            border: border,
            textColor: textColor,
            muted: muted,
            onSelect: (date) =>
                ref.read(selectedNutritionDateProvider.notifier).select(date),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? strings.today : _displayDate(selectedDate),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => context.push('/food-search'),
                child: Text(strings.logFood),
              ),
            ],
          ),
          const SizedBox(height: 12),
          summary.when(
            loading: () => const _LoadingCard(),
            error: (error, stackTrace) => _RetryCard(
              message: strings.authFailure,
              onRetry: () =>
                  ref.invalidate(nutritionSummaryForDateProvider(selectedDay)),
            ),
            data: (value) {
              final target = goal.asData?.value?.caloriesKcal;
              final progress = target == null || target <= 0
                  ? 0.0
                  : (value.caloriesKcal / target).clamp(0.0, 1.0).toDouble();
              return Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.consumed,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          value.caloriesKcal.toStringAsFixed(0),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 42,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            bottom: 8,
                          ),
                          child: Text(
                            'kcal',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                        const Spacer(),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => context.push('/nutrition-goal'),
                          child: Text(
                            target == null ? strings.setGoal : strings.edit,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 7,
                        color: border,
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: progress,
                          child: Container(color: textColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      children: [
                        _MacroValue(
                          label: strings.protein,
                          value: value.proteinGrams,
                          muted: muted,
                          textColor: textColor,
                        ),
                        _MacroValue(
                          label: strings.carbohydrates,
                          value: value.carbohydrateGrams,
                          muted: muted,
                          textColor: textColor,
                        ),
                        _MacroValue(
                          label: strings.fat,
                          value: value.fatGrams,
                          muted: muted,
                          textColor: textColor,
                        ),
                        _MacroValue(
                          label: strings.fiber,
                          value: value.fiberGrams,
                          muted: muted,
                          textColor: textColor,
                        ),
                        _MacroValue(
                          label: strings.sugar,
                          value: value.sugarGrams,
                          muted: muted,
                          textColor: textColor,
                        ),
                        _MacroValue(
                          label: strings.sodium,
                          value: value.sodiumMilligrams,
                          muted: muted,
                          textColor: textColor,
                          unit: 'mg',
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.meals,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => context.push('/food-search'),
                child: Text(strings.addFood),
              ),
            ],
          ),
          const SizedBox(height: 8),
          logs.when(
            loading: () => const _LoadingCard(),
            error: (error, stackTrace) => _RetryCard(
              message: strings.authFailure,
              onRetry: () =>
                  ref.invalidate(foodLogsForDateProvider(selectedDay)),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      Icon(CupertinoIcons.heart, color: muted, size: 28),
                      const SizedBox(height: 10),
                      Text(
                        strings.noMealsYet,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      CupertinoButton(
                        onPressed: () => context.push('/food-search'),
                        child: Text(strings.addFood),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: items
                    .map(
                      (log) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _MealCard(
                          log: log,
                          strings: strings,
                          surface: surface,
                          border: border,
                          textColor: textColor,
                          muted: muted,
                          onItemAction: (item) => _showItemActions(
                            context,
                            ref,
                            item,
                            selectedDay,
                            strings,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.strings,
    required this.selectedDate,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.muted,
    required this.onSelect,
  });

  final AppLocalizations strings;
  final DateTime selectedDate;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color muted;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final labels = [
      strings.monday,
      strings.tuesday,
      strings.wednesday,
      strings.thursday,
      strings.friday,
      strings.saturday,
      strings.sunday,
    ];

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                strings.week,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                strings.streak,
                style: TextStyle(color: muted, fontSize: 11),
              ),
              const SizedBox(width: 6),
              Text('—', style: TextStyle(color: textColor, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(7, (index) {
              final date = monday.add(Duration(days: index));
              final selected = _sameDay(date, selectedDate);
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      labels[index],
                      style: TextStyle(color: muted, fontSize: 10),
                    ),
                    const SizedBox(height: 7),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(34, 34),
                      onPressed: () => onSelect(date),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected ? textColor : const Color(0x00000000),
                          border: Border.all(
                            color: selected ? textColor : border,
                            width: 1.2,
                          ),
                        ),
                        child: null,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _MacroValue extends StatelessWidget {
  const _MacroValue({
    required this.label,
    required this.value,
    required this.muted,
    required this.textColor,
    this.unit = 'g',
  });

  final String label;
  final double? value;
  final Color muted;
  final Color textColor;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: muted, fontSize: 10)),
        const SizedBox(height: 3),
        Text(
          value == null ? '—' : '${value!.toStringAsFixed(1)} $unit',
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.log,
    required this.strings,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.muted,
    required this.onItemAction,
  });

  final FoodLog log;
  final AppLocalizations strings;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color muted;
  final ValueChanged<FoodLogItem> onItemAction;

  @override
  Widget build(BuildContext context) {
    final title = switch (log.mealType) {
      MealType.breakfast => strings.breakfast,
      MealType.lunch => strings.lunch,
      MealType.dinner => strings.dinner,
      MealType.snack => strings.snack,
    };
    final calories = log.items.fold<double>(
      0,
      (total, item) => total + item.totalNutrition.caloriesKcal,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${calories.toStringAsFixed(0)} kcal',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...log.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.foodName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textColor, fontSize: 13),
                    ),
                  ),
                  Text(
                    '× ${item.quantity.toStringAsFixed(1)}',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    item.totalNutrition.caloriesKcal.toStringAsFixed(0),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(30, 30),
                    onPressed: () => onItemAction(item),
                    child: Icon(
                      CupertinoIcons.ellipsis,
                      color: muted,
                      size: 17,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showItemActions(
  BuildContext context,
  WidgetRef ref,
  FoodLogItem item,
  String localDate,
  AppLocalizations strings,
) {
  showCupertinoModalPopup<void>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      actions: [
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.of(sheetContext).pop();
            _showQuantityDialog(context, ref, item, localDate, strings);
          },
          child: Text(strings.edit),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () {
            Navigator.of(sheetContext).pop();
            _confirmDeleteItem(context, ref, item, localDate, strings);
          },
          child: Text(strings.delete),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(sheetContext).pop(),
        child: Text(strings.cancel),
      ),
    ),
  );
}

Future<void> _showQuantityDialog(
  BuildContext context,
  WidgetRef ref,
  FoodLogItem item,
  String localDate,
  AppLocalizations strings,
) async {
  final controller = TextEditingController(
    text: item.quantity.toStringAsFixed(1),
  );
  try {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(strings.quantity),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          CupertinoDialogAction(
            onPressed: () {
              final quantity = double.tryParse(controller.text.trim());
              if (quantity == null || !quantity.isFinite || quantity <= 0) {
                return;
              }
              Navigator.of(dialogContext).pop(true);
            },
            child: Text(strings.saveFood),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final quantity = double.parse(controller.text.trim());
    await ref
        .read(nutritionLogRepositoryProvider)
        .updateItemQuantity(
          ownerId: ref.read(nutritionOwnerIdProvider),
          itemId: item.id,
          quantity: quantity,
        );
    ref.invalidate(nutritionSummaryForDateProvider(localDate));
    ref.invalidate(foodLogsForDateProvider(localDate));
  } finally {
    controller.dispose();
  }
}

Future<void> _confirmDeleteItem(
  BuildContext context,
  WidgetRef ref,
  FoodLogItem item,
  String localDate,
  AppLocalizations strings,
) async {
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => CupertinoAlertDialog(
      title: Text(strings.delete),
      content: Text(strings.confirmDeleteItem),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.cancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(strings.delete),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await ref
      .read(nutritionLogRepositoryProvider)
      .deleteItem(ownerId: ref.read(nutritionOwnerIdProvider), itemId: item.id);
  ref.invalidate(nutritionSummaryForDateProvider(localDate));
  ref.invalidate(foodLogsForDateProvider(localDate));
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CupertinoActivityIndicator()),
    );
  }
}

class _RetryCard extends StatelessWidget {
  const _RetryCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(child: Text(message)),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onRetry,
            child: const Icon(CupertinoIcons.refresh),
          ),
        ],
      ),
    );
  }
}

bool _sameDay(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

String _localDate(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _displayDate(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day/$month';
}
