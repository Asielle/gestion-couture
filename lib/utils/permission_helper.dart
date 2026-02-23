import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  /// Demande la permission caméra à l'exécution.
  /// Retourne `true` si la permission est accordée.
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) return true;

    final result = await Permission.camera.request();
    return result.isGranted;
  }

  /// Vérifie l'état de la permission caméra sans la demander.
  static Future<bool> isCameraGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }
}
