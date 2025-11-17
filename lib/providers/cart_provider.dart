// lib/providers/cart_provider.dart
import 'package:flutter/material.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _service = CartService();

  List<Map<String, dynamic>> items = [];
  bool loading = false;
  String? error;

  /// 🔹 Charger le panier
  Future<void> loadCart() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      items = await _service.fetchCart();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Ajouter un médicament
  Future<bool> addToCart(int medicamentId, int quantite) async {
    loading = true;
    notifyListeners();

    try {
      final ok = await _service.addToCart(
        medicamentId: medicamentId,
        quantite: quantite,
      );

      if (ok) await loadCart(); // Recharge le panier
      return ok;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Mettre à jour la quantité
  Future<bool> updateItem(int itemId, int quantite) async {
    loading = true;
    notifyListeners();

    try {
      final ok = await _service.updateCartItem(
        itemId: itemId,
        quantite: quantite,
      );

      if (ok) await loadCart();
      return ok;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Supprimer un article
  Future<bool> removeItem(int itemId) async {
    loading = true;
    notifyListeners();

    try {
      final ok = await _service.removeCartItem(itemId);

      if (ok) await loadCart();
      return ok;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Vider le panier
  Future<bool> clear() async {
    loading = true;
    notifyListeners();

    try {
      final ok = await _service.clearCart();

      if (ok) {
        items.clear();
        notifyListeners();
      }

      return ok;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Calcul du montant total
  double get totalAmount {
    double total = 0.0;

    for (var item in items) {
      final prix = (item['medicament']?['prix_standard'] ?? 0).toDouble();
      final quantite = (item['quantite'] ?? 0).toInt();

      total += prix * quantite;
    }

    return total;
  }

  /// 🔹 Nombre total d'articles
  int get totalItems {
    int total = 0;

    for (var item in items) {
      final raw = item['quantite'];

      // Sécurise tous les cas possibles
      final quantite = (raw is int)
          ? raw
          : (raw is double)
              ? raw.toInt()
              : int.tryParse(raw.toString()) ?? 0;

      total += quantite;
    }

    return total;
  }
}
