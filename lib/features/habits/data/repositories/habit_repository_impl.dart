import 'package:habit_tracker_portfolio_app/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker_portfolio_app/features/habits/domain/repositories/habit_repository.dart';

class HabitRepositoryImpl implements HabitRepository {
  final List<Habit> _localCache = [
    const Habit(id: "1", title: "Write 1 Riverpod unit test"),
    const Habit(id: "2", title: "Profile on physical Android"),
  ];

  @override
  Future<List<Habit>> getHabits({bool forceRefresh = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_localCache);
  }

  @override
  Future<Habit> toggleHabit(Habit habit) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    // Uncomment to test rollback + snackBar;
    // throw const CacheFailure('Simulated local write failure');

    final updated = habit.copyWith(
      completedToday: !habit.completedToday,
      isSynced: false,
    );
    final index = _localCache.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _localCache[index] = updated;
    }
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
    _localCache.insert(0, created);
    return created;
  }
}
