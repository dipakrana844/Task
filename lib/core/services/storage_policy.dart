enum StorageDestination {
  secureStore,
  plainPreferences,
  memoryOnly,
  nowhere,
}

class StoragePolicy {
  static const Set<String> _secureKeyFragments = {
    'token',
    'passcode',
    'note',
    'name',
    'email',
    'phone',
    'user_id',
    'userid',
    'useridentifier',
  };

  static const Set<String> _plainPreferenceKeys = {
    'locale',
    'theme',
    'region',
    'market',
  };

  static StorageDestination classifyKey(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (_secureKeyFragments.any(normalized.contains)) {
      return StorageDestination.secureStore;
    }
    if (_plainPreferenceKeys.contains(normalized)) {
      return StorageDestination.plainPreferences;
    }
    if (normalized.contains('requestbody') ||
        normalized.contains('responsebody') ||
        normalized.contains('authorizationheader') ||
        normalized.contains('filepath') ||
        normalized.contains('query')) {
      return StorageDestination.nowhere;
    }
    return StorageDestination.memoryOnly;
  }

  static bool isSensitiveKey(String key) {
    return classifyKey(key) == StorageDestination.secureStore;
  }
}
