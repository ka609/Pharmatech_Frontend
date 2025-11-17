import 'package:flutter/material.dart';
import '../models/ligne_commande.dart';
import '../services/ligne_commande_service.dart';

class LigneCommandeProvider with ChangeNotifier {
  final LigneCommandeService _service = LigneCommandeService();

  List<LigneCommande> _lignes = [];
  List<LigneCommande> get lignes => _lignes;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// 🔹 Charger toutes les lignes de commande
  Future<void> loadLignes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _lignes = await _service.getLignes();
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  /// 🔹 Ajouter une ligne
  Future<bool> addLigne(LigneCommande ligne) async {
    _loading = true;
    notifyListeners();

    try {
      final newLigne = await _service.createLigne(ligne);
      _lignes.insert(0, newLigne);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Mettre à jour
  Future<bool> updateLigne(LigneCommande ligne) async {
    _loading = true;
    notifyListeners();

    try {
      final updated = await _service.updateLigne(ligne.id, ligne.toJson());
      final index = _lignes.indexWhere((l) => l.id == ligne.id);

      if (index != -1) _lignes[index] = updated;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Supprimer
  Future<bool> removeLigne(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _service.deleteLigne(id);
      _lignes.removeWhere((l) => l.id == id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
