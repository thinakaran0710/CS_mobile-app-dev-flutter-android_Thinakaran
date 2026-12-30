import 'package:flutter/material.dart';

import 'styles.dart';
import 'task.dart';

/// One task. No fixed height, so it grows with the system font size.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.onDone,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final ValueChanged<bool> onDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gap.small),
        child: Row(
          children: [
            Semantics(
              label: 'Done: ${task.title}',
              child: Checkbox(
                value: task.done,
                onChanged: (v) => onDone(v ?? false),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.all(Gap.small),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title,
                          style: taskTitleStyle(context, task.done)),
                      Text('${task.subject} · Day ${task.plannedDay}',
                          style: taskMetaStyle(context)),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Edit ${task.title}',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Delete ${task.title}',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
