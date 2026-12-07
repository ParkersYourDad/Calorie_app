import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/nourish_database.dart';
import '../../domain/entities/nutrition_goal.dart';

class NutritionGoalRepository {
  const NutritionGoalRepository(this._database);

  final NourishDatabase _database;

  Future<NutritionGoal?> getGoal(String ownerId) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    final rows = await db.query(
      'nutrition_goals',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return NutritionGoal.fromMap(rows.single);
  }

  Future<void> saveGoal(NutritionGoal goal) async {
    _validateOwnerId(goal.ownerId);
    final db = await _database.database;
    await db.insert(
      'nutrition_goals',
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteGoal(String ownerId) async {
    _validateOwnerId(ownerId);
    final db = await _database.database;
    return db.delete(
      'nutrition_goals',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
    );
  }

  static void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }
}
