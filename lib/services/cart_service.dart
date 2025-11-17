// lib/services/cart_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class CartService {
  final String _endpoint = ApiConstants.CART;

  /// 🔹 Récupérer le panier du client
  Future<List<Map<String, dynamic>>> fetchCart() async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
    });

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception('Erreur lors du chargement du panier');
    }
  }

  /// 🔹 Ajouter un médicament au panier
  Future<bool> addToCart({
    required int medicamentId,
    required int quantite,
  }) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final body = jsonEncode({
      'medicament': medicamentId,
      'quantite': quantite,
    });

    final response = await http.post(url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Erreur lors de l\'ajout au panier: ${response.body}');
    }
  }

  /// 🔹 Mettre à jour la quantité d’un article dans le panier
  Future<bool> updateCartItem({
    required int itemId,
    required int quantite,
  }) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse('$_endpoint$itemId/');

    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'quantite': quantite}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Erreur lors de la mise à jour du panier');
    }
  }

  /// 🔹 Supprimer un article du panier
  Future<bool> removeCartItem(int itemId) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse('$_endpoint$itemId/');

    final response = await http.delete(url, headers: {
      'Authorization': 'Bearer $token',
    });

    if (response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Erreur lors de la suppression de l\'article du panier');
    }
  }

  /// 🔹 Vider tout le panier
  Future<bool> clearCart() async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse('$_endpoint/clear/');

    final response = await http.post(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Erreur lors du vidage du panier');
    }
  }
}
