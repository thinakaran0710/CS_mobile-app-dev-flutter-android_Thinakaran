import 'package:flutter/material.dart';

import 'edit_screen.dart';
import 'progress_card.dart';
import 'styles.dart';
import 'task.dart';
import 'task_row.dart';
import 'task_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskStore? _store;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final store = await TaskStore.load();
      if (!mounted) return;
      setState(() => _store = store);
      if (store.recovered) {
        WidgetsBinding.instance.addPostFrameCallback((_) =>
            _message('Saved tasks could not be read. A copy was kept.'));
      }
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  /// Runs a store change (which saves immediately) and redraws.
  Future<void> _change(Future<void> Function() action) async {
    try {
      final pending = action();
      setState(() {});
      await pending;
    } catch (_) {
      _message('Could not save. Your last change may be lost.');
    }
    if (mounted) setState(() {});
  }

  Future<void> _edit([Task? task]) async {
    final store = _store!;
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => EditScreen(task: task, subjects: store.subjects),
      ),
    );
    if (result == null) return;
    await _change(() async {
      if (await store.upsert(result)) {
        _message('Filter cleared so you can see "${result.title}".');
      }
    });
  }

  Future<void> _delete(Task task) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) await _change(() => _store!.delete(task.id));
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    return Scaffold(
      appBar: AppBar(title: const Text('PocketPlan')),
      floatingActionButton: store == null
          ? null
          : FloatingActionButton(
              tooltip: 'Add task',
              onPressed: _edit,
              child: const Icon(Icons.add),
            ),
      body: store == null
          ? Center(
              child: _loadFailed
                  ? const Text('Could not open storage. Restart the app.')
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Loading tasks'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                  Gap.medium, Gap.small, Gap.medium, Gap.fabClearance),
              children: [
                Wrap(
                  spacing: Gap.small,
                  children: [
                    for (final s in <String?>[null, ...store.subjects])
                      ChoiceChip(
                        label: Text(s ?? 'All'),
                        selected: store.filter == s,
                        onSelected: (_) => _change(() => store.setFilter(s)),
                      ),
                  ],
                ),
                ProgressCard(tasks: store.visibleTasks),
                if (store.visibleTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(Gap.medium),
                    child: Text('No tasks yet. Tap + to add one.'),
                  ),
                for (final task in store.visibleTasks)
                  TaskRow(
                    key: ValueKey(task.id),
                    task: task,
                    onDone: (v) => _change(() => store.setDone(task.id, v)),
                    onEdit: () => _edit(task),
                    onDelete: () => _delete(task),
                  ),
              ],
            ),
    );
  }
}
