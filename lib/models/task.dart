class Task {
  // =========================
  // PROPERTIES
  // =========================
  final int? id;
  final String title;
  final String description;
  final String dueDate;
  final String category; // 'important' atau 'normal'
  final int isCompleted; // 0 = belum, 1 = selesai
  final String createdDate;

  // =========================
  // CONSTRUCTOR
  // =========================
  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    this.isCompleted = 0,
    required this.createdDate,
  });

  // =========================
  // CONVERT KE MAP (untuk database)
  // =========================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'category': category,
      'is_completed': isCompleted,
      'created_date': createdDate,
    };
  }

  // =========================
  // CONVERT DARI MAP (dari database)
  // =========================
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      dueDate: map['due_date'],
      category: map['category'],
      isCompleted: map['is_completed'] ?? 0,
      createdDate: map['created_date'],
    );
  }

  // =========================
  // COPY WITH (untuk membuat copy dengan property yang berbeda)
  // =========================
  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    String? category,
    int? isCompleted,
    String? createdDate,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      createdDate: createdDate ?? this.createdDate,
    );
  }

  @override
  String toString() =>
      'Task(id: $id, title: $title, category: $category, isCompleted: $isCompleted)';
}
