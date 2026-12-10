import 'package:dio/dio.dart';
import '../core/api_exceptions.dart';
import 'auth_models.dart';

class AuthApi {
  final Dio dio;
  AuthApi(this.dio);
  Future<AuthResult> login(String username, String password) => guard(() async {
    final r = await dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    return AuthResult.fromJson(Map<String, dynamic>.from(r.data as Map));
  });
  Future<AuthResult> register(String name, String email, String password) =>
      guard(() async {
        final r = await dio.post(
          '/auth/register',
          data: {'name': name, 'email': email, 'password': password},
        );
        return AuthResult.fromJson(Map<String, dynamic>.from(r.data as Map));
      });
  Future<AppUser> me() => guard(() async {
    final r = await dio.get('/auth/me');
    return AppUser.fromJson(Map<String, dynamic>.from(r.data as Map));
  });
  Future<AuthResult> refresh(String token) => guard(() async {
    final r = await dio.post('/auth/refresh', data: {'refreshToken': token});
    return AuthResult.fromJson(Map<String, dynamic>.from(r.data as Map));
  });
}
