import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_user.dart';

class AuthRepository {
  AuthRepository(this._dio, this._tokenStorage);

  // ignore: unused_field
  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<AuthUser?> restoreSession() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      // TODO: Replace with live /me endpoint
      // final response = await _dio.get<Map<String, dynamic>>('/me');
      // return AuthUser.fromJson(response.data!);
      return const AuthUser(
        id: 'user_1',
        email: 'demo@example.com',
        name: 'Demo User',
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      // TODO: Replace with live /auth/login endpoint
      // final response = await _dio.post<Map<String, dynamic>>(
      //   '/auth/login',
      //   data: {'email': email, 'password': password},
      // );
      // final data = response.data!;
      // await _tokenStorage.saveToken(data['token'] as String);
      // return AuthUser.fromJson(data['user'] as Map<String, dynamic>);

      await Future<void>.delayed(const Duration(milliseconds: 600));

      if (password.length < 6) {
        throw const ApiException(
          message: 'Invalid email or password.',
          statusCode: 401,
        );
      }

      await _tokenStorage.saveToken('mock_access_token');

      final displayName = email.split('@').first;
      return AuthUser(
        id: 'user_1',
        email: email,
        name: displayName.isEmpty ? 'Demo User' : displayName,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() {
    return _tokenStorage.clearToken();
  }
}
