import 'dart:convert';

import 'package:web/web.dart' as web;

String _key(int eixoId) => 'agrocarajas:traffic:$eixoId';

Map<String, Object?>? readTrafficCache(int eixoId) {
  try {
    final stored = web.window.localStorage.getItem(_key(eixoId));
    return stored == null
        ? null
        : Map<String, Object?>.from(jsonDecode(stored) as Map);
  } catch (_) {
    return null;
  }
}

void saveTrafficCache(int eixoId, Map<String, Object?> payload) {
  try {
    web.window.localStorage.setItem(_key(eixoId), jsonEncode(payload));
  } catch (_) {
    // The live response stays available when localStorage is unavailable.
  }
}
