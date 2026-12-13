import 'package:dio/dio.dart';

abstract interface class AuthRepository {
  Future<void> signIn({required String email, required String password});
}

class DioAuthRepository implements AuthRepository {
  DioAuthRepository({
    Dio? dio,
    String apiUrl = const String.fromEnvironment('API_URL'),
  }) : _dio = dio ?? Dio(),
       _apiUrl = apiUrl.trim().replaceFirst(RegExp(r'/+$'), '');

  static const _demoEmail = 'merchant@demo.com';
  static const _demoPassword = 'Demo@1234';

  final Dio _dio;
  final String _apiUrl;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (_apiUrl.isEmpty) {
      if (email.trim().toLowerCase() == _demoEmail &&
          password == _demoPassword) {
        return;
      }
      throw const AuthException('Invalid email or password.');
    }

    try {
      await _dio.post<void>(
        '$_apiUrl/login',
        data: {'email': email.trim(), 'password': password},
      );
    } on DioException catch (error) {
      final responseData = error.response?.data;
      final message = responseData is Map<String, dynamic>
          ? responseData['message'] ?? responseData['error']
          : null;
      throw AuthException(
        message is String && message.isNotEmpty
            ? message
            : 'Unable to sign in. Check your credentials and try again.',
      );
    }
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
