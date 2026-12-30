import '../entities/habit.dart';

abstract interface class HabitRepository {
  Future<List<Habit>> getHabits({bool forceRefresh = false});
  Future<Habit> toggleHabit(Habit habit);
  Future<Habit> addHabit(String title);
}
