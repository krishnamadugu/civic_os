import 'dart:js_interop';

@JS('localStorage')
external _Storage get _storage;

extension type _Storage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

const _publicDemo = bool.fromEnvironment('CIVICOS_PUBLIC_PREVIEW');
final _temporary = <String, String>{};

const _key = 'civicos.property-journeys.v1';

String? _generation;

void setJourneyStorageGeneration(String? generation) {
  if (_publicDemo) _temporary.clear();
  _generation = generation;
}

String _storageKey(String key) =>
    _generation == null ? key : '$key.$_generation';

String? readJourneyState({String key = _key}) {
  if (_publicDemo) return _temporary[key];
  try {
    return _storage.getItem(_storageKey(key).toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

bool writeJourneyState(String value, {String key = _key}) {
  if (_publicDemo) {
    _temporary[key] = value;
    return true;
  }
  try {
    _storage.setItem(_storageKey(key).toJS, value.toJS);
    return true;
  } catch (_) {
    return false;
  }
}

void removeJourneyState({required String key}) {
  if (_publicDemo) {
    _temporary.remove(key);
    return;
  }
  try {
    _storage.removeItem(_storageKey(key).toJS);
  } catch (_) {
    // Browser storage may be unavailable in restricted sessions.
  }
}
