import '../../data/models/user.dart';

abstract class AuthRepository {
  Future<void> sendOtp(String phone);

  Future<User?> verifyOtp(String phone, String code);

  Future<User> register({
    required String phone,
    required String name,
    required String role,
  });

  Future<User?> getSavedUser();

  /// userId по телефону (если пользователь регистрировался на этом устройстве)
  Future<String?> getUserIdByPhone(String phone);

  Future<User> getUser(String id);

  Future<User?> getUserByPhone(String phone);

  Future<void> saveUser(User user);

  Future<User> updateUser(String id, {String? name, String? role});

  Future<void> logout();
}
