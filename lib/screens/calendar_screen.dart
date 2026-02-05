import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';

import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import '../models/recurrence_type.dart';
import '../models/task_priority.dart';
import '../providers/task_provider.dart';
import '../providers/weather_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/daily_timeline_view.dart';
import '../widgets/task_search_delegate.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final _sheetController = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    // Fetch weather for Ogaki, Gifu by default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).fetchWeather('Ogaki, JP');
    });
  }

  void _addTask() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) =>
              AddTaskDialog(selectedDate: _selectedDay ?? DateTime.now()),
    );

    if (result != null && mounted) {
      final title = result['title'] as String;
      final startTime = result['startTime'] as TimeOfDay;
      final endTime = result['endTime'] as TimeOfDay;
      final category = result['category'] as TaskCategory;
      final recurrence = result['recurrence'] as RecurrenceType;
      final priority = result['priority'] as TaskPriority;
      final memo = result['memo'] as String?;

      final recurrenceId =
          recurrence != RecurrenceType.none ? const Uuid().v4() : null;

      final newTask = Task(
        id: const Uuid().v4(),
        title: title,
        date: _selectedDay ?? DateTime.now(),
        startTime: startTime,
        endTime: endTime,
        category: category,
        recurrenceType: recurrence,
        priority: priority,
        recurrenceId: recurrenceId,
        memo: memo,
      );
      Provider.of<TaskProvider>(context, listen: false).addTask(newTask);
    }
  }

  void _editTask(Task task) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddTaskDialog(selectedDate: task.date, task: task),
    );

    if (result != null && mounted) {
      final recurrence = result['recurrence'] as RecurrenceType;
      final priority = result['priority'] as TaskPriority;
      final updatedTask = Task(
        id: task.id,
        title: result['title'] as String,
        date: task.date,
        startTime: result['startTime'] as TimeOfDay,
        endTime: result['endTime'] as TimeOfDay,
        category: result['category'] as TaskCategory,
        recurrenceType: recurrence,
        priority: priority,
        recurrenceId: task.recurrenceId,
        memo: result['memo'] as String?,
        isCompleted: task.isCompleted,
      );
      Provider.of<TaskProvider>(context, listen: false).updateTask(updatedTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 150,
        leading: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            final user = authProvider.user;
            if (user == null) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      user.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        title: const Text('タスク管理', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.blue,
        actions: [
          Consumer<WeatherProvider>(
            builder: (context, weatherProvider, child) {
              if (weatherProvider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }
              if (weatherProvider.error != null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Icon(Icons.error_outline, color: Colors.red),
                );
              }
              final weather = weatherProvider.getWeatherForDate(
                _selectedDay ?? DateTime.now(),
              );
              if (weather == null) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Image.network(
                      'https://openweathermap.org/img/wn/${weather.iconCode}.png',
                      width: 32,
                      height: 32,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${weather.temperature.toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${weather.tempMin.toStringAsFixed(0)}°',
                              style: const TextStyle(
                                color: Colors.lightBlueAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              '〜',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              '${weather.tempMax.toStringAsFixed(0)}°',
                              style: const TextStyle(
                                color: Colors.orangeAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        Provider.of<WeatherProvider>(
                          context,
                          listen: false,
                        ).fetchWeather('Ogaki, JP');
                      },
                      tooltip: '天気を更新',
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              final taskProvider = Provider.of<TaskProvider>(
                context,
                listen: false,
              );
              showSearch(
                context: context,
                delegate: TaskSearchDelegate(
                  allTasks: taskProvider.tasks,
                  onTaskTap: (task) {
                    setState(() {
                      _selectedDay = task.date;
                      _focusedDay = task.date;
                    });
                    // 遅延実行でスクロールなどを調整（必要に応じて）
                    Future.delayed(const Duration(milliseconds: 300), () {
                      _editTask(task);
                    });
                  },
                ),
              );
            },
            tooltip: 'タスクを検索',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              await authProvider.signOut();
            },
            tooltip: 'ログアウト',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background - Calendar
          Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                locale: 'ja_JP',
                availableCalendarFormats: const {
                  CalendarFormat.month: '月',
                  CalendarFormat.twoWeeks: '2週間',
                  CalendarFormat.week: '週',
                },
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: (day) {
                  return Provider.of<TaskProvider>(
                    context,
                    listen: false,
                  ).getTasksForDay(day);
                },
              ),
              const SizedBox(height: 100), // Space for the sheet peek
            ],
          ),

          // Draggable Task Sheet
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.4,
            minChildSize: 0.2,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Handle (Click to Slide & Long Press to Drag)
                    GestureDetector(
                      onTap: () {
                        if (_sheetController.size < 0.5) {
                          _sheetController.animateTo(
                            0.9,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                          );
                        } else {
                          _sheetController.animateTo(
                            0.4,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      onVerticalDragUpdate: (details) {
                        final screenHeight = MediaQuery.of(context).size.height;
                        double newSize =
                            (_sheetController.size * screenHeight -
                                details.delta.dy) /
                            screenHeight;
                        if (newSize < 0.2) newSize = 0.2;
                        if (newSize > 0.9) newSize = 0.9;
                        _sheetController.jumpTo(newSize);
                      },
                      onVerticalDragEnd: (_) {
                        if (_sheetController.size > 0.65) {
                          _sheetController.animateTo(
                            0.9,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                          );
                        } else {
                          _sheetController.animateTo(
                            0.4,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      child: Container(
                        color: Colors.transparent, // Expand tap area
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Consumer<TaskProvider>(
                        builder: (context, taskProvider, child) {
                          final tasks = taskProvider.getTasksForDay(
                            _selectedDay ?? DateTime.now(),
                          );
                          return DailyTimelineView(
                            tasks: tasks,
                            scrollController: scrollController,
                            onEdit: _editTask,
                            onToggle:
                                (id) => taskProvider.toggleTaskCompletion(id),
                            onDelete: (id) => taskProvider.deleteTask(id),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        heroTag: 'manual_add',
        tooltip: '手動で追加',
        child: const Icon(Icons.add),
      ),
    );
  }
}
