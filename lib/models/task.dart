
class Task {
  final int? id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String taskDate;
  final String startTime;
  final String endTime;
  final String status;
  final String createdAt;

  const Task({
    this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.priority,
    required this.taskDate,
    required this.startTime,
    required this.endTime,
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'task_date': taskDate,
      'start_time': startTime,
      'end_time': endTime,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      priority: map['priority'] as String? ?? 'medium',
      taskDate: map['task_date'] as String? ?? '',
      startTime: map['start_time'] as String? ?? '',
      endTime: map['end_time'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}
