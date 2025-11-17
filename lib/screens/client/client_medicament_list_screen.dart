import 'package:flutter/material.dart';
import '../../services/medicament_service.dart';
import '../../models/medicament.dart';
import 'client_medicament_details_screen.dart';

class ClientMedicamentListScreen extends StatefulWidget {
  const ClientMedicamentListScreen({super.key});

  @override
  _ClientMedicamentListScreenState createState() =>
      _ClientMedicamentListScreenState();
}

class _ClientMedicamentListScreenState
    extends State<ClientMedicamentListScreen> {
  final MedicamentService _service = MedicamentService();
  late Future<List<Medicament>> _futureMedicaments;

  @override
  void initState() {
    super.initState();
    _futureMedicaments = _service.fetchMedicaments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Médicaments disponibles")),
      body: FutureBuilder<List<Medicament>>(
        future: _futureMedicaments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text("Erreur: ${snapshot.error}",
                  style: const TextStyle(color: Colors.red)),
            );
          }

          final medicaments = snapshot.data ?? [];

          return ListView.builder(
            itemCount: medicaments.length,
            itemBuilder: (context, index) {
              final m = medicaments[index];

              return Card(
                child: ListTile(
                  title: Text(m.nomCommercial),
                  subtitle: Text("Prix: ${m.prixStandard} FCFA"),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ClientMedicamentDetailsScreen(medicament: m),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
