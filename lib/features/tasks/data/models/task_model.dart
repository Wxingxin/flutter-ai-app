import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

// typeId 手动定义，不依赖代码生成
class TaskPriority {
  static const int lowId = 0;
  static const int mediumId = 1;
  static const int highId = 2;

  final int _value;
  const TaskPriority._(this._value);

  static const low    = TaskPriority._(lowId);
  static const medium = TaskPriority._(mediumId);
  static const high   = TaskPriority._(highId);

  String get name => switch (_value) { 0 => 'low', 1 => 'medium', _ => 'high' };

  @override
  bool operator ==(Object other) => other is TaskPriority && other._value == _value;
  @override
  int get hashCode => _value.hashCode;
}

class TaskModel extends HiveObject {
  String id;
  String title;
  String? description;
  bool isDone;
  int priorityValue; // 0=low 1=medium 2=high
  DateTime? dueDate;
  final DateTime createdAt;
  DateTime? completedAt;
  String? category;

  TaskModel({
    String? id,
    required this.title,
    this.description,
    this.isDone = false,
    this.priorityValue = 1,
    this.dueDate,
    DateTime? createdAt,
    this.completedAt,
    this.category,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  TaskPriority get priority => switch (priorityValue) {
    0 => TaskPriority.low,
    2 => TaskPriority.high,
    _ => TaskPriority.medium,
  };

  set priority(TaskPriority p) => priorityValue = p._value;

  bool get isOverdue =>
      !isDone && dueDate != null && dueDate!.isBefore(DateTime.now());

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  TaskModel copyWith({
    String? title,
    String? description,
    bool? isDone,
    int? priorityValue,
    DateTime? dueDate,
    DateTime? completedAt,
    String? category,
    bool clearDueDate = false,
    bool clearDescription = false,
  }) =>
      TaskModel(
        id: id,
        title: title ?? this.title,
        description: clearDescription ? null : (description ?? this.description),
        isDone: isDone ?? this.isDone,
        priorityValue: priorityValue ?? this.priorityValue,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        createdAt: createdAt,
        completedAt: completedAt ?? this.completedAt,
        category: category ?? this.category,
      );
}

// 手写 TypeAdapter，无需 build_runner
class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 1;

  @override
  TaskModel read(BinaryReader reader) {
    final n = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      isDone: fields[3] as bool,
      priorityValue: fields[4] as int,
      dueDate: fields[5] as DateTime?,
      createdAt: fields[6] as DateTime,
      completedAt: fields[7] as DateTime?,
      category: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.description)
      ..writeByte(3)..write(obj.isDone)
      ..writeByte(4)..write(obj.priorityValue)
      ..writeByte(5)..write(obj.dueDate)
      ..writeByte(6)..write(obj.createdAt)
      ..writeByte(7)..write(obj.completedAt)
      ..writeByte(8)..write(obj.category);
  }
}
