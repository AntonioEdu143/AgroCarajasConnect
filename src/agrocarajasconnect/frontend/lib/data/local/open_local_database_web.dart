import 'package:drift/wasm.dart';

import 'local_database.dart';

Future<LocalDatabase> openLocalDatabase({
  String databaseName = 'agrocarajas_connect',
}) async {
  final result = await WasmDatabase.open(
    databaseName: databaseName,
    sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
    driftWorkerUri: Uri.base.resolve('drift_worker.js'),
  );
  if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
    await result.resolvedExecutor.close();
    throw StateError(
      'O navegador não disponibilizou armazenamento persistente.',
    );
  }

  final database = LocalDatabase(result.resolvedExecutor);
  try {
    await database.customSelect('SELECT 1').getSingle();
    return database;
  } catch (_) {
    await database.close();
    rethrow;
  }
}
