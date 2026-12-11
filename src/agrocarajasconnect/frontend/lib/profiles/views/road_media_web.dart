import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;

String createRoadReportId() => web.window.crypto.randomUUID();

Future<({double latitude, double longitude})> locateRoadReport() {
  final result = Completer<({double latitude, double longitude})>();
  web.window.navigator.geolocation.getCurrentPosition(
    ((web.GeolocationPosition position) {
      result.complete((
        latitude: position.coords.latitude,
        longitude: position.coords.longitude,
      ));
    }).toJS,
    ((web.GeolocationPositionError error) {
      result.completeError(StateError(error.message));
    }).toJS,
    web.PositionOptions(timeout: 8000),
  );
  return result.future;
}

Future<String?> takeRoadPhoto() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  input.style.display = 'none';
  final selection = Completer<web.File?>();
  input.onchange = ((web.Event _) {
    final files = input.files;
    selection.complete(
      files == null || files.length == 0 ? null : files.item(0),
    );
  }).toJS;
  input.oncancel = ((web.Event _) => selection.complete(null)).toJS;
  web.document.body!.append(input);
  input.click();

  web.File? file;
  try {
    file = await selection.future;
  } finally {
    input.remove();
  }
  if (file == null) return null;

  final url = web.URL.createObjectURL(file);
  final image = web.HTMLImageElement();
  try {
    image.src = url;
    await image.decode().toDart;
    final canvas = web.HTMLCanvasElement();
    final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    for (final size in [1280, 960, 720, 480, 320]) {
      final scale = math.min(
        1.0,
        size / math.max(image.naturalWidth, image.naturalHeight),
      );
      final width = math.max(1, (image.naturalWidth * scale).round());
      final height = math.max(1, (image.naturalHeight * scale).round());
      canvas.width = width;
      canvas.height = height;
      context.drawImage(image, 0, 0, width, height);
      final encoded = canvas.toDataURL('image/jpeg', 0.75.toJS);
      final base64Length = encoded.length - encoded.indexOf(',') - 1;
      if (encoded.startsWith('data:image/jpeg;base64,') &&
          base64Length <= 400000) {
        return encoded;
      }
    }
    throw StateError('A foto não pôde ser comprimida até 300 KB.');
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
