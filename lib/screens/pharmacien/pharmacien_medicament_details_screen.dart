import 'package:flutter/material.dart';
import '../../models/medicament.dart';

class PharmacienMedicamentDetailsScreen extends StatelessWidget {
  final Medicament medicament;

  const PharmacienMedicamentDetailsScreen({
    super.key,
    required this.medicament,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicament.nomCommercial)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (medicament.photoMedicament != null)
              Image.network(
                medicament.photoMedicament!,
                height: 180,
                fit: BoxFit.cover,
              ),
            const SizedBox(height: 20),
            Text("Nom commercial : ${medicament.nomCommercial}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text("Nom générique : ${medicament.nomGenerique ?? "N/A"}"),
            const SizedBox(height: 8),
            Text("Catégorie : ${medicament.categorie ?? "N/A"}"),
            const Divider(height: 25),
            Text("Description : ${medicament.description ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text("Composition : ${medicament.composition ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text("Indications : ${medicament.indications ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text(
                "Contre-indications : ${medicament.contreIndications ?? "Aucune"}"),
            const SizedBox(height: 10),
            Text("Posologie : ${medicament.posologie ?? "Aucune"}"),
            const Divider(height: 25),
            Text("Prix standard : ${medicament.prixStandard} FCFA",
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
