import 'package:dio/dio.dart';

import '../models/car.dart';
import 'api_client.dart';
import 'cars_api.dart';

class CarsApiImpl implements CarsApi {
  CarsApiImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Car>> getCarsByDriver(String driverId) async {
    final response = await _client.get<dynamic>('/api/users/$driverId/cars');
    if (response.statusCode != 200 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Ошибка загрузки авто',
      );
    }
    final list = response.data as List<dynamic>;
    return list.map((e) => Car.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Car> createCar({
    required String driverId,
    required String model,
    required String number,
    required String color,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/cars',
      data: {
        'driver_id': driverId,
        'model': model.trim(),
        'number': number.trim(),
        'color': color.trim(),
      },
    );
    if (response.statusCode != 201 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return Car.fromJson(response.data!);
  }

  String _extractMessage(Response<dynamic> response) {
    final data = response.data;
    if (data is Map && data['message'] != null) return data['message'] as String;
    return 'Ошибка добавления авто';
  }
}
