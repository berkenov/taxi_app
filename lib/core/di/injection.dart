import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api/api_client.dart';
import '../../data/api/auth_api.dart';
import '../../data/api/auth_api_impl.dart';
import '../../data/api/cars_api.dart';
import '../../data/api/cars_api_impl.dart';
import '../../data/storage/auth_storage.dart';
import '../../domain/auth/auth_repository.dart';
import '../../domain/auth/auth_repository_impl.dart';
import '../../domain/cars/cars_repository.dart';
import '../../domain/cars/cars_repository_impl.dart';

final GetIt sl = GetIt.instance;

/// Инициализация зависимостей
Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  sl.registerSingleton<ApiClient>(ApiClient());
  sl.registerSingleton<AuthStorage>(AuthStorageImpl(prefs));
  sl.registerSingleton<AuthApi>(AuthApiImpl(sl<ApiClient>()));
  sl.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(sl<AuthApi>(), sl<AuthStorage>()),
  );
  sl.registerSingleton<CarsApi>(CarsApiImpl(sl<ApiClient>()));
  sl.registerSingleton<CarsRepository>(CarsRepositoryImpl(sl<CarsApi>()));
}
