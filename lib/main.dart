import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/stock_provider.dart';
import 'providers/medicament_provider.dart';
import 'providers/commande_provider.dart';
import 'providers/ligne_commande_provider.dart';
import 'providers/prescription_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/client/client_home_screen.dart';
import 'screens/client/client_profile_screen.dart';
import 'screens/client/client_medicament_list_screen.dart';
import 'screens/client/client_medicament_details_screen.dart';
import 'screens/client/client_stock_list_screen.dart';
import 'screens/client/client_stock_details_screen.dart';
import 'screens/client/client_commande_create_screen.dart';
import 'screens/client/client_commande_list_screen.dart';
import 'screens/pharmacien/pharmacien_home_screen.dart';
import 'screens/pharmacien/pharmacien_profile_screen.dart';
import 'screens/pharmacien/pharmacien_medicament_list_screen.dart';
import 'screens/pharmacien/pharmacien_medicament_details_screen.dart';
import 'screens/pharmacien/pharmacien_medicament_add_screen.dart';
import 'screens/pharmacien/pharmacien_stock_list_screen.dart';
import 'screens/pharmacien/pharmacien_stock_add_screen.dart';
import 'screens/pharmacien/pharmacien_stock_update_screen.dart';
import 'screens/pharmacien/pharmacien_prescription_list_screen.dart';
import 'screens/pharmacien/pharmacien_pharmacie_details_screen.dart';
import 'screens/pharmacien/pharmacien_commande_list_screen.dart';
import 'models/stock.dart';
import 'models/medicament.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => StockProvider()),
        ChangeNotifierProvider(create: (_) => MedicamentProvider()),
        ChangeNotifierProvider(create: (_) => CommandeProvider()),
        ChangeNotifierProvider(create: (_) => LigneCommandeProvider()),
        ChangeNotifierProvider(create: (_) => PrescriptionProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// -----------------------------------------------------------
//                      MY APP
// -----------------------------------------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // Pendant chargement
        if (!auth.isInitialized) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return MaterialApp(
          title: 'PharmaTech',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(centerTitle: true),
          ),

          // Home selon le rôle
          home: _buildHome(auth),

          routes: {
            '/login': (_) => LoginScreen(),

            // ------------------- CLIENT -------------------
            '/home_client': (_) => const ClientHomeScreen(),
            '/client_profile': (_) => const ProfileScreen(),
            '/client_medicament_list': (_) => ClientMedicamentListScreen(),
            '/client_stock_list': (_) => ClientStockListScreen(),
            '/client_commande_list': (_) => ClientCommandeListScreen(),
            // ------------------- PHARMACIEN -------------------
            '/pharmacien_home': (_) => PharmacienHomeScreen(),
            '/pharmacien_profile': (_) => PharmacienProfileScreen(),
            '/pharmacien_medicament_list': (_) =>
                PharmacienMedicamentListScreen(),
            '/pharmacien_medicament_add': (_) =>
                PharmacienMedicamentAddScreen(),
            '/pharmacien_stock_list': (_) => PharmacienStockListScreen(),
            '/pharmacien/stock/add': (_) => PharmacienStockAddScreen(),
            '/pharmacien_commandes': (_) => PharmacienCommandeListScreen(),
            '/pharmacien_prescription_list': (_) =>
                PharmacienPrescriptionListScreen(),
            '/pharmacien_pharmacie_details': (_) => PharmacieDetailsScreen(),
          },

          // ROUTES AVEC ARGUMENTS
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/client_medicament_details':
                final medicament = settings.arguments as Medicament;
                return MaterialPageRoute(
                  builder: (_) =>
                      ClientMedicamentDetailsScreen(medicament: medicament),
                );

              case '/client_stock_details':
                final stock = settings.arguments as Stock;
                return MaterialPageRoute(
                  builder: (_) => ClientStockDetailsScreen(stock: stock),
                );

              case '/client_commande_create':
                final args = settings.arguments as Map;
                return MaterialPageRoute(
                  builder: (_) => ClientCommandeCreateScreen(
                    cartItems: args['cartItems'],
                    pharmacieId: args['pharmacieId'],
                  ),
                );

              case '/pharmacien_medicament_details':
                final medicament = settings.arguments as Medicament;
                return MaterialPageRoute(
                  builder: (_) =>
                      PharmacienMedicamentDetailsScreen(medicament: medicament),
                );

              case '/pharmacien/stock/update':
                final stock = settings.arguments as Stock;
                return MaterialPageRoute(
                  builder: (_) => PharmacienStockUpdateScreen(stock: stock),
                );
            }

            return null;
          },
        );
      },
    );
  }

  Widget _buildHome(AuthProvider auth) {
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.isAuthenticated) {
      final role = auth.user?.role.toUpperCase();

      if (role == 'PHARMACIEN') {
        return PharmacienHomeScreen();
      } else {
        return const ClientHomeScreen();
      }
    }

    return LoginScreen();
  }
}
