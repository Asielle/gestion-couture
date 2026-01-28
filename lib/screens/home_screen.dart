import 'package:flutter/material.dart';
import 'package:omega_clothing/screens/client_list_screen.dart';
import 'package:omega_clothing/screens/order_list_screen.dart';
import 'package:omega_clothing/screens/appointment_list_screen.dart';
import 'package:omega_clothing/screens/dashboard_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oméga Clothing'),
      ),
      body: Column( // Use Column to push copyright to bottom
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bienvenue chez Oméga Clothing',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Votre solution de gestion de maison de couture.',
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
                        MaterialPageRoute(builder: (context) => const AppointmentListScreen()),
                      );
                    },
                    child: const Text('Gérer les rendez-vous'),
                  ),
                  const SizedBox(height: 10), // Add spacing for the new button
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
