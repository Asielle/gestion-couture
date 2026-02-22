import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_couture/models/app_user.dart';

enum SubscriptionStatus {
  premium,    // Accès autorisé
  none        // Non connecté
}

class SubscriptionService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer les données de l'utilisateur actuel depuis Firestore
  Future<AppUser?> getAppUserData() async {
    User? user = _auth.currentUser;
    if (user == null) return null;

    DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Logique principale de validation demandée
  Future<SubscriptionStatus> checkSubscriptionStatus() async {
    // Toutes les fonctionnalités sont désormais accessibles en permanence.
    // Pour simplifier et garantir l'accès, on renvoie toujours `premium`.
    return SubscriptionStatus.premium;
  }

  Future<void> createUserProfile(User user) async {
    DateTime now = DateTime.now();
    // Crée un profil utilisateur avec accès complet permanent
    AppUser newUser = AppUser(
      uid: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber,
      firstLaunchDate: now,
    );

    await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
  }

  // Méthode pour vérifier si une fonctionnalité premium peut être utilisée
  Future<bool> canAccessPremiumFeatures() async {
    // Accès permanent à toutes les fonctionnalités
    return true;
  }
}
