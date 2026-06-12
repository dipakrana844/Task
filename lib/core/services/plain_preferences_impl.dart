import 'package:shared_preferences/shared_preferences.dart';
import 'package:task/core/utils/utils.dart';
import 'plain_preferences.dart';

class PlainPreferencesImpl implements PlainPreferences {
  final SharedPreferences _prefs;

  PlainPreferencesImpl(this._prefs);

  @override
  FutureEither<bool> setString(String key, String value) async =>
      runTask(() => _prefs.setString(key, value));

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  FutureEither<bool> setBool(String key, bool value) async =>
      runTask(() => _prefs.setBool(key, value));

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  FutureEither<bool> setInt(String key, int value) async =>
      runTask(() => _prefs.setInt(key, value));

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  FutureEither<bool> setDouble(String key, double value) async =>
      runTask(() => _prefs.setDouble(key, value));

  @override
  double? getDouble(String key) => _prefs.getDouble(key);

  @override
  bool containsKey(String key) => _prefs.containsKey(key);

  @override
  FutureEither<bool> remove(String key) async =>
      runTask(() => _prefs.remove(key));

  @override
  FutureEither<bool> clear() async => runTask(() => _prefs.clear());
}
