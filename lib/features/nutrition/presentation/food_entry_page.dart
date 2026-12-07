import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../application/nutrition_providers.dart';
import '../domain/entities/nutrition_facts.dart';

class FoodEntryPage extends ConsumerStatefulWidget {
  const FoodEntryPage({super.key});

  @override
  ConsumerState<FoodEntryPage> createState() => _FoodEntryPageState();
}

class _FoodEntryPageState extends ConsumerState<FoodEntryPage> {
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _serving = TextEditingController(text: '100 g');
  final _grams = TextEditingController(text: '100');
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _fiber = TextEditingController();
  final _sugar = TextEditingController();
  final _sodium = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _serving.dispose();
    _grams.dispose();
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

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(strings.addFood),
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => context.pop(),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            _Field(
              label: strings.foodName,
              controller: _name,
              placeholder: strings.foodName,
            ),
            _Field(
              label: strings.brand,
              controller: _brand,
              placeholder: strings.brand,
            ),
            _Field(
              label: strings.servingDescription,
              controller: _serving,
              placeholder: '100 g',
            ),
            _Field(
              label: strings.servingGrams,
              controller: _grams,
              placeholder: '100',
              numeric: true,
            ),
            const SizedBox(height: 12),
            Text(
              strings.nutritionSummary,
              style: CupertinoTheme.of(context)
                  .textTheme
                  .textStyle
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 12),
            _Field(
              label: strings.calories,
              controller: _calories,
              placeholder: '0',
              numeric: true,
            ),
            _Field(
              label: strings.protein,
              controller: _protein,
              placeholder: '—',
              numeric: true,
            ),
            _Field(
              label: strings.carbohydrates,
              controller: _carbs,
              placeholder: '—',
              numeric: true,
            ),
            _Field(
              label: strings.fat,
              controller: _fat,
              placeholder: '—',
              numeric: true,
            ),
            _Field(
              label: strings.fiber,
              controller: _fiber,
              placeholder: '—',
              numeric: true,
            ),
            _Field(
              label: strings.sugar,
              controller: _sugar,
              placeholder: '—',
              numeric: true,
            ),
            _Field(
              label: strings.sodium,
              controller: _sodium,
              placeholder: '—',
              numeric: true,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton.filled(
                onPressed: _saving ? null : _saveFood,
                child: _saving
                    ? const CupertinoActivityIndicator()
                    : Text(strings.saveFood),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveFood() async {
    final strings = AppLocalizations.of(context);
    final calories = double.tryParse(_calories.text.trim());
    final grams = double.tryParse(_grams.text.trim());
    final name = _name.text.trim();
    final serving = _serving.text.trim();

    if (name.isEmpty || serving.isEmpty || calories == null || grams == null) {
      await _showError(strings.authFailure);
      return;
    }

    final values = [
      _protein.text,
      _carbs.text,
      _fat.text,
      _fiber.text,
      _sugar.text,
      _sodium.text,
    ];
    final parsed = <double?>[];
    for (final value in values) {
      final trimmed = value.trim();
      final number = trimmed.isEmpty ? null : double.tryParse(trimmed);
      if (trimmed.isNotEmpty && number == null) {
        await _showError(strings.authFailure);
        return;
      }
      if (number != null && (!number.isFinite || number < 0)) {
        await _showError(strings.authFailure);
        return;
      }
      parsed.add(number);
    }

    if (!calories.isFinite || calories < 0 || !grams.isFinite || grams <= 0) {
      await _showError(strings.authFailure);
      return;
    }

    setState(() => _saving = true);
    try {
      final food = await ref.read(foodRepositoryProvider).createUserFood(
            ownerId: ref.read(nutritionOwnerIdProvider),
            name: name,
            brand: _brand.text,
            servingDescription: serving,
            servingGrams: grams,
            nutrition: NutritionFacts(
              caloriesKcal: calories,
              proteinGrams: parsed[0],
              carbohydrateGrams: parsed[1],
              fatGrams: parsed[2],
              fiberGrams: parsed[3],
              sugarGrams: parsed[4],
              sodiumMilligrams: parsed[5],
            ),
          );

      if (!mounted) return;
      ref.invalidate(foodSearchProvider(''));
      await context.push(AppRoutes.foodLogComposer, extra: food);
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
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.placeholder,
    this.numeric = false,
  });

  final String label;
  final TextEditingController controller;
  final String placeholder;
  final bool numeric;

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
            placeholder: placeholder,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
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
