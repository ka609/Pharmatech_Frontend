import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:pharmatech/services/pharmacie_service.dart';
import '../../utils/session_manager.dart'; // Import pour stocker l'ID après soumission

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});
  @override
  Widget build(BuildContext context) => const CircularProgressIndicator();
}

// -----------------------------------------------------------------------------

class PharmacieScreen extends StatefulWidget {
  const PharmacieScreen({super.key});

  @override
  State<PharmacieScreen> createState() => _PharmacieScreenState();
}

class _PharmacieScreenState extends State<PharmacieScreen> {
  final _formKey = GlobalKey<FormState>();
  final PharmacieService _service = PharmacieService();

  // Contrôleurs (Tous les champs inclus)
  final nomPharmacieController = TextEditingController();
  final adresseController = TextEditingController();
  final villeController = TextEditingController();
  final telephoneController = TextEditingController();
  final emailController = TextEditingController();
  final siteWebController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final licenceIdController = TextEditingController();
  final numeroFiscalController = TextEditingController();
  final dateOuvertureController = TextEditingController();

  // Fichiers
  PlatformFile? attestationFile;
  PlatformFile? copieIdFile;
  PlatformFile? planLocalFile;

  bool respecteReglementation = false;
  bool sEngageConformite = false;
  bool accepteConditionsApp = false;
  bool isLoading = false;

  @override
  void dispose() {
    for (final c in [
      nomPharmacieController,
      adresseController,
      villeController,
      telephoneController,
      emailController,
      siteWebController,
      latitudeController,
      longitudeController,
      licenceIdController,
      numeroFiscalController,
      dateOuvertureController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // Sélecteurs (inchangés)
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dateOuvertureController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickFile(Function(PlatformFile?) onFilePicked) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
    );
    if (result != null) {
      setState(() => onFilePicked(result.files.first));
    } else {
      onFilePicked(null);
    }
  }

  // Soumission (ADAPTÉ)
  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar("Veuillez remplir tous les champs obligatoires.");
      return;
    }

    if (!accepteConditionsApp) {
      _showSnackBar("Vous devez accepter les conditions d'application.");
      return;
    }

    if (attestationFile == null ||
        copieIdFile == null ||
        planLocalFile == null) {
      _showSnackBar("Veuillez téléverser tous les documents obligatoires.");
      return;
    }

    setState(() => isLoading = true);

    final textData = {
      'nom_pharmacie': nomPharmacieController.text.trim(),
      'adresse': adresseController.text.trim(),
      'ville': villeController.text.trim(),
      'telephone': telephoneController.text.trim(),
      'email': emailController.text.trim(),
      'site_web': siteWebController.text.trim(),
      'latitude': latitudeController.text.trim(),
      'longitude': longitudeController.text.trim(),
      'licence_id': licenceIdController.text.trim(),
      'numero_fiscal': numeroFiscalController.text.trim(),
      'date_ouverture': dateOuvertureController.text.trim(),
      'respecte_reglementation': respecteReglementation,
      's_engage_conformite': sEngageConformite,
      'accepte_conditions_app': accepteConditionsApp,
    };

    try {
      // ⚠️ Assurez-vous que cette méthode retourne la réponse JSON
      final response = await _service.soumettreDemandePharmacie(
        textData: textData,
        attestationFile: attestationFile,
        copieIdFile: copieIdFile,
        planLocalFile: planLocalFile,
      );

      // 1. Stocker l'ID de la pharmacie dans la sefinalssion
      final int newPharmacieId = response.id; // Récupérez l'ID de la réponse
      await SessionManager.savePharmacieId(newPharmacieId);

      if (mounted) {
        _showSnackBar("✅ Demande envoyée avec succès !");
        // 2. Retourner TRUE pour indiquer au ProfileScreen de rafraîchir
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _showSnackBar("❌ Erreur : ${e.toString()}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Utilitaires (inchangés)
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 25.0, bottom: 10.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const Expanded(child: Divider(indent: 10, thickness: 1)),
        ],
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
    IconData? icon,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: isRequired ? '$labelText *' : labelText,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (v) {
          if (isRequired && (v == null || v.trim().isEmpty)) {
            return "Ce champ est obligatoire.";
          }
          if (keyboardType == TextInputType.emailAddress &&
              v!.isNotEmpty &&
              !v.contains('@')) {
            return "Email invalide.";
          }
          return null;
        },
      ),
    );
  }

  Widget _buildFilePickerField({
    required String labelText,
    required IconData icon,
    required PlatformFile? file,
    required Future<void> Function() onPick,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: isRequired ? '$labelText *' : labelText,
          prefixIcon: Icon(icon, color: Colors.orange),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                file?.name ?? "Aucun fichier sélectionné",
                overflow: TextOverflow.ellipsis,
                style:
                    TextStyle(color: file == null ? Colors.grey : Colors.black),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: onPick,
              icon: Icon(file == null ? Icons.upload_file : Icons.edit),
              label: Text(file == null ? 'Choisir' : 'Modifier'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernCheckbox({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
    bool isRequired = false,
  }) {
    return CheckboxListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isRequired && !value ? Colors.red.shade700 : Colors.black,
        ),
      ),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: Theme.of(context).colorScheme.primary,
    );
  }

  // UI principale (inchangée)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Demande de Gestion Pharmacie 📝"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Veuillez remplir ce formulaire pour soumettre votre demande.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),

              // === INFORMATIONS DE LA PHARMACIE ===
              _buildSectionHeader("Informations de la pharmacie", Icons.store),
              _buildTextFormField(
                  controller: nomPharmacieController,
                  labelText: "Nom de la pharmacie",
                  isRequired: true,
                  icon: Icons.local_pharmacy),
              _buildTextFormField(
                  controller: adresseController,
                  labelText: "Adresse",
                  isRequired: true,
                  icon: Icons.location_on),
              _buildTextFormField(
                  controller: villeController,
                  labelText: "Ville",
                  isRequired: true,
                  icon: Icons.location_city),
              _buildTextFormField(
                  controller: telephoneController,
                  labelText: "Téléphone",
                  keyboardType: TextInputType.phone,
                  isRequired: true,
                  icon: Icons.phone),
              _buildTextFormField(
                  controller: emailController,
                  labelText: "Email",
                  keyboardType: TextInputType.emailAddress,
                  icon: Icons.email),
              _buildTextFormField(
                  controller: siteWebController,
                  labelText: "Site web (Optionnel)",
                  icon: Icons.web),
              _buildTextFormField(
                  controller: dateOuvertureController,
                  labelText: "Date d’ouverture",
                  readOnly: true,
                  isRequired: true,
                  onTap: () => _selectDate(context),
                  icon: Icons.calendar_today),

              // === INFORMATIONS LÉGALES ===
              _buildSectionHeader("Informations Légales", Icons.gavel),
              _buildTextFormField(
                  controller: licenceIdController,
                  labelText: "Licence ID",
                  isRequired: true,
                  icon: Icons.badge),
              _buildTextFormField(
                  controller: numeroFiscalController,
                  labelText: "Numéro Fiscal",
                  isRequired: true,
                  icon: Icons.corporate_fare),

              // === LOCALISATION ===
              _buildSectionHeader("Localisation (Optionnel)", Icons.map),
              _buildTextFormField(
                  controller: latitudeController,
                  labelText: "Latitude",
                  keyboardType: TextInputType.number,
                  icon: Icons.gps_fixed),
              _buildTextFormField(
                  controller: longitudeController,
                  labelText: "Longitude",
                  keyboardType: TextInputType.number,
                  icon: Icons.gps_fixed),

              // === DOCUMENTS ===
              _buildSectionHeader("Documents requis", Icons.attach_file),
              _buildFilePickerField(
                  labelText: "Attestation d'autorisation",
                  icon: Icons.picture_as_pdf,
                  file: attestationFile,
                  onPick: () => _pickFile((f) => attestationFile = f),
                  isRequired: true),
              _buildFilePickerField(
                  labelText: "Copie de la pièce d'identité du pharmacien",
                  icon: Icons.credit_card,
                  file: copieIdFile,
                  onPick: () => _pickFile((f) => copieIdFile = f),
                  isRequired: true),
              _buildFilePickerField(
                  labelText: "Plan du local/Attestation de propriété",
                  icon: Icons.map,
                  file: planLocalFile,
                  onPick: () => _pickFile((f) => planLocalFile = f),
                  isRequired: true),

              // === ENGAGEMENTS ===
              _buildSectionHeader("Engagements", Icons.check_circle_outline),
              _buildModernCheckbox(
                  title:
                      "Je respecte la réglementation en vigueur des pharmacies.",
                  value: respecteReglementation,
                  onChanged: (v) =>
                      setState(() => respecteReglementation = v ?? false)),
              _buildModernCheckbox(
                  title:
                      "Je m’engage à me conformer aux normes d’hygiène et de qualité.",
                  value: sEngageConformite,
                  onChanged: (v) =>
                      setState(() => sEngageConformite = v ?? false)),
              _buildModernCheckbox(
                  title:
                      "J’accepte les conditions générales d’utilisation de l’application. *",
                  value: accepteConditionsApp,
                  onChanged: (v) =>
                      setState(() => accepteConditionsApp = v ?? false),
                  isRequired: true),

              const SizedBox(height: 30),

              isLoading
                  ? const Center(child: LoadingWidget())
                  : ElevatedButton.icon(
                      onPressed: _create,
                      icon: const Icon(Icons.send),
                      label: const Text("Envoyer la demande"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
