import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../models/recurrence_type.dart';
import '../models/task_priority.dart';

class AddTaskDialog extends StatefulWidget {
  final DateTime selectedDate;
  final Task? task;

  const AddTaskDialog({super.key, required this.selectedDate, this.task});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _titleController = TextEditingController();
  final _memoController = TextEditingController();
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late TaskCategory _selectedCategory;
  late RecurrenceType _selectedRecurrence;
  late TaskPriority _selectedPriority;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task?.title ?? '';
    _memoController.text = widget.task?.memo ?? '';
    _startTime = widget.task?.startTime ?? const TimeOfDay(hour: 10, minute: 0);
    _endTime = widget.task?.endTime ?? const TimeOfDay(hour: 11, minute: 0);
    _selectedCategory = widget.task?.category ?? TaskCategory.other;
    _selectedRecurrence = widget.task?.recurrenceType ?? RecurrenceType.none;
    _selectedPriority = widget.task?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _memoController.dispose();
    super.dispose();
  }
  // ... (omitting intermediate parts for brevity in this internal thought)
  // Actually I need to provide more context to replace_file_content or use multi_replace.
  // Let's use multi_replace for AddTaskDialog to be safe and clear.

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (picked != null && picked != _startTime) {
      setState(() {
        _startTime = picked;
        // Auto-adjust end time if it becomes before start time
        if (_endTime.hour < _startTime.hour ||
            (_endTime.hour == _startTime.hour &&
                _endTime.minute < _startTime.minute)) {
          _endTime = TimeOfDay(
            hour: _startTime.hour + 1,
            minute: _startTime.minute,
          );
        }
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (picked != null && picked != _endTime) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? '新しいタスクを追加' : 'タスクを編集'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'タスク名'),
            autofocus: true,
          ),
          const SizedBox(height: 24),
          // Category Selector
          DropdownButtonFormField<TaskCategory>(
            value: _selectedCategory,
            decoration: const InputDecoration(
              labelText: 'カテゴリー',
              border: OutlineInputBorder(),
            ),
            items:
                TaskCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(category.icon, color: category.color, size: 20),
                        const SizedBox(width: 8),
                        Text(category.displayName),
                      ],
                    ),
                  );
                }).toList(),
            onChanged: (TaskCategory? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedCategory = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 24),
          // Recurrence Selector
          DropdownButtonFormField<RecurrenceType>(
            value: _selectedRecurrence,
            decoration: const InputDecoration(
              labelText: '繰り返し',
              border: OutlineInputBorder(),
            ),
            items:
                RecurrenceType.values.map((recurrence) {
                  return DropdownMenuItem(
                    value: recurrence,
                    child: Row(
                      children: [
                        Icon(recurrence.icon, color: Colors.blue, size: 20),
                        const SizedBox(width: 8),
                        Text(recurrence.displayName),
                      ],
                    ),
                  );
                }).toList(),
            onChanged: (RecurrenceType? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedRecurrence = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 24),
          // Priority Selector
          DropdownButtonFormField<TaskPriority>(
            value: _selectedPriority,
            decoration: const InputDecoration(
              labelText: '緊急度',
              border: OutlineInputBorder(),
            ),
            items:
                TaskPriority.values.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Row(
                      children: [
                        Icon(priority.icon, color: priority.color, size: 20),
                        const SizedBox(width: 8),
                        Text(priority.displayName),
                      ],
                    ),
                  );
                }).toList(),
            onChanged: (TaskPriority? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedPriority = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '開始時間',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () => _selectStartTime(context),
                    child: Text(
                      _startTime.format(context),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Icon(Icons.arrow_forward, color: Colors.grey),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '終了時間',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () => _selectEndTime(context),
                    child: Text(
                      _endTime.format(context),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _memoController,
            decoration: const InputDecoration(
              labelText: 'メモ',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty) {
              Navigator.pop(context, {
                'title': _titleController.text,
                'startTime': _startTime,
                'endTime': _endTime,
                'category': _selectedCategory,
                'recurrence': _selectedRecurrence,
                'priority': _selectedPriority,
                'memo': _memoController.text,
              });
            }
          },
          child: Text(widget.task == null ? '追加' : '保存'),
        ),
      ],
    );
  }
}
