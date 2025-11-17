import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/pharmacie.dart';
import '../../services/pharmacie_service.dart';

class PharmacieUpdateScreen extends StatefulWidget {
  final Pharmacie pharmacie;

  const PharmacieUpdateScreen({Key? key, required this.pharmacie})
      : super(key: key);

  @override
  State<PharmacieUpdateScreen> createState() => _PharmacieUpdateScreenState();
}

class _PharmacieUpdateScreenState extends State<PharmacieUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  final PharmacieService _service = PharmacieService();

  late TextEditingController _nomController;
  late TextEditingController _adresseController;
  late TextEditingController _villeController;
  late TextEditingController _telephoneController;
  late TextEditingController _emailController;

  PlatformFile? _attestationFile;
  PlatformFile? _copieIdFile;
  PlatformFile? _planLocalFile;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.pharmacie.nomPharmacie);
    _adresseController = TextEditingController(text: widget.pharmacie.adresse);
    _villeController = TextEditingController(text: widget.pharmacie.ville);
    _telephoneController =
        TextEditingController(text: widget.pharmacie.telephone);
    _emailController = TextEditingController(text: widget.pharmacie.email);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(Function(PlatformFile) setFile) async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      setFile(result.files.first);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await _service.soumettreDemandePharmacie(
        textData: {
          "nom_pharmacie": _nomController.text,
          "adresse": _adresseController.text,
          "ville": _villeController.text,
          "telephone": _telephoneController.text,
          "email": _emailController.text,
        },
        attestationFile: _attestationFile,
        copieIdFile: _copieIdFile,
        planLocalFile: _planLocalFile,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pharmacie mise à jour avec succès")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier ma pharmacie")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomController,
                decoration:
                    const InputDecoration(labelText: "Nom de la pharmacie"),
                validator: (v) => v!.isEmpty ? "Nom requis" : null,
              ),
              TextFormField(
                controller: _adresseController,
                decoration: const InputDecoration(labelText: "Adresse"),
                validator: (v) => v!.isEmpty ? "Adresse requise" : null,
              ),
              TextFormField(
                controller: _villeController,
                decoration: const InputDecoration(labelText: "Ville"),
                validator: (v) => v!.isEmpty ? "Ville requise" : null,
              ),
              TextFormField(
                controller: _telephoneController,
                decoration: const InputDecoration(labelText: "Téléphone"),
                validator: (v) => v!.isEmpty ? "Téléphone requis" : null,
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) => v!.isEmpty ? "Email requis" : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _pickFile((f) => _attestationFile = f),
                child: Text(_attestationFile == null
                    ? "Choisir attestation exercice"
                    : _attestationFile!.name),
              ),
              ElevatedButton(
                onPressed: () => _pickFile((f) => _copieIdFile = f),
                child: Text(_copieIdFile == null
                    ? "Choisir copie ID"
                    : _copieIdFile!.name),
              ),
              ElevatedButton(
                onPressed: () => _pickFile((f) => _planLocalFile = f),
                child: Text(_planLocalFile == null
                    ? "Choisir plan local"
                    : _planLocalFile!.name),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveChanges,
                child: const Text("Enregistrer"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
