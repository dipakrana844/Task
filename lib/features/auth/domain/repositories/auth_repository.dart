import 'package:task/core/utils/utils.dart';
import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/auth/domain/entities/session.dart';
import 'package:task/features/auth/domain/repositories/session_repository.dart';

abstract class AuthRepository implements SessionRepository {
  @override
  Stream<AppUser?> get onAuthStateChanged;

  @override
  FutureEither<AppUser> login({
    required String email,
    required String password,
  });

  @override
  FutureEither<void> logout();

  @override
  FutureEither<AppUser?> checkAuthState();

  @override
  FutureEither<AppSession?> getSession();

  @override
  FutureEither<AppSession> refreshSession({required String refreshToken});
}
