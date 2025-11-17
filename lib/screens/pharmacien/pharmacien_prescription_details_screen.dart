import 'package:flutter/material.dart';
import '../../models/prescription.dart';
import '../../utils/session_manager.dart';
import 'package:http/http.dart' as http;
import '../../constants/api_constants.dart';
import 'dart:convert';

class PharmacienPrescriptionDetailsScreen extends StatefulWidget {
  final Prescription prescription;

  const PharmacienPrescriptionDetailsScreen(
      {super.key, required this.prescription});

  @override
  State<PharmacienPrescriptionDetailsScreen> createState() =>
      _PharmacienPrescriptionDetailsScreenState();
}

class _PharmacienPrescriptionDetailsScreenState
    extends State<PharmacienPrescriptionDetailsScreen> {
  bool loading = false;

  Future<void> setStatus(bool value) async {
    setState(() => loading = true);

    final token = await SessionManager.getAuthToken();

    final response = await http.patch(
      Uri.parse("${ApiConstants.PRESCRIPTIONS}${widget.prescription.id}/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"valide": value}),
    );

    if (mounted && response.statusCode == 200) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.prescription;

    return Scaffold(
      appBar: AppBar(title: const Text("Prescription")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text("Commande : ${p.commande}",
                style: const TextStyle(fontSize: 20)),
            Text("Client : ${p.client}"),
            const SizedBox(height: 10),
            Text("Date d'envoi : ${p.dateTelechargement}"),
            const SizedBox(height: 20),
            const Text("Ordonnance :", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),

            // Affichage du fichier
            InkWell(
              onTap: () {
                // Ouvrir l'ordonnance
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.blue.shade50,
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf,
                        size: 40, color: Colors.blue),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p.fichierUrl)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (loading) const Center(child: CircularProgressIndicator()),

            if (!loading) ...[
              ElevatedButton.icon(
                onPressed: () => setStatus(true),
                icon: const Icon(Icons.verified),
                label: const Text("Valider"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => setStatus(false),
                icon: const Icon(Icons.cancel),
                label: const Text("Invalider"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
