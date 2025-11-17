import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../utils/session_manager.dart';

class NotificationItem {
  final int id;
  final String title;
  final String body;
  final DateTime date;
  final bool read;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.read = false,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      date: DateTime.parse(json['date']),
      read: json['read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'date': date.toIso8601String(),
      'read': read,
    };
  }
}

class NotificationService {
  final String? token;

  NotificationService({this.token});

  Map<String, String> get headers => {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

  /// 🔹 Mock temporaire pour test
  Future<List<NotificationItem>> fetchNotificationsMock() async {
    await Future.delayed(const Duration(seconds: 1)); // simulate delay
    return [
      NotificationItem(
        id: 1,
        title: 'Commande expédiée',
        body: 'Votre commande #1234 a été expédiée',
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationItem(
        id: 2,
        title: 'Promotion spéciale',
        body: 'Profitez de -20% sur le Paracétamol cette semaine !',
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationItem(
        id: 3,
        title: 'Prescription validée',
        body: 'Votre prescription pour le médicament XYZ a été validée.',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  /// 🔹 Méthode prête pour le futur backend
  Future<List<NotificationItem>> fetchNotifications() async {
    final authToken = token ?? await SessionManager.getAuthToken();
    if (authToken == null) throw Exception('Utilisateur non authentifié');

    final response = await http.get(
      Uri.parse(ApiConstants.NOTIFICATIONS), // à créer côté backend
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => NotificationItem.fromJson(json)).toList();
    } else {
      throw Exception(
          'Erreur récupération notifications: ${response.statusCode}');
    }
  }

  /// Marquer notification comme lue (future API)
  Future<void> markAsRead(int notificationId) async {
    final authToken = token ?? await SessionManager.getAuthToken();
    if (authToken == null) throw Exception('Utilisateur non authentifié');

    final response = await http.patch(
      Uri.parse('${ApiConstants.NOTIFICATIONS}$notificationId/'),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'read': true}),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Impossible de marquer la notification comme lue: ${response.body}');
    }
  }
}
