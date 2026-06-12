import 'dart:async';
import 'package:task/core/imports/imports.dart';
import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/auth/domain/repositories/auth_repository.dart';

abstract class SessionEvent extends Equatable {
  const SessionEvent();
  @override
  List<Object?> get props => [];
}

class SessionCheckRequested extends SessionEvent {
  const SessionCheckRequested();
}

class SessionUserChanged extends SessionEvent {
  final AppUser? user;
  const SessionUserChanged(this.user);
  @override
  List<Object?> get props => [user];
}

class SessionLogoutRequested extends SessionEvent {
  const SessionLogoutRequested();
}

enum SessionStatus { unknown, authenticated, unauthenticated }

class SessionState extends Equatable {
  final SessionStatus status;
  final AppUser? user;

  const SessionState({
    this.status = SessionStatus.unknown,
    this.user,
  });

  const SessionState.unknown() : this();
  const SessionState.authenticated(AppUser user)
      : this(status: SessionStatus.authenticated, user: user);
  const SessionState.unauthenticated()
      : this(status: SessionStatus.unauthenticated);

  @override
  List<Object?> get props => [status, user];
}

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final AuthRepository _repository;
  StreamSubscription<AppUser?>? _authSub;

  SessionBloc({required AuthRepository repository})
      : _repository = repository,
        super(const SessionState.unknown()) {
    on<SessionCheckRequested>(_onCheckRequested);
    on<SessionUserChanged>(_onUserChanged);
    on<SessionLogoutRequested>(_onLogoutRequested);

    add(const SessionCheckRequested());
  }

  Future<void> _onCheckRequested(
    SessionCheckRequested event,
    Emitter<SessionState> emit,
  ) async {
    final sessionResult = await _repository.getSession();
    final session = sessionResult.getOrElse((_) => null);

    if (session != null && session.isExpired(DateTime.now())) {
      final refreshResult =
          await _repository.refreshSession(refreshToken: session.refreshToken);
      await refreshResult.fold(
        (failure) async {
          emit(const SessionState.unauthenticated());
        },
        (newSession) async {
          final userResult = await _repository.checkAuthState();
          userResult.fold(
            (_) => emit(const SessionState.unauthenticated()),
            (user) {
              if (user != null) {
                emit(SessionState.authenticated(user));
              } else {
                emit(const SessionState.unauthenticated());
              }
            },
          );
        },
      );
      await _subscribeToAuthChanges();
      return;
    }

    final result = await _repository.checkAuthState();
    result.fold(
      (_) => emit(const SessionState.unauthenticated()),
      (user) {
        if (user != null) {
          emit(SessionState.authenticated(user));
        } else {
          emit(const SessionState.unauthenticated());
        }
      },
    );

    await _subscribeToAuthChanges();
  }

  Future<void> _subscribeToAuthChanges() async {
    await _authSub?.cancel();
    _authSub = _repository.onAuthStateChanged.listen((user) {
      add(SessionUserChanged(user));
    });
  }

  void _onUserChanged(
    SessionUserChanged event,
    Emitter<SessionState> emit,
  ) {
    if (event.user != null) {
      emit(SessionState.authenticated(event.user!));
    } else {
      emit(const SessionState.unauthenticated());
    }
  }

  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    await _repository.logout();
    emit(const SessionState.unauthenticated());
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
