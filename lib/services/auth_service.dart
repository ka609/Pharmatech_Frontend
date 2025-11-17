import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/user.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';

  /// 🔹 Connexion utilisateur
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.LOGIN),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'] ?? data['access']; // selon ton backend
      if (token != null) {
        await saveToken(token); // ✅ Sauvegarde du token localement
      }
      return data;
    } else {
      final msg = jsonDecode(response.body);
      throw Exception(
          'Échec de la connexion : ${msg['detail'] ?? 'Identifiants incorrects.'}');
    }
  }

  /// 🔹 Inscription utilisateur
  Future<Map<String, dynamic>> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.REGISTER),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'username': username,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final msg = jsonDecode(response.body);
      throw Exception('Échec de l\'inscription : $msg');
    }
  }

  /// 🔹 Récupération du profil utilisateur
  Future<User> fetchUserProfile(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.PROFILE),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print("DEBUG → Header Authorization envoyé: Bearer $token");
    print("DEBUG → Status code profil: ${response.statusCode}");

    if (response.statusCode == 200) {
      final body = utf8.decode(response.bodyBytes);
      final data = jsonDecode(body) as Map<String, dynamic>;

      final userData = data['utilisateur'] ?? data['user'] ?? data;
      final role = data['role'] ?? 'Client';

      userData['role'] = role;
      return User.fromJson(Map<String, dynamic>.from(userData));
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception(
          'Accès refusé (Code ${response.statusCode}). Vérifie les permissions du profil.');
    } else {
      throw Exception(
          'Erreur inattendue (${response.statusCode}) : ${response.body}');
    }
  }

  /// 🔹 Sauvegarde du token localement
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// 🔹 Récupération du token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// 🔹 Vérifie si un utilisateur est encore connecté
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  /// 🔹 Déconnexion
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
