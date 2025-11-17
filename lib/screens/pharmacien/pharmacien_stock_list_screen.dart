import 'package:flutter/material.dart';
import '../../models/stock.dart';
import '../../services/stock_service.dart';
import '../../utils/session_manager.dart';

class PharmacienStockListScreen extends StatefulWidget {
  const PharmacienStockListScreen({super.key});

  @override
  State<PharmacienStockListScreen> createState() =>
      _PharmacienStockListScreenState();
}

class _PharmacienStockListScreenState extends State<PharmacienStockListScreen> {
  late Future<List<Stock>> futureStocks;
  String search = "";

  Future<List<Stock>> loadStocks() async {
    final token = await SessionManager.getAuthToken();
    return StockService(token: token).getStocks();
  }

  @override
  void initState() {
    super.initState();
    futureStocks = loadStocks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock de la pharmacie"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, "/pharmacien/stock/add")
              .then((_) => setState(() => futureStocks = loadStocks()));
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "Rechercher un médicament",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Stock>>(
              future: futureStocks,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final stocks = snapshot.data!;
                final filtered = stocks
                    .where((s) => s.medicament.toString().contains(search))
                    .toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("Aucun stock trouvé"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final stock = filtered[index];
                    return ListTile(
                      title: Text("Médicament ID : ${stock.medicament}"),
                      subtitle: Text(
                          "Quantité : ${stock.quantiteDisponible} | Prix : ${stock.prixVente} FCFA"),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.pushNamed(
                        context,
                        "/pharmacien/stock/update",
                        arguments: stock,
                      ).then((_) {
                        setState(() => futureStocks = loadStocks());
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
