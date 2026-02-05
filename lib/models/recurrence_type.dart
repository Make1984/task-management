import 'package:flutter/material.dart';

enum RecurrenceType { none, daily, weekly, monthly }

extension RecurrenceTypeExtension on RecurrenceType {
  String get displayName {
    switch (this) {
      case RecurrenceType.none:
        return 'なし';
      case RecurrenceType.daily:
        return '毎日';
      case RecurrenceType.weekly:
        return '毎週';
      case RecurrenceType.monthly:
        return '毎月';
    }
  }

  IconData get icon {
    switch (this) {
      case RecurrenceType.none:
        return Icons.event;
      case RecurrenceType.daily:
        return Icons.today;
      case RecurrenceType.weekly:
        return Icons.date_range;
      case RecurrenceType.monthly:
        return Icons.calendar_month;
    }
  }

  String toJson() => name;

  static RecurrenceType fromJson(String json) {
    return RecurrenceType.values.firstWhere(
      (e) => e.name == json,
      orElse: () => RecurrenceType.none,
    );
  }
}
