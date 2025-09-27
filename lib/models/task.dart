class Task {
  int? id;
  String title;
  String description;
  String status;

  Task({this.id, required this.title, required this.description, required this.status});

/*
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
    );
  }
*/

factory Task.fromJson(Map<String, dynamic> json) {
  return Task(
    id: json['id'],
    title: json['title'] ?? "",
    description: json['description'] ?? "",
    status: json['status'] ?? "Pending",
  );
}



  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'status': status,
  };
}



