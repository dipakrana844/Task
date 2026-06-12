import 'package:flutter_test/flutter_test.dart';
import 'package:task/features/checkin/domain/entities/checkin_enums.dart';
import 'package:task/features/checkin/domain/entities/checkin_submission.dart';
import 'package:task/features/checkin/data/repositories/program_repository_impl.dart';
import 'package:task/features/checkin/data/models/mock_api_client.dart';
import 'package:task/features/observability/domain/observability_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:task/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:task/core/services/secure_store.dart';
import 'package:task/core/services/auth_service.dart';
import 'package:task/core/utils/utils.dart';
import 'package:fpdart/fpdart.dart';
import 'package:task/features/auth/domain/entities/session.dart';
import 'checkin_bloc_test.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
  });

  group('Locale and Formatting Tests', () {
    test('Date formats appropriately for locale', () {
      final date = DateTime(2026, 6, 10);
      final formattedEn = DateFormat.yMMMMd('en').format(date);
      final formattedDe = DateFormat.yMMMMd('de').format(date);

      expect(formattedEn, contains('June'));
      expect(formattedDe, contains('Juni'));
    });
  });

  group('Observability Lifecycle & Privacy Tests', () {
    test('Successful submit span lifecycle and redaction privacy check',
        () async {
      final clock = FakeClock();
      final obs = ObservabilityService(clock: clock);
      final client = MockApiClient();
      final repo = ProgramRepositoryImpl(apiClient: client, observability: obs);

      final submission = CheckInSubmission(
        correlationId: 'test-correlation-123',
        progressValue: 80.4,
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
        note: 'This is a private note with user@example.com email.',
        timestamp: DateTime(2026, 6, 10),
      );

      // Perform submit
      await repo.submitCheckIn(submission);

      // Verify Spans exist
      final spans = obs.spans;
      expect(spans, isNotEmpty);

      final submitSpan = spans.firstWhere((s) => s.name == 'checkin.submit');
      expect(submitSpan.status, 'ok');
      expect(submitSpan.traceId, 'test-correlation-123');

      final repoSpan =
          spans.firstWhere((s) => s.name == 'repository.submit_checkin');
      expect(repoSpan.parentId, submitSpan.spanId);

      // Privacy Check: Ensure no email, raw progress value, or private note exists in the attributes
      for (final span in spans) {
        expect(span.errorMessage, isNot(contains('user@example.com')));
        for (final val in span.attributes.values) {
          expect(val.toString(), isNot(contains('user@example.com')));
          expect(val.toString(), isNot(contains('80.4')));
        }
      }

      // Check log events
      for (final log in obs.logs) {
        for (final val in log.attributes.values) {
          expect(val.toString(), isNot(contains('user@example.com')));
          expect(val.toString(), isNot(contains('80.4')));
        }
      }
    });

    test(
        'Failed submit contains matching correlation ID in all telemetry elements',
        () async {
      final clock = FakeClock();
      final obs = ObservabilityService(clock: clock);
      final client = MockApiClient()
        ..currentScenario = MockNetworkScenario.offline;
      final repo = ProgramRepositoryImpl(apiClient: client, observability: obs);

      const correlationId = 'fail-correlation-id';
      final submission = CheckInSubmission(
        correlationId: correlationId,
        progressValue: 80.4,
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
        note: 'Note',
        timestamp: DateTime(2026, 6, 10),
      );

      obs.addBreadcrumb('Check-in failed breadcrumb for $correlationId');

      await repo.submitCheckIn(submission);

      // 1. Breadcrumb contains redacted ID
      expect(obs.breadcrumbs.first.message, isNot(contains(correlationId)));

      // 2. Metrics check
      expect(obs.metrics['checkin.submit_attempts'], 1.0);
      expect(obs.metrics['checkin.submit_failures'], 1.0);

      // 3. Spans contain correlation ID as trace ID
      final failSpan = obs.spans.firstWhere((s) => s.name == 'checkin.submit');
      expect(failSpan.traceId, correlationId);
      expect(failSpan.status, 'error');

      // 4. Log event contains correlation ID
      final failLog =
          obs.logs.firstWhere((l) => l.eventName == 'checkin_failed');
      expect(failLog.attributes['correlation_id'], correlationId);
    });

    test(
        'Error boundary: expected failure records event but does not crash or report exception',
        () async {
      final clock = FakeClock();
      final obs = ObservabilityService(clock: clock);
      final client = MockApiClient()
        ..currentScenario = MockNetworkScenario.offline;

      final repo = ProgramRepositoryImpl(apiClient: client, observability: obs);

      final result = await repo.getActiveProgram();

      expect(result.isLeft(), isTrue);
      // Expected failure should NOT call reportException
      expect(obs.reportedErrors, isEmpty);
      expect(
          obs.logs.any((l) => l.eventName == 'dashboard_load_failed'), isTrue);
    });
  });

  group('Session Persistence Tests', () {
    late FakeSecureStore secureStore;
    late AuthRepositoryImpl repo;

    setUp(() async {
      secureStore = FakeSecureStore();
      repo = AuthRepositoryImpl(secureStore: secureStore);
      await AuthService.instance.logout();
    });

    test(
        'AuthRepositoryImpl persists session on login and restores it on checkAuthState',
        () async {
      // Verify initial state is unauthenticated / null
      final initialResult = await repo.checkAuthState();
      expect(initialResult.getOrElse((_) => throw Exception('Left')), isNull);

      // Perform login
      final loginResult =
          await repo.login(email: 'test@example.com', password: 'password');
      expect(loginResult.isRight(), isTrue);
      final loggedInUser =
          loginResult.getOrElse((_) => throw Exception('Left'));
      expect(loggedInUser.email, 'test@example.com');
      expect(loggedInUser.phone, '+10000000000');

      // Verify session was saved to secure store
      final isSaved = await secureStore.containsKey('session_token');
      expect(isSaved.getOrElse((_) => false), isTrue);

      // Clear the in-memory AuthService state to simulate app restart
      await AuthService.instance.logout();

      // Verify in-memory state is cleared
      final currentUserResult = await AuthService.instance.getCurrentUser();
      expect(currentUserResult.getOrElse((_) => {}), isNull);

      // Now checkAuthState to see if it restores the session from SecureStore
      final restoredResult = await repo.checkAuthState();
      expect(restoredResult.isRight(), isTrue);
      final restoredUser =
          restoredResult.getOrElse((_) => throw Exception('Left'));
      expect(restoredUser, isNotNull);
      expect(restoredUser!.email, 'test@example.com');

      // Verify that AuthService state is also restored in memory
      final syncUserResult = await AuthService.instance.getCurrentUser();
      expect(syncUserResult.getOrElse((_) => null), isNotNull);
      final syncData = syncUserResult.getOrElse((_) => null)!;
      final syncUserData = syncData['user'] ?? syncData;
      expect(syncUserData['email'], 'test@example.com');

      // Logout should clear secure store
      await repo.logout();
      final hasTokenAfterLogout =
          await secureStore.containsKey('session_token');
      expect(hasTokenAfterLogout.getOrElse((_) => true), isFalse);
    });

    test('AppSession isExpired checks expiration times correctly', () {
      final now = DateTime.now();
      final expiredSession = AppSession(
        accessToken: 'expired',
        refreshToken: 'refresh',
        expiresAt: now.subtract(const Duration(minutes: 5)),
      );
      final validSession = AppSession(
        accessToken: 'valid',
        refreshToken: 'refresh',
        expiresAt: now.add(const Duration(minutes: 5)),
      );

      expect(expiredSession.isExpired(now), isTrue);
      expect(validSession.isExpired(now), isFalse);
    });

    test('AuthRepositoryImpl refreshSession updates tokens on success',
        () async {
      // Login to establish a session
      await repo.login(email: 'test@example.com', password: 'password');

      // Refresh session
      final refreshResult =
          await repo.refreshSession(refreshToken: 'fake_refresh_token');
      expect(refreshResult.isRight(), isTrue);

      final newSession =
          refreshResult.getOrElse((_) => throw Exception('Left'));
      expect(newSession.accessToken, startsWith('refreshed_access_token'));

      // Check that the new session is written back to secure store
      final getSessionResult = await repo.getSession();
      expect(getSessionResult.isRight(), isTrue);
      expect(getSessionResult.getOrElse((_) => null)?.accessToken,
          newSession.accessToken);
    });

    test(
        'AuthRepositoryImpl refreshSession failure clears storage and returns failure',
        () async {
      // Login to establish a session
      await repo.login(email: 'test@example.com', password: 'password');

      // Trigger refresh failure by passing 'error' in token
      final refreshResult =
          await repo.refreshSession(refreshToken: 'fake_refresh_token_error');
      expect(refreshResult.isLeft(), isTrue);

      // Verify session was cleared from secure store
      final getSessionResult = await repo.getSession();
      expect(getSessionResult.getOrElse((_) => null), isNull);
    });
  });
}

class FakeSecureStore implements SecureStore {
  final Map<String, String> _data = {};

  @override
  FutureEither<void> write(String key, String value) async {
    _data[key] = value;
    return right(null);
  }

  @override
  FutureEither<String?> read(String key) async {
    return right(_data[key]);
  }

  @override
  FutureEither<void> delete(String key) async {
    _data.remove(key);
    return right(null);
  }

  @override
  FutureEither<void> deleteAll() async {
    _data.clear();
    return right(null);
  }

  @override
  FutureEither<bool> containsKey(String key) async {
    return right(_data.containsKey(key));
  }
}
