import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../models/user_profile.dart';
import '../../../repositories/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.error,
    this.loading = false,
  });

  final AuthStatus status;
  final UserProfile? user;
  final String? error;
  final bool loading;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    String? error,
    bool? loading,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: clearError ? null : (error ?? this.error),
      loading: loading ?? this.loading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState()) {
    bootstrap();
  }

  final Ref _ref;

  Future<void> bootstrap() async {
    final repo = _ref.read(authRepositoryProvider);
    final ok = await repo.isLoggedIn();
    state = AuthState(
      status: ok ? AuthStatus.authenticated : AuthStatus.unauthenticated,
      user: repo.currentUser(),
    );
  }

  Future<bool> login(String email, String password, {bool remember = false}) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final user = await _ref.read(authRepositoryProvider).login(
            email,
            password,
            remember: remember,
          );
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        loading: false,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.message,
        status: AuthStatus.unauthenticated,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'Login failed',
        status: AuthStatus.unauthenticated,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

final onboardedProvider = StateProvider<bool>((ref) {
  return ref.watch(storageServiceProvider).onboarded;
});
