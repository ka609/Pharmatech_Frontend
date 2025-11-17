import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/commande.dart';
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class CommandeService {
  final String _endpoint = ApiConstants.COMMANDES; // ex: /api/commandes/

  /// 🔹 Récupérer toutes les commandes du client
  Future<List<Commande>> fetchCommandes() async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
    });

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Commande.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des commandes');
    }
  }

  /// 🔹 Créer une commande
  Future<Commande> createCommande({
    required int pharmacieId,
    required String adresseLivraison,
    required double montantTotal,
    required String methodePaiement,
    required List<Map<String, dynamic>> lignes,
  }) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final body = jsonEncode({
      'pharmacie': pharmacieId,
      'adresse_livraison': adresseLivraison,
      'montant_total': montantTotal,
      'methode_paiement': methodePaiement,
      'lignes': lignes,
    });

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return Commande.fromJson(jsonResponse);
    } else {
      throw Exception(
          'Erreur lors de la création de la commande: ${response.body}');
    }
  }

  /// 🔹 Mettre à jour le statut (pharmacien)
  Future<bool> updateCommandeStatus(int commandeId, String newStatus) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse("$_endpoint$commandeId/");

    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'statut': newStatus}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Erreur mise à jour statut: ${response.body}');
    }
  }

  /// 🔹 Récupérer une commande par ID (retourne un objet Commande)
  Future<Commande> fetchCommandeById(int commandeId) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse("$_endpoint$commandeId/");

    final response =
        await http.get(url, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      return Commande.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Commande non trouvée (ID: $commandeId)');
    }
  }

  /// 🔹 Récupérer détails d'une commande (retourne un Map)
  Future<Map<String, dynamic>> getCommandeDetails(int id) async {
    final token = await SessionManager.getAuthToken();

    final response = await http.get(
      Uri.parse("$_endpoint$id/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Erreur chargement détails commande: ${response.body}");
  }
}
