import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:task/core/utils/utils.dart';
import 'secure_store.dart';

class SecureStoreImpl implements SecureStore {
  final FlutterSecureStorage _storage;

  SecureStoreImpl({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions.defaultOptions,
            );

  @override
  FutureEither<void> write(String key, String value) async {
    return runTask(() => _storage.write(key: key, value: value));
  }

  @override
  FutureEither<String?> read(String key) async {
    return runTask(() => _storage.read(key: key));
  }

  @override
  FutureEither<void> delete(String key) async {
    return runTask(() => _storage.delete(key: key));
  }

  @override
  FutureEither<void> deleteAll() async {
    return runTask(() => _storage.deleteAll());
  }

  @override
  FutureEither<bool> containsKey(String key) async {
    return runTask(() => _storage.containsKey(key: key));
  }
}
