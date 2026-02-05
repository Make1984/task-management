import 'package:flutter/material.dart';
import '../models/task.dart';

class TimelineTaskTile extends StatelessWidget {
  final Task task;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TimelineTaskTile({
    super.key,
    required this.task,
    required this.isFirst,
    required this.isLast,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Task Card
        Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0.0),
            child: ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (_) => onToggle(),
                visualDensity: VisualDensity.compact,
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null,
                  color: task.isCompleted ? Colors.grey : null,
                ),
              ),
              subtitle: Text(
                '${task.startTime.format(context)} - ${task.endTime.format(context)}',
                style: TextStyle(
                  fontSize: 12,
                  color:
                      task.isCompleted
                          ? Colors.grey
                          : Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Connecting Line (only if not the last item)
        if (!isLast)
          Container(height: 40, width: 2, color: Colors.grey.shade400),
      ],
    );
  }
}
