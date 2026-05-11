class User {
  // =========================
  // PROPERTIES
  // =========================
  final int? id;
  final String username;
  final String password;

  // =========================
  // CONSTRUCTOR
  // =========================
  User({
    this.id,
    required this.username,
    required this.password,
  });

  // =========================
  // CONVERT KE MAP (untuk database)
  // =========================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
    };
  }

  // =========================
  // CONVERT DARI MAP (dari database)
  // =========================
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
    );
  }

  // =========================
  // COPY WITH (untuk membuat copy dengan property yang berbeda)
  // =========================
  User copyWith({
    int? id,
    String? username,
    String? password,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
    );
  }

  @override
  String toString() => 'User(id: $id, username: $username)';
}
