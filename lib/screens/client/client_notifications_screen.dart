import 'package:flutter/material.dart';

class ClientNotificationsScreen extends StatelessWidget {
  const ClientNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Remplacer par la logique réelle du backend
    final notifications = [
      'Votre commande #1234 a été expédiée',
      'Nouvelle promotion sur le Paracétamol !',
      'Votre prescription a été validée',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.notifications),
              title: Text(notifications[index]),
            ),
          );
        },
      ),
    );
  }
}
