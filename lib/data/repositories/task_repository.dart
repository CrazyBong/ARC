import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../local/hive_service.dart';

class TaskRepository {
  Box<TaskModel> get _box => HiveService.tasksBox;

  List<TaskModel> getAllTasks() {
    return _box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<TaskModel> getTodayTasks() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    // Use end-of-day to include tasks due at exactly midnight
    final todayEnd = todayStart.add(const Duration(days: 1, milliseconds: -1));
    return _box.values.where((t) {
      if (t.isDone && t.completedAt != null) {
        return !t.completedAt!.isBefore(todayStart) &&
            !t.completedAt!.isAfter(todayEnd);
      }
      if (t.dueDate != null) {
        return !t.dueDate!.isBefore(todayStart) &&
            !t.dueDate!.isAfter(todayEnd);
      }
      return !t.isDone;
    }).toList()
      ..sort((a, b) {
        // Sort by priority desc, then dueDate asc
        if (b.priority != a.priority) return b.priority.compareTo(a.priority);
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }
        return 0;
      });
  }

  List<TaskModel> getOverdueTasks() {
    return _box.values.where((t) => t.isOverdue).toList();
  }

  Future<void> addTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  Future<void> completeTask(String id) async {
    final task = _box.get(id);
    if (task != null) {
      task.status = 'done';
      task.completedAt = DateTime.now();
      // Use _box.put() for consistency — task.save() only works for
      // objects that are already attached to an open box.
      await _box.put(id, task);
    }
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  Future<void> updateTask(TaskModel task) async {
    await task.save();
  }

  TaskModel? getTask(String id) => _box.get(id);

  ValueListenable<Box<TaskModel>> listenable() => _box.listenable();
}
