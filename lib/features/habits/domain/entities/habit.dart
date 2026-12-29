class Habit {
  final String id;
  final String title;
  final bool completedToday;
  final bool isSynced;

  const Habit({
    required this.id,
    required this.title,
    this.completedToday = false,
    this.isSynced = true,
  });

  Habit copyWith({
    String? id,
    String? title,
    bool? completedToday,
    bool? isSynced,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      completedToday: completedToday ?? this.completedToday,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
