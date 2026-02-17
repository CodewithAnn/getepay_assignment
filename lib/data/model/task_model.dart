import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1)
class TaskModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  /// Store as millis for Hive simplicity
  @HiveField(3)
  final int dueDateMillis;

  @HiveField(4)
  final bool isCompleted;

  @HiveField(5)
  final int createdAtMillis;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDateMillis,
    required this.isCompleted,
    required this.createdAtMillis,
  });

  DateTime get dueDate => DateTime.fromMillisecondsSinceEpoch(dueDateMillis);
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMillis);

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    int? dueDateMillis,
    bool? isCompleted,
    int? createdAtMillis,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDateMillis: dueDateMillis ?? this.dueDateMillis,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
    );
  }
}
