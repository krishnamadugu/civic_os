import 'dart:js_interop';

@JS('localStorage')
external _Storage get _storage;

extension type _Storage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

const _key = 'civicos.property-journeys.v1';

String? readJourneyState({String key = _key}) {
  try {
    return _storage.getItem(key.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

bool writeJourneyState(String value, {String key = _key}) {
  try {
    _storage.setItem(key.toJS, value.toJS);
    return true;
  } catch (_) {
    return false;
  }
}

void removeJourneyState({required String key}) {
  try {
    _storage.removeItem(key.toJS);
  } catch (_) {
    // Browser storage may be unavailable in restricted sessions.
  }
}
