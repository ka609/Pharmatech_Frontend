import 'package:flutter/material.dart';
import '../../models/pharmacie.dart';
import '../../services/pharmacie_service.dart';
import '../../utils/session_manager.dart';
import 'pharmacien_pharmacie_update_screen.dart';

class PharmacieDetailsScreen extends StatefulWidget {
  const PharmacieDetailsScreen({Key? key}) : super(key: key);

  @override
  State<PharmacieDetailsScreen> createState() => _PharmacieDetailsScreenState();
}

class _PharmacieDetailsScreenState extends State<PharmacieDetailsScreen> {
  late Future<Pharmacie> _pharmacieFuture;
  final PharmacieService _service = PharmacieService();

  @override
  void initState() {
    super.initState();
    _loadPharmacie();
  }

  void _loadPharmacie() async {
    final id = await SessionManager.getPharmacieId();
    setState(() {
      _pharmacieFuture = _service.fetchPharmacieById(id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails de ma pharmacie"),
      ),
      body: FutureBuilder<Pharmacie>(
        future: _pharmacieFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("Pharmacie non trouvée"));
          }

          final pharmacie = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacie.nomPharmacie,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text("Adresse : ${pharmacie.adresse}, ${pharmacie.ville}"),
                Text("Téléphone : ${pharmacie.telephone}"),
                Text("Email : ${pharmacie.email}"),
                Text("Licence : ${pharmacie.licenceId}"),
                Text("Numéro fiscal : ${pharmacie.numeroFiscal}"),
                Text("Date ouverture : ${pharmacie.dateOuverture}"),
                const SizedBox(height: 16),
                Text("Documents envoyés :"),
                if (pharmacie.attestationExerciceUrl != null)
                  Text(
                      "Attestation exercice : ${pharmacie.attestationExerciceUrl}"),
                if (pharmacie.copieIdPharmacienUrl != null)
                  Text("Copie ID : ${pharmacie.copieIdPharmacienUrl}"),
                if (pharmacie.planLocalUrl != null)
                  Text("Plan local : ${pharmacie.planLocalUrl}"),
                const SizedBox(height: 16),
                Text("Statut : ${pharmacie.statut}"),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PharmacieUpdateScreen(pharmacie: pharmacie),
                        ),
                      ).then((_) => _loadPharmacie());
                    },
                    child: const Text("Modifier la pharmacie"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
