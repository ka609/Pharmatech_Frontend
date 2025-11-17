// lib/models/user.dart

class User {
  final int id;
  final String username;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final String? profileImageUrl; // URL complète de la photo de profil

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.firstName,
    required this.lastName,
    this.profileImageUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',

      // ✅ correspond à ton champ Django : photo_profil
      profileImageUrl: json['photo_profil'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'first_name': firstName,
      'last_name': lastName,

      // ✅ idem côté envoi (si tu modifies la photo)
      'photo_profil': profileImageUrl,
    };
  }
}
