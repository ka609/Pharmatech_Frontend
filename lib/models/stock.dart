//import 'medicament.dart';

class Stock {
  final int id;
  final int pharmacie;
  final int medicament;
  final String? nomCommercial;
  int quantiteDisponible;
  double? prixAchat;
  double prixVente;
  String? dateExpiration;
  String dateEntreeStock;
  String? lotNumber;

  Stock({
    required this.id,
    required this.pharmacie,
    required this.medicament,
    this.nomCommercial,
    required this.quantiteDisponible,
    required this.prixVente,
    required this.dateEntreeStock,
    this.prixAchat,
    this.dateExpiration,
    this.lotNumber,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'],
      pharmacie: json['pharmacie'],
      medicament: json['medicament'],
      nomCommercial: json['medicament']['nom_commercial'],
      quantiteDisponible: json['quantite_disponible'],
      prixAchat:
          json['prix_achat'] != null ? double.parse(json['prix_achat']) : null,
      prixVente: double.parse(json['prix_vente']),
      dateExpiration: json['date_expiration'],
      dateEntreeStock: json['date_entree_stock'],
      lotNumber: json['lot_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pharmacie": pharmacie,
      "medicament": medicament,
      "quantite_disponible": quantiteDisponible,
      "prix_achat": prixAchat,
      "prix_vente": prixVente,
      "date_expiration": dateExpiration,
      "lot_number": lotNumber,
    };
  }
}
