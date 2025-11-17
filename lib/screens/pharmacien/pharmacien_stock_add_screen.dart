import 'package:flutter/material.dart';
import '../../models/stock.dart';
import '../../services/stock_service.dart';
import '../../utils/session_manager.dart';

class PharmacienStockAddScreen extends StatefulWidget {
  const PharmacienStockAddScreen({super.key});

  @override
  State<PharmacienStockAddScreen> createState() =>
      _PharmacienStockAddScreenState();
}

class _PharmacienStockAddScreenState extends State<PharmacienStockAddScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController medicamentCtrl = TextEditingController();
  final TextEditingController quantiteCtrl = TextEditingController();
  final TextEditingController prixVenteCtrl = TextEditingController();
  final TextEditingController prixAchatCtrl = TextEditingController();
  final TextEditingController dateExpCtrl = TextEditingController();
  final TextEditingController lotCtrl = TextEditingController();

  bool loading = false;

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final token = await SessionManager.getAuthToken();

    final newStock = Stock(
      id: 0,
      pharmacie: 1,
      medicament: int.parse(medicamentCtrl.text),
      quantiteDisponible: int.parse(quantiteCtrl.text),
      prixVente: double.parse(prixVenteCtrl.text),
      dateEntreeStock: DateTime.now().toIso8601String(),
      prixAchat: double.tryParse(prixAchatCtrl.text),
      dateExpiration: dateExpCtrl.text.isNotEmpty ? dateExpCtrl.text : null,
      lotNumber: lotCtrl.text,
    );

    await StockService(token: token).createStock(newStock);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un stock")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: medicamentCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "ID Médicament"),
                validator: (v) => v!.isEmpty ? "Champ obligatoire" : null,
              ),
              TextFormField(
                controller: quantiteCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Quantité"),
              ),
              TextFormField(
                controller: prixVenteCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Prix de vente"),
              ),
              TextFormField(
                controller: prixAchatCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: "Prix d'achat (optionnel)"),
              ),
              TextFormField(
                controller: dateExpCtrl,
                decoration: const InputDecoration(
                    labelText: "Date expiration (optionnel)"),
              ),
              TextFormField(
                controller: lotCtrl,
                decoration: const InputDecoration(labelText: "Numéro de lot"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : save,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Enregistrer"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
