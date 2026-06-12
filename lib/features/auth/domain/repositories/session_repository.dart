import 'package:task/core/utils/utils.dart';
import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/auth/domain/entities/session.dart';

abstract class SessionRepository {
  Stream<AppUser?> get onAuthStateChanged;

  FutureEither<AppUser> login({
    required String email,
    required String password,
  });

  FutureEither<void> logout();

  FutureEither<AppUser?> checkAuthState();

  FutureEither<AppSession?> getSession();

  FutureEither<AppSession> refreshSession({required String refreshToken});
}
