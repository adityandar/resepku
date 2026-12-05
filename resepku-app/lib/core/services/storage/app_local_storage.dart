// lib/core/storage/local_storage.dart
import 'index.dart';

abstract class AppLocalStorage {
  Future<String?> getString(LocalStorageKey key);
  Future<bool> setString(LocalStorageKey key, String value);

  Future<int?> getInt(LocalStorageKey key);
  Future<bool> setInt(LocalStorageKey key, int value);

  Future<double?> getDouble(LocalStorageKey key);
  Future<bool> setDouble(LocalStorageKey key, double value);

  Future<bool?> getBool(LocalStorageKey key);
  Future<bool> setBool(LocalStorageKey key, bool value);

  Future<Map<String, dynamic>?> getMap(LocalStorageKey key);
  Future<bool> setMap(LocalStorageKey key, Map<String, dynamic> value);

  Future<bool> remove(LocalStorageKey key);
  Future<bool> clear();
}
