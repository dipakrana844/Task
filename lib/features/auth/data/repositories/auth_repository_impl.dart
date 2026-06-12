import 'dart:convert';
import 'package:task/core/imports/core_imports.dart';

import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/auth/domain/entities/session.dart';
import 'package:task/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService = AuthService.instance;
  final SecureStore _secureStore;

  AuthRepositoryImpl({required SecureStore secureStore})
      : _secureStore = secureStore;

  @override
  Stream<AppUser?> get onAuthStateChanged {
    return _authService.authStateChanges.map((userData) {
      if (userData == null) return null;
      final data = userData['user'] ?? userData;
      return AppUser(
        id: data['id']?.toString() ?? '',
        email: data['email'] ?? '',
        name: data['name'],
        firstName: data['firstName'],
        region: data['region'],
        photoUrl: data['photoUrl'],
        phone: data['phone'],
      );
    });
  }

  @override
  FutureEither<AppUser> login({
    required String email,
    required String password,
  }) async {
    final result = await _authService.login(email: email, password: password);

    return result.fold(
      (failure) async => left(failure),
      (userData) async {
        if (userData == null) {
          return left(
              const ServerFailure('Login failed: User record not found'));
        }

        final data = userData['user'] ?? userData;
        final user = AppUser(
          id: data['id'].toString(),
          email: data['email'] ?? email,
          name: data['name'],
          firstName: data['firstName'],
          region: data['region'],
          phone: data['phone'],
        );

        final sessionData = userData['session'];
        final session =
            sessionData != null ? AppSession.fromMap(sessionData) : null;

        final jsonStr = jsonEncode({
          'user': {
            'id': user.id,
            'email': user.email,
            'name': user.name,
            'firstName': user.firstName,
            'region': user.region,
            'phone': user.phone,
          },
          'session': session?.toMap(),
        });

        final writeResult = await _secureStore.write('session_token', jsonStr);
        return writeResult.fold(
          (failure) => left(failure),
          (_) => right(user),
        );
      },
    );
  }

  @override
  FutureEither<void> logout() async {
    final result = await _authService.logout();
    return result.fold(
      (failure) async => left(failure),
      (_) async {
        final deleteResult = await _secureStore.delete('session_token');
        return deleteResult.fold(
          (failure) => left(failure),
          (_) => right(null),
        );
      },
    );
  }

  @override
  FutureEither<AppUser?> checkAuthState() async {
    final storeResult = await _secureStore.read('session_token');
    return storeResult.fold(
      (failure) async => left(failure),
      (jsonStr) async {
        if (jsonStr == null) {
          return right(null);
        }
        try {
          final data = jsonDecode(jsonStr) as Map<String, dynamic>;
          final userData = data['user'] as Map<String, dynamic>;
          final user = AppUser(
            id: userData['id'] ?? '',
            email: userData['email'] ?? '',
            name: userData['name'],
            firstName: userData['firstName'],
            region: userData['region'],
            photoUrl: userData['photoUrl'],
            phone: userData['phone'],
          );

          // Sync with memory-based AuthService
          _authService.restoreSession(data);

          return right(user);
        } catch (e) {
          return left(ServerFailure('Failed to parse saved user: $e'));
        }
      },
    );
  }

  @override
  FutureEither<AppSession?> getSession() async {
    final storeResult = await _secureStore.read('session_token');
    return storeResult.fold(
      (failure) async => left(failure),
      (jsonStr) async {
        if (jsonStr == null) {
          return right(null);
        }
        try {
          final data = jsonDecode(jsonStr) as Map<String, dynamic>;
          final sessionData = data['session'];
          if (sessionData == null) {
            return right(null);
          }
          return right(AppSession.fromMap(sessionData));
        } catch (e) {
          return left(ServerFailure('Failed to parse saved session: $e'));
        }
      },
    );
  }

  @override
  FutureEither<AppSession> refreshSession(
      {required String refreshToken}) async {
    final result =
        await _authService.refreshSession(refreshToken: refreshToken);

    return result.fold(
      (failure) async {
        // Automatically logout on refresh failure
        await logout();
        return left(failure);
      },
      (newSessionData) async {
        final newSession = AppSession.fromMap(newSessionData);

        // Update the stored session payload
        final storeResult = await _secureStore.read('session_token');
        return storeResult.fold(
          (failure) => left(failure),
          (jsonStr) async {
            if (jsonStr == null) {
              return left(const ServerFailure('No session found to refresh'));
            }
            try {
              final data = jsonDecode(jsonStr) as Map<String, dynamic>;
              data['session'] = newSession.toMap();

              final writeResult =
                  await _secureStore.write('session_token', jsonEncode(data));
              return writeResult.fold(
                (failure) => left(failure),
                (_) {
                  // Sync memory-based AuthService
                  _authService.restoreSession(data);
                  return right(newSession);
                },
              );
            } catch (e) {
              return left(ServerFailure(
                  'Failed to parse saved session for update: $e'));
            }
          },
        );
      },
    );
  }
}
