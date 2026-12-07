class NutritionGoal {
  const NutritionGoal({
    required this.ownerId,
    required this.updatedAtUtc,
    this.caloriesKcal,
    this.proteinGrams,
    this.carbohydrateGrams,
    this.fatGrams,
    this.fiberGrams,
    this.sugarGrams,
    this.sodiumMilligrams,
  });

  final String ownerId;
  final double? caloriesKcal;
  final double? proteinGrams;
  final double? carbohydrateGrams;
  final double? fatGrams;
  final double? fiberGrams;
  final double? sugarGrams;
  final double? sodiumMilligrams;
  final DateTime updatedAtUtc;

  Map<String, Object?> toMap() {
    return {
      'owner_id': ownerId,
      'calories_kcal': caloriesKcal,
      'protein_g': proteinGrams,
      'carbs_g': carbohydrateGrams,
      'fat_g': fatGrams,
      'fiber_g': fiberGrams,
      'sugar_g': sugarGrams,
      'sodium_mg': sodiumMilligrams,
      'updated_at_utc': updatedAtUtc.toUtc().toIso8601String(),
    };
  }

  factory NutritionGoal.fromMap(Map<String, Object?> row) {
    return NutritionGoal(
      ownerId: row['owner_id'] as String,
      caloriesKcal: _optionalDouble(row['calories_kcal']),
      proteinGrams: _optionalDouble(row['protein_g']),
      carbohydrateGrams: _optionalDouble(row['carbs_g']),
      fatGrams: _optionalDouble(row['fat_g']),
      fiberGrams: _optionalDouble(row['fiber_g']),
      sugarGrams: _optionalDouble(row['sugar_g']),
      sodiumMilligrams: _optionalDouble(row['sodium_mg']),
      updatedAtUtc: DateTime.parse(row['updated_at_utc'] as String).toUtc(),
    );
  }

  static double? _optionalDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw const FormatException('Invalid nutrition goal value.');
  }
}
