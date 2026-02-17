part of 'tasks_bloc.dart';

enum TasksStatus { initial, loading, loaded, error }

class TasksState extends Equatable {
  final TasksStatus status;
  final List<TaskModel> allTasks;
  final TasksFilter filter;
  final String? errorMessage;

  const TasksState({
    this.status = TasksStatus.initial,
    this.allTasks = const [],
    this.filter = TasksFilter.all,
    this.errorMessage,
  });

  List<TaskModel> get visibleTasks {
    return switch (filter) {
      TasksFilter.all => allTasks,
      TasksFilter.completed => allTasks.where((task) => task.isCompleted).toList(growable: false),
      TasksFilter.pending => allTasks.where((task) => !task.isCompleted).toList(growable: false),
    };
  }

  TasksState copyWith({
    TasksStatus? status,
    List<TaskModel>? allTasks,
    TasksFilter? filter,
    String? errorMessage,
  }) {
    return TasksState(
      status: status ?? this.status,
      allTasks: allTasks ?? this.allTasks,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, allTasks, filter, errorMessage];
}
