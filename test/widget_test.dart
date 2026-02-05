// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_saisyuukadai/main.dart';
import 'package:flutter_application_saisyuukadai/providers/task_provider.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    final taskProvider = TaskProvider();
    await tester.pumpWidget(MyApp(taskProvider: taskProvider));

    // Verify that the app title is shown.
    expect(find.text('タスク管理'), findsOneWidget);
    // Verify that the empty state message is shown.
    expect(find.text('タスクはありません'), findsOneWidget);
  });
}
