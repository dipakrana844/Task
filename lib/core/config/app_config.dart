import 'package:task/core/imports/imports.dart';

class AppConfig {
  AppConfig._();

  static String get baseUrl => _getBaseUrl();

  static Future<void> init() async {
    await StorageService.instance.init();
  }

  static String _getBaseUrl() {
    return 'https://example.invalid';
  }
}
