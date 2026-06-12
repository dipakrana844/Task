import 'dart:async';
import '../utils/utils.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Map<String, dynamic>? _currentUser;
  final StreamController<Map<String, dynamic>?> _authStateController =
      StreamController<Map<String, dynamic>?>.broadcast();

  Stream<Map<String, dynamic>?> get authStateChanges =>
      _authStateController.stream;

  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    return runTask(() async {
      await Future<void>.delayed(const Duration(seconds: 2));

      if (email.contains('error')) {
        throw Exception('Mock authentication error');
      }

      _currentUser = {
        'user': {
          'id': 'demo_user_123',
          'email': email,
          'name': 'Maya',
          'firstName': 'Maya',
          'region': 'Region A',
          'phone': '+10000000000',
        },
        'session': {
          'accessToken': 'fake_access_token',
          'refreshToken': 'fake_refresh_token',
          'expiresAt':
              DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
        }
      };
      _authStateController.add(_currentUser);
      return _currentUser;
    }, requiresNetwork: true);
  }

  FutureEither<Map<String, dynamic>> refreshSession({
    required String refreshToken,
  }) async {
    return runTask(() async {
      await Future<void>.delayed(const Duration(milliseconds: 800));

      if (refreshToken.contains('error')) {
        throw Exception('Mock token refresh failure');
      }

      final refreshedSession = {
        'accessToken':
            'refreshed_access_token_${DateTime.now().millisecondsSinceEpoch}',
        'refreshToken': refreshToken,
        'expiresAt':
            DateTime.now().add(const Duration(minutes: 2)).toIso8601String(),
      };
      return refreshedSession;
    }, requiresNetwork: true);
  }

  FutureEither<void> logout() async {
    return runTask(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      _currentUser = null;
      _authStateController.add(null);
    });
  }

  FutureEither<Map<String, dynamic>?> getCurrentUser() async {
    return runTask(() async {
      return _currentUser;
    });
  }

  void restoreSession(Map<String, dynamic> userData) {
    _currentUser = userData;
    _authStateController.add(_currentUser);
  }

  void dispose() {
    _authStateController.close();
  }
}
