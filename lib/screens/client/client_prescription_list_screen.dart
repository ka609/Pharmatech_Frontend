import 'package:flutter/material.dart';
import '../../services/prescription_service.dart';
import '../../models/prescription.dart';

class ClientPrescriptionListScreen extends StatefulWidget {
  const ClientPrescriptionListScreen({super.key});

  @override
  State<ClientPrescriptionListScreen> createState() =>
      _ClientPrescriptionListScreenState();
}

class _ClientPrescriptionListScreenState
    extends State<ClientPrescriptionListScreen> {
  late Future<List<Prescription>> futureList;

  Future<List<Prescription>> load() async {
    return PrescriptionService().getPrescriptions();
  }

  @override
  void initState() {
    super.initState();
    futureList = load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes prescriptions")),
      body: FutureBuilder<List<Prescription>>(
        future: futureList,
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final prescriptions = snapshot.data!;

          if (prescriptions.isEmpty) {
            return const Center(child: Text("Aucune ordonnance envoyée"));
          }

          return ListView.builder(
            itemCount: prescriptions.length,
            itemBuilder: (_, i) {
              final p = prescriptions[i];
              return ListTile(
                title: Text("Commande #${p.commande}"),
                subtitle: Text("Envoyée le : ${p.dateTelechargement}"),
                trailing: Icon(
                  p.valide ? Icons.verified : Icons.schedule,
                  color: p.valide ? Colors.green : Colors.orange,
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    "/client/prescription/details",
                    arguments: p,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
