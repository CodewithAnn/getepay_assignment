import 'package:hive/hive.dart';

import '../model/task_model.dart';

class TaskRepository {
  final Box<TaskModel> _box;
  TaskRepository(this._box);

  Future<List<TaskModel>> getAll() async {
    final list = _box.values.toList(growable: false);
    list.sort((a, b) => a.dueDateMillis.compareTo(b.dueDateMillis));
    return list;
  }

  Future<void> upsert(TaskModel task) async {
    await _box.put(task.id, task);
  }

  Future<void> deleteById(String id) async {
    await _box.delete(id);
  }

  TaskModel? getById(String id) => _box.get(id);
}
