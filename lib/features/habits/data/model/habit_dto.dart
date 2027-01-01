import '../../domain/entities/habit.dart';

class HabitDto {
  final String id;
  final String title;
  final bool completedToday;
  final bool isSynced;

  const HabitDto({
    required this.id,
    required this.title,
    required this.completedToday,
    required this.isSynced,
  });

  factory HabitDto.fromEntity(Habit entity) {
    return HabitDto(
      id: entity.id,
      title: entity.title,
      completedToday: entity.completedToday,
      isSynced: entity.isSynced,
    );
  }

  Habit toEntity() {
    return Habit(
      id: id,
      title: title,
      completedToday: completedToday,
      isSynced: isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'completedToday': completedToday,
      'isSynced': isSynced,
    };
  }

  factory HabitDto.fromMap(Map<dynamic, dynamic> map) {
    return HabitDto(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      completedToday: map['completedToday'] as bool? ?? false,
      isSynced: map['isSynced'] as bool? ?? true,
    );
  }
}
