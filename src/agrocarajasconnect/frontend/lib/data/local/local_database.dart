import 'package:drift/drift.dart';

part 'local_database.g.dart';

enum OfferPerishability { alta, media, baixa }

enum OfferSyncStatus { pending, synced, failed }

enum PendingOperationType { publishOffer, reportIncident, reserveFreight }

class LocalOffers extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  IntColumn get ownerId => integer().nullable()();
  TextColumn get productName => text()();
  TextColumn get category => text()();
  TextColumn get unit => text()();
  IntColumn get estimatedQuantityHundredths => integer()();
  IntColumn get availableQuantityHundredths => integer()();
  IntColumn get unitPriceCents => integer()();
  TextColumn get perishability => textEnum<OfferPerishability>()();

  // The API uses calendar dates. Store them as YYYY-MM-DD without a time zone.
  TextColumn get availableFrom => text().withLength(min: 10, max: 10)();
  TextColumn get availableUntil => text().withLength(min: 10, max: 10)();

  TextColumn get syncStatus =>
      textEnum<OfferSyncStatus>().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
    'CHECK (estimated_quantity_hundredths > 0)',
    'CHECK (available_quantity_hundredths BETWEEN 0 AND estimated_quantity_hundredths)',
    'CHECK (unit_price_cents >= 0)',
    'CHECK (available_until >= available_from)',
  ];
}

@TableIndex(name: 'pending_operations_created_at', columns: {#createdAt})
class PendingOperations extends Table {
  TextColumn get type => textEnum<PendingOperationType>()();
  TextColumn get entityId => text()();
  TextColumn get payload => text().nullable()();
  IntColumn get ownerId => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {type, entityId};
}

class CachedOffers extends Table {
  IntColumn get ownerId => integer()();
  TextColumn get offerId => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {ownerId, offerId};
}

@DriftDatabase(tables: [LocalOffers, PendingOperations, CachedOffers])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(localOffers, localOffers.ownerId);
        await migrator.addColumn(pendingOperations, pendingOperations.ownerId);
      }
      if (from < 3) {
        await migrator.addColumn(pendingOperations, pendingOperations.payload);
      }
      if (from < 4) await migrator.createTable(cachedOffers);
    },
  );
}
