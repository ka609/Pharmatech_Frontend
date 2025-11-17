import 'package:flutter/material.dart';
import '../models/stock.dart';
import '../services/stock_service.dart';
import '../utils/session_manager.dart';

class StockProvider with ChangeNotifier {
  late StockService stockService;

  StockProvider() {
    _init();
  }

  List<Stock> _stocks = [];
  List<Stock> get stocks => _stocks;

  bool loading = false;

  /// Chargement à l'initialisation : récupère le token et crée le service
  Future<void> _init() async {
    String? token = await SessionManager.getAuthToken();
    stockService = StockService(token: token);
  }

  Future<void> loadStocks() async {
    loading = true;
    notifyListeners();

    _stocks = await stockService.getStocks();

    loading = false;
    notifyListeners();
  }

  Future<void> addStock(Stock stock) async {
    final newStock = await stockService.createStock(stock);
    _stocks.add(newStock);
    notifyListeners();
  }

  Future<void> updateStock(Stock stock) async {
    final updated = await stockService.updateStock(stock.id, stock.toJson());
    int index = _stocks.indexWhere((s) => s.id == stock.id);
    _stocks[index] = updated;
    notifyListeners();
  }

  Future<void> removeStock(int id) async {
    await stockService.deleteStock(id);
    _stocks.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
