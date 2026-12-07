import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/storage/nourish_database.dart';
import '../entities/food.dart';
import '../entities/food_log.dart';
import '../entities/nutrition_summary.dart';

class NutritionLogRepository {
  const NutritionLogRepository(this._database);

  final NourishDatabase _database;
  static const Uuid _uuid = Uuid();

  Future<FoodLog> createMealLog({
    required String ownerId,
    required MealType mealType,
    required List<FoodLogItemDraft> items,
    DateTime? eatenAt,
    String? localDate,
    int? timezoneOffsetMinutes,
    String? notes,
  }) async {
    _validateOwnerId(ownerId);
    if (items.isEmpty) {
      throw ArgumentError.value(items, 'items', 'must contain at least one item');
    }
    for (final item in items) {
      if (!item.quantity.isFinite || item.quantity <= 0) {
        throw ArgumentError.value(
          item.quantity,
          'quantity',
          'must be greater than zero',
        );
      }
    }

    final localEatenAt = eatenAt ?? DateTime.now();
    final date = localDate ?? _formatLocalDate(localEatenAt.toLocal());
    if (!_isValidLocalDate(date)) {
      throw ArgumentError.value(date, 'localDate', 'must use YYYY-MM-DD.');
    }
    final offset =
        timezoneOffsetMinutes ?? DateTime.now().timeZoneOffset.inMinutes;
    if (offset < -840 || offset > 840) {
      throw ArgumentError.value(
        offset,
        'timezoneOffsetMinutes',
        'must be within the valid UTC offset range.',
      );
    }

    final now = DateTime.now().toUtc();
    final logId = _uuid.v4();
    final log = FoodLog(
      id: logId,
      ownerId: ownerId,
      mealType: mealType,
      eatenAtUtc: localEatenAt.toUtc(),
      localDate: date,
      timezoneOffsetMinutes: offset,
      notes: _optionalTrim(notes),
      syncState: 'pending',
      createdAtUtc: now,
      updatedAtUtc: now,
    );

    final createdItems = <FoodLogItem>[];
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final draft in items) {
        await _verifyFoodOwnership(txn, ownerId, draft.food);
      }

      await txn.insert('food_logs', log.toMap());
      for (final draft in items) {
        final food = draft.food;
        final item = FoodLogItem(
          id: _uuid.v4(),
          ownerId: ownerId,
          foodLogId: logId,
          foodId: food.id,
          foodName: food.name,
          brand: food.brand,
          source: food.source,
          externalId: food.externalId,
          servingDescription: food.servingDescription,
          servingGrams: food.servingGrams,
          quantity: draft.quantity,
          nutritionPerServing: food.nutrition,
          createdAtUtc: now,
        );
        await txn.insert('food_log_items', item.toMap());
        createdItems.add(item);
      }
    });

    return FoodLog(
      id: log.id,
      ownerId: log.ownerId,
      mealType: log.mealType,
      eatenAtUtc: log.eatenAtUtc,
      localDate: log.localDate,
      timezoneOffsetMinutes: log.timezoneOffsetMinutes,
      notes: log.notes,
      syncState: log.syncState,
      createdAtUtc: log.createdAtUtc,
      updatedAtUtc: log.updatedAtUtc,
      items: createdItems,
    );
  }

  Future<List<FoodLog>> getLogsForDay({
    required String ownerId,
    required String localDate,
  }) async {
    _validateOwnerId(ownerId);
    _validateLocalDate(localDate);
    final db = await _database.database;
    final logRows = await db.query(
      'food_logs',
      where: 'owner_id = ? AND local_date = ?',
      whereArgs: [ownerId, localDate],
      orderBy: 'eaten_at_utc ASC',
    );

    final logs = <FoodLog>[];
    for (final row in logRows) {
      final itemRows = await db.query(
        'food_log_items',
        where: 'owner_id = ? AND food_log_id = ?',
        whereArgs: [ownerId, row['id']],
        orderBy: 'created_at_utc ASC',
      );
      logs.add(
        FoodLog.fromMap(
          row,
          items: itemRows.map(FoodLogItem.fromMap).toList(growable: false),
        ),
      );
    }
    return logs;
  }

  Future<NutritionSummary> getDailySummary({
    required String ownerId,
    required String localDate,
  }) async {
    _validateOwnerId(ownerId);
    _validateLocalDate(localDate);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        SUM(i.calories_per_serving_kcal * i.quantity) AS calories_kcal,
        SUM(i.protein_per_serving_g * i.quantity) AS protein_g,
        SUM(i.carbs_per_serving_g * i.quantity) AS carbs_g,
        SUM(i.fat_per_serving_g * i.quantity) AS fat_g,
        SUM(i.fiber_per_serving_g * i.quantity) AS fiber_g,
        SUM(i.sugar_per_serving_g * i.quantity) AS sugar_g,
        SUM(i.sodium_per_serving_mg * i.quantity) AS sodium_mg,
        COUNT(DISTINCT l.id) AS meal_count,
        COUNT(i.id) AS item_count
      FROM food_logs l
      INNER JOIN food_log_items i
        ON i.food_log_id = l.id AND i.owner_id = l.owner_id
      WHERE l.owner_id = ? AND l.local_date = ?
      ''',
      [ownerId, localDate],
    );
    return NutritionSummary.fromMap(localDate, rows.single);
  }

  Future<int> updateItemQuantity({
    required String ownerId,
    required String itemId,
    required double quantity,
  }) async {
    _validateOwnerId(ownerId);
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'must be greater than zero',
      );
    }

    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'food_log_items',
        columns: ['food_log_id'],
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
        limit: 1,
      );
      if (rows.isEmpty) return 0;

      final logId = rows.single['food_log_id'] as String;
      final updated = await txn.update(
        'food_log_items',
        {'quantity': quantity},
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
      );
      await _markLogPending(txn, ownerId, logId);
      return updated;
    });
  }

  Future<int> deleteItem({
    required String ownerId,
    required String itemId,
  }) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'food_log_items',
        columns: ['food_log_id'],
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
        limit: 1,
      );
      if (rows.isEmpty) return 0;

      final logId = rows.single['food_log_id'] as String;
      final deleted = await txn.delete(
        'food_log_items',
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
      );
      final remaining = Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM food_log_items '
              'WHERE food_log_id = ? AND owner_id = ?',
              [logId, ownerId],
            ),
          ) ??
          0;
      if (remaining == 0) {
        await txn.delete(
          'food_logs',
          where: 'id = ? AND owner_id = ?',
          whereArgs: [logId, ownerId],
        );
      } else {
        await _markLogPending(txn, ownerId, logId);
      }
      return deleted;
    });
  }

  Future<int> deleteLog({
    required String ownerId,
    required String logId,
  }) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.delete(
      'food_logs',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [logId, ownerId],
    );
  }

  Future<void> _markLogPending(
    Transaction txn,
    String ownerId,
    String logId,
  ) async {
    await txn.update(
      'food_logs',
      {
        'sync_state': 'pending',
        'updated_at_utc': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ? AND owner_id = ?',
      whereArgs: [logId, ownerId],
    );
  }

  Future<void> _verifyFoodOwnership(
    Transaction txn,
    String ownerId,
    Food food,
  ) async {
    final rows = await txn.query(
      'foods',
      columns: ['owner_id'],
      where: 'id = ?',
      whereArgs: [food.id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Food is not available in the local catalog.');
    }
    final foodOwnerId = rows.single['owner_id'] as String?;
    if (foodOwnerId != null && foodOwnerId != ownerId) {
      throw StateError('Food belongs to another account.');
    }
  }

  static String _formatLocalDate(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static void _validateLocalDate(String value) {
    if (!_isValidLocalDate(value)) {
      throw ArgumentError.value(value, 'localDate', 'must use YYYY-MM-DD.');
    }
  }

  static bool _isValidLocalDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return false;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return false;
    final parsed = DateTime(year, month, day);
    return parsed.year == year && parsed.month == month && parsed.day == day;
  }

  static String? _optionalTrim(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }
}
).hasMatch(date)) {
      throw ArgumentError.value(date, 'localDate', 'must use YYYY-MM-DD.');
    }
    final offset =
        timezoneOffsetMinutes ?? DateTime.now().timeZoneOffset.inMinutes;
    if (offset < -840 || offset > 840) {
      throw ArgumentError.value(
        offset,
        'timezoneOffsetMinutes',
        'must be within the valid UTC offset range.',
      );
    }

    final now = DateTime.now().toUtc();
    final logId = _uuid.v4();
    final log = FoodLog(
      id: logId,
      ownerId: ownerId,
      mealType: mealType,
      eatenAtUtc: localEatenAt.toUtc(),
      localDate: date,
      timezoneOffsetMinutes: offset,
      notes: _optionalTrim(notes),
      syncState: 'pending',
      createdAtUtc: now,
      updatedAtUtc: now,
    );

    final createdItems = <FoodLogItem>[];
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final draft in items) {
        await _verifyFoodOwnership(txn, ownerId, draft.food);
      }

      await txn.insert('food_logs', log.toMap());
      for (final draft in items) {
        final food = draft.food;
        final item = FoodLogItem(
          id: _uuid.v4(),
          ownerId: ownerId,
          foodLogId: logId,
          foodId: food.id,
          foodName: food.name,
          brand: food.brand,
          source: food.source,
          externalId: food.externalId,
          servingDescription: food.servingDescription,
          servingGrams: food.servingGrams,
          quantity: draft.quantity,
          nutritionPerServing: food.nutrition,
          createdAtUtc: now,
        );
        await txn.insert('food_log_items', item.toMap());
        createdItems.add(item);
      }
    });

    return FoodLog(
      id: log.id,
      ownerId: log.ownerId,
      mealType: log.mealType,
      eatenAtUtc: log.eatenAtUtc,
      localDate: log.localDate,
      timezoneOffsetMinutes: log.timezoneOffsetMinutes,
      notes: log.notes,
      syncState: log.syncState,
      createdAtUtc: log.createdAtUtc,
      updatedAtUtc: log.updatedAtUtc,
      items: createdItems,
    );
  }

  Future<List<FoodLog>> getLogsForDay({
    required String ownerId,
    required String localDate,
  }) async {
    _validateOwnerId(ownerId);
    _validateLocalDate(localDate);
    final db = await _database.database;
    final logRows = await db.query(
      'food_logs',
      where: 'owner_id = ? AND local_date = ?',
      whereArgs: [ownerId, localDate],
      orderBy: 'eaten_at_utc ASC',
    );

    final logs = <FoodLog>[];
    for (final row in logRows) {
      final itemRows = await db.query(
        'food_log_items',
        where: 'owner_id = ? AND food_log_id = ?',
        whereArgs: [ownerId, row['id']],
        orderBy: 'created_at_utc ASC',
      );
      logs.add(
        FoodLog.fromMap(
          row,
          items: itemRows.map(FoodLogItem.fromMap).toList(growable: false),
        ),
      );
    }
    return logs;
  }

  Future<NutritionSummary> getDailySummary({
    required String ownerId,
    required String localDate,
  }) async {
    _validateOwnerId(ownerId);
    _validateLocalDate(localDate);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        SUM(i.calories_per_serving_kcal * i.quantity) AS calories_kcal,
        SUM(i.protein_per_serving_g * i.quantity) AS protein_g,
        SUM(i.carbs_per_serving_g * i.quantity) AS carbs_g,
        SUM(i.fat_per_serving_g * i.quantity) AS fat_g,
        SUM(i.fiber_per_serving_g * i.quantity) AS fiber_g,
        SUM(i.sugar_per_serving_g * i.quantity) AS sugar_g,
        SUM(i.sodium_per_serving_mg * i.quantity) AS sodium_mg,
        COUNT(DISTINCT l.id) AS meal_count,
        COUNT(i.id) AS item_count
      FROM food_logs l
      INNER JOIN food_log_items i
        ON i.food_log_id = l.id AND i.owner_id = l.owner_id
      WHERE l.owner_id = ? AND l.local_date = ?
      ''',
      [ownerId, localDate],
    );
    return NutritionSummary.fromMap(localDate, rows.single);
  }

  Future<int> updateItemQuantity({
    required String ownerId,
    required String itemId,
    required double quantity,
  }) async {
    _validateOwnerId(ownerId);
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'must be greater than zero',
      );
    }

    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'food_log_items',
        columns: ['food_log_id'],
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
        limit: 1,
      );
      if (rows.isEmpty) return 0;

      final logId = rows.single['food_log_id'] as String;
      final updated = await txn.update(
        'food_log_items',
        {'quantity': quantity},
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
      );
      await _markLogPending(txn, ownerId, logId);
      return updated;
    });
  }

  Future<int> deleteItem({
    required String ownerId,
    required String itemId,
  }) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'food_log_items',
        columns: ['food_log_id'],
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
        limit: 1,
      );
      if (rows.isEmpty) return 0;

      final logId = rows.single['food_log_id'] as String;
      final deleted = await txn.delete(
        'food_log_items',
        where: 'id = ? AND owner_id = ?',
        whereArgs: [itemId, ownerId],
      );
      final remaining = Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM food_log_items '
              'WHERE food_log_id = ? AND owner_id = ?',
              [logId, ownerId],
            ),
          ) ??
          0;
      if (remaining == 0) {
        await txn.delete(
          'food_logs',
          where: 'id = ? AND owner_id = ?',
          whereArgs: [logId, ownerId],
        );
      } else {
        await _markLogPending(txn, ownerId, logId);
      }
      return deleted;
    });
  }

  Future<int> deleteLog({
    required String ownerId,
    required String logId,
  }) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.delete(
      'food_logs',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [logId, ownerId],
    );
  }

  Future<void> _markLogPending(
    Transaction txn,
    String ownerId,
    String logId,
  ) async {
    await txn.update(
      'food_logs',
      {
        'sync_state': 'pending',
        'updated_at_utc': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ? AND owner_id = ?',
      whereArgs: [logId, ownerId],
    );
  }

  Future<void> _verifyFoodOwnership(
    Transaction txn,
    String ownerId,
    Food food,
  ) async {
    final rows = await txn.query(
      'foods',
      columns: ['owner_id'],
      where: 'id = ?',
      whereArgs: [food.id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Food is not available in the local catalog.');
    }
    final foodOwnerId = rows.single['owner_id'] as String?;
    if (foodOwnerId != null && foodOwnerId != ownerId) {
      throw StateError('Food belongs to another account.');
    }
  }

  static String _formatLocalDate(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static void _validateLocalDate(String value) {
    if (!_isValidLocalDate(value)) {
      throw ArgumentError.value(value, 'localDate', 'must use YYYY-MM-DD.');
    }
  }

  static String? _optionalTrim(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }
}
).hasMatch(value)) {
      throw ArgumentError.value(value, 'localDate', 'must use YYYY-MM-DD.');
    }
  }

  static String? _optionalTrim(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }
}
