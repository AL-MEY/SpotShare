// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PendingSpotsTable extends PendingSpots
    with TableInfo<$PendingSpotsTable, PendingSpotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSpotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _spotIdMeta = const VerificationMeta('spotId');
  @override
  late final GeneratedColumn<String> spotId = GeneratedColumn<String>(
    'spot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMillisMeta = const VerificationMeta(
    'queuedAtMillis',
  );
  @override
  late final GeneratedColumn<int> queuedAtMillis = GeneratedColumn<int>(
    'queued_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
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
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> photoNames =
      GeneratedColumn<String>(
        'photo_names',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($PendingSpotsTable.$converterphotoNames);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($PendingSpotsTable.$convertertags);
  @override
  List<GeneratedColumn> get $columns => [
    spotId,
    authorId,
    queuedAtMillis,
    status,
    title,
    description,
    category,
    address,
    latitude,
    longitude,
    photoNames,
    tags,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_spots';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSpotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('spot_id')) {
      context.handle(
        _spotIdMeta,
        spotId.isAcceptableOrUnknown(data['spot_id']!, _spotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spotIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('queued_at_millis')) {
      context.handle(
        _queuedAtMillisMeta,
        queuedAtMillis.isAcceptableOrUnknown(
          data['queued_at_millis']!,
          _queuedAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMillisMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {spotId};
  @override
  PendingSpotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSpotRow(
      spotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spot_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      queuedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queued_at_millis'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      photoNames: $PendingSpotsTable.$converterphotoNames.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}photo_names'],
        )!,
      ),
      tags: $PendingSpotsTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
    );
  }

  @override
  $PendingSpotsTable createAlias(String alias) {
    return $PendingSpotsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterphotoNames =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertertags =
      const StringListConverter();
}

class PendingSpotRow extends DataClass implements Insertable<PendingSpotRow> {
  final String spotId;
  final String authorId;
  final int queuedAtMillis;
  final String status;
  final String title;
  final String description;
  final String category;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<String> photoNames;
  final List<String> tags;
  const PendingSpotRow({
    required this.spotId,
    required this.authorId,
    required this.queuedAtMillis,
    required this.status,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    this.latitude,
    this.longitude,
    required this.photoNames,
    required this.tags,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['spot_id'] = Variable<String>(spotId);
    map['author_id'] = Variable<String>(authorId);
    map['queued_at_millis'] = Variable<int>(queuedAtMillis);
    map['status'] = Variable<String>(status);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['address'] = Variable<String>(address);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    {
      map['photo_names'] = Variable<String>(
        $PendingSpotsTable.$converterphotoNames.toSql(photoNames),
      );
    }
    {
      map['tags'] = Variable<String>(
        $PendingSpotsTable.$convertertags.toSql(tags),
      );
    }
    return map;
  }

  PendingSpotsCompanion toCompanion(bool nullToAbsent) {
    return PendingSpotsCompanion(
      spotId: Value(spotId),
      authorId: Value(authorId),
      queuedAtMillis: Value(queuedAtMillis),
      status: Value(status),
      title: Value(title),
      description: Value(description),
      category: Value(category),
      address: Value(address),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      photoNames: Value(photoNames),
      tags: Value(tags),
    );
  }

  factory PendingSpotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSpotRow(
      spotId: serializer.fromJson<String>(json['spotId']),
      authorId: serializer.fromJson<String>(json['authorId']),
      queuedAtMillis: serializer.fromJson<int>(json['queuedAtMillis']),
      status: serializer.fromJson<String>(json['status']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      address: serializer.fromJson<String>(json['address']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      photoNames: serializer.fromJson<List<String>>(json['photoNames']),
      tags: serializer.fromJson<List<String>>(json['tags']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'spotId': serializer.toJson<String>(spotId),
      'authorId': serializer.toJson<String>(authorId),
      'queuedAtMillis': serializer.toJson<int>(queuedAtMillis),
      'status': serializer.toJson<String>(status),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'address': serializer.toJson<String>(address),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'photoNames': serializer.toJson<List<String>>(photoNames),
      'tags': serializer.toJson<List<String>>(tags),
    };
  }

  PendingSpotRow copyWith({
    String? spotId,
    String? authorId,
    int? queuedAtMillis,
    String? status,
    String? title,
    String? description,
    String? category,
    String? address,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    List<String>? photoNames,
    List<String>? tags,
  }) => PendingSpotRow(
    spotId: spotId ?? this.spotId,
    authorId: authorId ?? this.authorId,
    queuedAtMillis: queuedAtMillis ?? this.queuedAtMillis,
    status: status ?? this.status,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    address: address ?? this.address,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    photoNames: photoNames ?? this.photoNames,
    tags: tags ?? this.tags,
  );
  PendingSpotRow copyWithCompanion(PendingSpotsCompanion data) {
    return PendingSpotRow(
      spotId: data.spotId.present ? data.spotId.value : this.spotId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      queuedAtMillis: data.queuedAtMillis.present
          ? data.queuedAtMillis.value
          : this.queuedAtMillis,
      status: data.status.present ? data.status.value : this.status,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      address: data.address.present ? data.address.value : this.address,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      photoNames: data.photoNames.present
          ? data.photoNames.value
          : this.photoNames,
      tags: data.tags.present ? data.tags.value : this.tags,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSpotRow(')
          ..write('spotId: $spotId, ')
          ..write('authorId: $authorId, ')
          ..write('queuedAtMillis: $queuedAtMillis, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('photoNames: $photoNames, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    spotId,
    authorId,
    queuedAtMillis,
    status,
    title,
    description,
    category,
    address,
    latitude,
    longitude,
    photoNames,
    tags,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSpotRow &&
          other.spotId == this.spotId &&
          other.authorId == this.authorId &&
          other.queuedAtMillis == this.queuedAtMillis &&
          other.status == this.status &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.address == this.address &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.photoNames == this.photoNames &&
          other.tags == this.tags);
}

class PendingSpotsCompanion extends UpdateCompanion<PendingSpotRow> {
  final Value<String> spotId;
  final Value<String> authorId;
  final Value<int> queuedAtMillis;
  final Value<String> status;
  final Value<String> title;
  final Value<String> description;
  final Value<String> category;
  final Value<String> address;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<List<String>> photoNames;
  final Value<List<String>> tags;
  final Value<int> rowid;
  const PendingSpotsCompanion({
    this.spotId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.queuedAtMillis = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.address = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.photoNames = const Value.absent(),
    this.tags = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSpotsCompanion.insert({
    required String spotId,
    required String authorId,
    required int queuedAtMillis,
    required String status,
    required String title,
    required String description,
    required String category,
    required String address,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    required List<String> photoNames,
    required List<String> tags,
    this.rowid = const Value.absent(),
  }) : spotId = Value(spotId),
       authorId = Value(authorId),
       queuedAtMillis = Value(queuedAtMillis),
       status = Value(status),
       title = Value(title),
       description = Value(description),
       category = Value(category),
       address = Value(address),
       photoNames = Value(photoNames),
       tags = Value(tags);
  static Insertable<PendingSpotRow> custom({
    Expression<String>? spotId,
    Expression<String>? authorId,
    Expression<int>? queuedAtMillis,
    Expression<String>? status,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? address,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? photoNames,
    Expression<String>? tags,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (spotId != null) 'spot_id': spotId,
      if (authorId != null) 'author_id': authorId,
      if (queuedAtMillis != null) 'queued_at_millis': queuedAtMillis,
      if (status != null) 'status': status,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (photoNames != null) 'photo_names': photoNames,
      if (tags != null) 'tags': tags,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSpotsCompanion copyWith({
    Value<String>? spotId,
    Value<String>? authorId,
    Value<int>? queuedAtMillis,
    Value<String>? status,
    Value<String>? title,
    Value<String>? description,
    Value<String>? category,
    Value<String>? address,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<List<String>>? photoNames,
    Value<List<String>>? tags,
    Value<int>? rowid,
  }) {
    return PendingSpotsCompanion(
      spotId: spotId ?? this.spotId,
      authorId: authorId ?? this.authorId,
      queuedAtMillis: queuedAtMillis ?? this.queuedAtMillis,
      status: status ?? this.status,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoNames: photoNames ?? this.photoNames,
      tags: tags ?? this.tags,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (spotId.present) {
      map['spot_id'] = Variable<String>(spotId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (queuedAtMillis.present) {
      map['queued_at_millis'] = Variable<int>(queuedAtMillis.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (photoNames.present) {
      map['photo_names'] = Variable<String>(
        $PendingSpotsTable.$converterphotoNames.toSql(photoNames.value),
      );
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $PendingSpotsTable.$convertertags.toSql(tags.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSpotsCompanion(')
          ..write('spotId: $spotId, ')
          ..write('authorId: $authorId, ')
          ..write('queuedAtMillis: $queuedAtMillis, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('photoNames: $photoNames, ')
          ..write('tags: $tags, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PendingSpotsTable pendingSpots = $PendingSpotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [pendingSpots];
}

typedef $$PendingSpotsTableCreateCompanionBuilder =
    PendingSpotsCompanion Function({
      required String spotId,
      required String authorId,
      required int queuedAtMillis,
      required String status,
      required String title,
      required String description,
      required String category,
      required String address,
      Value<double?> latitude,
      Value<double?> longitude,
      required List<String> photoNames,
      required List<String> tags,
      Value<int> rowid,
    });
typedef $$PendingSpotsTableUpdateCompanionBuilder =
    PendingSpotsCompanion Function({
      Value<String> spotId,
      Value<String> authorId,
      Value<int> queuedAtMillis,
      Value<String> status,
      Value<String> title,
      Value<String> description,
      Value<String> category,
      Value<String> address,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<List<String>> photoNames,
      Value<List<String>> tags,
      Value<int> rowid,
    });

class $$PendingSpotsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSpotsTable> {
  $$PendingSpotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuedAtMillis => $composableBuilder(
    column: $table.queuedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get photoNames => $composableBuilder(
    column: $table.photoNames,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PendingSpotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSpotsTable> {
  $$PendingSpotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuedAtMillis => $composableBuilder(
    column: $table.queuedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoNames => $composableBuilder(
    column: $table.photoNames,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingSpotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSpotsTable> {
  $$PendingSpotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get spotId =>
      $composableBuilder(column: $table.spotId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<int> get queuedAtMillis => $composableBuilder(
    column: $table.queuedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get photoNames =>
      $composableBuilder(
        column: $table.photoNames,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);
}

class $$PendingSpotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingSpotsTable,
          PendingSpotRow,
          $$PendingSpotsTableFilterComposer,
          $$PendingSpotsTableOrderingComposer,
          $$PendingSpotsTableAnnotationComposer,
          $$PendingSpotsTableCreateCompanionBuilder,
          $$PendingSpotsTableUpdateCompanionBuilder,
          (
            PendingSpotRow,
            BaseReferences<_$AppDatabase, $PendingSpotsTable, PendingSpotRow>,
          ),
          PendingSpotRow,
          PrefetchHooks Function()
        > {
  $$PendingSpotsTableTableManager(_$AppDatabase db, $PendingSpotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSpotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSpotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSpotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> spotId = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<int> queuedAtMillis = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<List<String>> photoNames = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSpotsCompanion(
                spotId: spotId,
                authorId: authorId,
                queuedAtMillis: queuedAtMillis,
                status: status,
                title: title,
                description: description,
                category: category,
                address: address,
                latitude: latitude,
                longitude: longitude,
                photoNames: photoNames,
                tags: tags,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String spotId,
                required String authorId,
                required int queuedAtMillis,
                required String status,
                required String title,
                required String description,
                required String category,
                required String address,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                required List<String> photoNames,
                required List<String> tags,
                Value<int> rowid = const Value.absent(),
              }) => PendingSpotsCompanion.insert(
                spotId: spotId,
                authorId: authorId,
                queuedAtMillis: queuedAtMillis,
                status: status,
                title: title,
                description: description,
                category: category,
                address: address,
                latitude: latitude,
                longitude: longitude,
                photoNames: photoNames,
                tags: tags,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingSpotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingSpotsTable,
      PendingSpotRow,
      $$PendingSpotsTableFilterComposer,
      $$PendingSpotsTableOrderingComposer,
      $$PendingSpotsTableAnnotationComposer,
      $$PendingSpotsTableCreateCompanionBuilder,
      $$PendingSpotsTableUpdateCompanionBuilder,
      (
        PendingSpotRow,
        BaseReferences<_$AppDatabase, $PendingSpotsTable, PendingSpotRow>,
      ),
      PendingSpotRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PendingSpotsTableTableManager get pendingSpots =>
      $$PendingSpotsTableTableManager(_db, _db.pendingSpots);
}
