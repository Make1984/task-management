import 'package:flutter/material.dart';
import 'task_category.dart';
import 'recurrence_type.dart';
import 'task_priority.dart';

class Task {
  final String id;
  final String title;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final TaskCategory category;
  final RecurrenceType recurrenceType;
  final TaskPriority priority;
  final String? recurrenceId;
  final String? memo;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.category = TaskCategory.other,
    this.recurrenceType = RecurrenceType.none,
    this.priority = TaskPriority.medium,
    this.recurrenceId,
    this.memo,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'startTime': {'hour': startTime.hour, 'minute': startTime.minute},
      'endTime': {'hour': endTime.hour, 'minute': endTime.minute},
      'category': category.toJson(),
      'recurrenceType': recurrenceType.toJson(),
      'priority': priority.toJson(),
      'recurrenceId': recurrenceId,
      'memo': memo,
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      date: DateTime.parse(json['date']),
      startTime: TimeOfDay(
        hour: json['startTime']['hour'],
        minute: json['startTime']['minute'],
      ),
      endTime: TimeOfDay(
        hour: json['endTime']['hour'],
        minute: json['endTime']['minute'],
      ),
      category:
          json['category'] != null
              ? TaskCategoryExtension.fromJson(json['category'])
              : TaskCategory.other,
      recurrenceType:
          json['recurrenceType'] != null
              ? RecurrenceTypeExtension.fromJson(json['recurrenceType'])
              : RecurrenceType.none,
      priority:
          json['priority'] != null
              ? TaskPriorityExtension.fromJson(json['priority'])
              : TaskPriority.medium,
      recurrenceId: json['recurrenceId'],
      memo: json['memo'],
      isCompleted: json['isCompleted'],
    );
  }
}
