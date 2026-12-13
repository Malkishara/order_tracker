import 'package:flutter_test/flutter_test.dart';
import 'package:order_tracker/features/auth/bloc/auth_bloc.dart';
import 'package:order_tracker/features/auth/data/auth_repository.dart';

void main() {
  test(
    'login emits authenticated after repository accepts credentials',
    () async {
      final bloc = AuthBloc(_FakeAuthRepository());
      bloc.add(
        AuthSignInRequested(email: 'merchant@demo.com', password: 'Demo@1234'),
      );

      final state = await bloc.stream.firstWhere(
        (state) => state.status == AuthStatus.authenticated,
      );

      expect(state.status, AuthStatus.authenticated);
      await bloc.close();
    },
  );

  test('login emits an error state when credentials are rejected', () async {
    final bloc = AuthBloc(_FakeAuthRepository(rejectLogin: true));
    bloc.add(AuthSignInRequested(email: 'merchant@demo.com', password: 'bad'));

    final state = await bloc.stream.firstWhere(
      (state) => state.status == AuthStatus.failure,
    );

    expect(state.errorMessage, 'Invalid credentials');
    await bloc.close();
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.rejectLogin = false});

  final bool rejectLogin;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (rejectLogin) throw const AuthException('Invalid credentials');
  }
}
