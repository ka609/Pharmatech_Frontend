// lib/screens/client/statut_demande_screen.dart
import 'package:flutter/material.dart';
import '../../models/pharmacie.dart'; // Assurez-vous d'avoir ce modèle
import 'client_profile_screen.dart'; // Import pour retourner à l'écran de profil

class StatutDemandeScreen extends StatelessWidget {
  final Pharmacie pharmacie;

  const StatutDemandeScreen({super.key, required this.pharmacie});

  @override
  Widget build(BuildContext context) {
    // Déterminer les couleurs et icônes
    final Color color;
    final String title;
    final String message;
    final IconData icon;
    // Texte du bouton sera conditionnel
    final String buttonLabel;
    final Color buttonColor;

    switch (pharmacie.statut) {
      case 'EN_ATTENTE':
        color = Colors.orange;
        title = "Demande en cours";
        message =
            "Votre demande a été soumise et est actuellement en cours de vérification par notre équipe d'administration. Ce processus peut prendre quelques jours.";
        icon = Icons.access_time_filled;
        buttonLabel = "Retourner au Profil (Vérifier plus tard)";
        buttonColor = Colors.blueGrey;
        break;
      case 'REJETE':
        color = Colors.red;
        title = "Demande Rejetée";
        message =
            "Votre demande a été rejetée. Veuillez revoir les exigences et soumettre une nouvelle demande.";
        icon = Icons.cancel;
        buttonLabel = "Soumettre une nouvelle demande";
        buttonColor = Colors.red.shade700;
        break;
      case 'APPROUVE':
        // Ce cas ne devrait jamais arriver ici grâce à ProfileScreen, mais par sécurité.
        color = Colors.green;
        title = "Demande Approuvée";
        message =
            "Félicitations! Votre pharmacie est approuvée. Vous serez redirigé vers le Tableau de Bord.";
        icon = Icons.check_circle;
        buttonLabel = "Aller au Tableau de Bord";
        buttonColor = Colors.green;
        break;
      default:
        color = Colors.grey;
        title = "Statut Inconnu";
        message = "Statut inconnu. Veuillez contacter le support.";
        icon = Icons.help_outline;
        buttonLabel = "Retourner au Profil";
        buttonColor = Colors.blueGrey;
    }

    // Définir la fonction de navigation
    void onButtonPressed() {
      // Retourne toujours au ProfileScreen qui réévaluera la situation
      // Note: Le ProfileScreen gère la redirection vers le formulaire si la demande est rejetée.
      // Le `pop` est suffisant si cet écran est poussé. Si vous voulez un nettoyage complet, utilisez `pushReplacement`.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: color),
              const SizedBox(height: 20),
              Text(
                title,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Pharmacie: ${pharmacie.nomPharmacie}",
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 30),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 50),

              // Bouton d'action
              ElevatedButton.icon(
                onPressed: onButtonPressed,
                icon: Icon(pharmacie.statut == 'REJETE'
                    ? Icons.add_circle
                    : Icons.arrow_back),
                label: Text(buttonLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
