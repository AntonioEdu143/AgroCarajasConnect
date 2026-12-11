import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/local/local_database.dart';
import '../data/remote/api_client.dart';
import 'reconnect_stub.dart' if (dart.library.js_interop) 'reconnect_web.dart';

class SyncViewModel extends ChangeNotifier {
  SyncViewModel(this.db, this.ownerId, this.api) {
    _stopReconnect = watchReconnect(() => unawaited(syncNow()));
    _subscription = _operations().watch().listen(
      (operations) {
        final ids = operations.map((row) => (row.type, row.entityId)).toSet();
        final hasNew = ids.difference(_previousIds).isNotEmpty;
        _previousIds = ids;
        pending = operations;
        _notify();
        if (hasNew) unawaited(syncNow());
      },
      onError: (_) {
        error = 'A fila local não pôde ser carregada.';
        _notify();
      },
    );
  }

  final LocalDatabase db;
  final int ownerId;
  final ApiClient api;
  late final StreamSubscription<List<PendingOperation>> _subscription;
  late final void Function() _stopReconnect;
  Set<(PendingOperationType, String)> _previousIds = {};
  bool _disposed = false;
  bool _requested = false;
  bool running = false;
  String? error;
  List<PendingOperation> pending = const [];
  int completed = 0;

  SimpleSelectStatement<$PendingOperationsTable, PendingOperation>
  _operations() => db.select(db.pendingOperations)
    ..where((table) => table.ownerId.equals(ownerId))
    ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);

  @override
  void dispose() {
    _disposed = true;
    _stopReconnect();
    unawaited(_subscription.cancel());
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> queueReport(JsonObject payload) => _enqueue(
    PendingOperationType.reportIncident,
    payload['idempotency_key'] as String,
    payload,
  );

  Future<void> queueFreight({
    required int routeId,
    required int orderId,
    required String volume,
  }) {
    final id = const Uuid().v4();
    return _enqueue(PendingOperationType.reserveFreight, id, {
      'idempotency_key': id,
      'route_id': routeId,
      'pedido_id': orderId,
      'volume_ocupado': volume,
    });
  }

  Future<void> _enqueue(
    PendingOperationType type,
    String id,
    JsonObject payload,
  ) async {
    await db
        .into(db.pendingOperations)
        .insert(
          PendingOperationsCompanion.insert(
            type: type,
            entityId: id,
            ownerId: Value(ownerId),
            payload: Value(jsonEncode(payload)),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> syncNow() async {
    if (_disposed) return;
    _requested = true;
    if (running) return;
    running = true;
    error = null;
    _notify();
    try {
      while (_requested && !_disposed) {
        _requested = false;
        for (final operation in await _operations().get()) {
          if (_disposed) break;
          try {
            await _send(operation);
            await db.transaction(() async {
              if (operation.type == PendingOperationType.publishOffer) {
                await _setStatus(operation.entityId, OfferSyncStatus.synced);
              }
              await (db.delete(db.pendingOperations)..where(
                    (row) =>
                        row.type.equalsValue(operation.type) &
                        row.entityId.equals(operation.entityId) &
                        row.ownerId.equals(ownerId),
                  ))
                  .go();
            });
            completed++;
          } on ApiException catch (exception) {
            error = exception.message;
            if (exception.isRetryable) break;
            if (operation.type == PendingOperationType.publishOffer) {
              await _setStatus(operation.entityId, OfferSyncStatus.failed);
            }
          }
        }
      }
    } catch (_) {
      error = 'Não foi possível processar a fila local.';
    } finally {
      running = false;
      _notify();
    }
  }

  Future<void> _setStatus(String id, OfferSyncStatus status) async {
    await (db.update(db.localOffers)
          ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
        .write(LocalOffersCompanion(syncStatus: Value(status)));
  }

  Future<void> _send(PendingOperation operation) async {
    switch (operation.type) {
      case PendingOperationType.publishOffer:
        final offer =
            await (db.select(db.localOffers)..where(
                  (row) =>
                      row.id.equals(operation.entityId) &
                      row.ownerId.equals(ownerId),
                ))
                .getSingle();
        await api.post('/ofertas', {
          'id': offer.id,
          'categoria': offer.category,
          'nome_item': offer.productName,
          'unidade_medida': offer.unit,
          'quantidade_estimada': decimalHundredths(
            offer.estimatedQuantityHundredths,
          ),
          'valor_unitario': decimalHundredths(offer.unitPriceCents),
          'perecibilidade': offer.perishability.name.toUpperCase(),
          'data_inicio': offer.availableFrom,
          'data_fim': offer.availableUntil,
        });
      case PendingOperationType.reportIncident:
        await api.post(
          '/ocorrencias',
          jsonDecode(operation.payload!) as JsonObject,
        );
      case PendingOperationType.reserveFreight:
        final payload = jsonDecode(operation.payload!) as JsonObject;
        final routeId = payload.remove('route_id');
        await api.post('/rotas/$routeId/reservas', payload);
    }
  }
}

String decimalHundredths(int value) =>
    '${value ~/ 100}.${(value % 100).toString().padLeft(2, '0')}';
