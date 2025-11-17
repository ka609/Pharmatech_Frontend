import 'package:flutter/material.dart';
import '../../services/prescription_service.dart';
import '../../models/prescription.dart';

class PharmacienPrescriptionListScreen extends StatefulWidget {
  const PharmacienPrescriptionListScreen({super.key});

  @override
  State<PharmacienPrescriptionListScreen> createState() =>
      _PharmacienPrescriptionListScreenState();
}

class _PharmacienPrescriptionListScreenState
    extends State<PharmacienPrescriptionListScreen> {
  late Future<List<Prescription>> futurePrescriptions;

  Future<List<Prescription>> load() async {
    return PrescriptionService().getPrescriptions();
  }

  @override
  void initState() {
    super.initState();
    futurePrescriptions = load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Prescriptions clients")),
      body: FutureBuilder<List<Prescription>>(
        future: futurePrescriptions,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return const Center(child: Text("Aucune prescription trouvée"));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final p = items[i];

              return ListTile(
                title: Text("Commande #${p.commande}"),
                subtitle: Text("Client #${p.client} – ${p.dateTelechargement}"),
                trailing: Icon(
                  p.valide ? Icons.verified : Icons.hourglass_top,
                  color: p.valide ? Colors.green : Colors.orange,
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    "/pharmacien/prescription/details",
                    arguments: p,
                  ).then((_) {
                    setState(() => futurePrescriptions = load());
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}
