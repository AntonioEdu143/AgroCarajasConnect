// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $LocalOffersTable extends LocalOffers
    with TableInfo<$LocalOffersTable, LocalOffer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalOffersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimatedQuantityHundredthsMeta =
      const VerificationMeta('estimatedQuantityHundredths');
  @override
  late final GeneratedColumn<int> estimatedQuantityHundredths =
      GeneratedColumn<int>(
        'estimated_quantity_hundredths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _availableQuantityHundredthsMeta =
      const VerificationMeta('availableQuantityHundredths');
  @override
  late final GeneratedColumn<int> availableQuantityHundredths =
      GeneratedColumn<int>(
        'available_quantity_hundredths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OfferPerishability, String>
  perishability =
      GeneratedColumn<String>(
        'perishability',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OfferPerishability>(
        $LocalOffersTable.$converterperishability,
      );
  static const VerificationMeta _availableFromMeta = const VerificationMeta(
    'availableFrom',
  );
  @override
  late final GeneratedColumn<String> availableFrom = GeneratedColumn<String>(
    'available_from',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _availableUntilMeta = const VerificationMeta(
    'availableUntil',
  );
  @override
  late final GeneratedColumn<String> availableUntil = GeneratedColumn<String>(
    'available_until',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OfferSyncStatus, String>
  syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  ).withConverter<OfferSyncStatus>($LocalOffersTable.$convertersyncStatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    productName,
    category,
    unit,
    estimatedQuantityHundredths,
    availableQuantityHundredths,
    unitPriceCents,
    perishability,
    availableFrom,
    availableUntil,
    syncStatus,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_offers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalOffer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('estimated_quantity_hundredths')) {
      context.handle(
        _estimatedQuantityHundredthsMeta,
        estimatedQuantityHundredths.isAcceptableOrUnknown(
          data['estimated_quantity_hundredths']!,
          _estimatedQuantityHundredthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedQuantityHundredthsMeta);
    }
    if (data.containsKey('available_quantity_hundredths')) {
      context.handle(
        _availableQuantityHundredthsMeta,
        availableQuantityHundredths.isAcceptableOrUnknown(
          data['available_quantity_hundredths']!,
          _availableQuantityHundredthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_availableQuantityHundredthsMeta);
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPriceCentsMeta);
    }
    if (data.containsKey('available_from')) {
      context.handle(
        _availableFromMeta,
        availableFrom.isAcceptableOrUnknown(
          data['available_from']!,
          _availableFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_availableFromMeta);
    }
    if (data.containsKey('available_until')) {
      context.handle(
        _availableUntilMeta,
        availableUntil.isAcceptableOrUnknown(
          data['available_until']!,
          _availableUntilMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_availableUntilMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalOffer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalOffer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      estimatedQuantityHundredths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_quantity_hundredths'],
      )!,
      availableQuantityHundredths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_quantity_hundredths'],
      )!,
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      )!,
      perishability: $LocalOffersTable.$converterperishability.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}perishability'],
        )!,
      ),
      availableFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_from'],
      )!,
      availableUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_until'],
      )!,
      syncStatus: $LocalOffersTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalOffersTable createAlias(String alias) {
    return $LocalOffersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OfferPerishability, String, String>
  $converterperishability = const EnumNameConverter<OfferPerishability>(
    OfferPerishability.values,
  );
  static JsonTypeConverter2<OfferSyncStatus, String, String>
  $convertersyncStatus = const EnumNameConverter<OfferSyncStatus>(
    OfferSyncStatus.values,
  );
}

class LocalOffer extends DataClass implements Insertable<LocalOffer> {
  final String id;
  final int? ownerId;
  final String productName;
  final String category;
  final String unit;
  final int estimatedQuantityHundredths;
  final int availableQuantityHundredths;
  final int unitPriceCents;
  final OfferPerishability perishability;
  final String availableFrom;
  final String availableUntil;
  final OfferSyncStatus syncStatus;
  final DateTime createdAt;
  const LocalOffer({
    required this.id,
    this.ownerId,
    required this.productName,
    required this.category,
    required this.unit,
    required this.estimatedQuantityHundredths,
    required this.availableQuantityHundredths,
    required this.unitPriceCents,
    required this.perishability,
    required this.availableFrom,
    required this.availableUntil,
    required this.syncStatus,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<int>(ownerId);
    }
    map['product_name'] = Variable<String>(productName);
    map['category'] = Variable<String>(category);
    map['unit'] = Variable<String>(unit);
    map['estimated_quantity_hundredths'] = Variable<int>(
      estimatedQuantityHundredths,
    );
    map['available_quantity_hundredths'] = Variable<int>(
      availableQuantityHundredths,
    );
    map['unit_price_cents'] = Variable<int>(unitPriceCents);
    {
      map['perishability'] = Variable<String>(
        $LocalOffersTable.$converterperishability.toSql(perishability),
      );
    }
    map['available_from'] = Variable<String>(availableFrom);
    map['available_until'] = Variable<String>(availableUntil);
    {
      map['sync_status'] = Variable<String>(
        $LocalOffersTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalOffersCompanion toCompanion(bool nullToAbsent) {
    return LocalOffersCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      productName: Value(productName),
      category: Value(category),
      unit: Value(unit),
      estimatedQuantityHundredths: Value(estimatedQuantityHundredths),
      availableQuantityHundredths: Value(availableQuantityHundredths),
      unitPriceCents: Value(unitPriceCents),
      perishability: Value(perishability),
      availableFrom: Value(availableFrom),
      availableUntil: Value(availableUntil),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
    );
  }

  factory LocalOffer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalOffer(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<int?>(json['ownerId']),
      productName: serializer.fromJson<String>(json['productName']),
      category: serializer.fromJson<String>(json['category']),
      unit: serializer.fromJson<String>(json['unit']),
      estimatedQuantityHundredths: serializer.fromJson<int>(
        json['estimatedQuantityHundredths'],
      ),
      availableQuantityHundredths: serializer.fromJson<int>(
        json['availableQuantityHundredths'],
      ),
      unitPriceCents: serializer.fromJson<int>(json['unitPriceCents']),
      perishability: $LocalOffersTable.$converterperishability.fromJson(
        serializer.fromJson<String>(json['perishability']),
      ),
      availableFrom: serializer.fromJson<String>(json['availableFrom']),
      availableUntil: serializer.fromJson<String>(json['availableUntil']),
      syncStatus: $LocalOffersTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<int?>(ownerId),
      'productName': serializer.toJson<String>(productName),
      'category': serializer.toJson<String>(category),
      'unit': serializer.toJson<String>(unit),
      'estimatedQuantityHundredths': serializer.toJson<int>(
        estimatedQuantityHundredths,
      ),
      'availableQuantityHundredths': serializer.toJson<int>(
        availableQuantityHundredths,
      ),
      'unitPriceCents': serializer.toJson<int>(unitPriceCents),
      'perishability': serializer.toJson<String>(
        $LocalOffersTable.$converterperishability.toJson(perishability),
      ),
      'availableFrom': serializer.toJson<String>(availableFrom),
      'availableUntil': serializer.toJson<String>(availableUntil),
      'syncStatus': serializer.toJson<String>(
        $LocalOffersTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalOffer copyWith({
    String? id,
    Value<int?> ownerId = const Value.absent(),
    String? productName,
    String? category,
    String? unit,
    int? estimatedQuantityHundredths,
    int? availableQuantityHundredths,
    int? unitPriceCents,
    OfferPerishability? perishability,
    String? availableFrom,
    String? availableUntil,
    OfferSyncStatus? syncStatus,
    DateTime? createdAt,
  }) => LocalOffer(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    productName: productName ?? this.productName,
    category: category ?? this.category,
    unit: unit ?? this.unit,
    estimatedQuantityHundredths:
        estimatedQuantityHundredths ?? this.estimatedQuantityHundredths,
    availableQuantityHundredths:
        availableQuantityHundredths ?? this.availableQuantityHundredths,
    unitPriceCents: unitPriceCents ?? this.unitPriceCents,
    perishability: perishability ?? this.perishability,
    availableFrom: availableFrom ?? this.availableFrom,
    availableUntil: availableUntil ?? this.availableUntil,
    syncStatus: syncStatus ?? this.syncStatus,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalOffer copyWithCompanion(LocalOffersCompanion data) {
    return LocalOffer(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      category: data.category.present ? data.category.value : this.category,
      unit: data.unit.present ? data.unit.value : this.unit,
      estimatedQuantityHundredths: data.estimatedQuantityHundredths.present
          ? data.estimatedQuantityHundredths.value
          : this.estimatedQuantityHundredths,
      availableQuantityHundredths: data.availableQuantityHundredths.present
          ? data.availableQuantityHundredths.value
          : this.availableQuantityHundredths,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
      perishability: data.perishability.present
          ? data.perishability.value
          : this.perishability,
      availableFrom: data.availableFrom.present
          ? data.availableFrom.value
          : this.availableFrom,
      availableUntil: data.availableUntil.present
          ? data.availableUntil.value
          : this.availableUntil,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalOffer(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('productName: $productName, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('estimatedQuantityHundredths: $estimatedQuantityHundredths, ')
          ..write('availableQuantityHundredths: $availableQuantityHundredths, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('perishability: $perishability, ')
          ..write('availableFrom: $availableFrom, ')
          ..write('availableUntil: $availableUntil, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    productName,
    category,
    unit,
    estimatedQuantityHundredths,
    availableQuantityHundredths,
    unitPriceCents,
    perishability,
    availableFrom,
    availableUntil,
    syncStatus,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalOffer &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.productName == this.productName &&
          other.category == this.category &&
          other.unit == this.unit &&
          other.estimatedQuantityHundredths ==
              this.estimatedQuantityHundredths &&
          other.availableQuantityHundredths ==
              this.availableQuantityHundredths &&
          other.unitPriceCents == this.unitPriceCents &&
          other.perishability == this.perishability &&
          other.availableFrom == this.availableFrom &&
          other.availableUntil == this.availableUntil &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt);
}

class LocalOffersCompanion extends UpdateCompanion<LocalOffer> {
  final Value<String> id;
  final Value<int?> ownerId;
  final Value<String> productName;
  final Value<String> category;
  final Value<String> unit;
  final Value<int> estimatedQuantityHundredths;
  final Value<int> availableQuantityHundredths;
  final Value<int> unitPriceCents;
  final Value<OfferPerishability> perishability;
  final Value<String> availableFrom;
  final Value<String> availableUntil;
  final Value<OfferSyncStatus> syncStatus;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalOffersCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.productName = const Value.absent(),
    this.category = const Value.absent(),
    this.unit = const Value.absent(),
    this.estimatedQuantityHundredths = const Value.absent(),
    this.availableQuantityHundredths = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.perishability = const Value.absent(),
    this.availableFrom = const Value.absent(),
    this.availableUntil = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalOffersCompanion.insert({
    required String id,
    this.ownerId = const Value.absent(),
    required String productName,
    required String category,
    required String unit,
    required int estimatedQuantityHundredths,
    required int availableQuantityHundredths,
    required int unitPriceCents,
    required OfferPerishability perishability,
    required String availableFrom,
    required String availableUntil,
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productName = Value(productName),
       category = Value(category),
       unit = Value(unit),
       estimatedQuantityHundredths = Value(estimatedQuantityHundredths),
       availableQuantityHundredths = Value(availableQuantityHundredths),
       unitPriceCents = Value(unitPriceCents),
       perishability = Value(perishability),
       availableFrom = Value(availableFrom),
       availableUntil = Value(availableUntil);
  static Insertable<LocalOffer> custom({
    Expression<String>? id,
    Expression<int>? ownerId,
    Expression<String>? productName,
    Expression<String>? category,
    Expression<String>? unit,
    Expression<int>? estimatedQuantityHundredths,
    Expression<int>? availableQuantityHundredths,
    Expression<int>? unitPriceCents,
    Expression<String>? perishability,
    Expression<String>? availableFrom,
    Expression<String>? availableUntil,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (productName != null) 'product_name': productName,
      if (category != null) 'category': category,
      if (unit != null) 'unit': unit,
      if (estimatedQuantityHundredths != null)
        'estimated_quantity_hundredths': estimatedQuantityHundredths,
      if (availableQuantityHundredths != null)
        'available_quantity_hundredths': availableQuantityHundredths,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (perishability != null) 'perishability': perishability,
      if (availableFrom != null) 'available_from': availableFrom,
      if (availableUntil != null) 'available_until': availableUntil,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalOffersCompanion copyWith({
    Value<String>? id,
    Value<int?>? ownerId,
    Value<String>? productName,
    Value<String>? category,
    Value<String>? unit,
    Value<int>? estimatedQuantityHundredths,
    Value<int>? availableQuantityHundredths,
    Value<int>? unitPriceCents,
    Value<OfferPerishability>? perishability,
    Value<String>? availableFrom,
    Value<String>? availableUntil,
    Value<OfferSyncStatus>? syncStatus,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalOffersCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      estimatedQuantityHundredths:
          estimatedQuantityHundredths ?? this.estimatedQuantityHundredths,
      availableQuantityHundredths:
          availableQuantityHundredths ?? this.availableQuantityHundredths,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      perishability: perishability ?? this.perishability,
      availableFrom: availableFrom ?? this.availableFrom,
      availableUntil: availableUntil ?? this.availableUntil,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (estimatedQuantityHundredths.present) {
      map['estimated_quantity_hundredths'] = Variable<int>(
        estimatedQuantityHundredths.value,
      );
    }
    if (availableQuantityHundredths.present) {
      map['available_quantity_hundredths'] = Variable<int>(
        availableQuantityHundredths.value,
      );
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (perishability.present) {
      map['perishability'] = Variable<String>(
        $LocalOffersTable.$converterperishability.toSql(perishability.value),
      );
    }
    if (availableFrom.present) {
      map['available_from'] = Variable<String>(availableFrom.value);
    }
    if (availableUntil.present) {
      map['available_until'] = Variable<String>(availableUntil.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $LocalOffersTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalOffersCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('productName: $productName, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('estimatedQuantityHundredths: $estimatedQuantityHundredths, ')
          ..write('availableQuantityHundredths: $availableQuantityHundredths, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('perishability: $perishability, ')
          ..write('availableFrom: $availableFrom, ')
          ..write('availableUntil: $availableUntil, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations
    with TableInfo<$PendingOperationsTable, PendingOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<PendingOperationType, String>
  type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<PendingOperationType>($PendingOperationsTable.$convertertype);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    type,
    entityId,
    payload,
    ownerId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {type, entityId};
  @override
  PendingOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperation(
      type: $PendingOperationsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PendingOperationType, String, String>
  $convertertype = const EnumNameConverter<PendingOperationType>(
    PendingOperationType.values,
  );
}

class PendingOperation extends DataClass
    implements Insertable<PendingOperation> {
  final PendingOperationType type;
  final String entityId;
  final String? payload;
  final int? ownerId;
  final DateTime createdAt;
  const PendingOperation({
    required this.type,
    required this.entityId,
    this.payload,
    this.ownerId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['type'] = Variable<String>(
        $PendingOperationsTable.$convertertype.toSql(type),
      );
    }
    map['entity_id'] = Variable<String>(entityId);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<int>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      type: Value(type),
      entityId: Value(entityId),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
    );
  }

  factory PendingOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperation(
      type: $PendingOperationsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      entityId: serializer.fromJson<String>(json['entityId']),
      payload: serializer.fromJson<String?>(json['payload']),
      ownerId: serializer.fromJson<int?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type': serializer.toJson<String>(
        $PendingOperationsTable.$convertertype.toJson(type),
      ),
      'entityId': serializer.toJson<String>(entityId),
      'payload': serializer.toJson<String?>(payload),
      'ownerId': serializer.toJson<int?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingOperation copyWith({
    PendingOperationType? type,
    String? entityId,
    Value<String?> payload = const Value.absent(),
    Value<int?> ownerId = const Value.absent(),
    DateTime? createdAt,
  }) => PendingOperation(
    type: type ?? this.type,
    entityId: entityId ?? this.entityId,
    payload: payload.present ? payload.value : this.payload,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingOperation copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperation(
      type: data.type.present ? data.type.value : this.type,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payload: data.payload.present ? data.payload.value : this.payload,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperation(')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(type, entityId, payload, ownerId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperation &&
          other.type == this.type &&
          other.entityId == this.entityId &&
          other.payload == this.payload &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt);
}

class PendingOperationsCompanion extends UpdateCompanion<PendingOperation> {
  final Value<PendingOperationType> type;
  final Value<String> entityId;
  final Value<String?> payload;
  final Value<int?> ownerId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PendingOperationsCompanion({
    this.type = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payload = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    required PendingOperationType type,
    required String entityId,
    this.payload = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type),
       entityId = Value(entityId);
  static Insertable<PendingOperation> custom({
    Expression<String>? type,
    Expression<String>? entityId,
    Expression<String>? payload,
    Expression<int>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (type != null) 'type': type,
      if (entityId != null) 'entity_id': entityId,
      if (payload != null) 'payload': payload,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<PendingOperationType>? type,
    Value<String>? entityId,
    Value<String?>? payload,
    Value<int?>? ownerId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PendingOperationsCompanion(
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      payload: payload ?? this.payload,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (type.present) {
      map['type'] = Variable<String>(
        $PendingOperationsTable.$convertertype.toSql(type.value),
      );
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedOffersTable extends CachedOffers
    with TableInfo<$CachedOffersTable, CachedOffer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedOffersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offerIdMeta = const VerificationMeta(
    'offerId',
  );
  @override
  late final GeneratedColumn<String> offerId = GeneratedColumn<String>(
    'offer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, offerId, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_offers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedOffer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('offer_id')) {
      context.handle(
        _offerIdMeta,
        offerId.isAcceptableOrUnknown(data['offer_id']!, _offerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_offerIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, offerId};
  @override
  CachedOffer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedOffer(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      )!,
      offerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}offer_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedOffersTable createAlias(String alias) {
    return $CachedOffersTable(attachedDatabase, alias);
  }
}

class CachedOffer extends DataClass implements Insertable<CachedOffer> {
  final int ownerId;
  final String offerId;
  final String payload;
  const CachedOffer({
    required this.ownerId,
    required this.offerId,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<int>(ownerId);
    map['offer_id'] = Variable<String>(offerId);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedOffersCompanion toCompanion(bool nullToAbsent) {
    return CachedOffersCompanion(
      ownerId: Value(ownerId),
      offerId: Value(offerId),
      payload: Value(payload),
    );
  }

  factory CachedOffer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedOffer(
      ownerId: serializer.fromJson<int>(json['ownerId']),
      offerId: serializer.fromJson<String>(json['offerId']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<int>(ownerId),
      'offerId': serializer.toJson<String>(offerId),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedOffer copyWith({int? ownerId, String? offerId, String? payload}) =>
      CachedOffer(
        ownerId: ownerId ?? this.ownerId,
        offerId: offerId ?? this.offerId,
        payload: payload ?? this.payload,
      );
  CachedOffer copyWithCompanion(CachedOffersCompanion data) {
    return CachedOffer(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      offerId: data.offerId.present ? data.offerId.value : this.offerId,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedOffer(')
          ..write('ownerId: $ownerId, ')
          ..write('offerId: $offerId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, offerId, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedOffer &&
          other.ownerId == this.ownerId &&
          other.offerId == this.offerId &&
          other.payload == this.payload);
}

class CachedOffersCompanion extends UpdateCompanion<CachedOffer> {
  final Value<int> ownerId;
  final Value<String> offerId;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedOffersCompanion({
    this.ownerId = const Value.absent(),
    this.offerId = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedOffersCompanion.insert({
    required int ownerId,
    required String offerId,
    required String payload,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       offerId = Value(offerId),
       payload = Value(payload);
  static Insertable<CachedOffer> custom({
    Expression<int>? ownerId,
    Expression<String>? offerId,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (offerId != null) 'offer_id': offerId,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedOffersCompanion copyWith({
    Value<int>? ownerId,
    Value<String>? offerId,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedOffersCompanion(
      ownerId: ownerId ?? this.ownerId,
      offerId: offerId ?? this.offerId,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (offerId.present) {
      map['offer_id'] = Variable<String>(offerId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedOffersCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('offerId: $offerId, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $LocalOffersTable localOffers = $LocalOffersTable(this);
  late final $PendingOperationsTable pendingOperations =
      $PendingOperationsTable(this);
  late final $CachedOffersTable cachedOffers = $CachedOffersTable(this);
  late final Index pendingOperationsCreatedAt = Index(
    'pending_operations_created_at',
    'CREATE INDEX pending_operations_created_at ON pending_operations (created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localOffers,
    pendingOperations,
    cachedOffers,
    pendingOperationsCreatedAt,
  ];
}

typedef $$LocalOffersTableCreateCompanionBuilder =
    LocalOffersCompanion Function({
      required String id,
      Value<int?> ownerId,
      required String productName,
      required String category,
      required String unit,
      required int estimatedQuantityHundredths,
      required int availableQuantityHundredths,
      required int unitPriceCents,
      required OfferPerishability perishability,
      required String availableFrom,
      required String availableUntil,
      Value<OfferSyncStatus> syncStatus,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$LocalOffersTableUpdateCompanionBuilder =
    LocalOffersCompanion Function({
      Value<String> id,
      Value<int?> ownerId,
      Value<String> productName,
      Value<String> category,
      Value<String> unit,
      Value<int> estimatedQuantityHundredths,
      Value<int> availableQuantityHundredths,
      Value<int> unitPriceCents,
      Value<OfferPerishability> perishability,
      Value<String> availableFrom,
      Value<String> availableUntil,
      Value<OfferSyncStatus> syncStatus,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$LocalOffersTableFilterComposer
    extends Composer<_$LocalDatabase, $LocalOffersTable> {
  $$LocalOffersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedQuantityHundredths => $composableBuilder(
    column: $table.estimatedQuantityHundredths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableQuantityHundredths => $composableBuilder(
    column: $table.availableQuantityHundredths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OfferPerishability, OfferPerishability, String>
  get perishability => $composableBuilder(
    column: $table.perishability,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availableUntil => $composableBuilder(
    column: $table.availableUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OfferSyncStatus, OfferSyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalOffersTableOrderingComposer
    extends Composer<_$LocalDatabase, $LocalOffersTable> {
  $$LocalOffersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedQuantityHundredths => $composableBuilder(
    column: $table.estimatedQuantityHundredths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableQuantityHundredths => $composableBuilder(
    column: $table.availableQuantityHundredths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get perishability => $composableBuilder(
    column: $table.perishability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableUntil => $composableBuilder(
    column: $table.availableUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalOffersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $LocalOffersTable> {
  $$LocalOffersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get estimatedQuantityHundredths => $composableBuilder(
    column: $table.estimatedQuantityHundredths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableQuantityHundredths => $composableBuilder(
    column: $table.availableQuantityHundredths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OfferPerishability, String>
  get perishability => $composableBuilder(
    column: $table.perishability,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availableUntil => $composableBuilder(
    column: $table.availableUntil,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OfferSyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalOffersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $LocalOffersTable,
          LocalOffer,
          $$LocalOffersTableFilterComposer,
          $$LocalOffersTableOrderingComposer,
          $$LocalOffersTableAnnotationComposer,
          $$LocalOffersTableCreateCompanionBuilder,
          $$LocalOffersTableUpdateCompanionBuilder,
          (
            LocalOffer,
            BaseReferences<_$LocalDatabase, $LocalOffersTable, LocalOffer>,
          ),
          LocalOffer,
          PrefetchHooks Function()
        > {
  $$LocalOffersTableTableManager(_$LocalDatabase db, $LocalOffersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalOffersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalOffersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalOffersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> estimatedQuantityHundredths = const Value.absent(),
                Value<int> availableQuantityHundredths = const Value.absent(),
                Value<int> unitPriceCents = const Value.absent(),
                Value<OfferPerishability> perishability = const Value.absent(),
                Value<String> availableFrom = const Value.absent(),
                Value<String> availableUntil = const Value.absent(),
                Value<OfferSyncStatus> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalOffersCompanion(
                id: id,
                ownerId: ownerId,
                productName: productName,
                category: category,
                unit: unit,
                estimatedQuantityHundredths: estimatedQuantityHundredths,
                availableQuantityHundredths: availableQuantityHundredths,
                unitPriceCents: unitPriceCents,
                perishability: perishability,
                availableFrom: availableFrom,
                availableUntil: availableUntil,
                syncStatus: syncStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> ownerId = const Value.absent(),
                required String productName,
                required String category,
                required String unit,
                required int estimatedQuantityHundredths,
                required int availableQuantityHundredths,
                required int unitPriceCents,
                required OfferPerishability perishability,
                required String availableFrom,
                required String availableUntil,
                Value<OfferSyncStatus> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalOffersCompanion.insert(
                id: id,
                ownerId: ownerId,
                productName: productName,
                category: category,
                unit: unit,
                estimatedQuantityHundredths: estimatedQuantityHundredths,
                availableQuantityHundredths: availableQuantityHundredths,
                unitPriceCents: unitPriceCents,
                perishability: perishability,
                availableFrom: availableFrom,
                availableUntil: availableUntil,
                syncStatus: syncStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalOffersTable, LocalOffer>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $LocalOffersTable,
                    LocalOffer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalOffersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $LocalOffersTable,
      LocalOffer,
      $$LocalOffersTableFilterComposer,
      $$LocalOffersTableOrderingComposer,
      $$LocalOffersTableAnnotationComposer,
      $$LocalOffersTableCreateCompanionBuilder,
      $$LocalOffersTableUpdateCompanionBuilder,
      (
        LocalOffer,
        BaseReferences<_$LocalDatabase, $LocalOffersTable, LocalOffer>,
      ),
      LocalOffer,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder =
    PendingOperationsCompanion Function({
      required PendingOperationType type,
      required String entityId,
      Value<String?> payload,
      Value<int?> ownerId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$PendingOperationsTableUpdateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<PendingOperationType> type,
      Value<String> entityId,
      Value<String?> payload,
      Value<int?> ownerId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PendingOperationsTableFilterComposer
    extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<
    PendingOperationType,
    PendingOperationType,
    String
  >
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingOperationsTableOrderingComposer
    extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingOperationsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<PendingOperationType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PendingOperationsTable,
          PendingOperation,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (
            PendingOperation,
            BaseReferences<
              _$LocalDatabase,
              $PendingOperationsTable,
              PendingOperation
            >,
          ),
          PendingOperation,
          PrefetchHooks Function()
        > {
  $$PendingOperationsTableTableManager(
    _$LocalDatabase db,
    $PendingOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<PendingOperationType> type = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion(
                type: type,
                entityId: entityId,
                payload: payload,
                ownerId: ownerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required PendingOperationType type,
                required String entityId,
                Value<String?> payload = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion.insert(
                type: type,
                entityId: entityId,
                payload: payload,
                ownerId: ownerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOperationsTable, PendingOperation>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $PendingOperationsTable,
                    PendingOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PendingOperationsTable,
      PendingOperation,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (
        PendingOperation,
        BaseReferences<
          _$LocalDatabase,
          $PendingOperationsTable,
          PendingOperation
        >,
      ),
      PendingOperation,
      PrefetchHooks Function()
    >;
typedef $$CachedOffersTableCreateCompanionBuilder =
    CachedOffersCompanion Function({
      required int ownerId,
      required String offerId,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedOffersTableUpdateCompanionBuilder =
    CachedOffersCompanion Function({
      Value<int> ownerId,
      Value<String> offerId,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedOffersTableFilterComposer
    extends Composer<_$LocalDatabase, $CachedOffersTable> {
  $$CachedOffersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offerId => $composableBuilder(
    column: $table.offerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedOffersTableOrderingComposer
    extends Composer<_$LocalDatabase, $CachedOffersTable> {
  $$CachedOffersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offerId => $composableBuilder(
    column: $table.offerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedOffersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CachedOffersTable> {
  $$CachedOffersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get offerId =>
      $composableBuilder(column: $table.offerId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedOffersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CachedOffersTable,
          CachedOffer,
          $$CachedOffersTableFilterComposer,
          $$CachedOffersTableOrderingComposer,
          $$CachedOffersTableAnnotationComposer,
          $$CachedOffersTableCreateCompanionBuilder,
          $$CachedOffersTableUpdateCompanionBuilder,
          (
            CachedOffer,
            BaseReferences<_$LocalDatabase, $CachedOffersTable, CachedOffer>,
          ),
          CachedOffer,
          PrefetchHooks Function()
        > {
  $$CachedOffersTableTableManager(_$LocalDatabase db, $CachedOffersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedOffersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedOffersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedOffersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ownerId = const Value.absent(),
                Value<String> offerId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedOffersCompanion(
                ownerId: ownerId,
                offerId: offerId,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int ownerId,
                required String offerId,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedOffersCompanion.insert(
                ownerId: ownerId,
                offerId: offerId,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedOffersTable, CachedOffer>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $CachedOffersTable,
                    CachedOffer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedOffersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CachedOffersTable,
      CachedOffer,
      $$CachedOffersTableFilterComposer,
      $$CachedOffersTableOrderingComposer,
      $$CachedOffersTableAnnotationComposer,
      $$CachedOffersTableCreateCompanionBuilder,
      $$CachedOffersTableUpdateCompanionBuilder,
      (
        CachedOffer,
        BaseReferences<_$LocalDatabase, $CachedOffersTable, CachedOffer>,
      ),
      CachedOffer,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$LocalOffersTableTableManager get localOffers =>
      $$LocalOffersTableTableManager(_db, _db.localOffers);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
  $$CachedOffersTableTableManager get cachedOffers =>
      $$CachedOffersTableTableManager(_db, _db.cachedOffers);
}
