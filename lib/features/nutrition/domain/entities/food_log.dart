import 'food.dart';
import 'nutrition_facts.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

class FoodLogItemDraft {
  const FoodLogItemDraft({
    required this.food,
    this.quantity = 1,
  });

  final Food food;
  final double quantity;
}

class FoodLogItem {
  const FoodLogItem({
    required this.id,
    required this.ownerId,
    required this.foodLogId,
    required this.foodName,
    required this.source,
    required this.servingDescription,
    required this.servingGrams,
    required this.quantity,
    required this.nutritionPerServing,
    required this.createdAtUtc,
    this.foodId,
    this.brand,
    this.externalId,
  });

  final String id;
  final String ownerId;
  final String foodLogId;
  final String? foodId;
  final String foodName;
  final String? brand;
  final String source;
  final String? externalId;
  final String servingDescription;
  final double servingGrams;
  final double quantity;
  final NutritionFacts nutritionPerServing;
  final DateTime createdAtUtc;

  NutritionFacts get totalNutrition => nutritionPerServing.multipliedBy(quantity);

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'food_log_id': foodLogId,
      'food_id': foodId,
      'food_name': foodName,
      'brand': brand,
      'source': source,
      'external_id': externalId,
      'serving_description': servingDescription,
      'serving_grams': servingGrams,
      'quantity': quantity,
      ...nutritionPerServing.toLogItemColumns(),
      'created_at_utc': createdAtUtc.toUtc().toIso8601String(),
    };
  }

  factory FoodLogItem.fromMap(Map<String, Object?> row) {
    return FoodLogItem(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      foodLogId: row['food_log_id'] as String,
      foodId: row['food_id'] as String?,
      foodName: row['food_name'] as String,
      brand: row['brand'] as String?,
      source: row['source'] as String,
      externalId: row['external_id'] as String?,
      servingDescription: row['serving_description'] as String,
      servingGrams: (row['serving_grams'] as num).toDouble(),
      quantity: (row['quantity'] as num).toDouble(),
      nutritionPerServing: NutritionFacts.fromLogItemRow(row),
      createdAtUtc: DateTime.parse(row['created_at_utc'] as String).toUtc(),
    );
  }
}

class FoodLog {
  const FoodLog({
    required this.id,
    required this.ownerId,
    required this.mealType,
    required this.eatenAtUtc,
    required this.localDate,
    required this.timezoneOffsetMinutes,
    required this.syncState,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.notes,
    this.items = const [],
  });

  final String id;
  final String ownerId;
  final MealType mealType;
  final DateTime eatenAtUtc;
  final String localDate;
  final int timezoneOffsetMinutes;
  final String syncState;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final String? notes;
  final List<FoodLogItem> items;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'meal_type': mealType.name,
      'eaten_at_utc': eatenAtUtc.toUtc().toIso8601String(),
      'local_date': localDate,
      'timezone_offset_minutes': timezoneOffsetMinutes,
      'notes': notes,
      'sync_state': syncState,
      'created_at_utc': createdAtUtc.toUtc().toIso8601String(),
      'updated_at_utc': updatedAtUtc.toUtc().toIso8601String(),
    };
  }

  factory FoodLog.fromMap(
    Map<String, Object?> row, {
    List<FoodLogItem> items = const [],
  }) {
    return FoodLog(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      mealType: MealType.values.byName(row['meal_type'] as String),
      eatenAtUtc: DateTime.parse(row['eaten_at_utc'] as String).toUtc(),
      localDate: row['local_date'] as String,
      timezoneOffsetMinutes: row['timezone_offset_minutes'] as int,
      notes: row['notes'] as String?,
      syncState: row['sync_state'] as String,
      createdAtUtc: DateTime.parse(row['created_at_utc'] as String).toUtc(),
      updatedAtUtc: DateTime.parse(row['updated_at_utc'] as String).toUtc(),
      items: items,
    );
  }
}
