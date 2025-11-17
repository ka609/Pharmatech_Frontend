// lib/services/medicament_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/medicament.dart';
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class MedicamentService {
  final String _endpoint = ApiConstants.MEDICAMENTS;

  /// 🔹 Récupérer tous les médicaments
  Future<List<Medicament>> fetchMedicaments() async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Medicament.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des médicaments');
    }
  }

  /// 🔹 Rechercher des médicaments
  Future<List<Medicament>> searchMedicaments({
    String? nomCommercial,
    String? categorie,
    String? symptome,
  }) async {
    final token = await SessionManager.getAuthToken();
    final queryParams = <String, String>{};

    if (nomCommercial != null && nomCommercial.isNotEmpty) {
      queryParams['nom_commercial'] = nomCommercial;
    }
    if (categorie != null && categorie.isNotEmpty) {
      queryParams['categorie'] = categorie;
    }
    if (symptome != null && symptome.isNotEmpty) {
      queryParams['symptome'] = symptome;
    }

    final url = Uri.parse(_endpoint).replace(queryParameters: queryParams);

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Medicament.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la recherche des médicaments');
    }
  }

  /// 🔹 Récupérer un médicament par son ID
  Future<Medicament> fetchMedicamentById(int id) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse('$_endpoint$id/');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return Medicament.fromJson(jsonResponse);
    } else {
      throw Exception('Médicament non trouvé (ID: $id)');
    }
  }

  /// 🔹 Créer un nouveau médicament
  Future<Medicament> createMedicament({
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
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    final body = jsonEncode({
      'nom_commercial': nomCommercial,
      'prix_standard': prixStandard,
      'description': description,
      'composition': composition,
      'indications': indications,
      'contre_indications': contreIndications,
      'posologie': posologie,
      'categorie': categorie,
      'forme': forme,
      'presentation': presentation,
      'photo_medicament': photoMedicament,
      'code_barre': codeBarre,
      'fabricant': fabricant,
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
      return Medicament.fromJson(jsonResponse);
    } else {
      throw Exception(
          'Erreur lors de la création du médicament: ${response.body}');
    }
  }
}
