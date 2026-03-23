import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/task_model.dart';
import '../providers/tasks_provider.dart';

Future<void> showTaskEditor(BuildContext context, {TaskModel? task}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TaskEditorSheet(existingTask: task),
  );
}

// 优先级选项：0=低 1=中 2=高
const _priorities = [
  (value: 0, label: '低', icon: Icons.arrow_downward, color: Colors.green),
  (value: 1, label: '中', icon: Icons.remove, color: Colors.orange),
  (value: 2, label: '高', icon: Icons.arrow_upward, color: Colors.red),
];

const _categories = ['工作', '个人', '学习', '健康', '购物', '其他'];

class TaskEditorSheet extends ConsumerStatefulWidget {
  final TaskModel? existingTask;
  const TaskEditorSheet({super.key, this.existingTask});

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  int _priorityValue = 1;
  DateTime? _dueDate;
  String? _category;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final t = widget.existingTask!;
      _titleController.text = t.title;
      _descController.text = t.description ?? '';
      _priorityValue = t.priorityValue;
      _dueDate = t.dueDate;
      _category = t.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate ?? DateTime.now()),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final notifier = ref.read(tasksProvider.notifier);
    if (_isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: title,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        priorityValue: _priorityValue,
        dueDate: _dueDate,
        category: _category,
        clearDescription: _descController.text.trim().isEmpty,
        clearDueDate: _dueDate == null,
      );
      notifier.updateTask(updated);
    } else {
      notifier.addTask(TaskModel(
        title: title,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        priorityValue: _priorityValue,
        dueDate: _dueDate,
        category: _category,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text(_isEditing ? '编辑任务' : '新建任务',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              autofocus: !_isEditing,
              decoration: const InputDecoration(labelText: '任务标题 *', hintText: '输入任务内容...'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: '备注（可选）', hintText: '添加更多描述...'),
            ),
            const SizedBox(height: 20),

            // 优先级
            Text('优先级', style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 8),
            Row(
              children: _priorities.map((p) {
                final selected = _priorityValue == p.value;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _priorityValue = p.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? p.color.withOpacity(0.15) : colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? p.color : colorScheme.outlineVariant.withOpacity(0.4),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(children: [
                          Icon(p.icon, size: 18, color: p.color),
                          const SizedBox(height: 4),
                          Text(p.label, style: TextStyle(
                            fontSize: 12,
                            color: selected ? p.color : colorScheme.onSurface.withOpacity(0.7),
                            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                          )),
                        ]),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // 截止时间
            Text('截止时间', style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.4)),
                ),
                child: Row(children: [
                  Icon(Icons.schedule_outlined, size: 18,
                      color: _dueDate != null ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.4)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _dueDate != null ? DateFormat('MM月dd日 HH:mm').format(_dueDate!) : '点击选择时间',
                    style: TextStyle(fontSize: 14,
                        color: _dueDate != null ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.4)),
                  )),
                  if (_dueDate != null)
                    GestureDetector(
                      onTap: () => setState(() => _dueDate = null),
                      child: Icon(Icons.close, size: 16, color: colorScheme.onSurface.withOpacity(0.4)),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            // 分类
            Text('分类', style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _categories.map((cat) {
                final selected = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = selected ? null : cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected ? colorScheme.primary.withOpacity(0.12) : colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? colorScheme.primary : colorScheme.outlineVariant.withOpacity(0.4),
                      ),
                    ),
                    child: Text(cat, style: TextStyle(
                      fontSize: 13,
                      color: selected ? colorScheme.primary : colorScheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            FilledButton(
              onPressed: _titleController.text.trim().isNotEmpty ? _save : null,
              child: Text(_isEditing ? '保存修改' : '创建任务'),
            ),
          ],
        ),
      ),
    );
  }
}
