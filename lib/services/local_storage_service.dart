import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _managerNameKey = 'managerName';
  static const String _fashionHouseNameKey = 'fashionHouseName';
  static const String _isConfiguredKey = 'isConfigured';

  Future<void> saveConfig({
    required String managerName,
    required String fashionHouseName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_managerNameKey, managerName);
    await prefs.setString(_fashionHouseNameKey, fashionHouseName);
    await prefs.setBool(_isConfiguredKey, true);
  }

  Future<Map<String, String?>> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final managerName = prefs.getString(_managerNameKey);
    final fashionHouseName = prefs.getString(_fashionHouseNameKey);
    return {
      'managerName': managerName,
      'fashionHouseName': fashionHouseName,
    };
  }

  Future<bool> isAppConfigured() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isConfiguredKey) ?? false;
  }

  Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_managerNameKey);
    await prefs.remove(_fashionHouseNameKey);
    await prefs.remove(_isConfiguredKey);
  }
}
