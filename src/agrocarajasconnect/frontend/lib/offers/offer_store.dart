import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../data/local/local_database.dart';

class OfferDraft {
  const OfferDraft({
    required this.product,
    required this.category,
    required this.unit,
    required this.quantityHundredths,
    required this.priceCents,
    required this.perishability,
    required this.startsOn,
    required this.endsOn,
  });

  final String product, category, unit, startsOn, endsOn;
  final int quantityHundredths, priceCents;
  final OfferPerishability perishability;
}

class OfferStore {
  const OfferStore(this.db, this.ownerId);

  final LocalDatabase db;
  final int ownerId;

  Stream<List<LocalOffer>> watch() =>
      (db.select(db.localOffers)
            ..where((table) => table.ownerId.equals(ownerId))
            ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]))
          .watch();

  Future<void> save(OfferDraft draft) => db.transaction(() async {
    final id = const Uuid().v4();
    await db
        .into(db.localOffers)
        .insert(
          LocalOffersCompanion.insert(
            id: id,
            ownerId: Value(ownerId),
            productName: draft.product,
            category: draft.category,
            unit: draft.unit,
            estimatedQuantityHundredths: draft.quantityHundredths,
            availableQuantityHundredths: draft.quantityHundredths,
            unitPriceCents: draft.priceCents,
            perishability: draft.perishability,
            availableFrom: draft.startsOn,
            availableUntil: draft.endsOn,
          ),
        );
    await db
        .into(db.pendingOperations)
        .insert(
          PendingOperationsCompanion.insert(
            type: PendingOperationType.publishOffer,
            entityId: id,
            ownerId: Value(ownerId),
          ),
        );
  });
}
