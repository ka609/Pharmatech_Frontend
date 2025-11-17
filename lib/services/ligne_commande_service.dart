import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ligne_commande.dart';
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class LigneCommandeService {
  Future<Map<String, String>> _headers() async {
    final token = await SessionManager.getAuthToken();
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  Future<List<LigneCommande>> getLignes() async {
    final response = await http.get(
      Uri.parse(ApiConstants.LIGNES_COMMANDE),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => LigneCommande.fromJson(json)).toList();
    }

    throw Exception("Erreur chargement lignes de commande: ${response.body}");
  }

  /// 🔹 POST /lignes/ - créer une nouvelle ligne
  Future<LigneCommande> createLigne(LigneCommande ligne) async {
    final response = await http.post(
      Uri.parse(ApiConstants.LIGNES_COMMANDE),
      headers: await _headers(),
      body: jsonEncode(ligne.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LigneCommande.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur création ligne de commande: ${response.body}");
  }

  /// 🔹 PUT /lignes/:id/ - mettre à jour une ligne existante
  Future<LigneCommande> updateLigne(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.LIGNES_COMMANDE}$id/"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return LigneCommande.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur mise à jour ligne de commande: ${response.body}");
  }

  /// 🔹 DELETE /lignes/:id/
  Future<void> deleteLigne(int id) async {
    final response = await http.delete(
      Uri.parse("${ApiConstants.LIGNES_COMMANDE}$id/"),
      headers: await _headers(),
    );

    if (response.statusCode != 204) {
      throw Exception("Erreur suppression ligne de commande: ${response.body}");
    }
  }
}
