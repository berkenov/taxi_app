import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/phone_utils.dart';
import '../models/user.dart';

abstract class AuthStorage {
  Future<void> saveUser(User user);
  Future<User?> loadUser();
  Future<String?> getUserIdByPhone(String phone);
  Future<void> clear();
}

class AuthStorageImpl implements AuthStorage {
  AuthStorageImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> saveUser(User user) async {
    await _prefs.setString(AppConstants.storageUser, jsonEncode(user.toJson()));
    await _savePhoneMapping(user.phone, user.id);
  }

  Future<void> _savePhoneMapping(String phone, String userId) async {
    final map = await _loadPhoneMapping();
    map[normalizePhone(phone)] = userId;
    await _prefs.setString(AppConstants.storagePhoneToUserId, jsonEncode(map));
  }

  Future<Map<String, String>> _loadPhoneMapping() async {
    final json = _prefs.getString(AppConstants.storagePhoneToUserId);
    if (json == null) return {};
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) return {};
    return decoded.map((k, v) => MapEntry(k, v.toString()));
  }

  @override
  Future<String?> getUserIdByPhone(String phone) async {
    final map = await _loadPhoneMapping();
    return map[normalizePhone(phone)];
  }

  @override
  Future<User?> loadUser() async {
    final json = _prefs.getString(AppConstants.storageUser);
    if (json == null) return null;
    return User.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(AppConstants.storageUser);
    // Не удаляем phone->userId — нужен для входа после logout
  }
}
