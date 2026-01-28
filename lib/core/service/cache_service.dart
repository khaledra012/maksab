import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class RegisterModule {
  @preResolve
  @lazySingleton
  Future<CacheService> get cacheService => CacheService.create();
}

class AppKeys {
  static const accessToken = 'accessToken';
  static const refreshToken = 'refreshToken';
  static const isFinishedOnboarding = 'isFinishedOnboarding';
  static const cachedUser = 'cachedUser';
  static const themeMode = 'themeMode';
}

class CacheService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  CacheService._(this._prefs, this._secureStorage);

  @factoryMethod
  static Future<CacheService> create() async {
    final prefs = await SharedPreferences.getInstance();
    const secure = FlutterSecureStorage();
    return CacheService._(prefs, secure);
  }

  /// Build the key (optional prefix if you want)
  String _key(String key) => 'AppCache.$key';

  /// 🧱 SET (Generic)
  Future<void> setValue<T>(String key, T value, {bool secure = false}) async {
    final fullKey = _key(key);

    if (secure) {
      await _secureStorage.write(key: fullKey, value: value.toString());
      return;
    }

    if (value is String) {
      await _prefs.setString(fullKey, value);
    } else if (value is int) {
      await _prefs.setInt(fullKey, value);
    } else if (value is bool) {
      await _prefs.setBool(fullKey, value);
    } else if (value is double) {
      await _prefs.setDouble(fullKey, value);
    } else if (value is List<String>) {
      await _prefs.setStringList(fullKey, value);
    } else {
      throw UnsupportedError('Type ${T.runtimeType} is not supported');
    }
  }

  /// 🧱 GET (Generic)
  Future<T?> getValue<T>(String key, {bool secure = false}) async {
    final fullKey = _key(key);

    if (secure) {
      final value = await _secureStorage.read(key: fullKey);
      if (value == null) return null;

      if (T == String) return value as T;
      if (T == int) return int.tryParse(value) as T?;
      if (T == double) return double.tryParse(value) as T?;
      if (T == bool) return (value == 'true') as T;
      if (T == List<String>) {
        // you can encode/decode list as comma separated if you ever need
        return value.split(',') as T;
      }
      return null;
    }

    if (T == String) return _prefs.getString(fullKey) as T?;
    if (T == int) return _prefs.getInt(fullKey) as T?;
    if (T == bool) return _prefs.getBool(fullKey) as T?;
    if (T == double) return _prefs.getDouble(fullKey) as T?;
    if (T == List<String>) return _prefs.getStringList(fullKey) as T?;

    return null;
  }

  /// 🗑 Remove
  Future<void> remove(String key, {bool secure = false}) async {
    final fullKey = _key(key);
    if (secure) {
      await _secureStorage.delete(key: fullKey);
    } else {
      await _prefs.remove(fullKey);
    }
  }

  /// 🧹 Clear All
  Future<void> clearAll() async {
    await _prefs.clear();
    await _secureStorage.deleteAll();
  }
}
