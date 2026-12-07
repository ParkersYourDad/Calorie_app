import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nourish/core/storage/nourish_database.dart';
import 'package:nourish/features/nutrition/data/repositories/food_repository.dart';
import 'package:nourish/features/nutrition/data/repositories/nutrition_goal_repository.dart';
import 'package:nourish/features/nutrition/data/repositories/nutrition_log_repository.dart';
import 'package:nourish/features/nutrition/domain/entities/food.dart';
import 'package:nourish/features/nutrition/domain/entities/food_log.dart';
import 'package:nourish/features/nutrition/domain/entities/nutrition_facts.dart';
import 'package:nourish/features/nutrition/domain/entities/nutrition_goal.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory temporaryDirectory;
  late NourishDatabase database;
  late FoodRepository foodRepository;
  late NutritionLogRepository logRepository;
  late NutritionGoalRepository goalRepository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp('nourish-db-');
    database = NourishDatabase(
      factory: databaseFactoryFfi,
      databasePath: '${temporaryDirectory.path}/nourish-test.db',
    );
    foodRepository = FoodRepository(database);
    logRepository = NutritionLogRepository(database);
    goalRepository = NutritionGoalRepository(database);
  });

  tearDown(() async {
    await database.close();
    await temporaryDirectory.delete(recursive: true);
  });

  test('creates the versioned schema and enables foreign keys', () async {
    final db = await database.database;
    final version = await db.getVersion();
    final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');

    expect(version, NourishDatabase.schemaVersion);
    expect(foreignKeys.single['foreign_keys'], 1);
  });

  test('food search only returns shared and current-owner foods', () async {
    final ownerFood = await foodRepository.createUserFood(
      ownerId: 'owner-a',
      name: 'My oats',
      servingDescription: '1 bowl',
      servingGrams: 80,
      nutrition: const NutritionFacts(
        caloriesKcal: 300,
        proteinGrams: 10,
        carbohydrateGrams: 50,
        fatGrams: 6,
      ),
    );
    final sharedFood = _sharedFood('Shared rice');

    await foodRepository.saveCatalogFood(sharedFood);

    final ownerResults = await foodRepository.searchFoods('owner-a', '');
    final otherResults = await foodRepository.searchFoods('owner-b', '');

    expect(ownerResults.map((food) => food.id), contains(ownerFood.id));
    expect(ownerResults.map((food) => food.id), contains(sharedFood.id));
    expect(otherResults.map((food) => food.id), isNot(contains(ownerFood.id)));
    expect(otherResults.map((food) => food.id), contains(sharedFood.id));
  });

  test(
    'meal writes are transactional and daily totals scale by quantity',
    () async {
      final food = await foodRepository.createUserFood(
        ownerId: 'owner-a',
        name: 'Greek yogurt',
        servingDescription: '170 g cup',
        servingGrams: 170,
        nutrition: const NutritionFacts(
          caloriesKcal: 120,
          proteinGrams: 17,
          carbohydrateGrams: 8,
          fatGrams: 3,
          sugarGrams: 6,
          sodiumMilligrams: 60,
        ),
      );

      final log = await logRepository.createMealLog(
        ownerId: 'owner-a',
        mealType: MealType.breakfast,
        localDate: '2026-12-07',
        items: [FoodLogItemDraft(food: food, quantity: 2)],
      );

      final summary = await logRepository.getDailySummary(
        ownerId: 'owner-a',
        localDate: '2026-12-07',
      );

      expect(log.items, hasLength(1));
      expect(summary.caloriesKcal, 240);
      expect(summary.proteinGrams, 34);
      expect(summary.carbohydrateGrams, 16);
      expect(summary.fatGrams, 6);
      expect(summary.mealCount, 1);
      expect(summary.itemCount, 1);
      expect(summary.sugarGrams, 12);
      expect(summary.sodiumMilligrams, 120);

      final updated = await logRepository.updateItemQuantity(
        ownerId: 'owner-a',
        itemId: log.items.single.id,
        quantity: 1.5,
      );
      final updatedSummary = await logRepository.getDailySummary(
        ownerId: 'owner-a',
        localDate: '2026-12-07',
      );
      expect(updated, 1);
      expect(updatedSummary.caloriesKcal, 180);
    },
  );

  test('logged nutrition snapshots do not change with catalog edits', () async {
    final food = await foodRepository.createUserFood(
      ownerId: 'owner-a',
      name: 'Apple',
      servingDescription: '1 medium',
      servingGrams: 182,
      nutrition: const NutritionFacts(caloriesKcal: 95),
    );

    await logRepository.createMealLog(
      ownerId: 'owner-a',
      mealType: MealType.snack,
      localDate: '2026-12-07',
      items: [FoodLogItemDraft(food: food)],
    );

    final db = await database.database;
    await db.update(
      'foods',
      {'name': 'Renamed apple', 'calories_kcal': 150},
      where: 'id = ?',
      whereArgs: [food.id],
    );

    final logs = await logRepository.getLogsForDay(
      ownerId: 'owner-a',
      localDate: '2026-12-07',
    );
    final summary = await logRepository.getDailySummary(
      ownerId: 'owner-a',
      localDate: '2026-12-07',
    );

    expect(logs.single.items.single.foodName, 'Apple');
    expect(summary.caloriesKcal, 95);
  });

  test('another account cannot log a private food', () async {
    final food = await foodRepository.createUserFood(
      ownerId: 'owner-a',
      name: 'Private recipe',
      servingDescription: '1 portion',
      servingGrams: 100,
      nutrition: const NutritionFacts(caloriesKcal: 250),
    );

    await expectLater(
      logRepository.createMealLog(
        ownerId: 'owner-b',
        mealType: MealType.lunch,
        items: [FoodLogItemDraft(food: food)],
      ),
      throwsStateError,
    );

    final logs = await logRepository.getLogsForDay(
      ownerId: 'owner-b',
      localDate: _today(),
    );
    expect(logs, isEmpty);
  });

  test('deleting the last item removes its empty meal log', () async {
    final food = await foodRepository.createUserFood(
      ownerId: 'owner-a',
      name: 'Banana',
      servingDescription: '1 medium',
      servingGrams: 118,
      nutrition: const NutritionFacts(caloriesKcal: 105),
    );
    final log = await logRepository.createMealLog(
      ownerId: 'owner-a',
      mealType: MealType.snack,
      items: [FoodLogItemDraft(food: food)],
    );

    final deleted = await logRepository.deleteItem(
      ownerId: 'owner-a',
      itemId: log.items.single.id,
    );
    final logs = await logRepository.getLogsForDay(
      ownerId: 'owner-a',
      localDate: log.localDate,
    );

    expect(deleted, 1);
    expect(logs, isEmpty);
  });

  test('nutrition goals are saved and isolated by owner', () async {
    final goal = NutritionGoal(
      ownerId: 'owner-a',
      caloriesKcal: 2100,
      proteinGrams: 130,
      carbohydrateGrams: 220,
      fatGrams: 70,
      updatedAtUtc: DateTime.utc(2026, 12, 7),
    );

    await goalRepository.saveGoal(goal);

    expect((await goalRepository.getGoal('owner-a'))?.caloriesKcal, 2100);
    expect(await goalRepository.getGoal('owner-b'), isNull);
  });
}

String _today() {
  final now = DateTime.now();
  return '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}

Food _sharedFood(String name) {
  final now = DateTime.now().toUtc();
  return Food(
    id: 'shared-food-${name.toLowerCase().replaceAll(' ', '-')}',
    source: 'test-fixture',
    name: name,
    servingDescription: '100 g',
    servingGrams: 100,
    nutrition: const NutritionFacts(caloriesKcal: 130),
    isUserCreated: false,
    createdAtUtc: now,
    updatedAtUtc: now,
  );
}
