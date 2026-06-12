import 'package:task/core/utils/utils.dart';

abstract class SecureStore {
  FutureEither<void> write(String key, String value);
  FutureEither<String?> read(String key);
  FutureEither<void> delete(String key);
  FutureEither<void> deleteAll();
  FutureEither<bool> containsKey(String key);
}
