import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/storage/nourish_database.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/nutrition_facts.dart';

class FoodRepository {
  const FoodRepository(this._database);

  final NourishDatabase _database;
  static const Uuid _uuid = Uuid();

  Future<List<Food>> searchFoods(
    String ownerId,
    String query, {
    int limit = 30,
  }) async {
    _validateOwnerId(ownerId);
    if (limit <= 0) return <Food>[];

    final normalizedQuery = query.trim();
    final db = await _database.database;
    final rows = normalizedQuery.isEmpty
        ? await db.query(
            'foods',
            where: 'owner_id IS NULL OR owner_id = ?',
            whereArgs: [ownerId],
            orderBy: 'name COLLATE NOCASE ASC',
            limit: limit,
          )
        : await db.query(
            'foods',
            where: '''
              (owner_id IS NULL OR owner_id = ?)
              AND (
                name LIKE ? COLLATE NOCASE
                OR name_ar LIKE ?
                OR brand LIKE ? COLLATE NOCASE
                OR barcode = ?
              )
            ''',
            whereArgs: [
              ownerId,
              '%$normalizedQuery%',
              '%$normalizedQuery%',
              '%$normalizedQuery%',
              normalizedQuery,
            ],
            orderBy: 'name COLLATE NOCASE ASC',
            limit: limit,
          );

    return rows.map(Food.fromMap).toList(growable: false);
  }

  Future<Food?> getFoodById(String ownerId, String foodId) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    final rows = await db.query(
      'foods',
      where: 'id = ? AND (owner_id IS NULL OR owner_id = ?)',
      whereArgs: [foodId, ownerId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Food.fromMap(rows.single);
  }

  Future<Food> createUserFood({
    required String ownerId,
    required String name,
    required String servingDescription,
    required double servingGrams,
    required NutritionFacts nutrition,
    String? brand,
    String? barcode,
    String? nameArabic,
  }) async {
    _validateOwnerId(ownerId);
    _validateNutrition(nutrition);
    _validateFoodInput(
      name: name,
      servingDescription: servingDescription,
      servingGrams: servingGrams,
    );

    final now = DateTime.now().toUtc();
    final food = Food(
      id: _uuid.v4(),
      ownerId: ownerId,
      source: 'user',
      barcode: _optionalTrim(barcode),
      name: name.trim(),
      nameArabic: _optionalTrim(nameArabic),
      brand: _optionalTrim(brand),
      servingDescription: servingDescription.trim(),
      servingGrams: servingGrams,
      nutrition: nutrition,
      isUserCreated: true,
      createdAtUtc: now,
      updatedAtUtc: now,
    );

    final db = await _database.database;
    await db.insert('foods', food.toMap());
    return food;
  }

  Future<void> saveCatalogFood(Food food) async {
    if (food.isUserCreated || food.ownerId != null) {
      throw ArgumentError('Catalog foods must be shared and provider-sourced.');
    }
    _validateNutrition(food.nutrition);
    _validateFoodInput(
      name: food.name,
      servingDescription: food.servingDescription,
      servingGrams: food.servingGrams,
    );
    final db = await _database.database;
    await db.insert(
      'foods',
      food.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteUserFood(String ownerId, String foodId) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.delete(
      'foods',
      where: 'id = ? AND owner_id = ? AND is_user_created = 1',
      whereArgs: [foodId, ownerId],
    );
  }

  static void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }

  static void _validateFoodInput({
    required String name,
    required String servingDescription,
    required double servingGrams,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (servingDescription.trim().isEmpty) {
      throw ArgumentError.value(
        servingDescription,
        'servingDescription',
        'must not be empty',
      );
    }
    if (!servingGrams.isFinite || servingGrams <= 0) {
      throw ArgumentError.value(
        servingGrams,
        'servingGrams',
        'must be greater than zero',
      );
    }
  }

  static void _validateNutrition(NutritionFacts nutrition) {
    final List<double?> values = [
      nutrition.caloriesKcal,
      nutrition.proteinGrams,
      nutrition.carbohydrateGrams,
      nutrition.fatGrams,
      nutrition.fiberGrams,
      nutrition.sugarGrams,
      nutrition.sodiumMilligrams,
    ];
    if (values.any(
      (value) => value != null && (!value.isFinite || value < 0),
    )) {
      throw ArgumentError('Nutrition values must be finite and non-negative.');
    }
  }

  static String? _optionalTrim(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
