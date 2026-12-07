import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../application/nutrition_providers.dart';
import '../domain/entities/food.dart';
import '../domain/entities/food_log.dart';

class FoodLogComposerPage extends ConsumerStatefulWidget {
  const FoodLogComposerPage({required this.food, super.key});

  final Food food;

  @override
  ConsumerState<FoodLogComposerPage> createState() =>
      _FoodLogComposerPageState();
}

class _FoodLogComposerPageState extends ConsumerState<FoodLogComposerPage> {
  final _quantity = TextEditingController(text: '1');
  MealType _mealType = MealType.snack;
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final quantity = double.tryParse(_quantity.text.trim()) ?? 1;
    final food = widget.food;
    final totalCalories = food.nutrition.caloriesKcal * quantity;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(strings.logFood),
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => context.pop(),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .textStyle
                        .copyWith(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    food.servingDescription,
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .textStyle
                        .copyWith(
                          color: CupertinoColors.secondaryLabel.resolveFrom(
                            context,
                          ),
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    totalCalories.toStringAsFixed(0),
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .navLargeTitleTextStyle
                        .copyWith(fontSize: 42, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    strings.calories,
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .textStyle
                        .copyWith(
                          color: CupertinoColors.secondaryLabel.resolveFrom(
                            context,
                          ),
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _SectionLabel(text: strings.quantity),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(text: strings.mealType),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: CupertinoSegmentedControl<MealType>(
                groupValue: _mealType,
                children: {
                  MealType.breakfast: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(strings.breakfast),
                  ),
                  MealType.lunch: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(strings.lunch),
                  ),
                  MealType.dinner: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(strings.dinner),
                  ),
                  MealType.snack: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(strings.snack),
                  ),
                },
                onValueChanged: (value) => setState(() => _mealType = value),
              ),
            ),
            const SizedBox(height: 26),
            _SectionLabel(text: strings.nutritionSummary),
            const SizedBox(height: 12),
            _NutrientRow(
              label: strings.protein,
              value: food.nutrition.proteinGrams,
              quantity: quantity,
            ),
            _NutrientRow(
              label: strings.carbohydrates,
              value: food.nutrition.carbohydrateGrams,
              quantity: quantity,
            ),
            _NutrientRow(
              label: strings.fat,
              value: food.nutrition.fatGrams,
              quantity: quantity,
            ),
            _NutrientRow(
              label: strings.fiber,
              value: food.nutrition.fiberGrams,
              quantity: quantity,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton.filled(
                onPressed: _saving ? null : _logFood,
                child: _saving
                    ? const CupertinoActivityIndicator()
                    : Text(strings.logMeal),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logFood() async {
    final strings = AppLocalizations.of(context);
    final quantity = double.tryParse(_quantity.text.trim());
    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      await _showMessage(strings.authFailure);
      return;
    }

    setState(() => _saving = true);
    try {
      final ownerId = ref.read(nutritionOwnerIdProvider);
      await ref.read(nutritionLogRepositoryProvider).createMealLog(
            ownerId: ownerId,
            mealType: _mealType,
            items: [
              FoodLogItemDraft(food: widget.food, quantity: quantity),
            ],
          );

      ref.invalidate(todayNutritionSummaryProvider);
      ref.invalidate(todayFoodLogsProvider);
      final now = DateTime.now();
      final dateKey = '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      ref.invalidate(nutritionSummaryForDateProvider(dateKey));
      ref.invalidate(foodLogsForDateProvider(dateKey));
      ref.read(selectedNutritionDateProvider.notifier).resetToToday();

      if (!mounted) return;
      await _showMessage(strings.mealLogged);
      if (mounted) context.go(AppRoutes.home);
    } catch (error) {
      if (mounted) await _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showMessage(String message) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context).close),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: CupertinoTheme.of(context)
          .textTheme
          .textStyle
          .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }
}

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({
    required this.label,
    required this.value,
    required this.quantity,
  });

  final String label;
  final double? value;
  final double quantity;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: CupertinoTheme.of(context)
                  .textTheme
                  .textStyle
                  .copyWith(
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    fontSize: 13,
                  ),
            ),
          ),
          Text(
            value == null ? '—' : '${(value! * quantity).toStringAsFixed(1)}',
            style: CupertinoTheme.of(context)
                .textTheme
                .textStyle
                .copyWith(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
