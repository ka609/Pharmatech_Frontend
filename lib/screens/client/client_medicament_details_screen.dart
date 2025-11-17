import 'package:flutter/material.dart';
import '../../models/medicament.dart';

class ClientMedicamentDetailsScreen extends StatelessWidget {
  final Medicament medicament;

  const ClientMedicamentDetailsScreen({super.key, required this.medicament});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicament.nomCommercial)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (medicament.photoMedicament != null)
              Image.network(medicament.photoMedicament!,
                  height: 180, fit: BoxFit.cover),
            const SizedBox(height: 20),
            Text(medicament.nomCommercial,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text("Prix : ${medicament.prixStandard} FCFA",
                style: const TextStyle(fontSize: 16)),
            const Divider(height: 25),
            Text("Description : ${medicament.description ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text("Indications : ${medicament.indications ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text("Posologie : ${medicament.posologie ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text(
                "Contre-Indications : ${medicament.contreIndications ?? "Aucune"}"),
          ],
        ),
      ),
    );
  }
}
