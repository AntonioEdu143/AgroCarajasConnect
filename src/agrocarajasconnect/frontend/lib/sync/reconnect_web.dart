import 'dart:js_interop';

import 'package:web/web.dart' as web;

void Function() watchReconnect(void Function() callback) {
  final listener = ((web.Event _) => callback()).toJS;
  web.window.addEventListener('online', listener);
  return () => web.window.removeEventListener('online', listener);
}
