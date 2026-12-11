@TestOn('vm')
library;

import 'dart:async';

import 'package:agrocarajas_connect_web/data/local/local_database.dart';
import 'package:agrocarajas_connect_web/data/remote/api_client.dart';
import 'package:agrocarajas_connect_web/offers/offer_store.dart';
import 'package:agrocarajas_connect_web/sync/sync_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/open_database_unsupported.dart'
    if (dart.library.ffi) 'support/open_database_native.dart';

const offerId = '8e52734b-e2a9-49b1-8b03-c4dd7b02ce22';
const anotherOfferId = 'fa8fd409-2f2d-4a7e-a2e8-c7db7ba1a438';

LocalOffersCompanion offer(String id) => LocalOffersCompanion.insert(
  id: id,
  productName: 'Banana-prata',
  category: 'Fruta',
  unit: 'kg',
  estimatedQuantityHundredths: 12050,
  availableQuantityHundredths: 12050,
  unitPriceCents: 325,
  perishability: OfferPerishability.media,
  availableFrom: '2026-12-12',
  availableUntil: '2026-12-15',
);

PendingOperationsCompanion publication(String id) =>
    PendingOperationsCompanion.insert(
      type: PendingOperationType.publishOffer,
      entityId: id,
    );

void main() {
  late LocalDatabase database;

  setUp(() => database = openTestDatabase());
  tearDown(() => database.close());

  test('cria o schema v4 e grava uma oferta e operação juntas', () async {
    await database.transaction(() async {
      await database.into(database.localOffers).insert(offer(offerId));
      await database
          .into(database.pendingOperations)
          .insert(publication(offerId));
    });

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), 4);

    final saved = await database.select(database.localOffers).getSingle();
    expect(saved.id, offerId);
    expect(saved.estimatedQuantityHundredths, 12050);
    expect(saved.unitPriceCents, 325);
    expect(saved.syncStatus, OfferSyncStatus.pending);

    final pending = await database
        .select(database.pendingOperations)
        .getSingle();
    expect(pending.entityId, offerId);
    expect(pending.type, PendingOperationType.publishOffer);
  });

  test('uma operação duplicada reverte a gravação na transação', () async {
    await database.into(database.localOffers).insert(offer(offerId));
    await database
        .into(database.pendingOperations)
        .insert(publication(offerId));

    await expectLater(
      database.transaction(() async {
        await database.into(database.localOffers).insert(offer(anotherOfferId));
        await database
            .into(database.pendingOperations)
            .insert(publication(offerId));
      }),
      throwsA(isA<Exception>()),
    );

    expect(
      (await database.select(database.localOffers).get()).map((row) => row.id),
      [offerId],
    );
    expect(
      await database.select(database.pendingOperations).get(),
      hasLength(1),
    );
  });

  test(
    'repete o mesmo UUID se a confirmação da publicação se perder',
    () async {
      final api = _LostConfirmationApi();
      final sync = SyncViewModel(database, 10, api);
      addTearDown(sync.dispose);

      await OfferStore(database, 10).save(
        const OfferDraft(
          product: 'Banana-prata',
          category: 'Fruta',
          unit: 'kg',
          quantityHundredths: 12050,
          priceCents: 325,
          perishability: OfferPerishability.media,
          startsOn: '2026-12-12',
          endsOn: '2026-12-15',
        ),
      );
      await api.firstAttempt.future.timeout(const Duration(seconds: 3));
      await _waitFor(() => !sync.running && sync.error != null);
      expect(
        await database.select(database.pendingOperations).get(),
        hasLength(1),
      );

      await sync.syncNow();
      expect(api.requests, hasLength(2));
      expect(api.requests.toSet(), hasLength(1));
      expect(await database.select(database.pendingOperations).get(), isEmpty);
      expect(
        (await database.select(database.localOffers).getSingle()).syncStatus,
        OfferSyncStatus.synced,
      );
    },
  );
}

class _LostConfirmationApi extends ApiClient {
  final firstAttempt = Completer<void>();
  final requests = <String>[];

  @override
  Future<Object?> post(String path, JsonObject body) async {
    expect(path, '/ofertas');
    requests.add(body['id'] as String);
    if (requests.length == 1) {
      firstAttempt.complete();
      throw const ApiException('A resposta da publicação se perdeu.');
    }
    return body;
  }
}

Future<void> _waitFor(bool Function() condition) async {
  for (var turn = 0; turn < 200 && !condition(); turn++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(condition(), isTrue);
}
