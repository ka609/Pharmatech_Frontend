class LigneCommande {
  final int id;
  final int commande;
  final int medicament;
  final int pharmacieFournisseur;
  final int quantiteCommandee;
  final double prixUnitaireAchete;

  LigneCommande({
    required this.id,
    required this.commande,
    required this.medicament,
    required this.pharmacieFournisseur,
    required this.quantiteCommandee,
    required this.prixUnitaireAchete,
  });

  factory LigneCommande.fromJson(Map<String, dynamic> json) {
    return LigneCommande(
      id: json["id"],
      commande: json["commande"],
      medicament: json["medicament"],
      pharmacieFournisseur: json["pharmacie_fournisseur"],
      quantiteCommandee: json["quantite_commandee"],
      prixUnitaireAchete: double.parse(json["prix_unitaire_achete"].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "commande": commande,
      "medicament": medicament,
      "pharmacie_fournisseur": pharmacieFournisseur,
      "quantite_commandee": quantiteCommandee,
      "prix_unitaire_achete": prixUnitaireAchete,
    };
  }
}
