import 'package:flutter/material.dart';

enum TaskCategory {
  work,
  personal,
  study,
  exercise,
  wakeUp,
  sleep,
  shopping,
  break_,
  workTask,
  other,
}

extension TaskCategoryExtension on TaskCategory {
  String get displayName {
    switch (this) {
      case TaskCategory.work:
        return '仕事';
      case TaskCategory.personal:
        return '個人';
      case TaskCategory.study:
        return '勉強';
      case TaskCategory.exercise:
        return '運動';
      case TaskCategory.wakeUp:
        return '起床';
      case TaskCategory.sleep:
        return '就寝';
      case TaskCategory.shopping:
        return '買い物';
      case TaskCategory.break_:
        return '休憩';
      case TaskCategory.workTask:
        return '作業';
      case TaskCategory.other:
        return 'その他';
    }
  }

  Color get color {
    switch (this) {
      case TaskCategory.work:
        return Colors.blue;
      case TaskCategory.personal:
        return Colors.green;
      case TaskCategory.study:
        return Colors.orange;
      case TaskCategory.exercise:
        return Colors.red;
      case TaskCategory.wakeUp:
        return Colors.amber;
      case TaskCategory.sleep:
        return Colors.deepPurple;
      case TaskCategory.shopping:
        return Colors.pink;
      case TaskCategory.break_:
        return Colors.cyan;
      case TaskCategory.workTask:
        return Colors.indigo;
      case TaskCategory.other:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.work:
        return Icons.work;
      case TaskCategory.personal:
        return Icons.person;
      case TaskCategory.study:
        return Icons.school;
      case TaskCategory.exercise:
        return Icons.fitness_center;
      case TaskCategory.wakeUp:
        return Icons.wb_sunny;
      case TaskCategory.sleep:
        return Icons.bedtime;
      case TaskCategory.shopping:
        return Icons.shopping_cart;
      case TaskCategory.break_:
        return Icons.coffee;
      case TaskCategory.workTask:
        return Icons.build;
      case TaskCategory.other:
        return Icons.more_horiz;
    }
  }

  String toJson() => name;

  static TaskCategory fromJson(String json) {
    return TaskCategory.values.firstWhere(
      (e) => e.name == json,
      orElse: () => TaskCategory.other,
    );
  }
}
