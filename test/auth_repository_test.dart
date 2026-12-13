import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/auth/data/auth_repository.dart';

void main() {
  group('DioAuthRepository', () {
    test('accepts only the demo credentials when API_URL is empty', () async {
      final repository = DioAuthRepository(apiUrl: '');

      await repository.signIn(
        email: 'merchant@demo.com',
        password: 'Demo@1234',
      );
      await expectLater(
        repository.signIn(email: 'merchant@demo.com', password: 'wrong'),
        throwsA(isA<AuthException>()),
      );
    });

    test('posts credentials to the configured login endpoint', () async {
      final dio = Dio();
      RequestOptions? request;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response<void>(requestOptions: options, statusCode: 200),
            );
          },
        ),
      );
      final repository = DioAuthRepository(
        dio: dio,
        apiUrl: 'https://merchant.example/api/',
      );

      await repository.signIn(
        email: 'merchant@example.com',
        password: 'secret',
      );

      expect(request?.uri.toString(), 'https://merchant.example/api/login');
      expect(request?.data, {
        'email': 'merchant@example.com',
        'password': 'secret',
      });
    });

    test('returns API authentication errors to the caller', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 401,
                  data: {'message': 'Invalid credentials'},
                ),
              ),
            );
          },
        ),
      );
      final repository = DioAuthRepository(
        dio: dio,
        apiUrl: 'https://merchant.example',
      );

      await expectLater(
        repository.signIn(email: 'user@example.com', password: 'wrong'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    });
  });
}
