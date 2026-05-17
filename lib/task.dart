class Task {
  final int id;
  final String title;
  final String? description; 
  final DateTime deadline;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.deadline,
    required this.isCompleted,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: int.parse(json['id'].toString()),
      title: json['title'],
      description: json['description'],
      deadline: DateTime.parse(json['deadline']),
      isCompleted: json['is_completed'] == '1' || json['is_completed'] == 1,
    );
  }
}