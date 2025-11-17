import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pharmatech/providers/auth_provider.dart';
import 'package:pharmatech/screens/auth/register_screen.dart'
    show RegisterScreen;
import 'package:pharmatech/screens/client/client_home_screen.dart';
import 'package:pharmatech/screens/pharmacien/pharmacien_home_screen.dart';
import 'package:pharmatech/services/auth_service.dart';
import '../../widgets/custom_button.dart' as button;
import '../../widgets/custom_text_field.dart' as text;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService(); // ✅ Nom valide

  @override
  void initState() {
    super.initState();
    _checkLoginStatus(); // Vérifie si l’utilisateur est déjà connecté
  }

  Future<void> _checkLoginStatus() async {
    final isLogged = await _authService.isLoggedIn();
    if (isLogged && mounted) {
      final token = await _authService.getToken();
      if (token != null) {
        // On pourrait recharger le profil ici si besoin
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ClientHomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 10,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Bienvenue",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Connectez-vous pour accéder à votre espace.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  text.CustomTextField(
                    controller: _usernameController,
                    labelText: 'Nom d\'utilisateur ou Email',
                    prefixIcon: const Icon(Icons.person_pin_circle),
                  ),
                  const SizedBox(height: 15),
                  text.CustomTextField(
                    controller: _passwordController,
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    obscureText: true,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  "Fonctionnalité 'Mot de passe oublié' à implémenter.")),
                        );
                      },
                      child: Text("Mot de passe oublié ?",
                          style: TextStyle(color: Colors.grey[700])),
                    ),
                  ),
                  const SizedBox(height: 20),
                  authProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : button.CustomButton(
                          text: 'Se connecter',
                          onPressed: () => _submitLogin(context, authProvider),
                        ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: Text(
                      "Je n'ai pas de compte ? S'inscrire",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submitLogin(BuildContext context, AuthProvider authProvider) async {
    final success = await authProvider.login(
      _usernameController.text,
      _passwordController.text,
    );

    if (!context.mounted) return;

    if (success) {
      // ✅ Le token est déjà sauvegardé dans AuthProvider via SessionManager
      Widget homeScreen = authProvider.user?.role == 'Pharmacien'
          ? const PharmacienHomeScreen()
          : ClientHomeScreen();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => homeScreen),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Échec de la connexion. Vérifiez vos identifiants.'),
        ),
      );
    }
  }
}
