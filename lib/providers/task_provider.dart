import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import '../models/recurrence_type.dart';

class TaskProvider with ChangeNotifier {
  static const String _tasksKey = 'user_tasks';
  List<Task> _tasks = [];
  Set<TaskCategory> _selectedCategories = {};

  List<Task> get tasks => _tasks;
  Set<TaskCategory> get selectedCategories => _selectedCategories;

  bool get hasActiveFilter => _selectedCategories.isNotEmpty;

  List<Task> getTasksForDay(DateTime day) {
    var dayTasks = <Task>[];

    // Add regular tasks for this day
    dayTasks.addAll(
      _tasks.where((task) {
        return task.date.year == day.year &&
            task.date.month == day.month &&
            task.date.day == day.day;
      }),
    );

    // Generate recurring tasks for this day
    for (var task in _tasks) {
      if (task.recurrenceType != RecurrenceType.none &&
          task.recurrenceId != null) {
        // Check if this task should appear on the requested day
        if (_shouldShowRecurringTask(task, day)) {
          // Create a new instance for this day
          final recurringTask = Task(
            id: '${task.recurrenceId}_${day.toIso8601String().split('T')[0]}',
            title: task.title,
            date: day,
            startTime: task.startTime,
            endTime: task.endTime,
            category: task.category,
            recurrenceType: task.recurrenceType,
            recurrenceId: task.recurrenceId,
            isCompleted: false,
          );

          // Check if this specific instance already exists (to preserve completion status)
          final existingTask = _tasks.firstWhere(
            (t) => t.id == recurringTask.id,
            orElse: () => recurringTask,
          );

          if (existingTask.id == recurringTask.id) {
            dayTasks.add(existingTask);
          } else {
            dayTasks.add(recurringTask);
          }
        }
      }
    }

    // Apply category filter if any categories are selected
    if (_selectedCategories.isNotEmpty) {
      dayTasks =
          dayTasks
              .where((task) => _selectedCategories.contains(task.category))
              .toList();
    }

    return dayTasks..sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });
  }

  bool _shouldShowRecurringTask(Task task, DateTime day) {
    // Don't show on the original task's date (it's already in the list)
    if (task.date.year == day.year &&
        task.date.month == day.month &&
        task.date.day == day.day) {
      return false;
    }

    // Don't show before the original task's date
    if (day.isBefore(
      DateTime(task.date.year, task.date.month, task.date.day),
    )) {
      return false;
    }

    switch (task.recurrenceType) {
      case RecurrenceType.daily:
        return true;
      case RecurrenceType.weekly:
        return task.date.weekday == day.weekday;
      case RecurrenceType.monthly:
        return task.date.day == day.day;
      case RecurrenceType.none:
        return false;
    }
  }

  void toggleCategoryFilter(TaskCategory category) {
    if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    notifyListeners();
  }

  void clearCategoryFilter() {
    _selectedCategories.clear();
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    _saveTasks();
    notifyListeners();
  }

  void toggleTaskCompletion(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
      _saveTasks();
      notifyListeners();
    } else {
      // This might be a generated recurring task instance
      // We need to save it as a separate task to preserve its completion status
      final dayTasks = getTasksForDay(DateTime.now());
      final recurringTask = dayTasks.firstWhere(
        (t) => t.id == id,
        orElse: () => throw Exception('Task not found'),
      );

      recurringTask.isCompleted = !recurringTask.isCompleted;
      _tasks.add(recurringTask);
      _saveTasks();
      notifyListeners();
    }
  }

  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      _saveTasks();
      notifyListeners();
    }
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString(_tasksKey);
    if (tasksJson != null) {
      final List<dynamic> decodedTasks = jsonDecode(tasksJson);
      _tasks = decodedTasks.map((item) => Task.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedTasks = jsonEncode(
      _tasks.map((task) => task.toJson()).toList(),
    );
    await prefs.setString(_tasksKey, encodedTasks);
  }
}
