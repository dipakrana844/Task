import 'dart:collection';
import 'package:equatable/equatable.dart';
import 'package:task/features/observability/data/redactor_builder.dart';
import 'package:task/core/services/clock.dart';

class SafeLog extends Equatable {
  final String eventName;
  final String level;
  final DateTime timestamp;
  final Map<String, dynamic> attributes;

  const SafeLog({
    required this.eventName,
    required this.level,
    required this.timestamp,
    required this.attributes,
  });

  @override
  List<Object?> get props => [eventName, level, timestamp, attributes];
}

class SafeSpan extends Equatable {
  final String name;
  final String traceId;
  final String spanId;
  final String? parentId;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? duration;
  final String status; // 'unset', 'ok', 'error'
  final String? errorMessage;
  final Map<String, dynamic> attributes;

  const SafeSpan({
    required this.name,
    required this.traceId,
    required this.spanId,
    this.parentId,
    required this.startTime,
    this.endTime,
    this.duration,
    required this.status,
    this.errorMessage,
    required this.attributes,
  });

  SafeSpan copyWith({
    DateTime? endTime,
    Duration? duration,
    String? status,
    String? errorMessage,
    Map<String, dynamic>? attributes,
  }) {
    return SafeSpan(
      name: name,
      traceId: traceId,
      spanId: spanId,
      parentId: parentId,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      attributes: attributes ?? this.attributes,
    );
  }

  @override
  List<Object?> get props => [
        name,
        traceId,
        spanId,
        parentId,
        startTime,
        endTime,
        duration,
        status,
        errorMessage,
        attributes
      ];
}

class SafeBreadcrumb extends Equatable {
  final String message;
  final DateTime timestamp;
  final String category;

  const SafeBreadcrumb({
    required this.message,
    required this.timestamp,
    required this.category,
  });

  @override
  List<Object?> get props => [message, timestamp, category];
}

class ObservabilityService {
  final Clock _clock;

  // Storage for in-memory records
  final List<SafeLog> _logs = [];
  final List<SafeSpan> _spans = [];
  final Queue<SafeBreadcrumb> _breadcrumbs = Queue<SafeBreadcrumb>();
  final Map<String, double> _metrics = {};
  final List<Map<String, dynamic>> _reportedErrors = [];

  static const int _maxBreadcrumbs = 20;

  ObservabilityService({Clock clock = const SystemClock()}) : _clock = clock;

  List<SafeLog> get logs => List.unmodifiable(_logs);
  List<SafeSpan> get spans => List.unmodifiable(_spans);
  List<SafeBreadcrumb> get breadcrumbs => List.unmodifiable(_breadcrumbs);
  Map<String, double> get metrics => Map.unmodifiable(_metrics);
  List<Map<String, dynamic>> get reportedErrors =>
      List.unmodifiable(_reportedErrors);

  void clearAll() {
    _logs.clear();
    _spans.clear();
    _breadcrumbs.clear();
    _metrics.clear();
    _reportedErrors.clear();
  }

  // Correlation/Request ID helpers can be generated outside or inside.

  /// Log structured event
  void logEvent(String eventName,
      {String level = 'info', Map<String, dynamic>? attributes}) {
    final redactedAttrs = RedactorBuilder.redactMap(attributes ?? {});
    final log = SafeLog(
      eventName: eventName,
      level: level,
      timestamp: _clock.now(),
      attributes: redactedAttrs,
    );
    _logs.add(log);
  }

  /// Start a Span
  SafeSpan startSpan(
    String name, {
    required String traceId,
    required String spanId,
    String? parentId,
    Map<String, dynamic>? attributes,
  }) {
    final redactedAttrs = RedactorBuilder.redactMap(attributes ?? {});
    final span = SafeSpan(
      name: name,
      traceId: traceId,
      spanId: spanId,
      parentId: parentId,
      startTime: _clock.now(),
      status: 'unset',
      attributes: redactedAttrs,
    );
    _spans.add(span);
    return span;
  }

  /// Complete a Span
  void endSpan(
    String spanId, {
    String status = 'ok',
    String? errorMessage,
    Map<String, dynamic>? additionalAttributes,
  }) {
    final index = _spans.indexWhere((s) => s.spanId == spanId);
    if (index != -1) {
      final span = _spans[index];
      final endTime = _clock.now();
      final duration = endTime.difference(span.startTime);
      final combinedAttrs = {
        ...span.attributes,
        if (additionalAttributes != null) ...additionalAttributes,
      };
      final redactedAttrs = RedactorBuilder.redactMap(combinedAttrs);

      _spans[index] = span.copyWith(
        endTime: endTime,
        duration: duration,
        status: status,
        errorMessage: errorMessage != null
            ? RedactorBuilder.redactString(errorMessage)
            : null,
        attributes: redactedAttrs,
      );
    }
  }

  /// Add breadcrumb
  void addBreadcrumb(String message, {String category = 'navigation'}) {
    final redactedMsg = RedactorBuilder.redactString(message);
    if (_breadcrumbs.length >= _maxBreadcrumbs) {
      _breadcrumbs.removeFirst();
    }
    _breadcrumbs.addLast(SafeBreadcrumb(
      message: redactedMsg,
      timestamp: _clock.now(),
      category: category,
    ));
  }

  /// Set or increment metric
  void setMetric(String metricName, double value) {
    _metrics[metricName] = value;
  }

  void incrementMetric(String metricName, [double amount = 1.0]) {
    _metrics[metricName] = (_metrics[metricName] ?? 0.0) + amount;
  }

  /// Report unexpected exception boundary
  void reportException(dynamic exception, StackTrace? stackTrace,
      {Map<String, dynamic>? context}) {
    final redactedContext = RedactorBuilder.redactMap(context ?? {});
    final exceptionStr = exception.toString();
    final redactedException = RedactorBuilder.redactString(exceptionStr);

    _reportedErrors.add({
      'exception': redactedException,
      'timestamp': _clock.now().toIso8601String(),
      'context': redactedContext,
    });
  }
}
