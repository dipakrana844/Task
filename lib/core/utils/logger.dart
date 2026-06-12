class AppLogger {
  static void info(String message) {
    _record(message, name: 'INFO');
  }

  static void success(String message) {
    _record(message, name: 'SUCCESS');
  }

  static void warning(String message) {
    _record(message, name: 'WARNING');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _record(message, name: 'ERROR', error: error, stackTrace: stackTrace);
  }

  static void _record(
    String message, {
    String name = '',
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

void logInfo(String msg) => AppLogger.info(msg);
void logSuccess(String msg) => AppLogger.success(msg);
void logWarning(String msg) => AppLogger.warning(msg);
void logError(String msg) => AppLogger.error(msg);
