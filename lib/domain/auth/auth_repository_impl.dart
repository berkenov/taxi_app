import '../../data/api/auth_api.dart';
import '../../data/models/user.dart';
import '../../data/storage/auth_storage.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._storage);

  final AuthApi _api;
  final AuthStorage _storage;

  @override
  Future<void> sendOtp(String phone) => _api.sendOtp(phone);

  @override
  Future<User?> verifyOtp(String phone, String code) => _api.verifyOtp(phone, code);

  @override
  Future<User> register({
    required String phone,
    required String name,
    required String role,
  }) =>
      _api.register(phone: phone, name: name, role: role);

  @override
  Future<User?> getSavedUser() => _storage.loadUser();

  @override
  Future<String?> getUserIdByPhone(String phone) => _storage.getUserIdByPhone(phone);

  @override
  Future<User> getUser(String id) => _api.getUser(id);

  @override
  Future<User?> getUserByPhone(String phone) => _api.getUserByPhone(phone);

  @override
  Future<void> saveUser(User user) => _storage.saveUser(user);

  @override
  Future<User> updateUser(String id, {String? name, String? role}) => _api.updateUser(id, name: name, role: role);

  @override
  Future<void> logout() => _storage.clear();
}
