class User {
  final int id;
  final String email;
  final String role;
  final int? routeId;

  User({required this.id, required this.email, required this.role, this.routeId});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0, // Fallback if not in JWT yet
      email: json['email'],
      role: json['role'],
      routeId: json['route_id'],
    );
  }
}