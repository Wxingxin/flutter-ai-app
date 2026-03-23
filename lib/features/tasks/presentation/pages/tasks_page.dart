import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tasks_provider.dart';
import '../widgets/task_list_item.dart';
import '../widgets/task_editor_sheet.dart';
import '../../data/models/task_model.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasksProvider);
    final notifier = ref.read(tasksProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('日程任务'),
        actions: [
          if (state.tasks.any((t) => t.isDone))
            IconButton(
              icon: const Icon(Icons.done_all_outlined),
              tooltip: '清除已完成',
              onPressed: () => _confirmDeleteCompleted(context, notifier),
            ),
        ],
      ),
      body: Column(
        children: [
          _StatsRow(state: state),
          _FilterTabs(current: state.filter, onChanged: notifier.setFilter),
          if (state.errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: colorScheme.errorContainer, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                Icon(Icons.error_outline, size: 16, color: colorScheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(child: Text(state.errorMessage!, style: TextStyle(fontSize: 13, color: colorScheme.onErrorContainer))),
                GestureDetector(onTap: notifier.clearError, child: Icon(Icons.close, size: 16, color: colorScheme.onErrorContainer)),
              ]),
            ),
          Expanded(
            child: state.filteredTasks.isEmpty
                ? _EmptyView(filter: state.filter)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 100),
                    itemCount: state.filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = state.filteredTasks[index];
                      return TaskListItem(
                        task: task,
                        onToggle: () => notifier.toggleDone(task.id),
                        onEdit: () => showTaskEditor(context, task: task),
                        onDelete: () => notifier.deleteTask(task.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTaskEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('新建任务'),
      ),
    );
  }

  void _confirmDeleteCompleted(BuildContext context, TasksNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清除已完成'),
        content: const Text('确定要删除所有已完成的任务吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () { Navigator.pop(ctx); notifier.deleteCompleted(); },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final TasksState state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(children: [
        _StatCard(label: '待完成', count: state.activeCount, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        _StatCard(label: '今天到期', count: state.todayCount, color: Colors.orange),
        const SizedBox(width: 10),
        _StatCard(label: '已过期', count: state.overdueCount, color: Theme.of(context).colorScheme.error),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label; final int count; final Color color;
  const _StatCard({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Text('$count', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
        ]),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  final TaskFilter current;
  final ValueChanged<TaskFilter> onChanged;
  const _FilterTabs({required this.current, required this.onChanged});

  static const _tabs = [
    (TaskFilter.all, '全部'), (TaskFilter.active, '待完成'),
    (TaskFilter.today, '今天'), (TaskFilter.completed, '已完成'),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: _tabs.map((tab) {
          final isSelected = current == tab.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(tab.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(child: Text(tab.$2, style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.55),
                ))),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final TaskFilter filter;
  const _EmptyView({required this.filter});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (icon, text) = switch (filter) {
      TaskFilter.all => (Icons.check_circle_outline, '还没有任务\n点击下方按钮新建'),
      TaskFilter.active => (Icons.task_alt, '太棒了！没有待完成的任务'),
      TaskFilter.today => (Icons.today_outlined, '今天没有到期任务'),
      TaskFilter.completed => (Icons.hourglass_empty_outlined, '还没有完成的任务'),
    };
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 56, color: colorScheme.onSurface.withOpacity(0.15)),
      const SizedBox(height: 16),
      Text(text, textAlign: TextAlign.center, style: TextStyle(
        fontSize: 14, color: colorScheme.onSurface.withOpacity(0.4), height: 1.6)),
    ]));
  }
}
