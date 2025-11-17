import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/commande_provider.dart';
import 'client_commande_details_screen.dart';

class ClientCommandeListScreen extends StatefulWidget {
  const ClientCommandeListScreen({super.key});

  @override
  State<ClientCommandeListScreen> createState() =>
      _ClientCommandeListScreenState();
}

class _ClientCommandeListScreenState extends State<ClientCommandeListScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<CommandeProvider>(context, listen: false).loadCommandes();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CommandeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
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
                        subtitle: Text(
                            'Statut: ${o.statut}\nMontant: ${o.montantTotal.toStringAsFixed(0)}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    ClientCommandeDetailsScreen(commande: o))),
                      ),
                    );
                  },
                ),
    );
  }
}
