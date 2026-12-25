import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_flow/main.dart';
import 'package:task_flow/providers/task_provider.dart';
import 'package:task_flow/screens/create_update_task_screen.dart';
import 'package:task_flow/screens/dashboard_screen.dart';
import 'package:task_flow/screens/login_screen.dart';
import 'package:task_flow/widgets/task_card.dart';

Future<void> pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  // Tall enough that the whole task form is on screen.
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // Without mock values, getInstance() never completes in a widget test.
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPreferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(MyApp(sharedPreferences: sharedPreferences));
  await tester.pump(const Duration(seconds: 3)); // Splash delay
  await tester.pumpAndSettle();
}

/// Lets the flushbar animate in, time out after 3 seconds, and animate out.
Future<void> dismissFlushbar(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('splash leads to login when signed out', (tester) async {
    await pumpApp(tester, {});
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a task created in the form can be swiped away', (tester) async {
    await pumpApp(tester, {
      'isAuthenticated': true,
      'username': 'Test',
      'email': 'test@example.com',
    });
    expect(find.byType(DashboardScreen), findsOneWidget);
    final tasks = tester
        .element(find.byType(DashboardScreen))
        .read<TaskProvider>();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    final form = find.byType(CreateUpdateTaskScreen);
    final fields = find.descendant(
      of: form,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'My new task');
    await tester.enterText(fields.at(1), 'Description');
    final submit = find.descendant(
      of: form,
      matching: find.byType(ElevatedButton),
    );
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await dismissFlushbar(tester);

    expect(tasks.tasks.first.title, 'My new task');
    expect(tasks.tasks.first.id, isNotNull);

    final card = find.widgetWithText(TaskCard, 'My new task');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.fling(card, const Offset(-600, 0), 2000);
    await dismissFlushbar(tester);

    expect(tasks.tasks.where((t) => t.title == 'My new task'), isEmpty);
  });
}
