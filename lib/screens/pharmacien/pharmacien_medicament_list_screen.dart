import 'package:flutter/material.dart';
import '../../models/medicament.dart';
import '../../services/medicament_service.dart';
import 'pharmacien_medicament_details_screen.dart';
import 'pharmacien_medicament_add_screen.dart';

class PharmacienMedicamentListScreen extends StatefulWidget {
  const PharmacienMedicamentListScreen({super.key});

  @override
  _PharmacienMedicamentListScreenState createState() =>
      _PharmacienMedicamentListScreenState();
}

class _PharmacienMedicamentListScreenState
    extends State<PharmacienMedicamentListScreen> {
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
      appBar: AppBar(
        title: const Text("Médicaments (Pharmacien)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const PharmacienMedicamentAddScreen()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Medicament>>(
        future: _futureMedicaments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text("Erreur: ${snapshot.error}",
                    style: const TextStyle(color: Colors.red)));
          }

          final medicaments = snapshot.data ?? [];

          if (medicaments.isEmpty) {
            return const Center(child: Text("Aucun médicament trouvé."));
          }

          return ListView.builder(
            itemCount: medicaments.length,
            itemBuilder: (context, index) {
              final m = medicaments[index];
              return ListTile(
                leading: const Icon(Icons.medical_services),
                title: Text(m.nomCommercial),
                subtitle: Text("Prix: ${m.prixStandard} FCFA"),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PharmacienMedicamentDetailsScreen(medicament: m),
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
