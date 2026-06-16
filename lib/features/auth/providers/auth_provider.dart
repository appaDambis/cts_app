import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/storage_service.dart';
import '../data/auth_repository.dart';

// ── Auth State ─────────────────────────────────────────────────────────

/// Sealed hierarchy for authentication states.
abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final String token;
  final String? userName;
  final String? userEmail;
  const AuthAuthenticated({required this.token, this.userName, this.userEmail});
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// ── Providers ──────────────────────────────────────────────────────────

/// Singleton storage service.
final storageServiceProvider = Provider<StorageService>((_) => StorageService());

/// Singleton Dio client – depends on storage service.
final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.read(storageServiceProvider);
  return DioClient(storage);
});

/// Auth repository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(dioClientProvider),
    ref.read(storageServiceProvider),
  );
});

/// Main auth state provider.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

// ── Auth Notifier ──────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AuthInitial());

  AuthRepository get _repo => _ref.read(authRepositoryProvider);
  StorageService get _storage => _ref.read(storageServiceProvider);

  /// Check persisted token on app start.
  Future<void> checkAuthStatus() async {
    try {
      final hasToken = await _repo.hasToken();
      if (hasToken) {
        final token = await _storage.getToken();
        final name = await _storage.getUserName();
        final email = await _storage.getUserEmail();
        state = AuthAuthenticated(token: token!, userName: name, userEmail: email);
      } else {
        state = const AuthUnauthenticated();
      }
    } catch (_) {
      state = const AuthUnauthenticated();
    }
  }

  /// Login with email and password.
  Future<void> login(String email, String password) async {
    state = const AuthLoading();
    try {
      final response = await _repo.login(email, password);
      final name = await _storage.getUserName();
      state = AuthAuthenticated(
        token: response.token,
        userName: name,
        userEmail: email,
      );
    } on ApiException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// Register a new account.
  Future<void> register(String name, String email, String password) async {
    state = const AuthLoading();
    try {
      final response = await _repo.register(name, email, password);
      state = AuthAuthenticated(
        token: response.token,
        userName: name,
        userEmail: email,
      );
    } on ApiException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// Clear session and go to unauthenticated state.
  Future<void> logout() async {
    await _repo.logout();
    state = const AuthUnauthenticated();
  }
}
