import 'dart:js_interop';

@JS('localStorage')
external _Storage get _storage;

extension type _Storage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
}

const _key = 'civicos.property-journeys.v1';

String? readJourneyState() {
  try {
    return _storage.getItem(_key.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

bool writeJourneyState(String value) {
  try {
    _storage.setItem(_key.toJS, value.toJS);
    return true;
  } catch (_) {
    return false;
  }
}
