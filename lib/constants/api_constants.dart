// lib/constants/api_constants.dart
class ApiConstants {
  static const String BASE_URL =
      'http://127.0.0.1:8000/api'; // Utilisez 10.0.2.2 pour l'émulateur Android

  // Users / Auth
  static const String REGISTER = '$BASE_URL/auth/register/';
  static const String LOGIN = '$BASE_URL/auth/login/';
  static const String LOGOUT = '$BASE_URL/auth/logout/';
  static const String PROFILE = '$BASE_URL/auth/profile/';
  static const String ALL_USERS = '$BASE_URL/auth/all/';

  // Pharmacies
  static const String PHARMACIES = '$BASE_URL/pharmacies/';

  // Products / Médicaments
  static const String MEDICAMENTS = '$BASE_URL/products/';

  // Stocks
  static const String STOCKS = '$BASE_URL/stocks/';

  // Orders
  static const String COMMANDES = '$BASE_URL/commandes/';
  static const String LIGNES_COMMANDE = '$BASE_URL/lignes/';
  static const String PRESCRIPTIONS = '$BASE_URL/prescriptions/';
  static const String NOTIFICATIONS = "$BASE_URL/notifications";
  static const String CART = '$BASE_URL/cart/';
}
