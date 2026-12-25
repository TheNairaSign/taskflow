import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/models/task.dart';
import 'package:task_flow/providers/task_provider.dart';

Task newTask(String title, {int? id}) => Task(
      id: id,
      userId: 1,
      title: title,
      description: '',
      project: 'Test',
      createdAt: DateTime(2026),
    );

void main() {
  late TaskProvider provider;

  setUp(() => provider = TaskProvider());

  Task byTitle(String title) =>
      provider.tasks.singleWhere((task) => task.title == title);

  test('created tasks get unique IDs', () async {
    await provider.createTask(newTask('A'));
    await provider.createTask(newTask('B'));

    final ids = provider.tasks.map((task) => task.id).toList();
    expect(ids, isNot(contains(null)));
    expect(ids.toSet().length, ids.length);
  });

  test('updating a created task leaves other created tasks alone', () async {
    await provider.createTask(newTask('A'));
    await provider.createTask(newTask('B'));

    await provider.updateTask(newTask('A edited', id: byTitle('A').id));

    expect(byTitle('A edited').id, isNotNull);
    expect(byTitle('B').id, isNotNull);
    expect(provider.tasks.where((task) => task.title == 'A'), isEmpty);
  });

  test('created tasks can be deleted and their IDs are not reused', () async {
    await provider.createTask(newTask('A'));
    final deletedId = byTitle('A').id!;
    await provider.deleteTask(deletedId);
    expect(provider.tasks.where((task) => task.title == 'A'), isEmpty);

    await provider.createTask(newTask('B'));
    expect(byTitle('B').id, isNot(deletedId));
  });
}
