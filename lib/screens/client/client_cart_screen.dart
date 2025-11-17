import 'package:flutter/material.dart';

class ClientCartScreen extends StatelessWidget {
  const ClientCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Remplacer avec la vraie logique du backend plus tard
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart, size: 80, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Votre panier est vide',
              style: TextStyle(fontSize: 22, color: Colors.grey),
            ),
            const SizedBox(height: 15),
            const Text(
              'Les articles ajoutés apparaîtront ici.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Retour au catalogue'),
              onPressed: () => Navigator.pop(context),
            )
          ],
        ),
      ),
    );
  }
}
