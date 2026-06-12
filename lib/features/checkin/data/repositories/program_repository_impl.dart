import 'package:task/core/imports/packages_imports.dart';
import 'package:task/core/utils/utils.dart';
import 'package:task/features/observability/domain/observability_service.dart';
import '../../domain/entities/program_info.dart';
import '../../domain/entities/checkin_history_item.dart';
import '../../domain/entities/checkin_submission.dart';
import '../../domain/repositories/program_repository.dart';
import '../models/mock_api_client.dart';

class ProgramRepositoryImpl implements ProgramRepository {
  final MockApiClient _apiClient;
  final ObservabilityService _observability;

  ProgramInfo _activeProgram = ProgramInfo.fromMap(const {
    'id': 'program_001',
    'name': '12 Week Coaching Program',
    'currentWeek': 8,
    'nextCheckinDue': '2026-06-11',
    'taskStatus': 'pending',
  });

  final List<CheckInHistoryItem> _history = [
    CheckInHistoryItem.fromMap(const {
      'id': 'c5',
      'date': '2026-06-08',
      'progressValue': null,
      'adherence': 'missed',
      'wellbeing': 'okay',
    }),
    CheckInHistoryItem.fromMap(const {
      'id': 'c4',
      'date': '2026-06-01',
      'progressValue': 82,
      'adherence': 'partial',
      'wellbeing': 'needs_support',
    }),
    CheckInHistoryItem.fromMap(const {
      'id': 'c1',
      'date': '2026-05-11',
      'progressValue': 84,
      'adherence': 'completed',
      'wellbeing': 'good',
    }),
    CheckInHistoryItem.fromMap(const {
      'id': 'c2',
      'date': '2026-05-18',
      'progressValue': 83.2,
      'adherence': 'partial',
      'wellbeing': 'okay',
    }),
    CheckInHistoryItem.fromMap(const {
      'id': 'c3',
      'date': '2026-05-25',
      'progressValue': '82,7',
      'adherence': 'completed',
      'wellbeing': 'good',
    }),
  ];

  DateTime _lastUpdatedTime = DateTime.fromMillisecondsSinceEpoch(0);

  final VoidCallback? onUnauthorized;

  ProgramRepositoryImpl({
    required MockApiClient apiClient,
    required ObservabilityService observability,
    this.onUnauthorized,
  })  : _apiClient = apiClient,
        _observability = observability;

  @override
  FutureEither<ProgramInfo> getActiveProgram() async {
    final traceId = 'trace-${DateTime.now().millisecondsSinceEpoch}';
    final spanId = 'span-${DateTime.now().millisecondsSinceEpoch}';
    _observability.startSpan(
      'dashboard.load',
      traceId: traceId,
      spanId: spanId,
      attributes: {'action': 'get_active_program'},
    );

    final result = await _apiClient.request<ProgramInfo>(
      parser: ProgramInfo.fromMap,
      rawSuccessData: _activeProgram.toMap(),
    );

    return result.fold(
      (failure) {
        _observability.endSpan(
          spanId,
          status: 'error',
          errorMessage: failure.message,
        );
        _observability
            .logEvent('dashboard_load_failed', level: 'error', attributes: {
          'error_code': (failure as ApiFailure).errorCode,
          'status_class': failure.statusCode?.toString() ?? 'unknown',
        });
        if (failure.statusCode == 401) {
          onUnauthorized?.call();
        }
        return left<Failure, ProgramInfo>(failure);
      },
      (program) {
        _observability.endSpan(spanId, status: 'ok');
        _observability.logEvent('dashboard_loaded', attributes: {
          'success': true,
          'program_id': program.id,
        });
        return right<Failure, ProgramInfo>(program);
      },
    );
  }

  @override
  FutureEither<List<CheckInHistoryItem>> getHistory() async {
    final traceId = 'trace-${DateTime.now().millisecondsSinceEpoch}';
    final spanId = 'span-${DateTime.now().millisecondsSinceEpoch}';
    _observability.startSpan(
      'history.refresh',
      traceId: traceId,
      spanId: spanId,
      attributes: {'action': 'get_history'},
    );

    final rawHistory = _history.map((e) => e.toMap()).toList();
    final result = await _apiClient.request<List<CheckInHistoryItem>>(
      parser: (data) {
        final list = data['items'] as List;
        return list
            .map((item) =>
                CheckInHistoryItem.fromMap(item as Map<String, dynamic>))
            .toList();
      },
      rawSuccessData: {'items': rawHistory},
    );

    return result.fold(
      (failure) {
        _observability.endSpan(
          spanId,
          status: 'error',
          errorMessage: failure.message,
        );
        if ((failure as ApiFailure).statusCode == 401) {
          onUnauthorized?.call();
        }
        return left<Failure, List<CheckInHistoryItem>>(failure);
      },
      (historyList) {
        _observability.endSpan(spanId, status: 'ok');
        return right<Failure, List<CheckInHistoryItem>>(historyList);
      },
    );
  }

  @override
  FutureEither<void> submitCheckIn(CheckInSubmission submission) async {
    final traceId = submission.correlationId;
    final submitSpanId = 'submit-${DateTime.now().millisecondsSinceEpoch}';
    final repoSpanId = 'repo-${DateTime.now().millisecondsSinceEpoch}';

    _observability.incrementMetric('checkin.submit_attempts');
    _observability.logEvent('checkin_submit_attempted', attributes: {
      'correlation_id': submission.correlationId,
      'wellbeing_level': submission.wellbeing.toMapValue(),
      'adherence': submission.adherence.toMapValue(),
    });

    _observability.startSpan(
      'checkin.submit',
      traceId: traceId,
      spanId: submitSpanId,
    );

    _observability.startSpan(
      'repository.submit_checkin',
      traceId: traceId,
      spanId: repoSpanId,
      parentId: submitSpanId,
    );

    final startTime = DateTime.now();

    final result = await _apiClient.request<void>(
      parser: (_) {},
      rawSuccessData: {},
    );

    final endTime = DateTime.now();
    final durationMs = endTime.difference(startTime).inMilliseconds.toDouble();
    _observability.setMetric('checkin.submit_duration_ms', durationMs);

    return result.fold(
      (failure) {
        _observability.incrementMetric('checkin.submit_failures');
        _observability.endSpan(repoSpanId,
            status: 'error', errorMessage: failure.message);
        _observability.endSpan(submitSpanId,
            status: 'error', errorMessage: failure.message);
        _observability.logEvent('checkin_failed', level: 'error', attributes: {
          'correlation_id': submission.correlationId,
          'error_code': (failure as ApiFailure).errorCode,
          'status_class': failure.statusCode?.toString() ?? 'unknown',
        });

        if (failure.statusCode == 401) {
          onUnauthorized?.call();
        }
        return left<Failure, void>(failure);
      },
      (_) {
        if (submission.timestamp.isAfter(_lastUpdatedTime)) {
          _lastUpdatedTime = submission.timestamp;

          final newItem = CheckInHistoryItem(
            id: submission.correlationId,
            date: submission.timestamp,
            progressValue: submission.progressValue,
            adherence: submission.adherence,
            wellbeing: submission.wellbeing,
            note: submission.note,
          );
          _history.insert(0, newItem);

          _activeProgram = _activeProgram.copyWith(
            taskStatus: 'completed',
          );
        }

        _observability.endSpan(repoSpanId, status: 'ok');
        _observability.endSpan(submitSpanId, status: 'ok');
        _observability.logEvent('checkin_submitted', attributes: {
          'correlation_id': submission.correlationId,
          'success': true,
        });
        return right<Failure, void>(null);
      },
    );
  }
}
