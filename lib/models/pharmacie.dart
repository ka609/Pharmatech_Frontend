class Pharmacie {
  final int id;
  // Détails de base
  final String nomPharmacie;
  final String adresse;
  final String ville;
  final String telephone;
  final String email;
  final String? siteWeb; // Optionnel

  // Localisation
  final String? latitude; // Optionnel
  final String? longitude; // Optionnel

  // Légal
  final String licenceId;
  final String numeroFiscal;
  final String dateOuverture;

  // Documents (URLs renvoyées par l'API)
  final String? attestationExerciceUrl;
  final String? copieIdPharmacienUrl;
  final String? planLocalUrl;

  // Engagements (Booléens)
  final bool
      respecteReglementation; // Non-nullable, mais peut être null dans JSON
  final bool sEngageConformite; // Non-nullable, mais peut être null dans JSON
  final bool
      accepteConditionsApp; // Non-nullable, mais peut être null dans JSON

  // Statut pour la logique de navigation
  final String statut; // Ex: 'EN_ATTENTE', 'APPROUVE', 'REJETE'

  Pharmacie({
    required this.id,
    required this.nomPharmacie,
    required this.adresse,
    required this.ville,
    required this.telephone,
    required this.email,
    this.siteWeb,
    this.latitude,
    this.longitude,
    required this.licenceId,
    required this.numeroFiscal,
    required this.dateOuverture,
    this.attestationExerciceUrl,
    this.copieIdPharmacienUrl,
    this.planLocalUrl,
    required this.respecteReglementation,
    required this.sEngageConformite,
    required this.accepteConditionsApp,
    required this.statut,
  });

  factory Pharmacie.fromJson(Map<String, dynamic> json) {
    return Pharmacie(
      id: json['id'] as int,
      nomPharmacie: json['nom_pharmacie'] as String? ?? 'N/A',
      adresse: json['adresse'] as String? ?? 'Adresse Inconnue',
      ville: json['ville'] as String? ?? 'Ville Inconnue',
      telephone: json['telephone'] as String? ?? '00000000',
      email: json['email'] as String? ?? 'non-specifie@example.com',

      // Champs déjà optionnels (String?)
      siteWeb: json['site_web'] as String?,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,

      // Légal
      licenceId: json['licence_id'] as String? ?? 'N/A',
      numeroFiscal: json['numero_fiscal'] as String? ?? 'N/A',
      dateOuverture: json['date_ouverture'] as String? ?? '2000-01-01',

      // Documents (Clés JSON pour les URLs des fichiers) - Déjà String?
      attestationExerciceUrl: json['attestation_exercice'] as String?,
      copieIdPharmacienUrl: json['copie_id_pharmacien'] as String?,
      planLocalUrl: json['plan_local'] as String?,

      // ⚠️ Booléens - Doivent être bool. Si null, on force à false.
      respecteReglementation: json['respecte_reglementation'] as bool? ?? false,
      sEngageConformite:
          json['s_engage_conformite'] as bool? ?? false, // 👈 Correction Bool
      accepteConditionsApp: json['accepte_conditions_app'] as bool? ??
          false, // 👈 Correction Bool

      // Statut - Doit être String, par défaut 'INCONNU' ou 'EN_ATTENTE'
      statut: json['statut_approbation'] as String? ??
          'EN_ATTENTE', // 👈 Correction Statut
    );
  }

  Map<String, dynamic> toJson() {
    // ... (inchangé)
    return {
      'nom_pharmacie': nomPharmacie,
      'adresse': adresse,
      'ville': ville,
      'telephone': telephone,
      'email': email,
      'site_web': siteWeb,
      'latitude': latitude,
      'longitude': longitude,
      'licence_id': licenceId,
      'numero_fiscal': numeroFiscal,
      'date_ouverture': dateOuverture,
      'respecte_reglementation': respecteReglementation,
      's_engage_conformite': sEngageConformite,
      'accepte_conditions_app': accepteConditionsApp,
    };
  }
}
