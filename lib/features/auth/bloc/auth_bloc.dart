import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';

enum AuthStatus { initial, submitting, authenticated, unauthenticated, failure }

class AuthState {
  const AuthState({this.status = AuthStatus.initial, this.errorMessage});

  final AuthStatus status;
  final String? errorMessage;
}

sealed class AuthEvent {}

class AuthSignInRequested extends AuthEvent {
  AuthSignInRequested({required this.email, required this.password});

  final String email;
  final String password;
}

class AuthLogoutRequested extends AuthEvent {}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthLogoutRequested>((event, emit) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    });
  }

  final AuthRepository _repository;

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      await _repository.signIn(email: event.email, password: event.password);
      emit(const AuthState(status: AuthStatus.authenticated));
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, errorMessage: error.toString()),
      );
    }
  }
}
