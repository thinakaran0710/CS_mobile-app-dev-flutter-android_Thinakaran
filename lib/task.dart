class Task {
  const Task({
    required this.id,
    required this.title,
    required this.subject,
    required this.plannedDay,
    this.done = false,
  });

  final String id;
  final String title;
  final String subject;
  final int plannedDay;
  final bool done;

  Task copyWith({String? title, String? subject, int? plannedDay, bool? done}) =>
      Task(
        id: id,
        title: title ?? this.title,
        subject: subject ?? this.subject,
        plannedDay: plannedDay ?? this.plannedDay,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'planned_day': plannedDay,
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: json['subject'] as String,
        plannedDay: json['planned_day'] as int,
        done: json['done'] as bool,
      );
}

const seedTasks = [
  Task(id: 'seed-1', title: 'Algebra', subject: 'Math', plannedDay: 2),
  Task(id: 'seed-2', title: 'Read brief', subject: 'Design', plannedDay: 3),
  Task(id: 'seed-3', title: 'Python exercises', subject: 'Code', plannedDay: 2),
  Task(id: 'seed-4', title: 'Revise notes', subject: 'Math', plannedDay: 4),
];
