import 'package:flutter/foundation.dart';

/// The small debug switch from the brief. There are no random errors:
/// a "fail next" switch makes exactly one call fail, then turns itself off.
class DebugFlags extends ChangeNotifier {
  bool _failNextLoad = false;
  bool _failNextSave = false;
  bool _emptyResponse = false;

  bool get failNextLoad => _failNextLoad;
  bool get failNextSave => _failNextSave;

  /// Makes every load return an empty list (to see the empty state).
  bool get emptyResponse => _emptyResponse;

  set failNextLoad(bool value) => _set(() => _failNextLoad = value);
  set failNextSave(bool value) => _set(() => _failNextSave = value);
  set emptyResponse(bool value) => _set(() => _emptyResponse = value);

  /// Returns true (once) if the next load should fail.
  bool consumeLoadFailure() {
    if (!_failNextLoad) return false;
    _set(() => _failNextLoad = false);
    return true;
  }

  /// Returns true (once) if the next save should fail.
  bool consumeSaveFailure() {
    if (!_failNextSave) return false;
    _set(() => _failNextSave = false);
    return true;
  }

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }
}
