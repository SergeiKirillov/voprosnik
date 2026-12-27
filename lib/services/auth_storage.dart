import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const String _userIdKey = 'user_id';

  //Читает сохранённый табельный номер.
  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  //Сохраняет табельный номер.
  Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  //Удаляет только ключ авторизации.
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
  }
}
