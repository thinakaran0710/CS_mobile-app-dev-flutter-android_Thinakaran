import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/main.dart';
import 'package:pocketplan/task.dart';
import 'package:pocketplan/task_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empty storage gives the four seed tasks', () async {
    expect((await TaskStore.load()).tasks.length, 4);
  });

  test('changes are still there after loading again', () async {
    final a = await TaskStore.load();
    await a.setDone('seed-3', true);
    await a.upsert(const Task(
        id: 'new', title: 'Past papers', subject: 'Math', plannedDay: 5));

    final b = await TaskStore.load();
    expect(b.tasks.length, 5);
    expect(b.tasks.firstWhere((t) => t.id == 'seed-3').done, isTrue);
  });

  test('deleting everything does not bring the seeds back', () async {
    final a = await TaskStore.load();
    for (final t in a.tasks) {
      await a.delete(t.id);
    }
    expect((await TaskStore.load()).tasks, isEmpty);
  });

  test('adding outside the filter clears it', () async {
    final s = await TaskStore.load();
    await s.setFilter('Math');
    final cleared = await s.upsert(const Task(
        id: 'new', title: 'Poster', subject: 'Design', plannedDay: 5));
    expect(cleared, isTrue);
    expect(s.filter, isNull);
  });

  test('unreadable data is backed up', () async {
    SharedPreferences.setMockInitialValues({TaskStore.tasksKey: 'broken'});
    final s = await TaskStore.load();
    expect(s.recovered, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(TaskStore.backupKey), 'broken');
  });

  testWidgets('home screen shows seed tasks', (tester) async {
    await tester.pumpWidget(const PocketPlanApp());
    await tester.pumpAndSettle();
    expect(find.text('Algebra'), findsOneWidget);
  });
}
