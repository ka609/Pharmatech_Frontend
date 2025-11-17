import 'package:flutter/material.dart';
import '../../models/stock.dart';
import '../../services/stock_service.dart';

class ClientStockListScreen extends StatefulWidget {
  const ClientStockListScreen({super.key});

  @override
  State<ClientStockListScreen> createState() => _ClientStockListScreenState();
}

class _ClientStockListScreenState extends State<ClientStockListScreen> {
  late Future<List<Stock>> futureStocks;

  @override
  void initState() {
    super.initState();
    futureStocks = StockService(token: null).getStocks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stocks disponibles")),
      body: FutureBuilder<List<Stock>>(
        future: futureStocks,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final stocks = snapshot.data!;

          return ListView.builder(
            itemCount: stocks.length,
            itemBuilder: (context, i) {
              final s = stocks[i];
              return ListTile(
                title: Text("Médicament ID : ${s.medicament}"),
                subtitle: Text(
                    "Pharmacie : ${s.pharmacie} | Prix : ${s.prixVente} FCFA | Qté : ${s.quantiteDisponible}"),
                onTap: () => Navigator.pushNamed(
                  context,
                  "/client/stock/details",
                  arguments: s,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
