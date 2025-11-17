// lib/utils/session_manager.dart
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _authTokenKey = 'authToken';
  // Clé pour stocker l'ID de la pharmacie (ou de la demande) soumise par l'utilisateur
  static const String _pharmacieIdKey = 'pharmacieId';

  // --- Auth Token ---
  static Future<void> saveAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authTokenKey, token);
  }

  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  // --- Pharmacie ID ---
  static Future<void> savePharmacieId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pharmacieIdKey, id);
  }

  static Future<int?> getPharmacieId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pharmacieIdKey);
  }

  // --- Clear Session ---
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
    await prefs.remove(_pharmacieIdKey); // Nettoyer aussi l'ID de la pharmacie
  }

  static Future<void> clearAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
  }
}
