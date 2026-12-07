import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/storage/nourish_database_provider.dart';
import '../data/repositories/food_repository.dart';
import '../data/repositories/nutrition_goal_repository.dart';
import '../data/repositories/nutrition_log_repository.dart';
import '../domain/entities/food.dart';
import '../domain/entities/food_log.dart';
import '../domain/entities/nutrition_goal.dart';
import '../domain/entities/nutrition_summary.dart';

class SelectedNutritionDateController extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void select(DateTime value) {
    state = DateTime(value.year, value.month, value.day);
  }

  void resetToToday() {
    state = DateTime.now();
  }
}

final selectedNutritionDateProvider =
    NotifierProvider<SelectedNutritionDateController, DateTime>(
  SelectedNutritionDateController.new,
);

const String localPreviewOwnerId = 'local-preview';

final nutritionOwnerIdProvider = Provider<String>((ref) {
  if (!AppConfig.isSupabaseConfigured) return localPreviewOwnerId;
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) {
    throw StateError('A signed-in account is required for nutrition data.');
  }
  return userId;
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  return FoodRepository(ref.watch(nourishDatabaseProvider));
});

final nutritionLogRepositoryProvider = Provider<NutritionLogRepository>((ref) {
  return NutritionLogRepository(ref.watch(nourishDatabaseProvider));
});

final nutritionGoalRepositoryProvider = Provider<NutritionGoalRepository>((
  ref,
) {
  return NutritionGoalRepository(ref.watch(nourishDatabaseProvider));
});

final foodSearchProvider =
    FutureProvider.autoDispose.family<List<Food>, String>((ref, query) {
      final ownerId = ref.watch(nutritionOwnerIdProvider);
      return ref
          .watch(foodRepositoryProvider)
          .searchFoods(ownerId, query);
    });

final todayFoodLogsProvider = FutureProvider.autoDispose<List<FoodLog>>((
  ref,
) {
  final ownerId = ref.watch(nutritionOwnerIdProvider);
  final now = DateTime.now();
  return ref.watch(nutritionLogRepositoryProvider).getLogsForDay(
        ownerId: ownerId,
        localDate: _localDate(now),
      );
});

final todayNutritionSummaryProvider =
    FutureProvider.autoDispose<NutritionSummary>((ref) {
      final ownerId = ref.watch(nutritionOwnerIdProvider);
      final localDate = _localDate(DateTime.now());
      return ref.watch(nutritionLogRepositoryProvider).getDailySummary(
            ownerId: ownerId,
            localDate: localDate,
          );
    });


final foodLogsForDateProvider =
    FutureProvider.autoDispose.family<List<FoodLog>, String>((ref, localDate) {
  final ownerId = ref.watch(nutritionOwnerIdProvider);
  return ref.watch(nutritionLogRepositoryProvider).getLogsForDay(
        ownerId: ownerId,
        localDate: localDate,
      );
});

final nutritionSummaryForDateProvider =
    FutureProvider.autoDispose.family<NutritionSummary, String>((ref, localDate) {
  final ownerId = ref.watch(nutritionOwnerIdProvider);
  return ref.watch(nutritionLogRepositoryProvider).getDailySummary(
        ownerId: ownerId,
        localDate: localDate,
      );
});

final nutritionGoalProvider =
    FutureProvider.autoDispose<NutritionGoal?>((ref) {
      final ownerId = ref.watch(nutritionOwnerIdProvider);
      return ref.watch(nutritionGoalRepositoryProvider).getGoal(ownerId);
    });

String _localDate(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
