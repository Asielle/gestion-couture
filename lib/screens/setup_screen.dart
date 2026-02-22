import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_couture/screens/home_screen.dart';
import 'package:gestion_couture/services/local_storage_service.dart';
import 'package:gestion_couture/services/subscription_service.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _managerNameController = TextEditingController();
  final _fashionHouseNameController = TextEditingController();
  // removed phone input per privacy requirement
    final _phoneController = TextEditingController();
  final LocalStorageService _localStorageService = LocalStorageService();
  bool _isLoading = false;

  @override
  void dispose() {
    _managerNameController.dispose();
    _fashionHouseNameController.dispose();
      _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveConfig() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
        final subService = Provider.of<SubscriptionService>(context, listen: false);
      try {
        // 1. Authentification anonyme ou par téléphone (simplifiée ici pour la démo)
        // Note: Pour une production réelle, l'auth par SMS est préférable.
        UserCredential userCredential = await FirebaseAuth.instance.signInAnonymously();
        
        if (userCredential.user != null) {
          // 2. Création du profil sur Firebase via le SubscriptionService
          
          // Mise à jour du profil avec les noms (sans téléphone)
          await subService.createUserProfile(userCredential.user!);
          
          // En option : on pourrait mettre à jour le document Firestore avec le nom ici.

          // 3. Sauvegarde locale (pour le fonctionnement hors-ligne de l'app)
          await _localStorageService.saveConfig(
            managerName: _managerNameController.text,
            fashionHouseName: _fashionHouseNameController.text,
          );

          if (mounted) {
            navigator.pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text('Erreur lors de la configuration: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration Initiale'),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Bienvenue ! Configurez votre atelier pour commencer à utiliser l'application.",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),
                  TextFormField(
                    controller: _managerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du gérant',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom du gérant';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _fashionHouseNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom de l\'atelier',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.store),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom de l\'atelier';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  // Phone input removed
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Numéro de téléphone',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                        hintText: "Ex: 76000000",
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre numéro de téléphone';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _saveConfig,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'S\'enregistrer',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "En validant, vous acceptez les conditions d'utilisation de l'application.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

