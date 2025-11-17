import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/session_manager.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String? _token;
  bool _isLoading = true; // 👈 commence à true le temps du check
  bool _isInitialized = false; // Pour indiquer que la vérification est finie

  User? get user => _user;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  /// 🔹 Constructeur : vérifie automatiquement si une session existe
  AuthProvider() {
    tryAutoLogin();
  }

  /// 🔹 Connexion manuelle (depuis LoginScreen)
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final authData =
          await _authService.login(username: username, password: password);

      final token = authData['access'];
      if (token == null) throw Exception("Token d'accès manquant");

      final userProfile = await _authService.fetchUserProfile(token);
      _token = token;
      _user = userProfile;
      await SessionManager.saveAuthToken(_token!);

      return true;
    } catch (e) {
      print("Erreur de connexion: $e");
      return false;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// 🔹 Inscription suivie d'une connexion automatique
  Future<bool> register(String username, String firstName, String lastName,
      String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.register(
        username: username,
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

      return await login(username, password);
    } catch (e) {
      print("Erreur d'inscription: $e");
      return false;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// 🔹 Déconnexion complète
  Future<void> logout(BuildContext context) async {
    await _authService.logout();
    await SessionManager.clearSession();
    _user = null;
    _token = null;
    notifyListeners();

    // Retourne vers la page de connexion
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  /// 🔹 Connexion automatique si un token est encore valide
  Future<void> tryAutoLogin() async {
    final token = await SessionManager.getAuthToken();

    if (token == null) {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final userProfile = await _authService.fetchUserProfile(token);
      _user = userProfile;
      _token = token;
    } catch (e) {
      print("Auto-login échoué: $e");
      await SessionManager.clearSession();
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }
}
