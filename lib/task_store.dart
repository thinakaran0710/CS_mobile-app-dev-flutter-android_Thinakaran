import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'task.dart';

/// Holds the tasks and the active filter. Every change is written at once.
class TaskStore {
  TaskStore._(this._prefs);

  static const tasksKey = 'tasks';
  static const filterKey = 'filter';
  static const backupKey = 'tasks_unreadable_backup';

  final SharedPreferences _prefs;
  List<Task> _tasks = [];
  String? _filter; // null means All

  /// True if saved data could not be read and was set aside.
  bool recovered = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  String? get filter => _filter;

  List<Task> get visibleTasks => _filter == null
      ? tasks
      : _tasks.where((t) => t.subject == _filter).toList();

  List<String> get subjects =>
      _tasks.map((t) => t.subject).toSet().toList()..sort();

  static Future<TaskStore> load() async {
    final store = TaskStore._(await SharedPreferences.getInstance());
    await store._read();
    return store;
  }

  Future<void> _read() async {
    final raw = _prefs.getString(tasksKey);
    if (raw == null) {
      // First launch. A saved empty list is "[]", so it is not re-seeded.
      _tasks = List.of(seedTasks);
      await _saveTasks();
    } else {
      try {
        _tasks = (jsonDecode(raw) as List)
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        // Keep the unreadable text instead of destroying it.
        await _prefs.setString(backupKey, raw);
        _tasks = [];
        recovered = true;
        await _saveTasks();
      }
    }
    _filter = _prefs.getString(filterKey);
    if (_filter != null && !subjects.contains(_filter)) await setFilter(null);
  }

  Future<void> setFilter(String? subject) async {
    _filter = subject;
    final ok = subject == null
        ? await _prefs.remove(filterKey)
        : await _prefs.setString(filterKey, subject);
    if (!ok) throw StateError('Filter was not saved');
  }

  /// Adds or edits a task. Returns true if the filter had to be cleared
  /// so that the saved task stays visible.
  Future<bool> upsert(Task task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i == -1) {
      _tasks.add(task);
    } else {
      _tasks[i] = task;
    }
    final hidden = _filter != null && task.subject != _filter;
    await _saveTasks();
    if (hidden) await setFilter(null);
    return hidden;
  }

  Future<void> setDone(String id, bool done) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i] = _tasks[i].copyWith(done: done);
    await _saveTasks();
  }

  Future<void> delete(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    if (_filter != null && !subjects.contains(_filter)) await setFilter(null);
  }

  Future<void> _saveTasks() async {
    final ok = await _prefs.setString(
        tasksKey, jsonEncode(_tasks.map((t) => t.toJson()).toList()));
    if (!ok) throw StateError('Tasks were not saved');
  }
}
