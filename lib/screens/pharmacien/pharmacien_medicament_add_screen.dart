import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../constants/api_constants.dart';

class PharmacienMedicamentAddScreen extends StatefulWidget {
  const PharmacienMedicamentAddScreen({super.key});

  @override
  _PharmacienMedicamentAddScreenState createState() =>
      _PharmacienMedicamentAddScreenState();
}

class _PharmacienMedicamentAddScreenState
    extends State<PharmacienMedicamentAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _prixCtrl = TextEditingController();

  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final response = await http.post(
      Uri.parse(ApiConstants.MEDICAMENTS),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nom_commercial": _nomCtrl.text,
        "prix_standard": _prixCtrl.text,
      }),
    );

    setState(() => _loading = false);

    if (response.statusCode == 201) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Échec: ${response.body}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un médicament")),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(labelText: "Nom commercial"),
                validator: (v) => v!.isEmpty ? "Le nom est obligatoire" : null,
              ),
              TextFormField(
                controller: _prixCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Prix standard"),
                validator: (v) => v!.isEmpty ? "Le prix est obligatoire" : null,
              ),
              const SizedBox(height: 20),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit, child: const Text("Ajouter")),
            ],
          ),
        ),
      ),
    );
  }
}
