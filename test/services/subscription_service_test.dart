import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_couture/services/subscription_service.dart';

void main() {
  test('SubscriptionService test skipped (requires Firebase)', () {
    // Ce test est ignoré en local/CI car SubscriptionService utilise FirebaseAuth
  }, skip: 'Requires Firebase initialization');
}
