import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/commande_provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/prescription_provider.dart';

class PharmacienHomeScreen extends StatelessWidget {
  const PharmacienHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final commandes = Provider.of<CommandeProvider>(context);
    final stocks = Provider.of<StockProvider>(context);
    final prescriptions = Provider.of<PrescriptionProvider>(context);

    final Color primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de Bord Pharmacien"),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await commandes.loadCommandes();
          await stocks.loadStocks();
          await prescriptions.loadPrescriptions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 👋 En-tête bienvenue
              _header(primary),

              const SizedBox(height: 25),

              // 📊 Statistiques
              _title("Statistiques Clés", primary),
              const SizedBox(height: 10),
              _metrics(context, commandes, stocks, prescriptions, primary),

              const SizedBox(height: 25),

              // 🌐 Navigation
              _title("Navigation Rapide", primary),
              const SizedBox(height: 10),
              _quickActions(context),

              const SizedBox(height: 25),

              // ⚠️ Alertes stock faible
              _title("Alertes Stock", Colors.red.shade700),
              const SizedBox(height: 10),
              _stockAlerts(context, stocks),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------------------------
  // --- SECTIONS DE L’INTERFACE ---
  // -----------------------------------------

  Widget _header(Color primary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primary.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary),
      ),
      child: Row(
        children: [
          Icon(Icons.local_pharmacy, color: primary, size: 40),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Bienvenue dans la Console Pharmacien !\nGérez vos opérations facilement.",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          )
        ],
      ),
    );
  }

  Widget _title(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 20,
        color: color,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // -----------------------------------------
  // --- METRICS DASHBOARD ---
  // -----------------------------------------

  Widget _metrics(
    BuildContext context,
    CommandeProvider commandes,
    StockProvider stocks,
    PrescriptionProvider prescriptions,
    Color primary,
  ) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.3,
      ),
      children: [
        _metricCard(
          "Commandes en Attente",
          commandes.commandes
              .where((c) => c.statut == "NOUVELLE")
              .length
              .toString(),
          Icons.pending_actions,
          Colors.orange,
        ),
        _metricCard(
          "Stock Faible",
          stocks.stocks
              .where((s) => s.quantiteDisponible < 10)
              .length
              .toString(),
          Icons.warning,
          Colors.red,
        ),
        _metricCard(
          "Prescriptions",
          prescriptions.prescriptions.length.toString(),
          Icons.receipt_long,
          primary,
        ),
        _metricCard(
          "Commandes Traitées",
          commandes.commandes
              .where((c) => c.statut == "LIVREE")
              .length
              .toString(),
          Icons.check_circle,
          Colors.green,
        ),
      ],
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------
  // --- MENU NAVIGATION RAPIDE ---
  // -----------------------------------------

  Widget _quickActions(BuildContext context) {
    final actions = [
      {
        'icon': Icons.shopping_cart,
        'title': "Gestion des Commandes",
        'subtitle': "Voir et traiter les commandes",
        'color': Colors.blue,
        'route': '/pharmacien_commandes'
      },
      {
        'icon': Icons.inventory,
        'title': "Gestion des Stocks",
        'subtitle': "Inventaire et prix de vente",
        'color': Colors.teal,
        'route': '/pharmacien_stock_list'
      },
      {
        'icon': Icons.receipt,
        'title': "Prescriptions",
        'subtitle': "Valider les ordonnances reçues",
        'color': Colors.deepPurple,
        'route': '/pharmacien_prescription_list'
      },
      {
        'icon': Icons.store,
        'title': "Profil Pharmacie",
        'subtitle': "Informations de la pharmacie",
        'color': Colors.green,
        'route': '/pharmacien_pharmacie_details'
      },
    ];

    return Column(
      children: actions.map((item) {
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: (item['color'] as Color).withOpacity(.1),
              child:
                  Icon(item['icon'] as IconData, color: item['color'] as Color),
            ),
            title: Text(item['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(item['subtitle'] as String),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.pushNamed(context, item['route'] as String),
          ),
        );
      }).toList(),
    );
  }

  // -----------------------------------------
  // --- ALERTES DE STOCK ---
  // -----------------------------------------

  Widget _stockAlerts(BuildContext context, StockProvider stocks) {
    final lowStocks = stocks.stocks.where((e) => e.quantiteDisponible < 10);

    if (lowStocks.isEmpty) {
      return const Text("Aucun stock critique ✔️");
    }

    return Column(
      children: lowStocks.map((s) {
        return Card(
          color: Colors.red.shade50,
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.error_outline, color: Colors.red),
            title: Text("${s.nomCommercial}"),
            subtitle: Text("Restant : ${s.quantiteDisponible} unités"),
            trailing: TextButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  "/pharmacien/stock/update",
                  arguments: s,
                );
              },
              child: const Text("Réapprovisionner"),
            ),
          ),
        );
      }).toList(),
    );
  }
}
