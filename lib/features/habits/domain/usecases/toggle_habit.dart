import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';
import 'package:habit_tracker_portfolio_app/core/error/app_result.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';

import '../entities/habit.dart';

class ToggleHabit {
  final HabitRepository _repository;
  const ToggleHabit(this._repository);

  Future<AppResult<Habit>> call(Habit habit) async {
    if (habit.id.trim().isEmpty) {
      return const Err(CacheFailure("Habit id cannot be empty"));
    }
    try {
      final updated = await _repository.toggleHabit(habit);
      return Ok(updated);
    } on AppFailure catch (failure) {
      return Err(failure);
    }
  }
}
