import 'package:task/core/utils/utils.dart';
import 'package:task/core/services/preferences_store.dart';

abstract class PlainPreferences implements PreferencesStore {
  @override
  FutureEither<bool> setString(String key, String value);
  @override
  String? getString(String key);
  @override
  FutureEither<bool> setBool(String key, bool value);
  @override
  bool? getBool(String key);
  @override
  FutureEither<bool> setInt(String key, int value);
  @override
  int? getInt(String key);
  @override
  FutureEither<bool> setDouble(String key, double value);
  @override
  double? getDouble(String key);
  @override
  bool containsKey(String key);
  @override
  FutureEither<bool> remove(String key);
  @override
  FutureEither<bool> clear();
}
