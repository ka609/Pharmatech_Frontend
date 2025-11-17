import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import '../../services/medicament_service.dart';
import '../../services/commande_service.dart';
import '../../services/notification_service.dart';
import '../../models/medicament.dart';
import 'client_cart_screen.dart';
import 'client_profile_screen.dart';
import 'client_notifications_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  _ClientHomeScreenState createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _selectedIndex = 0;

  final MedicamentService _medicamentService = MedicamentService();
  final CommandeService _commandeService = CommandeService();
  final NotificationService _notificationService = NotificationService();

  late Future<List<Medicament>> _futureMedicaments;
  int _cartItemCount = 0;
  int _notificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  void _loadHomeData() {
    _futureMedicaments = _medicamentService.fetchMedicaments();
    _fetchNotifications();
    // TODO: récupérer le panier pour _cartItemCount
  }

  Future<void> _fetchNotifications() async {
    try {
      final notifs = await _notificationService.fetchNotifications();
      setState(() => _notificationCount = notifs.length);
    } catch (e) {
      debugPrint('Erreur chargement notifications: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeTab() {
    return FutureBuilder<List<Medicament>>(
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
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          itemCount: medicaments.length,
          itemBuilder: (context, index) {
            final med = medicaments[index];

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.symmetric(vertical: 6.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    med.photoMedicament != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.network(
                              med.photoMedicament!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.medication, size: 50),
                            ),
                          )
                        : const Icon(Icons.medication,
                            size: 50, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(med.nomCommercial,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          if (med.categorie != null)
                            Text(med.categorie!,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(
                            "${med.prixStandard.toStringAsFixed(0)} FCFA",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.secondary),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Ajouter au panier via CommandeService
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content:
                                Text("${med.nomCommercial} ajouté au panier")));
                        setState(() => _cartItemCount++);
                      },
                      child: const Text("Ajouter"),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _tabs = [
      _buildHomeTab(),
      const ClientCartScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("PHARMATECH",
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: badges.Badge(
              badgeContent: Text(
                _notificationCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              showBadge: _notificationCount > 0,
              badgeStyle: badges.BadgeStyle(badgeColor: Colors.red.shade700),
              child: const Icon(Icons.notifications),
            ),
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ClientNotificationsScreen()));
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
        onTap: _onItemTapped,
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
          BottomNavigationBarItem(
            icon: badges.Badge(
              badgeContent: Text(
                _cartItemCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              showBadge: _cartItemCount > 0,
              badgeStyle: badges.BadgeStyle(badgeColor: Colors.red.shade700),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            activeIcon: badges.Badge(
              badgeContent: Text(
                _cartItemCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              showBadge: _cartItemCount > 0,
              badgeStyle: badges.BadgeStyle(badgeColor: Colors.red.shade700),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Panier',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}
