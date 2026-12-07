class NutritionSummary {
  const NutritionSummary({
    required this.localDate,
    required this.caloriesKcal,
    required this.mealCount,
    required this.itemCount,
    this.proteinGrams,
    this.carbohydrateGrams,
    this.fatGrams,
    this.fiberGrams,
    this.sugarGrams,
    this.sodiumMilligrams,
  });

  final String localDate;
  final double caloriesKcal;
  final double? proteinGrams;
  final double? carbohydrateGrams;
  final double? fatGrams;
  final double? fiberGrams;
  final double? sugarGrams;
  final double? sodiumMilligrams;
  final int mealCount;
  final int itemCount;

  factory NutritionSummary.fromMap(
    String localDate,
    Map<String, Object?> row,
  ) {
    return NutritionSummary(
      localDate: localDate,
      caloriesKcal: _number(row['calories_kcal']) ?? 0,
      proteinGrams: _number(row['protein_g']),
      carbohydrateGrams: _number(row['carbs_g']),
      fatGrams: _number(row['fat_g']),
      fiberGrams: _number(row['fiber_g']),
      sugarGrams: _number(row['sugar_g']),
      sodiumMilligrams: _number(row['sodium_mg']),
      mealCount: (row['meal_count'] as num?)?.toInt() ?? 0,
      itemCount: (row['item_count'] as num?)?.toInt() ?? 0,
    );
  }

  static double? _number(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw const FormatException('Invalid daily nutrition total.');
  }
}
