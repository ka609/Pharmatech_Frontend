import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/commande.dart';
import '../../providers/commande_provider.dart';

class ClientCommandeDetailsScreen extends StatefulWidget {
  final Commande commande;
  const ClientCommandeDetailsScreen({super.key, required this.commande});

  @override
  State<ClientCommandeDetailsScreen> createState() =>
      _ClientCommandeDetailsScreenState();
}

class _ClientCommandeDetailsScreenState
    extends State<ClientCommandeDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<CommandeProvider>(context, listen: false)
        .loadCommandeDetails(widget.commande.id);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CommandeProvider>(context);
    final lignes = prov.lignes;
    return Scaffold(
      appBar: AppBar(title: Text('Commande #${widget.commande.id}')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: prov.lignesLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Statut: ${widget.commande.statut}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Adresse: ${widget.commande.adresseLivraison}'),
                  const SizedBox(height: 8),
                  Text(
                      'Montant: ${widget.commande.montantTotal.toStringAsFixed(0)} FCFA'),
                  const Divider(),
                  const Text('Lignes de commande',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: lignes.isEmpty
                        ? const Center(child: Text('Aucune ligne trouvée'))
                        : ListView.builder(
                            itemCount: lignes.length,
                            itemBuilder: (_, i) {
                              final l = lignes[i];
                              return ListTile(
                                title: Text('Med #${l.medicament}'),
                                subtitle: Text(
                                    '${l.quantiteCommandee} x ${l.prixUnitaireAchete.toStringAsFixed(0)}'),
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
