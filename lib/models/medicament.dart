class Medicament {
  final int id;
  final String nomCommercial;
  final String? nomGenerique;
  final String? description;
  final String? composition;
  final String? indications;
  final String? contreIndications;
  final String? posologie;
  final String? categorie;
  final String? forme;
  final String? presentation;
  final String? photoMedicament;
  final double prixStandard;
  final String? codeBarre;
  final String? fabricant;
  final String dateAjout;

  Medicament({
    required this.id,
    required this.nomCommercial,
    this.nomGenerique,
    this.description,
    this.composition,
    this.indications,
    this.contreIndications,
    this.posologie,
    this.categorie,
    this.forme,
    this.presentation,
    this.photoMedicament,
    required this.prixStandard,
    this.codeBarre,
    this.fabricant,
    required this.dateAjout,
  });

  factory Medicament.fromJson(Map<String, dynamic> json) {
    return Medicament(
      id: json['id'],
      nomCommercial: json['nom_commercial'],
      nomGenerique: json['nom_generique'],
      description: json['description'],
      composition: json['composition'],
      indications: json['indications'],
      contreIndications: json['contre_indications'],
      posologie: json['posologie'],
      categorie: json['categorie'],
      forme: json['forme'],
      presentation: json['presentation'],
      photoMedicament: json['photo_medicament'],
      prixStandard: double.tryParse(json['prix_standard'].toString()) ?? 0.0,
      codeBarre: json['code_barre'],
      fabricant: json['fabricant'],
      dateAjout: json['date_ajout'],
    );
  }
}
