// lib/providers/commande_provider.dart
import 'package:flutter/material.dart';
import '../models/commande.dart';
import '../services/commande_service.dart';

class CommandeProvider extends ChangeNotifier {
  final CommandeService _service = CommandeService();

  List<Commande> commandes = [];
  Map<String, dynamic>? selectedCommande; // détails d'une commande
  List<dynamic> lignes = []; // lignes de la commande sélectionnée
  bool lignesLoading = false; // état de chargement des lignes
  bool loading = false;
  String? error;

  /// Charger toutes les commandes
  Future<void> loadCommandes() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      commandes = await _service.fetchCommandes();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Créer une nouvelle commande
  Future<bool> createCommande({
    required int pharmacieId,
    required String adresseLivraison,
    required double montantTotal,
    required String methodePaiement,
    required List<Map<String, dynamic>> lignes,
  }) async {
    loading = true;
    notifyListeners();

    try {
      final commande = await _service.createCommande(
        pharmacieId: pharmacieId,
        adresseLivraison: adresseLivraison,
        montantTotal: montantTotal,
        methodePaiement: methodePaiement,
        lignes: lignes,
      );
      commandes.insert(0, commande);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Mettre à jour le statut d'une commande (pharmacien)
  Future<bool> updateStatus(int commandeId, String newStatus) async {
    try {
      final ok = await _service.updateCommandeStatus(commandeId, newStatus);
      if (ok) {
        final idx = commandes.indexWhere((c) => c.id == commandeId);
        if (idx != -1) {
          commandes[idx] = commandes[idx].copyWith(statut: newStatus);
          notifyListeners();
        }
      }
      return ok;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Récupérer une commande par ID depuis la liste locale ou via API
  Commande? getCommandeById(int id) {
    try {
      return commandes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadCommandeDetails(int commandeId) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final details = await _service.getCommandeDetails(commandeId);
      selectedCommande =
          details; // 👈 Assure-toi d’avoir ce champ dans le provider
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
