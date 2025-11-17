import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prescription.dart';
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class PrescriptionService {
  /// 🔹 Récupérer toutes les prescriptions
  Future<List<Prescription>> getPrescriptions() async {
    final token = await SessionManager.getAuthToken();

    final response = await http.get(
      Uri.parse(ApiConstants.PRESCRIPTIONS),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      return data.map((json) => Prescription.fromJson(json)).toList();
    }

    throw Exception("Erreur chargement prescriptions: ${response.body}");
  }

  /// 🔹 POST /prescriptions/ - créer une prescription
  Future<Prescription> createPrescription(Prescription prescription) async {
    final token = await SessionManager.getAuthToken();

    final response = await http.post(
      Uri.parse(ApiConstants.PRESCRIPTIONS),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(prescription.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Prescription.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur création prescription: ${response.body}");
  }

  /// 🔹 PUT /prescriptions/:id/ - mettre à jour une prescription
  Future<Prescription> updatePrescription(
    int id,
    Map<String, dynamic> data,
  ) async {
    final token = await SessionManager.getAuthToken();

    final response = await http.put(
      Uri.parse("${ApiConstants.PRESCRIPTIONS}$id/"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return Prescription.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur mise à jour prescription: ${response.body}");
  }

  /// 🔹 DELETE /prescriptions/:id/
  Future<void> deletePrescription(int id) async {
    final token = await SessionManager.getAuthToken();

    final response = await http.delete(
      Uri.parse("${ApiConstants.PRESCRIPTIONS}$id/"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 204) {
      throw Exception("Erreur suppression prescription: ${response.body}");
    }
  }
}
