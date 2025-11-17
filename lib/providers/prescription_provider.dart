import 'package:flutter/material.dart';
import '../models/prescription.dart';
import '../services/prescription_service.dart';

class PrescriptionProvider with ChangeNotifier {
  final PrescriptionService _service = PrescriptionService();

  List<Prescription> _prescriptions = [];
  List<Prescription> get prescriptions => _prescriptions;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// 🔹 Charger toutes les prescriptions
  Future<void> loadPrescriptions() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _prescriptions = await _service.getPrescriptions();
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  /// 🔹 Ajouter une prescription
  Future<bool> addPrescription(Prescription prescription) async {
    _loading = true;
    notifyListeners();

    try {
      final newPrescription = await _service.createPrescription(prescription);
      _prescriptions.insert(0, newPrescription);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Mettre à jour une prescription
  Future<bool> updatePrescription(Prescription prescription) async {
    _loading = true;
    notifyListeners();

    try {
      final updated = await _service.updatePrescription(
        prescription.id,
        prescription.toJson(),
      );

      final index = _prescriptions.indexWhere((p) => p.id == prescription.id);
      if (index != -1) _prescriptions[index] = updated;

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Supprimer une prescription
  Future<bool> removePrescription(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _service.deletePrescription(id);
      _prescriptions.removeWhere((p) => p.id == id);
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
