import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/commande_provider.dart';
import 'pharmacien_commande_details_screen.dart';

class PharmacienCommandeListScreen extends StatefulWidget {
  const PharmacienCommandeListScreen({super.key});

  @override
  State<PharmacienCommandeListScreen> createState() =>
      _PharmacienCommandeListScreenState();
}

class _PharmacienCommandeListScreenState
    extends State<PharmacienCommandeListScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<CommandeProvider>(context, listen: false).loadCommandes();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CommandeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Commandes reçues')),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : prov.commandes.isEmpty
              ? const Center(child: Text('Aucune commande'))
              : ListView.builder(
                  itemCount: prov.commandes.length,
                  itemBuilder: (_, i) {
                    final o = prov.commandes[i];
                    return Card(
                      child: ListTile(
                        title: Text('Commande #${o.id}'),
                        subtitle:
                            Text('Client: ${o.client} • Statut: ${o.statut}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PharmacienCommandeDetailsScreen(
                                    commande: o))),
                      ),
                    );
                  },
                ),
    );
  }
}
