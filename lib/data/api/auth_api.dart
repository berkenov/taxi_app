import '../models/user.dart';

abstract class AuthApi {
  /// Запросить код (генерируется сервером, отправляется в WhatsApp)
  Future<void> sendOtp(String phone);

  /// Ввести код — возвращает User если есть, иначе null (404 = регистрация)
  Future<User?> verifyOtp(String phone, String code);

  Future<User> register({
    required String phone,
    required String name,
    required String role,
  });

  Future<User> getUser(String id);

  Future<User?> getUserByPhone(String phone);

  Future<User> updateUser(String id, {String? name, String? role});
}
