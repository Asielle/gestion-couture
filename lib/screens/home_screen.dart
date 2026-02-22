import 'package:flutter/material.dart';
import 'package:gestion_couture/screens/client_list_screen.dart';
import 'package:gestion_couture/screens/order_list_screen.dart';
import 'package:gestion_couture/screens/appointment_list_screen.dart';
import 'package:gestion_couture/screens/dashboard_screen.dart';
import 'package:gestion_couture/screens/stock_list_screen.dart';
import 'package:gestion_couture/screens/catalog_list_screen.dart';
import 'package:gestion_couture/services/local_storage_service.dart'; // NEW IMPORT

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _managerName = '';
  String _fashionHouseName = '';
  final LocalStorageService _localStorageService = LocalStorageService();

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = await _localStorageService.loadConfig();
    setState(() {
      _managerName = config['managerName'] ?? 'Utilisateur';
      _fashionHouseName = config['fashionHouseName'] ?? 'Votre Atelier';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_fashionHouseName), // Dynamic title
      ),
      body: Column( // Use Column to push copyright to bottom
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bienvenue $_managerName', // Dynamic welcome
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'sur $_fashionHouseName,', // Dynamic fashion house name
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'votre application de gestion de votre maison de couture.',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientListScreen()),
                      );
                    },
                    child: const Text('Gérer les clients'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrderListScreen()),
                      );
                    },
                    child: const Text('Gérer les commandes'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CatalogListScreen()),
                      );
                    },
                    child: const Text('Catalogue & Moodboard'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AppointmentListScreen()),
                      );
                    },
                    child: const Text('Gérer les rendez-vous'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const StockListScreen()),
                      );
                    },
                    child: const Text('Gérer le stock'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DashboardScreen()),
                      );
                    },
                    child: const Text('Tableau de bord'),
                  ),
                ],
              ),
            ),
          ),
          // Copyright text at the bottom
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '© 2026 Asielle Wassa, tous droits réservés',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add new client or order
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

