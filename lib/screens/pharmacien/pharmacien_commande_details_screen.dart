import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/commande.dart';
import '../../providers/commande_provider.dart';
import 'pharmacien_ligne_commande_details.dart';

class PharmacienCommandeDetailsScreen extends StatefulWidget {
  final Commande commande;
  const PharmacienCommandeDetailsScreen({super.key, required this.commande});

  @override
  State<PharmacienCommandeDetailsScreen> createState() =>
      _PharmacienCommandeDetailsScreenState();
}

class _PharmacienCommandeDetailsScreenState
    extends State<PharmacienCommandeDetailsScreen> {
  late String statut;
  final Map<String, List<String>> transitions = {
    "NOUVELLE": ["EN_PREPARATION", "ANNULEE"],
    "EN_PREPARATION": ["PRET_LIVRAISON", "ANNULEE"],
    "PRET_LIVRAISON": ["LIVREE", "ANNULEE"],
    "LIVREE": [],
    "ANNULEE": [],
  };

  @override
  void initState() {
    super.initState();
    statut = widget.commande.statut;
    Provider.of<CommandeProvider>(context, listen: false)
        .loadCommandeDetails(widget.commande.id);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CommandeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Commande #${widget.commande.id}')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: prov.lignesLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Client: ${widget.commande.client}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Adresse: ${widget.commande.adresseLivraison}'),
                  const SizedBox(height: 8),
                  Text('Statut actuel: $statut',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  const Text('Actions disponibles:'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: transitions[statut]!.map((s) {
                      return ElevatedButton(
                        onPressed: () async {
                          final ok =
                              await prov.updateStatus(widget.commande.id, s);
                          if (ok) setState(() => statut = s);
                          final msg =
                              ok ? 'Statut mis à jour' : 'Erreur mise à jour';
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(msg)));
                        },
                        child: Text(s),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('Lignes de commande:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: prov.lignes.isEmpty
                        ? const Center(child: Text('Aucune ligne'))
                        : ListView.builder(
                            itemCount: prov.lignes.length,
                            itemBuilder: (_, i) {
                              final l = prov.lignes[i];
                              return ListTile(
                                title: Text('Med #${l.medicament}'),
                                subtitle: Text(
                                    '${l.quantiteCommandee} x ${l.prixUnitaireAchete.toStringAsFixed(0)}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.info_outline),
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                PharmacienLigneCommandeDetailsScreen(
                                                    ligne: l)));
                                  },
                                ),
                              );
                            },
                          ),
                  )
                ],
              ),
      ),
    );
  }
}
