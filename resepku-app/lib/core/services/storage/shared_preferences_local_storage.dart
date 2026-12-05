// lib/core/storage/shared_preferences_storage.dart
import 'dart:convert';

import 'package:resepku_app/core/index.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesLocalStorage implements AppLocalStorage {
  SharedPreferencesLocalStorage();

  final _prefs = SharedPreferencesAsync();

  @override
  Future<bool> clear() async {
    await _prefs.clear();

    return true;
  }

  @override
  Future<bool?> getBool(LocalStorageKey key) async {
    return _prefs.getBool(key.id);
  }

  @override
  Future<double?> getDouble(LocalStorageKey key) async {
    return _prefs.getDouble(key.id);
  }

  @override
  Future<int?> getInt(LocalStorageKey key) async {
    return _prefs.getInt(key.id);
  }

  @override
  Future<Map<String, dynamic>?> getMap(LocalStorageKey key) async {
    final str = await getString(key);

    return ValueParser.orNull.map(jsonDecode(str ?? ''));
  }

  @override
  Future<String?> getString(LocalStorageKey key) async {
    return _prefs.getString(key.id);
  }

  @override
  Future<bool> remove(LocalStorageKey key) async {
    await _prefs.remove(key.id);

    return true;
  }

  @override
  Future<bool> setBool(LocalStorageKey key, bool value) async {
    await _prefs.setBool(key.id, value);

    return true;
  }

  @override
  Future<bool> setDouble(LocalStorageKey key, double value) async {
    await _prefs.setDouble(key.id, value);

    return true;
  }

  @override
  Future<bool> setInt(LocalStorageKey key, int value) async {
    await _prefs.setInt(key.id, value);

    return true;
  }

  @override
  Future<bool> setMap(LocalStorageKey key, Map<String, dynamic> value) async {
    final str = jsonEncode(value);

    return setString(key, str);
  }

  @override
  Future<bool> setString(LocalStorageKey key, String value) async {
    await _prefs.setString(key.id, value);

    return true;
  }
}
