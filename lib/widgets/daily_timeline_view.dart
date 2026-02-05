import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import '../models/recurrence_type.dart';
import '../models/task_priority.dart';

class DailyTimelineView extends StatelessWidget {
  final List<Task> tasks;
  final ScrollController scrollController;
  final Function(Task) onEdit;
  final Function(String) onToggle;
  final Function(String) onDelete;

  const DailyTimelineView({
    super.key,
    required this.tasks,
    required this.scrollController,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  static const double _hourHeight =
      80.0; // Slightly increased for larger elements
  static const double _timeLabelWidth = 60.0;

  @override
  Widget build(BuildContext context) {
    // Sort tasks by start time for consistent overlap grouping
    final sortedTasks = List<Task>.from(tasks)..sort((a, b) {
      final startA = a.startTime.hour * 60 + a.startTime.minute;
      final startB = b.startTime.hour * 60 + b.startTime.minute;
      return startA.compareTo(startB);
    });

    return SingleChildScrollView(
      controller: scrollController,
      child: Stack(
        children: [
          // Grid lines and time labels
          Column(
            children: List.generate(25, (index) {
              return SizedBox(
                height: _hourHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: _timeLabelWidth,
                      child: Text(
                        '$index:00',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14, // Slightly larger
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10),
                        height: 1,
                        color: Colors.grey[300],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Task Cards Area
          Padding(
            padding: const EdgeInsets.only(left: _timeLabelWidth),
            child: SizedBox(
              height: _hourHeight * 24,
              child: Builder(
                builder: (context) {
                  if (tasks.isEmpty) {
                    return const Center(
                      child: Text(
                        'タスクはありません',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 18, // Larger
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  // Group overlapping tasks to display side-by-side
                  List<List<Task>> groups = [];
                  for (var task in sortedTasks) {
                    bool addedToGroup = false;
                    for (var group in groups) {
                      bool overlapsWithAny = group.any((t) {
                        final start1 =
                            t.startTime.hour * 60 + t.startTime.minute;
                        final end1 = t.endTime.hour * 60 + t.endTime.minute;
                        final start2 =
                            task.startTime.hour * 60 + task.startTime.minute;
                        final end2 =
                            task.endTime.hour * 60 + task.endTime.minute;
                        return start1 < end2 && start2 < end1;
                      });
                      if (overlapsWithAny) {
                        group.add(task);
                        addedToGroup = true;
                        break;
                      }
                    }
                    if (!addedToGroup) {
                      groups.add([task]);
                    }
                  }

                  return Stack(
                    children:
                        groups.expand((group) {
                          return group.asMap().entries.map((entry) {
                            final index = entry.key;
                            final task = entry.value;
                            final totalInGroup = group.length;

                            final startMinutes =
                                task.startTime.hour * 60 +
                                task.startTime.minute;
                            final endMinutes =
                                task.endTime.hour * 60 + task.endTime.minute;

                            // Vertical positioning
                            final top = (startMinutes / 60) * _hourHeight + 8;
                            final height =
                                ((endMinutes - startMinutes) / 60) *
                                _hourHeight;

                            // Horizontal positioning
                            final fullWidth =
                                MediaQuery.of(context).size.width -
                                _timeLabelWidth;
                            final width = (fullWidth / totalInGroup);
                            final left = index * width;

                            return Positioned(
                              top: top,
                              left: left + 2,
                              width: width - 6,
                              height:
                                  height > 70
                                      ? height
                                      : 70, // Slightly more min height for larger text
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white, // White background
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        task.isCompleted
                                            ? Colors.grey[400]!
                                            : Colors.black,
                                    width: 1.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Category accent bar
                                    Container(
                                      width: 4,
                                      decoration: BoxDecoration(
                                        color: task.category.color,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(9),
                                          bottomLeft: Radius.circular(9),
                                        ),
                                      ),
                                    ),
                                    Transform.scale(
                                      scale: 1.0, // Standard/Larger scale
                                      child: Checkbox(
                                        value: task.isCompleted,
                                        onChanged: (_) => onToggle(task.id),
                                        activeColor: Colors.blue,
                                        visualDensity:
                                            VisualDensity.comfortable,
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                task.category.icon,
                                                size: 14,
                                                color: task.category.color,
                                              ),
                                              const SizedBox(width: 4),
                                              if (task.recurrenceType !=
                                                  RecurrenceType.none)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        right: 4,
                                                      ),
                                                  child: Icon(
                                                    task.recurrenceType.icon,
                                                    size: 12,
                                                    color: Colors.blue,
                                                  ),
                                                ),
                                              Icon(
                                                task.priority.icon,
                                                size: 14,
                                                color: task.priority.color,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  task.title,
                                                  style: TextStyle(
                                                    fontSize:
                                                        totalInGroup > 1
                                                            ? 14
                                                            : 15, // Larger
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        task.isCompleted
                                                            ? Colors.grey
                                                            : Colors.black,
                                                    decoration:
                                                        task.isCompleted
                                                            ? TextDecoration
                                                                .lineThrough
                                                            : null,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${task.startTime.format(context)} - ${task.endTime.format(context)}',
                                            style: TextStyle(
                                              fontSize: 11, // Larger
                                              color:
                                                  task.isCompleted
                                                      ? Colors.grey
                                                      : Colors.blueGrey[700],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (task.memo != null &&
                                            task.memo!.isNotEmpty)
                                          IconButton(
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            iconSize: 22,
                                            icon: const Icon(
                                              Icons.note_alt_outlined,
                                              color: Colors.orange,
                                            ),
                                            onPressed:
                                                () => _showMemoDialog(
                                                  context,
                                                  task,
                                                ),
                                            tooltip: 'メモを表示',
                                          ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          iconSize: 22, // Larger
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () => onEdit(task),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          iconSize: 22, // Larger
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ), // Red delete
                                          onPressed: () => onDelete(task.id),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          });
                        }).toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMemoDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(task.category.icon, color: task.category.color),
              const SizedBox(width: 8),
              Expanded(child: Text(task.title)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'メモ:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(task.memo ?? ''),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('閉じる'),
            ),
          ],
        );
      },
    );
  }
}
