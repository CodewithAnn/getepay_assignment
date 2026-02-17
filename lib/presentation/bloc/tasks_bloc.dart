import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/model/task_model.dart';
import '../../data/repositories/task_repository.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TaskRepository repository;

  TasksBloc({required this.repository}) : super(const TasksState()) {
    on<TasksStarted>(_onStarted);
    on<TasksFilterChanged>(_onFilterChanged);
    on<TaskAdded>(_onAdded);
    on<TaskUpdated>(_onUpdated);
    on<TaskDeleted>(_onDeleted);
    on<TaskToggledCompleted>(_onToggled);
  }

  Future<void> _onStarted(TasksStarted event, Emitter<TasksState> emit) async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      final tasks = await repository.getAll();
      emit(state.copyWith(status: TasksStatus.loaded, allTasks: tasks));
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, errorMessage: e.toString()));
    }
  }

  void _onFilterChanged(TasksFilterChanged event, Emitter<TasksState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onAdded(TaskAdded event, Emitter<TasksState> emit) async {
    await repository.upsert(event.task);
    add(const TasksStarted());
  }

  Future<void> _onUpdated(TaskUpdated event, Emitter<TasksState> emit) async {
    await repository.upsert(event.task);
    add(const TasksStarted());
  }

  Future<void> _onDeleted(TaskDeleted event, Emitter<TasksState> emit) async {
    await repository.deleteById(event.id);
    add(const TasksStarted());
  }

  Future<void> _onToggled(TaskToggledCompleted event, Emitter<TasksState> emit) async {
    final existing = repository.getById(event.id);
    if (existing == null) return;
    await repository.upsert(existing.copyWith(isCompleted: !existing.isCompleted));
    add(const TasksStarted());
  }
}
