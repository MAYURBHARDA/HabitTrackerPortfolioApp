import 'package:habit_tracker_portfolio_app/features/habits/data/datasources/habit_local_source.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';

import '../model/habit_dto.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitLocalDataSource _localDataSource;
  HabitRepositoryImpl(this._localDataSource);

  static const List<HabitDto> _defaultHabits = [
    HabitDto(
      id: "seed_1",
      title: "Write 1 Riverpod unit test",
      completedToday: false,
      isSynced: true,
    ),
    HabitDto(
      id: "seed_2",
      title: "Profile on physical Android",
      completedToday: false,
      isSynced: true,
    ),
  ];

  @override
  Future<List<Habit>> getHabits({bool forceRefresh = false}) async {
    await _localDataSource.seedDefaultsIfEmpty(_defaultHabits);
    final dtos = await _localDataSource.getHabits();
    return dtos.map((dto) => dto.toEntity()).toList(growable: false);
  }

  @override
  Future<Habit> toggleHabit(Habit habit) async {
    final updated = habit.copyWith(
      completedToday: !habit.completedToday,
      isSynced: false,
    );
    await _localDataSource.upsertHabit(HabitDto.fromEntity(updated));
    return updated;
  }

  @override
  Future<Habit> addHabit(String title) async {
    final created = Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      completedToday: false,
      isSynced: false,
    );
    await _localDataSource.upsertHabit(HabitDto.fromEntity(created));
    return created;
  }
}
