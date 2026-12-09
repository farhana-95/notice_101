import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the ids of read notices so read state survives an app restart.
class NoticesLocalSource {
  NoticesLocalSource(this._prefs);

  static const _key = 'read_overrides';

  final SharedPreferences _prefs;

  Map<String, bool> readOverrides() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).cast<String, bool>();
  }

  Future<void> saveRead(Iterable<String> ids, {required bool isRead}) {
    final overrides = {...readOverrides(), for (final id in ids) id: isRead};
    return _prefs.setString(_key, jsonEncode(overrides));
  }
}
