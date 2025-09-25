// lib/models/user.dart
class User {
  final int id;
  final String username;
  final String? email;
  final String? role; // opcional si alguna vez lo usas

  User({
    required this.id,
    required this.username,
    this.email,
    this.role,
  });

  /// Para mapear directo desde la respuesta del login_api que devuelve:
  /// { status, user: <username>, email, id }
  factory User.fromLoginResponse(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['user'] ?? json['username'] ?? '',
      email: json['email'],
      role: json['role'], // si no viene, queda null
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'role': role,
  };
}
