// lib/providers/medicament_provider.dart
import 'package:flutter/material.dart';
import '../models/medicament.dart';
import '../services/medicament_service.dart';

class MedicamentProvider extends ChangeNotifier {
  final MedicamentService _service = MedicamentService();

  List<Medicament> medicaments = [];
  bool loading = false;
  String? error;

  /// ⚡ Charger tous les médicaments
  Future<void> loadMedicaments() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      medicaments = await _service.fetchMedicaments();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Rechercher des médicaments par nom, catégorie ou symptôme
  Future<void> searchMedicaments({
    String? nomCommercial,
    String? categorie,
    String? symptome,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      medicaments = await _service.searchMedicaments(
        nomCommercial: nomCommercial,
        categorie: categorie,
        symptome: symptome,
      );
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Ajouter un nouveau médicament
  Future<bool> createMedicament({
    required String nomCommercial,
    required double prixStandard,
    String? description,
    String? composition,
    String? indications,
    String? contreIndications,
    String? posologie,
    String? categorie,
    String? forme,
    String? presentation,
    String? photoMedicament,
    String? codeBarre,
    String? fabricant,
  }) async {
    loading = true;
    notifyListeners();
    try {
      final med = await _service.createMedicament(
        nomCommercial: nomCommercial,
        prixStandard: prixStandard,
        description: description,
        composition: composition,
        indications: indications,
        contreIndications: contreIndications,
        posologie: posologie,
        categorie: categorie,
        forme: forme,
        presentation: presentation,
        photoMedicament: photoMedicament,
        codeBarre: codeBarre,
        fabricant: fabricant,
      );
      medicaments.insert(0, med);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Récupérer un médicament par son ID
  Future<Medicament?> getMedicamentById(int id) async {
    try {
      return await _service.fetchMedicamentById(id);
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
