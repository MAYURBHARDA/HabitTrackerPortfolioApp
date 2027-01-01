import 'package:habit_tracker_portfolio_app/features/habits/data/model/habit_dto.dart';
import 'package:hive/hive.dart';

import '../../../../core/error/app_failure.dart';

abstract interface class HabitLocalDataSource {
  Future<List<HabitDto>> getHabits();
  Future<void> upsertHabit(HabitDto dto);
  Future<void> seedDefaultsIfEmpty(List<HabitDto> defaults);
}

class HiveHabitLocalDataSource implements HabitLocalDataSource {
  final Box _box;

  const HiveHabitLocalDataSource(this._box);

  @override
  Future<List<HabitDto>> getHabits() async {
    try {
      final habits = <HabitDto>[];
      for (final raw in _box.values) {
        final dto = HabitDto.fromMap(raw);
        if (dto.id.isNotEmpty) {
          habits.add(dto);
        }
      }
      return List<HabitDto>.unmodifiable(habits);
    } catch (e) {
      throw CacheFailure('Failed to read habits from local storage: $e');
    }
  }

  @override
  Future<void> upsertHabit(HabitDto dto) async {
    try {
      await _box.put(dto.id, dto.toMap());
    } catch (e) {
      throw CacheFailure('Failed to save habit locally: $e');
    }
  }

  @override
  Future<void> seedDefaultsIfEmpty(List<HabitDto> defaults) async {
    try {
      if (_box.isNotEmpty) return;
      final entries = <String, Map<String, dynamic>>{
        for (final dto in defaults) dto.id: dto.toMap(),
      };
      await _box.putAll(entries);
    } catch (e) {
      throw CacheFailure('Failed to seed default habits: $e');
    }
  }
}
