import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';
import 'package:habit_tracker_portfolio_app/features/habits/data/datasources/habit_local_source.dart';
import 'package:habit_tracker_portfolio_app/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/usecases/get_habits.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/usecases/toggle_habit.dart';
import 'package:hive/hive.dart';

import '../../../../core/error/app_result.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/add_habit.dart';

final habitsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError(
    'habitsBoxProvider must be overridden in ProviderScope',
  );
});

final habitLocalDataSourceProvider = Provider<HabitLocalDataSource>((ref) {
  return HiveHabitLocalDataSource(ref.watch(habitsBoxProvider));
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  // Wrong: ref.watch(habitLocalDataSourceProvider) expects HabitLocalDataSource,
  // not habitsBoxProvider.
  return HabitRepositoryImpl(ref.watch(habitLocalDataSourceProvider));
});

final getHabitsUseCasProvider = Provider<GetHabits>((ref) {
  return GetHabits(ref.watch(habitRepositoryProvider));
});

final toggleHabitUseCaseProvider = Provider<ToggleHabit>((ref) {
  return ToggleHabit(ref.watch(habitRepositoryProvider));
});

final addHabitUserCaseProvider = Provider<AddHabit>((ref) {
  return AddHabit(ref.watch(habitRepositoryProvider));
});

final habitActionErrorProvider =
    NotifierProvider<HabitActionErrorNotifier, AppFailure?>(
      HabitActionErrorNotifier.new,
    );

class HabitActionErrorNotifier extends Notifier<AppFailure?> {
  @override
  AppFailure? build() => null;
  void emit(AppFailure failure) => state = failure;
  void clear() => state = null;
}

final addHabitUseCaseProvider = Provider<AddHabit>((ref) {
  return AddHabit(ref.watch(habitRepositoryProvider));
});

final habitListProvider = AsyncNotifierProvider<HabitListNotifier, List<Habit>>(
  HabitListNotifier.new,
);

class HabitListNotifier extends AsyncNotifier<List<Habit>> {
  @override
  FutureOr<List<Habit>> build() async {
    final result = await ref.watch(getHabitsUseCasProvider).call();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  Future<void> toggle(Habit habit) async {
    final previous = state.value;
    if (previous == null) return;

    // 1. Optimistic update
    state = AsyncData([
      for (final item in previous)
        if (item.id == habit.id)
          item.copyWith(completedToday: !item.completedToday, isSynced: false)
        else
          item,
    ]);

    // 2. Execute use case
    final result = await ref.read(toggleHabitUseCaseProvider).call(habit);
    if (!ref.mounted) return;

    // 3 Reconcile or roll back without wiping the list
    switch (result) {
      case Ok(:final value):
        state = AsyncData([
          for (final item in state.value ?? previous)
            if (item.id == value.id) value else item,
        ]);
      case Err(:final failure):
        state = AsyncData(previous);
        ref.read(habitActionErrorProvider.notifier).emit(failure);
    }
  }

  Future<bool> add(String title) async {
    final previous = state.value ?? const <Habit>[];
    final result = await ref.read(addHabitUseCaseProvider).call(title);
    if (!ref.mounted) return false;
    switch (result) {
      case Ok(:final value):
        state = AsyncData([value, ...previous]);
        return true;
      case Err(:final failure):
        ref.read(habitActionErrorProvider.notifier).emit(failure);
        return false;
    }
  }
}
