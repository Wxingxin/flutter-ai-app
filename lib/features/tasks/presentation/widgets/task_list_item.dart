import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/task_model.dart';

class TaskListItem extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  // 优先级颜色（0=低绿 1=中橙 2=高红）
  Color _priorityColor(ColorScheme cs) => switch (task.priorityValue) {
        0 => Colors.green,
        2 => cs.error,
        _ => Colors.orange,
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pColor = _priorityColor(colorScheme);

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: task.isDone ? colorScheme.surfaceContainerLowest : colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: task.isOverdue
                  ? colorScheme.error.withOpacity(0.4)
                  : colorScheme.outlineVariant.withOpacity(0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24, height: 24,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isDone ? colorScheme.primary : Colors.transparent,
                    border: Border.all(
                      color: task.isDone ? colorScheme.primary : pColor,
                      width: 2,
                    ),
                  ),
                  child: task.isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          decoration: task.isDone ? TextDecoration.lineThrough : null,
                          color: task.isDone ? colorScheme.onSurface.withOpacity(0.4) : colorScheme.onSurface,
                        ),
                      )),
                      // 优先级徽标（非中等才显示）
                      if (!task.isDone && task.priorityValue != 1)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(left: 6),
                          decoration: BoxDecoration(
                            color: pColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task.priorityValue == 2 ? '高' : '低',
                            style: TextStyle(fontSize: 10, color: pColor, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ]),
                    if (task.description != null && task.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description!, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withOpacity(0.5))),
                    ],
                    if (task.dueDate != null || task.category != null) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        if (task.dueDate != null) ...[
                          Icon(Icons.schedule_outlined, size: 12,
                              color: task.isOverdue ? colorScheme.error : colorScheme.onSurface.withOpacity(0.4)),
                          const SizedBox(width: 3),
                          Text(_formatDate(task.dueDate!), style: TextStyle(
                            fontSize: 11,
                            color: task.isOverdue ? colorScheme.error : colorScheme.onSurface.withOpacity(0.4),
                            fontWeight: task.isOverdue ? FontWeight.w600 : FontWeight.normal,
                          )),
                        ],
                        if (task.dueDate != null && task.category != null) const SizedBox(width: 8),
                        if (task.category != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(task.category!, style: TextStyle(fontSize: 11, color: colorScheme.primary)),
                          ),
                      ]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);
    if (diff.inDays == 0) return '今天 ${DateFormat('HH:mm').format(dt)}';
    if (diff.inDays == 1) return '明天 ${DateFormat('HH:mm').format(dt)}';
    if (diff.inDays == -1) return '昨天 ${DateFormat('HH:mm').format(dt)}';
    if (diff.inDays < -1) return '已过期 ${DateFormat('MM/dd').format(dt)}';
    return DateFormat('MM月dd日 HH:mm').format(dt);
  }
}
