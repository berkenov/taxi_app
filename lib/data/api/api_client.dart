import 'package:dio/dio.dart';

import '../../core/config/api_config.dart';

/// HTTP клиент для API
class ApiClient {
  ApiClient({String? baseUrl}) : _dio = Dio(BaseOptions(baseUrl: baseUrl ?? apiBaseUrl));

  final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(String path) => _dio.get<T>(path);

  Future<Response<T>> post<T>(String path, {Object? data}) => _dio.post<T>(path, data: data);

  Future<Response<T>> patch<T>(String path, {Object? data}) => _dio.patch<T>(path, data: data);

  Future<Response<T>> delete<T>(String path) => _dio.delete<T>(path);
}
