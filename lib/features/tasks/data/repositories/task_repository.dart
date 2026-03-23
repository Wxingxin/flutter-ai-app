import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_model.dart';
import '../services/notification_service.dart';

class TaskRepository {
  final Box<TaskModel> _box;
  final NotificationService _notifications;

  TaskRepository(this._box, this._notifications);

  // ── 读取 ───────────────────────────────────────────────────────

  List<TaskModel> getAll() {
    return _box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  TaskModel? getById(String id) {
    try {
      return _box.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── 写入 ───────────────────────────────────────────────────────

  Future<void> add(TaskModel task) async {
    await _box.put(task.id, task);
    if (task.dueDate != null) {
      await _notifications.scheduleTaskReminder(
        taskId: task.id,
        title: task.title,
        description: task.description,
        scheduledTime: task.dueDate!,
      );
    }
  }

  Future<void> update(TaskModel task) async {
    await _box.put(task.id, task);
    // 先取消旧通知，再按新时间重新安排
    await _notifications.cancelTaskReminder(task.id);
    if (task.dueDate != null && !task.isDone) {
      await _notifications.scheduleTaskReminder(
        taskId: task.id,
        title: task.title,
        description: task.description,
        scheduledTime: task.dueDate!,
      );
    }
  }

  Future<void> toggleDone(String id) async {
    final task = getById(id);
    if (task == null) return;
    final updated = task.copyWith(
      isDone: !task.isDone,
      completedAt: !task.isDone ? DateTime.now() : null,
    );
    await update(updated);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    await _notifications.cancelTaskReminder(id);
  }

  Future<void> deleteCompleted() async {
    final completed = _box.values.where((t) => t.isDone).toList();
    for (final task in completed) {
      await delete(task.id);
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.initialize();
  return service;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final notifications = ref.read(notificationServiceProvider);
  return TaskRepository(
    Hive.box<TaskModel>('tasks'),
    notifications,
  );
});
