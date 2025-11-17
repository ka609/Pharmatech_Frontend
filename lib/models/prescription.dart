class Prescription {
  final int id;
  final int commande;
  final int client;
  final String fichierUrl;
  final String dateTelechargement;
  final bool valide;

  Prescription({
    required this.id,
    required this.commande,
    required this.client,
    required this.fichierUrl,
    required this.dateTelechargement,
    required this.valide,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json["id"],
      commande: json["commande"],
      client: json["client"],
      fichierUrl: json["chemin_fichier"],
      dateTelechargement: json["date_telechargement"],
      valide: json["valide"],
    );
  }
  Map<String, dynamic> toJson() {
    return {};
  }
}
