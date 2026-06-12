import 'package:task/core/utils/utils.dart';

abstract class PreferencesStore {
  FutureEither<bool> setString(String key, String value);
  String? getString(String key);
  FutureEither<bool> setBool(String key, bool value);
  bool? getBool(String key);
  FutureEither<bool> setInt(String key, int value);
  int? getInt(String key);
  FutureEither<bool> setDouble(String key, double value);
  double? getDouble(String key);
  bool containsKey(String key);
  FutureEither<bool> remove(String key);
  FutureEither<bool> clear();
}
