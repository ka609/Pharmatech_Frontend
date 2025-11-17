import 'package:flutter/material.dart';
import '../../services/stock_service.dart';
import '../../models/stock.dart';
import '../../utils/session_manager.dart';

class PharmacienStockUpdateScreen extends StatefulWidget {
  final Stock stock;

  const PharmacienStockUpdateScreen({super.key, required this.stock});

  @override
  State<PharmacienStockUpdateScreen> createState() =>
      _PharmacienStockUpdateScreenState();
}

class _PharmacienStockUpdateScreenState
    extends State<PharmacienStockUpdateScreen> {
  late TextEditingController quantiteCtrl;
  late TextEditingController prixCtrl;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    quantiteCtrl =
        TextEditingController(text: widget.stock.quantiteDisponible.toString());
    prixCtrl = TextEditingController(text: widget.stock.prixVente.toString());
  }

  Future<void> update() async {
    setState(() => loading = true);

    final token = await SessionManager.getAuthToken();

    await StockService(token: token).updateStock(widget.stock.id, {
      "quantite_disponible": int.parse(quantiteCtrl.text),
      "prix_vente": double.parse(prixCtrl.text),
    });

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Modifier stock #${widget.stock.id}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: quantiteCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantité"),
            ),
            TextFormField(
              controller: prixCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Prix de vente"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : update,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Mettre à jour"),
            )
          ],
        ),
      ),
    );
  }
}
