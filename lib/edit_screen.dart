import 'package:flutter/material.dart';

import 'styles.dart';
import 'task.dart';

/// Add or edit a task. Pops with the Task on save, or null on back.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.task, required this.subjects});

  final Task? task;
  final List<String> subjects;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _subject = TextEditingController(text: widget.task?.subject);
  late final _day =
      TextEditingController(text: '${widget.task?.plannedDay ?? 1}');

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _day.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    var subject = _subject.text.trim();
    // "math" and "Math" are the same subject.
    for (final s in widget.subjects) {
      if (s.toLowerCase() == subject.toLowerCase()) subject = s;
    }
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ?? '${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        subject: subject,
        plannedDay: int.parse(_day.text.trim()),
        done: widget.task?.done ?? false,
      ),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.task == null ? 'Add task' : 'Edit task')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gap.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: Gap.medium),
              TextFormField(
                controller: _subject,
                decoration: const InputDecoration(labelText: 'Subject'),
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              Wrap(
                spacing: Gap.small,
                children: [
                  for (final s in widget.subjects)
                    ActionChip(
                        label: Text(s), onPressed: () => _subject.text = s),
                ],
              ),
              const SizedBox(height: Gap.medium),
              TextFormField(
                controller: _day,
                decoration: const InputDecoration(labelText: 'Project day'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return (n == null || n < 1) ? 'Enter 1 or more' : null;
                },
              ),
              const SizedBox(height: Gap.medium),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
