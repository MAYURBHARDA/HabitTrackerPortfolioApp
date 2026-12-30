import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_portfolio_app/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/usecases/get_habits.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/usecases/toggle_habit.dart';

import '../../../../core/error/app_result.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/add_habit.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepositoryImpl();
});

final getHabitsUseCasProvider = Provider<GetHabits>((ref) {
  return GetHabits(ref.watch(habitRepositoryProvider));
});

final toggleHabitUseCaseProvider = Provider<ToggleHabit>((ref) {
  return ToggleHabit(ref.watch(habitRepositoryProvider));
});

final addHabitUseCaseProvider = Provider<AddHabit>((ref) {
  return AddHabit(ref.watch(habitRepositoryProvider));
});

final habitListProvider = AsyncNotifierProvider<HabitListNotifier, List<Habit>>(
  HabitListNotifier.new,
);

class HabitListNotifier extends AsyncNotifier<List<Habit>> {
  @override
  FutureOr<List<Habit>> build() {
    return ref.watch(habitRepositoryProvider).getHabits();
  }

  Future<void> toggle(Habit habit) async {
    final previous = state.value ?? const <Habit>[];

    state = AsyncData([
      for (final item in previous)
        if (item.id == habit.id)
          item.copyWith(completedToday: !item.completedToday, isSynced: false)
        else
          item,
    ]);

    try {
      final saved = await ref.read(habitRepositoryProvider).toggleHabit(habit);
      if (!ref.mounted) return;
      state = AsyncData([
        for (final item in state.value ?? previous)
          if (item.id == saved.id) saved else item,
      ]);
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncData(previous);
      state = AsyncError(e, st);
    }
  }

  Future<void> add(String title) async {
    final previous = state.value ?? const <Habit>[];
    final result = await ref.read(addHabitUseCaseProvider).call(title);
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        state = AsyncData([value, ...previous]);
      case Err(:final failure):
        state = AsyncError(failure, StackTrace.current);
    }
  }
}
