/// Константы приложения
abstract final class AppConstants {
  static const String appName = 'Aruna';

  /// Базовый URL API (документация: docs/API.md)
  static const String apiBaseUrl = 'http://localhost:8080';

  static const String _storagePrefix = 'aruna_';
  static const String storageUser = '${_storagePrefix}user';
  /// phone -> userId (для входа на том же устройстве после logout)
  static const String storagePhoneToUserId = '${_storagePrefix}phone_to_user';
}
