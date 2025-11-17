// lib/screens/client/catalogue_screen.dart
import 'package:flutter/material.dart';

// --- Simuler les dépendances manquantes pour l'exemple ---
class Medicament {
  final int id;
  final String nom;
  final String description;
  final double prixUnitaire;
  final String? imageUrl;
  Medicament(
      {required this.id,
      required this.nom,
      this.description = 'Description par défaut',
      required this.prixUnitaire,
      this.imageUrl});
}

class MedicamentService {
  Future<List<Medicament>> fetchMedicaments({String? query}) async {
    // Simulation d'un appel API
    await Future.delayed(const Duration(seconds: 1));
    final allMeds = [
      Medicament(
          id: 1, nom: 'Paracétamol 500mg', prixUnitaire: 500.0, imageUrl: null),
      Medicament(
          id: 2,
          nom: 'Amoxicilline 250mg',
          prixUnitaire: 2500.0,
          imageUrl: 'https://via.placeholder.com/150'),
      Medicament(id: 3, nom: 'Vitamax C', prixUnitaire: 3000.0, imageUrl: null),
    ];
    if (query == null || query.isEmpty) return allMeds;
    return allMeds
        .where((m) => m.nom.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
// --------------------------------------------------------

class CatalogueScreen extends StatefulWidget {
  @override
  _CatalogueScreenState createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late Future<List<Medicament>> _medicamentsFuture;
  final MedicamentService _medicamentService = MedicamentService();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMedicaments();
  }

  void _fetchMedicaments({String? query}) {
    setState(() {
      // Nettoyage de la requête vide pour éviter les espaces inutiles
      final effectiveQuery = query?.trim();
      _medicamentsFuture =
          _medicamentService.fetchMedicaments(query: effectiveQuery);
    });
  }

  // Ajout de la fonction pour construire l'item du catalogue en Card
  Widget _buildMedicamentCard(BuildContext context, Medicament medicament) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // Naviguer vers MedicamentDetailScreen
          // Navigator.pushNamed(context, '/medicament-detail', arguments: medicament.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text("Détails de ${medicament.nom} (à implémenter)")),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Image ou Placeholder stylisé
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: medicament.imageUrl != null
                    ? Image.network(
                        medicament.imageUrl!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _defaultImagePlaceholder(),
                      )
                    : _defaultImagePlaceholder(),
              ),
              const SizedBox(width: 15),
              // Titre et Sous-titre
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicament.nom,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Prix : ${medicament.prixUnitaire.toStringAsFixed(0)} FCFA',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              // Bouton d'action
              IconButton(
                icon: const Icon(Icons.add_shopping_cart, color: Colors.green),
                tooltip: 'Ajouter au panier',
                onPressed: () {
                  // Logique pour ajouter au panier
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("${medicament.nom} ajouté au panier!")),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _defaultImagePlaceholder() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.medication_liquid, color: Colors.grey, size: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Champ de recherche stylisé
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un médicament (nom ou principe actif)...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _fetchMedicaments(); // Recharger sans filtre
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(30), // Bords arrondis modernes
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onSubmitted: (value) => _fetchMedicaments(query: value),
          ),
        ),

        // Liste des médicaments
        Expanded(
          child: FutureBuilder<List<Medicament>>(
            future: _medicamentsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                    child: Text('❌ Erreur de chargement: ${snapshot.error}',
                        textAlign: TextAlign.center));
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final medicament = snapshot.data![index];
                    return _buildMedicamentCard(context, medicament);
                  },
                );
              } else {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sentiment_dissatisfied,
                          size: 50, color: Colors.grey),
                      SizedBox(height: 10),
                      Text('Aucun médicament trouvé.',
                          style: TextStyle(fontSize: 16)),
                    ],
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
