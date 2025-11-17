// lib/providers/pharmacie_provider.dart

import 'package:flutter/material.dart';
import '../models/pharmacie.dart';
import '../services/pharmacie_service.dart';
import '../utils/session_manager.dart';
import 'package:file_picker/file_picker.dart';

class PharmacieProvider with ChangeNotifier {
  final PharmacieService _pharmacieService = PharmacieService();

  Pharmacie? _pharmacie;
  bool _isLoading = false;
  String? _errorMessage;

  Pharmacie? get pharmacie => _pharmacie;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// 🔹 Charger la pharmacie du pharmacien connecté
  Future<void> loadPharmacie() async {
    try {
      _isLoading = true;
      notifyListeners();

      final pharmacieId = await SessionManager.getPharmacieId();

      if (pharmacieId == null) {
        _errorMessage = "Aucune pharmacie associée à ce compte.";
        _pharmacie = null;
        _isLoading = false;
        notifyListeners();
        return;
      }

      final data = await _pharmacieService.fetchPharmacieById(pharmacieId);

      _pharmacie = data;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Erreur : $e";
      _pharmacie = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 🔹 Soumettre une demande de création/gestion de pharmacie
  Future<bool> soumettreDemandePharmacie({
    required Map<String, dynamic> textData,
    required PlatformFile? attestationFile,
    required PlatformFile? copieIdFile,
    required PlatformFile? planLocalFile,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final pharmacie = await _pharmacieService.soumettreDemandePharmacie(
        textData: textData,
        attestationFile: attestationFile,
        copieIdFile: copieIdFile,
        planLocalFile: planLocalFile,
      );

      _pharmacie = pharmacie;
      _errorMessage = null;

      return true;
    } catch (e) {
      _errorMessage = "Échec de l'envoi : $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Réinitialiser les données (ex: déconnexion)
  void reset() {
    _pharmacie = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
