import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';
import '../constants/api_constants.dart';

class StockService {
  final String _endpoint = ApiConstants.STOCKS;
  final String? token;

  StockService({required this.token});

  Map<String, String> get headers => {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

  /// GET /stocks/
  Future<List<Stock>> getStocks() async {
    final response = await http.get(
      Uri.parse(_endpoint),
      headers: headers,
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => Stock.fromJson(json)).toList();
    }

    throw Exception("Erreur chargement stocks : ${response.body}");
  }

  /// POST /stocks/
  Future<Stock> createStock(Stock stock) async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: headers,
      body: jsonEncode(stock.toJson()),
    );

    if (response.statusCode == 201) {
      return Stock.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur création stock : ${response.body}");
  }

  /// PUT /stocks/:id/
  Future<Stock> updateStock(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("$_endpoint$id/"),
      headers: headers,
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return Stock.fromJson(jsonDecode(response.body));
    }

    throw Exception("Erreur mise à jour stock : ${response.body}");
  }

  /// DELETE /stocks/:id/
  Future<void> deleteStock(int id) async {
    final response = await http.delete(
      Uri.parse("$_endpoint$id/"),
      headers: headers,
    );

    if (response.statusCode != 204) {
      throw Exception("Erreur suppression stock : ${response.body}");
    }
  }
}
