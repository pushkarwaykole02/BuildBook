import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

enum AuthStatus { initializing, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isSubmitting = false,
    this.errorCode,
    this.errorMessage,
  });

  final AuthStatus status;
  final UserModel? user;
  final bool isSubmitting;
  final String? errorCode;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isSubmitting,
    String? errorCode,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<int>(unauthorizedEventProvider, (prev, next) {
      if (prev != null && next != prev) {
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          errorCode: 'TOKEN_EXPIRED',
        );
      }
    });

    Future.microtask(_restoreSession);
    return const AuthState(status: AuthStatus.initializing);
  }

  Future<void> _restoreSession() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.readToken();
    if (token == null || token.isEmpty) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await ref.read(authRepositoryProvider).getMe();
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await storage.deleteToken();
        state = const AuthState(status: AuthStatus.unauthenticated);
      } else {
        // Transient/offline startup: keep user signed in if token is stored
        state = const AuthState(status: AuthStatus.authenticated);
      }
    } catch (_) {
      state = const AuthState(status: AuthStatus.authenticated);
    }
  }

  Future<bool> login({required String identifier, required String pin}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .login(identifier: identifier, pin: pin);
      final storage = ref.read(tokenStorageProvider);
      await storage.writeToken(result.token);
      state = AuthState(status: AuthStatus.authenticated, user: result.user);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorCode: e.code,
        errorMessage: e.message,
      );
      return false;
    }
  }

  Future<void> logout() async {
    final storage = ref.read(tokenStorageProvider);
    await storage.deleteToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
