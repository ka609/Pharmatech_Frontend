import 'package:flutter/material.dart';
import '../../models/prescription.dart';

class ClientPrescriptionDetailsScreen extends StatelessWidget {
  final Prescription prescription;

  const ClientPrescriptionDetailsScreen(
      {super.key, required this.prescription});

  @override
  Widget build(BuildContext context) {
    final p = prescription;

    return Scaffold(
      appBar: AppBar(title: const Text("Détails de la prescription")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Commande : ${p.commande}",
                style: const TextStyle(fontSize: 20)),
            Text("Date d'envoi : ${p.dateTelechargement}"),
            const SizedBox(height: 20),
            Text("Fichier :", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                // Ouvrir le fichier
              },
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf, size: 40),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.fichierUrl)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              p.valide ? "Prescription validée" : "En attente de validation",
              style: TextStyle(
                fontSize: 18,
                color: p.valide ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
