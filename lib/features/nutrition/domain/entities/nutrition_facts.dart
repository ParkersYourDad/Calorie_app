class NutritionFacts {
  const NutritionFacts({
    required this.caloriesKcal,
    this.proteinGrams,
    this.carbohydrateGrams,
    this.fatGrams,
    this.fiberGrams,
    this.sugarGrams,
    this.sodiumMilligrams,
  });

  final double caloriesKcal;
  final double? proteinGrams;
  final double? carbohydrateGrams;
  final double? fatGrams;
  final double? fiberGrams;
  final double? sugarGrams;
  final double? sodiumMilligrams;

  NutritionFacts multipliedBy(double quantity) {
    return NutritionFacts(
      caloriesKcal: caloriesKcal * quantity,
      proteinGrams: _multiply(proteinGrams, quantity),
      carbohydrateGrams: _multiply(carbohydrateGrams, quantity),
      fatGrams: _multiply(fatGrams, quantity),
      fiberGrams: _multiply(fiberGrams, quantity),
      sugarGrams: _multiply(sugarGrams, quantity),
      sodiumMilligrams: _multiply(sodiumMilligrams, quantity),
    );
  }

  Map<String, Object?> toFoodColumns() {
    return {
      'calories_kcal': caloriesKcal,
      'protein_g': proteinGrams,
      'carbs_g': carbohydrateGrams,
      'fat_g': fatGrams,
      'fiber_g': fiberGrams,
      'sugar_g': sugarGrams,
      'sodium_mg': sodiumMilligrams,
    };
  }

  Map<String, Object?> toLogItemColumns() {
    return {
      'calories_per_serving_kcal': caloriesKcal,
      'protein_per_serving_g': proteinGrams,
      'carbs_per_serving_g': carbohydrateGrams,
      'fat_per_serving_g': fatGrams,
      'fiber_per_serving_g': fiberGrams,
      'sugar_per_serving_g': sugarGrams,
      'sodium_per_serving_mg': sodiumMilligrams,
    };
  }

  factory NutritionFacts.fromFoodRow(Map<String, Object?> row) {
    return NutritionFacts(
      caloriesKcal: _requiredDouble(row, 'calories_kcal'),
      proteinGrams: _optionalDouble(row, 'protein_g'),
      carbohydrateGrams: _optionalDouble(row, 'carbs_g'),
      fatGrams: _optionalDouble(row, 'fat_g'),
      fiberGrams: _optionalDouble(row, 'fiber_g'),
      sugarGrams: _optionalDouble(row, 'sugar_g'),
      sodiumMilligrams: _optionalDouble(row, 'sodium_mg'),
    );
  }

  factory NutritionFacts.fromLogItemRow(Map<String, Object?> row) {
    return NutritionFacts(
      caloriesKcal: _requiredDouble(row, 'calories_per_serving_kcal'),
      proteinGrams: _optionalDouble(row, 'protein_per_serving_g'),
      carbohydrateGrams: _optionalDouble(row, 'carbs_per_serving_g'),
      fatGrams: _optionalDouble(row, 'fat_per_serving_g'),
      fiberGrams: _optionalDouble(row, 'fiber_per_serving_g'),
      sugarGrams: _optionalDouble(row, 'sugar_per_serving_g'),
      sodiumMilligrams: _optionalDouble(row, 'sodium_per_serving_mg'),
    );
  }

  static double _requiredDouble(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is num) return value.toDouble();
    throw FormatException('Missing or invalid numeric field: $key');
  }

  static double? _optionalDouble(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw FormatException('Invalid numeric field: $key');
  }

  static double? _multiply(double? value, double quantity) {
    return value == null ? null : value * quantity;
  }
}
