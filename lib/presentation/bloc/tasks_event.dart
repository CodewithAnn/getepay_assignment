part of 'tasks_bloc.dart';

enum TasksFilter { all, completed, pending }

sealed class TasksEvent extends Equatable {
  const TasksEvent();
  @override
  List<Object?> get props => [];
}

class TasksStarted extends TasksEvent {
  const TasksStarted();
}

class TasksFilterChanged extends TasksEvent {
  final TasksFilter filter;
  const TasksFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

class TaskAdded extends TasksEvent {
  final TaskModel task;
  const TaskAdded(this.task);

  @override
  List<Object?> get props => [task];
}

class TaskUpdated extends TasksEvent {
  final TaskModel task;
  const TaskUpdated(this.task);

  @override
  List<Object?> get props => [task];
}

class TaskDeleted extends TasksEvent {
  final String id;
  const TaskDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class TaskToggledCompleted extends TasksEvent {
  final String id;
  const TaskToggledCompleted(this.id);

  @override
  List<Object?> get props => [id];
}
