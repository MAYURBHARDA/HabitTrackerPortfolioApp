import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';
import 'package:habit_tracker_portfolio_app/core/error/app_result.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';

import '../entities/habit.dart';

class AddHabit {
  final HabitRepository _repository;
  const AddHabit(this._repository);

  Future<AppResult<Habit>> call(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return const Err(CacheFailure("Habit title cannot be empty"));
    }
    if (trimmed.length > 80) {
      return const Err(CacheFailure("Habit title must be 80 chars or less"));
    }

    try {
      final created = await _repository.addHabit(trimmed);
      return Ok(created);
    } on AppFailure catch (failure) {
      return Err(failure);
    }
  }
}
