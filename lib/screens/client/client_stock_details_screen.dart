import 'package:flutter/material.dart';
import '../../models/stock.dart';

class ClientStockDetailsScreen extends StatelessWidget {
  final Stock stock;

  const ClientStockDetailsScreen({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Détails du stock")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Médicament ID : ${stock.medicament}",
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text("Pharmacie ID : ${stock.pharmacie}"),
            Text("Prix de vente : ${stock.prixVente} FCFA"),
            Text("Quantité disponible : ${stock.quantiteDisponible}"),
            Text("Date entrée stock : ${stock.dateEntreeStock}"),
            if (stock.dateExpiration != null)
              Text("Expiration : ${stock.dateExpiration}"),
            if (stock.lotNumber != null) Text("Lot : ${stock.lotNumber}"),
          ],
        ),
      ),
    );
  }
}
