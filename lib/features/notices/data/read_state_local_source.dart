import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ReadStateLocalSource {
  const ReadStateLocalSource(this._prefs);

  static const storageKey = 'notice_read_overrides_v1';

  final SharedPreferences _prefs;

  Map<String, bool> load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value == true));
    } on Object {
      return {};
    }
  }

  Future<void> setRead(Iterable<String> ids, {required bool isRead}) async {
    final current = load();
    for (final id in ids) {
      current[id] = isRead;
    }
    await _prefs.setString(storageKey, jsonEncode(current));
  }
}
