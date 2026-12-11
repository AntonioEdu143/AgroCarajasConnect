Future<({double latitude, double longitude})> locateRoadReport() async =>
    throw UnsupportedError('O navegador precisa disponibilizar a localização.');

Future<String?> takeRoadPhoto() async => throw UnsupportedError(
  'O navegador precisa disponibilizar o seletor de fotos.',
);

String createRoadReportId() => throw UnsupportedError(
  'O navegador precisa disponibilizar a geração de UUID.',
);
