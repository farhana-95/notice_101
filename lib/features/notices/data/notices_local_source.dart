import 'package:shared_preferences/shared_preferences.dart';

/// Persists the ids of read notices so read state survives an app restart.
class NoticesLocalSource {
  NoticesLocalSource(this._prefs);

  static const _key = 'read_notice_ids';

  final SharedPreferences _prefs;

  Set<String> readIds() => _prefs.getStringList(_key)?.toSet() ?? {};

  Future<void> addReadIds(Iterable<String> ids) =>
      _prefs.setStringList(_key, {...readIds(), ...ids}.toList());
}
