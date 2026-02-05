import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/task_category.dart';

class TaskSearchDelegate extends SearchDelegate<Task?> {
  final List<Task> allTasks;
  final Function(Task) onTaskTap;

  TaskSearchDelegate({required this.allTasks, required this.onTaskTap});

  @override
  String get searchFieldLabel => 'タスクを検索';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final results =
        allTasks.where((task) {
          final searchLower = query.toLowerCase();
          final titleLower = task.title.toLowerCase();
          final memoLower = task.memo?.toLowerCase() ?? '';
          return titleLower.contains(searchLower) ||
              memoLower.contains(searchLower);
        }).toList();

    if (results.isEmpty) {
      return const Center(child: Text('見つかりませんでした'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final task = results[index];
        final dateStr = DateFormat('yyyy/MM/dd').format(task.date);

        return ListTile(
          leading: Icon(task.category.icon, color: task.category.color),
          title: Text(task.title),
          subtitle: Text(
            '$dateStr ${task.startTime.format(context)} - ${task.endTime.format(context)}',
          ),
          trailing:
              task.isCompleted
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
          onTap: () {
            close(context, task);
            onTaskTap(task);
          },
        );
      },
    );
  }
}
