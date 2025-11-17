// lib/models/commande.dart
class Commande {
  final int id;
  final int client;
  final int? pharmacie;
  final String statut;
  final String adresseLivraison;
  final double montantTotal;
  final String methodePaiement;
  final DateTime dateCommande;

  Commande({
    required this.id,
    required this.client,
    this.pharmacie,
    required this.statut,
    required this.adresseLivraison,
    required this.montantTotal,
    required this.methodePaiement,
    required this.dateCommande,
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      id: json['id'],
      client: json['client'] is Map ? json['client']['id'] : json['client'],
      pharmacie: json['pharmacie'] is Map
          ? json['pharmacie']['id']
          : json['pharmacie'],
      statut: json['statut'],
      adresseLivraison: json['adresse_livraison'] ?? '',
      montantTotal: double.tryParse(json['montant_total'].toString()) ?? 0.0,
      methodePaiement: json['methode_paiement'] ?? '',
      dateCommande: DateTime.parse(json['date_commande']),
    );
  }

  Commande copyWith({
    int? id,
    int? client,
    int? pharmacie,
    String? statut,
    String? adresseLivraison,
    double? montantTotal,
    String? methodePaiement,
    DateTime? dateCommande,
  }) {
    return Commande(
      id: id ?? this.id,
      client: client ?? this.client,
      pharmacie: pharmacie ?? this.pharmacie,
      statut: statut ?? this.statut,
      adresseLivraison: adresseLivraison ?? this.adresseLivraison,
      montantTotal: montantTotal ?? this.montantTotal,
      methodePaiement: methodePaiement ?? this.methodePaiement,
      dateCommande: dateCommande ?? this.dateCommande,
    );
  }
}
