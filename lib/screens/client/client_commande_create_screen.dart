import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/commande_provider.dart';

/// Attend un panier (cartItems) sous forme List<Map<String,dynamic>>
/// Example item: {'medicament': 1, 'quantite_commandee': 2, 'prix_unitaire_achete': 1500.0}
class ClientCommandeCreateScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final int pharmacieId;

  const ClientCommandeCreateScreen(
      {super.key, required this.cartItems, required this.pharmacieId});

  @override
  State<ClientCommandeCreateScreen> createState() =>
      _ClientCommandeCreateScreenState();
}

class _ClientCommandeCreateScreenState
    extends State<ClientCommandeCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _adresseCtrl = TextEditingController();
  String _paymentMethod = 'CASH';
  bool _submitting = false;

  double get total {
    return widget.cartItems.fold(
        0.0,
        (prev, it) =>
            prev +
            ((it['prix_unitaire_achete'] ?? 0) *
                (it['quantite_commandee'] ?? 0)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CommandeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle commande')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Form(
            key: _formKey,
            child: Column(children: [
              TextFormField(
                controller: _adresseCtrl,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Adresse de livraison'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Adresse requise' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                items: const [
                  DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                  DropdownMenuItem(
                      value: 'MOBILE_MONEY', child: Text('Mobile Money')),
                  DropdownMenuItem(
                      value: 'CARD', child: Text('Carte bancaire')),
                ],
                onChanged: (v) => setState(() => _paymentMethod = v ?? 'CASH'),
                decoration:
                    const InputDecoration(labelText: 'Méthode de paiement'),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (_, i) {
                final it = widget.cartItems[i];
                return ListTile(
                  title: Text('Med #${it['medicament']}'),
                  subtitle: Text(
                      '${it['quantite_commandee']} x ${it['prix_unitaire_achete']}'),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text('Total: ${total.toStringAsFixed(0)} FCFA',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      setState(() => _submitting = true);
                      final success = await provider.createCommande(
                        pharmacieId: widget.pharmacieId,
                        adresseLivraison: _adresseCtrl.text,
                        montantTotal: total,
                        methodePaiement: _paymentMethod,
                        lignes: widget.cartItems,
                      );
                      setState(() => _submitting = false);
                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Commande créée')));
                        Navigator.pop(context, true);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(provider.error ?? 'Erreur')));
                      }
                    },
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Valider la commande'),
            ),
          )
        ]),
      ),
    );
  }
}
