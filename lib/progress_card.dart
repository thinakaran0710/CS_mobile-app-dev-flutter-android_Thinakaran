import 'package:flutter/material.dart';

import 'styles.dart';
import 'task.dart';

/// Done / total for the tasks shown. Zero tasks: no division.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final value = total == 0 ? 0.0 : done / total;
    return Padding(
      padding: const EdgeInsets.all(Gap.small),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(total == 0
              ? 'No tasks to measure'
              : '$done of $total done (${(value * 100).round()}%)'),
          const SizedBox(height: Gap.small),
          LinearProgressIndicator(value: value, semanticsLabel: 'Progress'),
        ],
      ),
    );
  }
}
