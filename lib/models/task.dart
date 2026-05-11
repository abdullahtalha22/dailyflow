import 'package:flutter/material.dart';

enum TaskPriority { low, medium, high }

enum TaskCategory { work, personal, health, finance, social, other }

class Task {
  final String id;
  final String title;
  final String? description;
  final DateTime date;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final Color color;
  final TaskPriority priority;
  final TaskCategory category;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    this.startTime,
    this.endTime,
    required this.color,
    this.priority = TaskPriority.medium,
    this.category = TaskCategory.other,
    this.isCompleted = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    Color? color,
    TaskPriority? priority,
    TaskCategory? category,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'startTimeHour': startTime?.hour,
      'startTimeMinute': startTime?.minute,
      'endTimeHour': endTime?.hour,
      'endTimeMinute': endTime?.minute,
      'colorValue': color.value,
      'priority': priority.index,
      'category': category.index,
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      date: DateTime.parse(json['date'] as String),
      startTime: json['startTimeHour'] != null
          ? TimeOfDay(
        hour: json['startTimeHour'] as int,
        minute: json['startTimeMinute'] as int,
      )
          : null,
      endTime: json['endTimeHour'] != null
          ? TimeOfDay(
        hour: json['endTimeHour'] as int,
        minute: json['endTimeMinute'] as int,
      )
          : null,
      color: Color(json['colorValue'] as int),
      priority: TaskPriority.values[json['priority'] as int],
      category: TaskCategory.values[json['category'] as int],
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  String get categoryLabel {
    switch (category) {
      case TaskCategory.work: return 'Work';
      case TaskCategory.personal: return 'Personal';
      case TaskCategory.health: return 'Health';
      case TaskCategory.finance: return 'Finance';
      case TaskCategory.social: return 'Social';
      case TaskCategory.other: return 'Other';
    }
  }

  String get priorityLabel {
    switch (priority) {
      case TaskPriority.low: return 'Low';
      case TaskPriority.medium: return 'Medium';
      case TaskPriority.high: return 'High';
    }
  }

  String get timeRangeLabel {
    if (startTime == null) return 'All day';
    final start = _formatTime(startTime!);
    if (endTime == null) return start;
    return '$start - ${_formatTime(endTime!)}';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
