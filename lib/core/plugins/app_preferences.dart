import 'package:shared_preferences/shared_preferences.dart';

abstract final class AppPreferences {
  static Future<bool?> getBool(String key) async {
    return (await SharedPreferences.getInstance()).getBool(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await (await SharedPreferences.getInstance()).setBool(key, value);
  }
}
