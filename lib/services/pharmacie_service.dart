import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ pour détecter Web
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../constants/api_constants.dart';
import '../models/pharmacie.dart';
import '../utils/session_manager.dart';

class PharmacieService {
  final String _endpoint = ApiConstants.PHARMACIES;

  /// 🔹 Récupérer une pharmacie spécifique par son ID
  Future<Pharmacie> fetchPharmacieById(int id) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse('$_endpoint$id/'); // Ex: /api/pharmacies/123/

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));
      return Pharmacie.fromJson(jsonResponse); // Retourne l'objet Pharmacie
    } else if (response.statusCode == 404) {
      throw Exception('Pharmacie non trouvée (ID: $id)');
    } else {
      throw Exception('Échec du chargement du statut (${response.statusCode})');
    }
  }

  /// 🔹 Soumettre une demande de création/gestion de pharmacie (MULTIPART)
  Future<Pharmacie> soumettreDemandePharmacie({
    required Map<String, dynamic> textData,
    required PlatformFile? attestationFile,
    required PlatformFile? copieIdFile,
    required PlatformFile? planLocalFile,
  }) async {
    final token = await SessionManager.getAuthToken();
    final url = Uri.parse(_endpoint);

    if (token == null || token.isEmpty) {
      throw Exception("Authentification requise. Veuillez vous reconnecter.");
    }

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    // Champs texte
    textData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    // Fonction utilitaire pour ajouter un fichier (Mobile + Web)
    void addFile(PlatformFile? file, String fieldName) async {
      if (file == null) return;

      if (kIsWeb) {
        // Web : utiliser bytes
        if (file.bytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              fieldName,
              file.bytes!,
              filename: file.name,
            ),
          );
        }
      } else {
        // Mobile : utiliser path
        if (file.path != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              fieldName,
              file.path!,
            ),
          );
        }
      }
    }

    addFile(attestationFile, 'attestation_exercice');
    addFile(copieIdFile, 'copie_id_pharmacien');
    addFile(planLocalFile, 'plan_local');

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201) {
      final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));
      final createdPharmacie = Pharmacie.fromJson(jsonResponse['pharmacie']);
      await SessionManager.savePharmacieId(createdPharmacie.id);
      return createdPharmacie;
    } else {
      print("❌ Erreur Soumission (${response.statusCode}): ${response.body}");
      throw Exception(
          'Échec de la soumission de la demande (${response.statusCode}). Réponse: ${response.body}');
    }
  }
}
