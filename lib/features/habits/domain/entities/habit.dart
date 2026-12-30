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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Habit &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          completedToday == other.completedToday &&
          isSynced == other.isSynced;

  @override
  int get hashCode => Object.hash(id, title, completedToday, isSynced);
}
