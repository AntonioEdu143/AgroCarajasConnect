import 'package:web/web.dart' as web;

const _key = 'agrocarajas.field-session.v1';

String? readSession() {
  try {
    return web.window.localStorage.getItem(_key);
  } catch (_) {
    return null;
  }
}

void writeSession(String? value) {
  try {
    if (value == null) {
      web.window.localStorage.removeItem(_key);
    } else {
      web.window.localStorage.setItem(_key, value);
    }
  } catch (_) {
    // The session remains available in the current tab.
  }
}
