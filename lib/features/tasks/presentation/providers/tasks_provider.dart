import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';

enum TaskFilter { all, active, completed, today }

class TasksState {
  final List<TaskModel> tasks;
  final TaskFilter filter;
  final String? errorMessage;

  const TasksState({
    this.tasks = const [],
    this.filter = TaskFilter.all,
    this.errorMessage,
  });

  /// 根据当前 filter 过滤后的任务
  List<TaskModel> get filteredTasks {
    switch (filter) {
      case TaskFilter.all:
        return tasks;
      case TaskFilter.active:
        return tasks.where((t) => !t.isDone).toList();
      case TaskFilter.completed:
        return tasks.where((t) => t.isDone).toList();
      case TaskFilter.today:
        return tasks.where((t) => t.isDueToday).toList();
    }
  }

  int get activeCount => tasks.where((t) => !t.isDone).length;
  int get overdueCount => tasks.where((t) => t.isOverdue).length;
  int get todayCount => tasks.where((t) => t.isDueToday && !t.isDone).length;

  TasksState copyWith({
    List<TaskModel>? tasks,
    TaskFilter? filter,
    String? errorMessage,
    bool clearError = false,
  }) =>
      TasksState(
        tasks: tasks ?? this.tasks,
        filter: filter ?? this.filter,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class TasksNotifier extends Notifier<TasksState> {
  @override
  TasksState build() {
    final tasks = ref.read(taskRepositoryProvider).getAll();
    return TasksState(tasks: tasks);
  }

  void _reload() {
    final tasks = ref.read(taskRepositoryProvider).getAll();
    state = state.copyWith(tasks: tasks);
  }

  Future<void> addTask(TaskModel task) async {
    try {
      await ref.read(taskRepositoryProvider).add(task);
      _reload();
    } catch (e) {
      state = state.copyWith(errorMessage: '添加任务失败：$e');
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await ref.read(taskRepositoryProvider).update(task);
      _reload();
    } catch (e) {
      state = state.copyWith(errorMessage: '更新任务失败：$e');
    }
  }

  Future<void> toggleDone(String taskId) async {
    try {
      await ref.read(taskRepositoryProvider).toggleDone(taskId);
      _reload();
    } catch (e) {
      state = state.copyWith(errorMessage: '操作失败：$e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await ref.read(taskRepositoryProvider).delete(taskId);
      _reload();
    } catch (e) {
      state = state.copyWith(errorMessage: '删除失败：$e');
    }
  }

  Future<void> deleteCompleted() async {
    try {
      await ref.read(taskRepositoryProvider).deleteCompleted();
      _reload();
    } catch (e) {
      state = state.copyWith(errorMessage: '删除失败：$e');
    }
  }

  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final tasksProvider = NotifierProvider<TasksNotifier, TasksState>(
  TasksNotifier.new,
);
