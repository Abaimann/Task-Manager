class Task {
  final String id;
  final String title;
  final String? description;
  final DateTime? deadline;
  final String priority;
  final bool isCompleted;
  final bool hasReminder;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.deadline,
    required this.priority,
    this.isCompleted = false,
    this.hasReminder = false,
  });

  // Convert Task to JSON (for sending to API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'priority': priority,
      'is_completed': isCompleted,
      'has_reminder': hasReminder,
    };
  }

  // Create Task from JSON (from API response)
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'].toString(),
      title: json['title'],
      description: json['description'],
      deadline: json['deadline'] != null 
          ? DateTime.parse(json['deadline']) 
          : null,
      priority: json['priority'],
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      hasReminder: json['has_reminder'] == true || json['has_reminder'] == 1,
    );
  }
}