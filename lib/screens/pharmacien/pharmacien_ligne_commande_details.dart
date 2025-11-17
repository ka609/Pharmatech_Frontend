import 'package:flutter/material.dart';
import '../../models/ligne_commande.dart';

class PharmacienLigneCommandeDetailsScreen extends StatelessWidget {
  final LigneCommande ligne;
  const PharmacienLigneCommandeDetailsScreen({super.key, required this.ligne});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ligne #${ligne.id}')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Commande: ${ligne.commande}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Médicament: ${ligne.medicament}'),
          const SizedBox(height: 8),
          Text('Pharmacie fournisseur: ${ligne.pharmacieFournisseur}'),
          const SizedBox(height: 8),
          Text('Quantité commandée: ${ligne.quantiteCommandee}'),
          const SizedBox(height: 8),
          Text(
              'Prix unitaire acheté: ${ligne.prixUnitaireAchete.toStringAsFixed(0)} FCFA'),
        ]),
      ),
    );
  }
}
