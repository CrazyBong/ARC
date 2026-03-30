import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../core/services/calendar_service.dart';
import 'profile_provider.dart';

final taskRepositoryProvider = Provider<TaskRepository>((_) => TaskRepository());

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final TaskRepository _repo;
  final Ref _ref;

  TaskNotifier(this._repo, this._ref) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAllTasks();
  }

  void refresh() => _load();

  Future<void> addTask(TaskModel task) async {
    await _repo.addTask(task);
    await CalendarService().syncTask(task);
    _load();
  }

  Future<bool> completeTask(String id) async {
    final task = _repo.getTask(id);
    if (task == null || task.isDone) return false;

    await _repo.completeTask(id);
    await HapticFeedback.heavyImpact(); // Arc-style aggression

    // Award XP
    await _ref.read(profileNotifierProvider.notifier).awardXP(task.xpReward);

    _load();
    return true;
  }

  Future<void> deleteTask(String id) async {
    final task = _repo.getTask(id);
    if (task != null) {
      await CalendarService().desyncTask(task);
    }
    await _repo.deleteTask(id);
    _load();
  }

  Future<void> updateTask(TaskModel task) async {
    await _repo.updateTask(task);
    await CalendarService().syncTask(task);
    _load();
  }

  List<TaskModel> get todayTasks => _repo.getTodayTasks();
  List<TaskModel> get overdueTasks => _repo.getOverdueTasks();
  List<TaskModel> get allTasks => state;
}

final taskNotifierProvider =
    StateNotifierProvider<TaskNotifier, List<TaskModel>>((ref) {
  return TaskNotifier(ref.read(taskRepositoryProvider), ref);
});
