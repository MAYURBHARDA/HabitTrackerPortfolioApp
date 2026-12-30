import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';
import 'package:habit_tracker_portfolio_app/core/error/app_result.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';

import '../entities/habit.dart';

class GetHabits {
  final HabitRepository _repository;
  const GetHabits(this._repository);

  Future<AppResult<List<Habit>>> call({bool forceRefresh = false}) async {
    try {
      final habits = await _repository.getHabits(forceRefresh: forceRefresh);
      return Ok(habits);
    } on AppFailure catch (failure) {
      return Err(failure);
    }
  }
}
