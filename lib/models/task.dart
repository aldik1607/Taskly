import 'dart:math';

enum Priority { low, medium, high }

class Task {
  final int id;
  final String title;
  bool completed;
  final Priority priority;

  Task({
    required this.id,
    required this.title,
    required this.completed,
    required this.priority,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final priorities = Priority.values;
    final priority = priorities[Random().nextInt(priorities.length)];
    return Task(
      id: json['id'],
      title: json['title'],
      completed: json['completed'],
      priority: priority,
    );
  }

  Task copyWith({bool? completed}) {
    return Task(
      id: id,
      title: title,
      completed: completed ?? this.completed,
      priority: priority,
    );
  }
}
