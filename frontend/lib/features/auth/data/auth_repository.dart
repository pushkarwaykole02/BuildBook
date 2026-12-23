import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});

class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<({String token, UserModel user})> login({
    required String identifier,
    required String pin,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'identifier': identifier.trim(), 'pin': pin.trim()},
      );
      final data = response.data!;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      return (token: token, user: user);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      return UserModel.fromJson(response.data!['user'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/auth/change-pin',
        data: {'currentPin': currentPin.trim(), 'newPin': newPin.trim()},
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
