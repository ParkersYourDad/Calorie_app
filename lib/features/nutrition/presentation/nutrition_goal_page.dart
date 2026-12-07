import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../application/nutrition_providers.dart';
import '../../domain/entities/nutrition_goal.dart';

class NutritionGoalPage extends ConsumerStatefulWidget {
  const NutritionGoalPage({super.key});

  @override
  ConsumerState<NutritionGoalPage> createState() => _NutritionGoalPageState();
}

class _NutritionGoalPageState extends ConsumerState<NutritionGoalPage> {
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _fiber = TextEditingController();
  final _sugar = TextEditingController();
  final _sodium = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    _fiber.dispose();
    _sugar.dispose();
    _sodium.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final goal = ref.watch(nutritionGoalProvider);

    goal.whenData((value) {
      if (!_loaded && value != null) {
        _calories.text = _format(value.caloriesKcal);
        _protein.text = _format(value.proteinGrams);
        _carbs.text = _format(value.carbohydrateGrams);
        _fat.text = _format(value.fatGrams);
        _fiber.text = _format(value.fiberGrams);
        _sugar.text = _format(value.sugarGrams);
        _sodium.text = _format(value.sodiumMilligrams);
        _loaded = true;
      }
    });

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(strings.dailyGoal),
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => context.pop(),
        ),
      ),
      child: SafeArea(
        child: goal.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (error, stackTrace) => Center(
            child: Text(strings.authFailure),
          ),
          data: (_) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
            children: [
              _GoalField(label: strings.calories, controller: _calories),
              _GoalField(label: strings.protein, controller: _protein),
              _GoalField(label: strings.carbohydrates, controller: _carbs),
              _GoalField(label: strings.fat, controller: _fat),
              _GoalField(label: strings.fiber, controller: _fiber),
              _GoalField(label: strings.sugar, controller: _sugar),
              _GoalField(label: strings.sodium, controller: _sodium),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const CupertinoActivityIndicator()
                      : Text(strings.saveFood),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final strings = AppLocalizations.of(context);
    final values = [
      _calories.text,
      _protein.text,
      _carbs.text,
      _fat.text,
      _fiber.text,
      _sugar.text,
      _sodium.text,
    ];
    final parsed = <double?>[];
    for (final raw in values) {
      final value = raw.trim().isEmpty ? null : double.tryParse(raw.trim());
      if (raw.trim().isNotEmpty &&
          (value == null || !value.isFinite || value < 0)) {
        await _showError(strings.authFailure);
        return;
      }
      parsed.add(value);
    }
    if (parsed.every((value) => value == null)) {
      await _showError(strings.authFailure);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(nutritionGoalRepositoryProvider).saveGoal(
            NutritionGoal(
              ownerId: ref.read(nutritionOwnerIdProvider),
              caloriesKcal: parsed[0],
              proteinGrams: parsed[1],
              carbohydrateGrams: parsed[2],
              fatGrams: parsed[3],
              fiberGrams: parsed[4],
              sugarGrams: parsed[5],
              sodiumMilligrams: parsed[6],
              updatedAtUtc: DateTime.now().toUtc(),
            ),
          );
      ref.invalidate(nutritionGoalProvider);
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) await _showError(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showError(String message) {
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

  String _format(double? value) {
    return value == null ? '' : value.toStringAsFixed(0);
  }
}

class _GoalField extends StatelessWidget {
  const _GoalField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 2, bottom: 7),
            child: Text(
              label,
              style: CupertinoTheme.of(context)
                  .textTheme
                  .textStyle
                  .copyWith(
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          CupertinoTextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            placeholder: '—',
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ],
      ),
    );
  }
}
