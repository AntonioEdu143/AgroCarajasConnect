import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/local/local_database.dart';
import '../data/remote/api_client.dart';
import '../sync/sync_view_model.dart';

class OfferCatalogViewModel extends ChangeNotifier {
  OfferCatalogViewModel(this.db, this.ownerId, this.sync) {
    _subscription =
        (db.select(
          db.cachedOffers,
        )..where((row) => row.ownerId.equals(ownerId))).watch().listen((rows) {
          offers = rows
              .map((row) => jsonDecode(row.payload) as JsonObject)
              .toList();
          if (!_disposed) notifyListeners();
        });
    _seenSync = sync.completed;
    sync.addListener(_afterSync);
    unawaited(refresh());
  }

  final LocalDatabase db;
  final int ownerId;
  final SyncViewModel sync;
  late final StreamSubscription<List<CachedOffer>> _subscription;
  late int _seenSync;
  bool _disposed = false;
  bool _refreshAgain = false;
  bool loading = false;
  String? error;
  List<JsonObject> offers = const [];

  void _afterSync() {
    if (sync.completed <= _seenSync) return;
    _seenSync = sync.completed;
    unawaited(refresh());
  }

  Future<void> refresh() async {
    if (loading) {
      _refreshAgain = true;
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      do {
        _refreshAgain = false;
        final remoteOffers = await sync.api.list('/ofertas');
        if (_disposed) return;
        await db.transaction(() async {
          await (db.delete(
            db.cachedOffers,
          )..where((row) => row.ownerId.equals(ownerId))).go();
          await db.batch(
            (batch) => batch.insertAll(
              db.cachedOffers,
              remoteOffers.map(
                (offer) => CachedOffersCompanion.insert(
                  ownerId: ownerId,
                  offerId: offer['id'] as String,
                  payload: jsonEncode(offer),
                ),
              ),
              mode: InsertMode.insertOrReplace,
            ),
          );
        });
      } while (_refreshAgain && !_disposed);
    } catch (_) {
      error = 'Vitrine sem atualização da API. Os dados locais continuam disponíveis.';
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    sync.removeListener(_afterSync);
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
