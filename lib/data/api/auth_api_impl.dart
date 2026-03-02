import 'package:dio/dio.dart';

import '../models/user.dart';
import 'api_client.dart';
import 'auth_api.dart';

class AuthApiImpl implements AuthApi {
  AuthApiImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> sendOtp(String phone) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/auth/send-otp',
      data: {'phone': _normalizePhone(phone)},
    );
    if (response.statusCode != 200) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
  }

  @override
  Future<User?> verifyOtp(String phone, String code) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/auth/verify',
      data: {'phone': _normalizePhone(phone), 'code': code},
    );
    if (response.statusCode == 404) return null;
    if (response.statusCode == 401) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Неверный или истёкший код',
      );
    }
    if (response.statusCode != 200 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return User.fromJson(response.data!);
  }

  @override
  Future<User> register({
    required String phone,
    required String name,
    required String role,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/users',
      data: {
        'phone': _normalizePhone(phone),
        'name': name.trim(),
        'role': role,
      },
    );
    if (response.statusCode != 201 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return User.fromJson(response.data!);
  }

  @override
  Future<User> getUser(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/api/users/$id');
    if (response.statusCode != 200 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return User.fromJson(response.data!);
  }

  @override
  Future<User?> getUserByPhone(String phone) async {
    final normalized = _normalizePhone(phone);
    final response = await _client.get<Map<String, dynamic>>('/api/users/phone/$normalized');
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return User.fromJson(response.data!);
  }

  @override
  Future<User> updateUser(String id, {String? name, String? role}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (role != null) data['role'] = role;
    final response = await _client.patch<Map<String, dynamic>>('/api/users/$id', data: data.isEmpty ? null : data);
    if (response.statusCode != 200 || response.data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: _extractMessage(response),
      );
    }
    return User.fromJson(response.data!);
  }

  String _normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10 && digits.startsWith('7')) {
      return '7$digits';
    }
    if (digits.length == 11 && digits.startsWith('8')) {
      return '7${digits.substring(1)}';
    }
    return digits.startsWith('7') ? digits : '7$digits';
  }

  String _extractMessage(Response<dynamic> response) {
    final data = response.data;
    if (data is Map && data['message'] != null) {
      return data['message'] as String;
    }
    if (data is Map && data['error'] != null) {
      return data['error'] as String;
    }
    return data?.toString() ?? 'Ошибка запроса';
  }
}
