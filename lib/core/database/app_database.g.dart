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

class $SpotsTable extends Spots with TableInfo<$SpotsTable, SpotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geohashMeta = const VerificationMeta(
    'geohash',
  );
  @override
  late final GeneratedColumn<String> geohash = GeneratedColumn<String>(
    'geohash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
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
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _averageRatingMeta = const VerificationMeta(
    'averageRating',
  );
  @override
  late final GeneratedColumn<double> averageRating = GeneratedColumn<double>(
    'average_rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingCountMeta = const VerificationMeta(
    'ratingCount',
  );
  @override
  late final GeneratedColumn<int> ratingCount = GeneratedColumn<int>(
    'rating_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favoriteCountMeta = const VerificationMeta(
    'favoriteCount',
  );
  @override
  late final GeneratedColumn<int> favoriteCount = GeneratedColumn<int>(
    'favorite_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oneStarMeta = const VerificationMeta(
    'oneStar',
  );
  @override
  late final GeneratedColumn<int> oneStar = GeneratedColumn<int>(
    'one_star',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _twoStarsMeta = const VerificationMeta(
    'twoStars',
  );
  @override
  late final GeneratedColumn<int> twoStars = GeneratedColumn<int>(
    'two_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threeStarsMeta = const VerificationMeta(
    'threeStars',
  );
  @override
  late final GeneratedColumn<int> threeStars = GeneratedColumn<int>(
    'three_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fourStarsMeta = const VerificationMeta(
    'fourStars',
  );
  @override
  late final GeneratedColumn<int> fourStars = GeneratedColumn<int>(
    'four_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fiveStarsMeta = const VerificationMeta(
    'fiveStars',
  );
  @override
  late final GeneratedColumn<int> fiveStars = GeneratedColumn<int>(
    'five_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    category,
    address,
    latitude,
    longitude,
    geohash,
    mediaJson,
    tagsJson,
    authorId,
    createdAtMicros,
    averageRating,
    ratingCount,
    favoriteCount,
    oneStar,
    twoStars,
    threeStars,
    fourStars,
    fiveStars,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spots';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('geohash')) {
      context.handle(
        _geohashMeta,
        geohash.isAcceptableOrUnknown(data['geohash']!, _geohashMeta),
      );
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaJsonMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('average_rating')) {
      context.handle(
        _averageRatingMeta,
        averageRating.isAcceptableOrUnknown(
          data['average_rating']!,
          _averageRatingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_averageRatingMeta);
    }
    if (data.containsKey('rating_count')) {
      context.handle(
        _ratingCountMeta,
        ratingCount.isAcceptableOrUnknown(
          data['rating_count']!,
          _ratingCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ratingCountMeta);
    }
    if (data.containsKey('favorite_count')) {
      context.handle(
        _favoriteCountMeta,
        favoriteCount.isAcceptableOrUnknown(
          data['favorite_count']!,
          _favoriteCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_favoriteCountMeta);
    }
    if (data.containsKey('one_star')) {
      context.handle(
        _oneStarMeta,
        oneStar.isAcceptableOrUnknown(data['one_star']!, _oneStarMeta),
      );
    } else if (isInserting) {
      context.missing(_oneStarMeta);
    }
    if (data.containsKey('two_stars')) {
      context.handle(
        _twoStarsMeta,
        twoStars.isAcceptableOrUnknown(data['two_stars']!, _twoStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_twoStarsMeta);
    }
    if (data.containsKey('three_stars')) {
      context.handle(
        _threeStarsMeta,
        threeStars.isAcceptableOrUnknown(data['three_stars']!, _threeStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_threeStarsMeta);
    }
    if (data.containsKey('four_stars')) {
      context.handle(
        _fourStarsMeta,
        fourStars.isAcceptableOrUnknown(data['four_stars']!, _fourStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_fourStarsMeta);
    }
    if (data.containsKey('five_stars')) {
      context.handle(
        _fiveStarsMeta,
        fiveStars.isAcceptableOrUnknown(data['five_stars']!, _fiveStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_fiveStarsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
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
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      geohash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geohash'],
      ),
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      averageRating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}average_rating'],
      )!,
      ratingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating_count'],
      )!,
      favoriteCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}favorite_count'],
      )!,
      oneStar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}one_star'],
      )!,
      twoStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}two_stars'],
      )!,
      threeStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}three_stars'],
      )!,
      fourStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}four_stars'],
      )!,
      fiveStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}five_stars'],
      )!,
    );
  }

  @override
  $SpotsTable createAlias(String alias) {
    return $SpotsTable(attachedDatabase, alias);
  }
}

class SpotRow extends DataClass implements Insertable<SpotRow> {
  final String id;
  final String title;
  final String description;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final String? geohash;
  final String mediaJson;
  final String tagsJson;
  final String authorId;
  final int createdAtMicros;
  final double averageRating;
  final int ratingCount;
  final int favoriteCount;
  final int oneStar;
  final int twoStars;
  final int threeStars;
  final int fourStars;
  final int fiveStars;
  const SpotRow({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.geohash,
    required this.mediaJson,
    required this.tagsJson,
    required this.authorId,
    required this.createdAtMicros,
    required this.averageRating,
    required this.ratingCount,
    required this.favoriteCount,
    required this.oneStar,
    required this.twoStars,
    required this.threeStars,
    required this.fourStars,
    required this.fiveStars,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['address'] = Variable<String>(address);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || geohash != null) {
      map['geohash'] = Variable<String>(geohash);
    }
    map['media_json'] = Variable<String>(mediaJson);
    map['tags_json'] = Variable<String>(tagsJson);
    map['author_id'] = Variable<String>(authorId);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['average_rating'] = Variable<double>(averageRating);
    map['rating_count'] = Variable<int>(ratingCount);
    map['favorite_count'] = Variable<int>(favoriteCount);
    map['one_star'] = Variable<int>(oneStar);
    map['two_stars'] = Variable<int>(twoStars);
    map['three_stars'] = Variable<int>(threeStars);
    map['four_stars'] = Variable<int>(fourStars);
    map['five_stars'] = Variable<int>(fiveStars);
    return map;
  }

  SpotsCompanion toCompanion(bool nullToAbsent) {
    return SpotsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      category: Value(category),
      address: Value(address),
      latitude: Value(latitude),
      longitude: Value(longitude),
      geohash: geohash == null && nullToAbsent
          ? const Value.absent()
          : Value(geohash),
      mediaJson: Value(mediaJson),
      tagsJson: Value(tagsJson),
      authorId: Value(authorId),
      createdAtMicros: Value(createdAtMicros),
      averageRating: Value(averageRating),
      ratingCount: Value(ratingCount),
      favoriteCount: Value(favoriteCount),
      oneStar: Value(oneStar),
      twoStars: Value(twoStars),
      threeStars: Value(threeStars),
      fourStars: Value(fourStars),
      fiveStars: Value(fiveStars),
    );
  }

  factory SpotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpotRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      address: serializer.fromJson<String>(json['address']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      geohash: serializer.fromJson<String?>(json['geohash']),
      mediaJson: serializer.fromJson<String>(json['mediaJson']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      authorId: serializer.fromJson<String>(json['authorId']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      averageRating: serializer.fromJson<double>(json['averageRating']),
      ratingCount: serializer.fromJson<int>(json['ratingCount']),
      favoriteCount: serializer.fromJson<int>(json['favoriteCount']),
      oneStar: serializer.fromJson<int>(json['oneStar']),
      twoStars: serializer.fromJson<int>(json['twoStars']),
      threeStars: serializer.fromJson<int>(json['threeStars']),
      fourStars: serializer.fromJson<int>(json['fourStars']),
      fiveStars: serializer.fromJson<int>(json['fiveStars']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'address': serializer.toJson<String>(address),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'geohash': serializer.toJson<String?>(geohash),
      'mediaJson': serializer.toJson<String>(mediaJson),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'authorId': serializer.toJson<String>(authorId),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'averageRating': serializer.toJson<double>(averageRating),
      'ratingCount': serializer.toJson<int>(ratingCount),
      'favoriteCount': serializer.toJson<int>(favoriteCount),
      'oneStar': serializer.toJson<int>(oneStar),
      'twoStars': serializer.toJson<int>(twoStars),
      'threeStars': serializer.toJson<int>(threeStars),
      'fourStars': serializer.toJson<int>(fourStars),
      'fiveStars': serializer.toJson<int>(fiveStars),
    };
  }

  SpotRow copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    Value<String?> geohash = const Value.absent(),
    String? mediaJson,
    String? tagsJson,
    String? authorId,
    int? createdAtMicros,
    double? averageRating,
    int? ratingCount,
    int? favoriteCount,
    int? oneStar,
    int? twoStars,
    int? threeStars,
    int? fourStars,
    int? fiveStars,
  }) => SpotRow(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    address: address ?? this.address,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    geohash: geohash.present ? geohash.value : this.geohash,
    mediaJson: mediaJson ?? this.mediaJson,
    tagsJson: tagsJson ?? this.tagsJson,
    authorId: authorId ?? this.authorId,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    averageRating: averageRating ?? this.averageRating,
    ratingCount: ratingCount ?? this.ratingCount,
    favoriteCount: favoriteCount ?? this.favoriteCount,
    oneStar: oneStar ?? this.oneStar,
    twoStars: twoStars ?? this.twoStars,
    threeStars: threeStars ?? this.threeStars,
    fourStars: fourStars ?? this.fourStars,
    fiveStars: fiveStars ?? this.fiveStars,
  );
  SpotRow copyWithCompanion(SpotsCompanion data) {
    return SpotRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      address: data.address.present ? data.address.value : this.address,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      geohash: data.geohash.present ? data.geohash.value : this.geohash,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      averageRating: data.averageRating.present
          ? data.averageRating.value
          : this.averageRating,
      ratingCount: data.ratingCount.present
          ? data.ratingCount.value
          : this.ratingCount,
      favoriteCount: data.favoriteCount.present
          ? data.favoriteCount.value
          : this.favoriteCount,
      oneStar: data.oneStar.present ? data.oneStar.value : this.oneStar,
      twoStars: data.twoStars.present ? data.twoStars.value : this.twoStars,
      threeStars: data.threeStars.present
          ? data.threeStars.value
          : this.threeStars,
      fourStars: data.fourStars.present ? data.fourStars.value : this.fourStars,
      fiveStars: data.fiveStars.present ? data.fiveStars.value : this.fiveStars,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpotRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('geohash: $geohash, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('authorId: $authorId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('averageRating: $averageRating, ')
          ..write('ratingCount: $ratingCount, ')
          ..write('favoriteCount: $favoriteCount, ')
          ..write('oneStar: $oneStar, ')
          ..write('twoStars: $twoStars, ')
          ..write('threeStars: $threeStars, ')
          ..write('fourStars: $fourStars, ')
          ..write('fiveStars: $fiveStars')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    address,
    latitude,
    longitude,
    geohash,
    mediaJson,
    tagsJson,
    authorId,
    createdAtMicros,
    averageRating,
    ratingCount,
    favoriteCount,
    oneStar,
    twoStars,
    threeStars,
    fourStars,
    fiveStars,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpotRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.address == this.address &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.geohash == this.geohash &&
          other.mediaJson == this.mediaJson &&
          other.tagsJson == this.tagsJson &&
          other.authorId == this.authorId &&
          other.createdAtMicros == this.createdAtMicros &&
          other.averageRating == this.averageRating &&
          other.ratingCount == this.ratingCount &&
          other.favoriteCount == this.favoriteCount &&
          other.oneStar == this.oneStar &&
          other.twoStars == this.twoStars &&
          other.threeStars == this.threeStars &&
          other.fourStars == this.fourStars &&
          other.fiveStars == this.fiveStars);
}

class SpotsCompanion extends UpdateCompanion<SpotRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> description;
  final Value<String> category;
  final Value<String> address;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String?> geohash;
  final Value<String> mediaJson;
  final Value<String> tagsJson;
  final Value<String> authorId;
  final Value<int> createdAtMicros;
  final Value<double> averageRating;
  final Value<int> ratingCount;
  final Value<int> favoriteCount;
  final Value<int> oneStar;
  final Value<int> twoStars;
  final Value<int> threeStars;
  final Value<int> fourStars;
  final Value<int> fiveStars;
  final Value<int> rowid;
  const SpotsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.address = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.geohash = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.authorId = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.averageRating = const Value.absent(),
    this.ratingCount = const Value.absent(),
    this.favoriteCount = const Value.absent(),
    this.oneStar = const Value.absent(),
    this.twoStars = const Value.absent(),
    this.threeStars = const Value.absent(),
    this.fourStars = const Value.absent(),
    this.fiveStars = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpotsCompanion.insert({
    required String id,
    required String title,
    required String description,
    required String category,
    required String address,
    required double latitude,
    required double longitude,
    this.geohash = const Value.absent(),
    required String mediaJson,
    required String tagsJson,
    required String authorId,
    required int createdAtMicros,
    required double averageRating,
    required int ratingCount,
    required int favoriteCount,
    required int oneStar,
    required int twoStars,
    required int threeStars,
    required int fourStars,
    required int fiveStars,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       description = Value(description),
       category = Value(category),
       address = Value(address),
       latitude = Value(latitude),
       longitude = Value(longitude),
       mediaJson = Value(mediaJson),
       tagsJson = Value(tagsJson),
       authorId = Value(authorId),
       createdAtMicros = Value(createdAtMicros),
       averageRating = Value(averageRating),
       ratingCount = Value(ratingCount),
       favoriteCount = Value(favoriteCount),
       oneStar = Value(oneStar),
       twoStars = Value(twoStars),
       threeStars = Value(threeStars),
       fourStars = Value(fourStars),
       fiveStars = Value(fiveStars);
  static Insertable<SpotRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? address,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? geohash,
    Expression<String>? mediaJson,
    Expression<String>? tagsJson,
    Expression<String>? authorId,
    Expression<int>? createdAtMicros,
    Expression<double>? averageRating,
    Expression<int>? ratingCount,
    Expression<int>? favoriteCount,
    Expression<int>? oneStar,
    Expression<int>? twoStars,
    Expression<int>? threeStars,
    Expression<int>? fourStars,
    Expression<int>? fiveStars,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (geohash != null) 'geohash': geohash,
      if (mediaJson != null) 'media_json': mediaJson,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (authorId != null) 'author_id': authorId,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (averageRating != null) 'average_rating': averageRating,
      if (ratingCount != null) 'rating_count': ratingCount,
      if (favoriteCount != null) 'favorite_count': favoriteCount,
      if (oneStar != null) 'one_star': oneStar,
      if (twoStars != null) 'two_stars': twoStars,
      if (threeStars != null) 'three_stars': threeStars,
      if (fourStars != null) 'four_stars': fourStars,
      if (fiveStars != null) 'five_stars': fiveStars,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpotsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? description,
    Value<String>? category,
    Value<String>? address,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String?>? geohash,
    Value<String>? mediaJson,
    Value<String>? tagsJson,
    Value<String>? authorId,
    Value<int>? createdAtMicros,
    Value<double>? averageRating,
    Value<int>? ratingCount,
    Value<int>? favoriteCount,
    Value<int>? oneStar,
    Value<int>? twoStars,
    Value<int>? threeStars,
    Value<int>? fourStars,
    Value<int>? fiveStars,
    Value<int>? rowid,
  }) {
    return SpotsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      geohash: geohash ?? this.geohash,
      mediaJson: mediaJson ?? this.mediaJson,
      tagsJson: tagsJson ?? this.tagsJson,
      authorId: authorId ?? this.authorId,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      averageRating: averageRating ?? this.averageRating,
      ratingCount: ratingCount ?? this.ratingCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      oneStar: oneStar ?? this.oneStar,
      twoStars: twoStars ?? this.twoStars,
      threeStars: threeStars ?? this.threeStars,
      fourStars: fourStars ?? this.fourStars,
      fiveStars: fiveStars ?? this.fiveStars,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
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
    if (geohash.present) {
      map['geohash'] = Variable<String>(geohash.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (averageRating.present) {
      map['average_rating'] = Variable<double>(averageRating.value);
    }
    if (ratingCount.present) {
      map['rating_count'] = Variable<int>(ratingCount.value);
    }
    if (favoriteCount.present) {
      map['favorite_count'] = Variable<int>(favoriteCount.value);
    }
    if (oneStar.present) {
      map['one_star'] = Variable<int>(oneStar.value);
    }
    if (twoStars.present) {
      map['two_stars'] = Variable<int>(twoStars.value);
    }
    if (threeStars.present) {
      map['three_stars'] = Variable<int>(threeStars.value);
    }
    if (fourStars.present) {
      map['four_stars'] = Variable<int>(fourStars.value);
    }
    if (fiveStars.present) {
      map['five_stars'] = Variable<int>(fiveStars.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpotsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('geohash: $geohash, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('authorId: $authorId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('averageRating: $averageRating, ')
          ..write('ratingCount: $ratingCount, ')
          ..write('favoriteCount: $favoriteCount, ')
          ..write('oneStar: $oneStar, ')
          ..write('twoStars: $twoStars, ')
          ..write('threeStars: $threeStars, ')
          ..write('fourStars: $fourStars, ')
          ..write('fiveStars: $fiveStars, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpotAuthorsTable extends SpotAuthors
    with TableInfo<$SpotAuthorsTable, SpotAuthorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpotAuthorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayName, avatarUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spot_authors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpotAuthorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpotAuthorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpotAuthorRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
    );
  }

  @override
  $SpotAuthorsTable createAlias(String alias) {
    return $SpotAuthorsTable(attachedDatabase, alias);
  }
}

class SpotAuthorRow extends DataClass implements Insertable<SpotAuthorRow> {
  final String id;
  final String displayName;
  final String? avatarUrl;
  const SpotAuthorRow({
    required this.id,
    required this.displayName,
    this.avatarUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    return map;
  }

  SpotAuthorsCompanion toCompanion(bool nullToAbsent) {
    return SpotAuthorsCompanion(
      id: Value(id),
      displayName: Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
    );
  }

  factory SpotAuthorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpotAuthorRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
    };
  }

  SpotAuthorRow copyWith({
    String? id,
    String? displayName,
    Value<String?> avatarUrl = const Value.absent(),
  }) => SpotAuthorRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
  );
  SpotAuthorRow copyWithCompanion(SpotAuthorsCompanion data) {
    return SpotAuthorRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpotAuthorRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, avatarUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpotAuthorRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl);
}

class SpotAuthorsCompanion extends UpdateCompanion<SpotAuthorRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String?> avatarUrl;
  final Value<int> rowid;
  const SpotAuthorsCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpotAuthorsCompanion.insert({
    required String id,
    required String displayName,
    this.avatarUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<SpotAuthorRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpotAuthorsCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String?>? avatarUrl,
    Value<int>? rowid,
  }) {
    return SpotAuthorsCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpotAuthorsCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spotIdMeta = const VerificationMeta('spotId');
  @override
  late final GeneratedColumn<String> spotId = GeneratedColumn<String>(
    'spot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, spotId, createdAtMicros];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('spot_id')) {
      context.handle(
        _spotIdMeta,
        spotId.isAcceptableOrUnknown(data['spot_id']!, _spotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spotIdMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, spotId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      spotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spot_id'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final String userId;
  final String spotId;
  final int createdAtMicros;
  const FavoriteRow({
    required this.userId,
    required this.spotId,
    required this.createdAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['spot_id'] = Variable<String>(spotId);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      userId: Value(userId),
      spotId: Value(spotId),
      createdAtMicros: Value(createdAtMicros),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      userId: serializer.fromJson<String>(json['userId']),
      spotId: serializer.fromJson<String>(json['spotId']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'spotId': serializer.toJson<String>(spotId),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
    };
  }

  FavoriteRow copyWith({
    String? userId,
    String? spotId,
    int? createdAtMicros,
  }) => FavoriteRow(
    userId: userId ?? this.userId,
    spotId: spotId ?? this.spotId,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
  );
  FavoriteRow copyWithCompanion(FavoritesCompanion data) {
    return FavoriteRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      spotId: data.spotId.present ? data.spotId.value : this.spotId,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('userId: $userId, ')
          ..write('spotId: $spotId, ')
          ..write('createdAtMicros: $createdAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, spotId, createdAtMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.userId == this.userId &&
          other.spotId == this.spotId &&
          other.createdAtMicros == this.createdAtMicros);
}

class FavoritesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<String> userId;
  final Value<String> spotId;
  final Value<int> createdAtMicros;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.userId = const Value.absent(),
    this.spotId = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String userId,
    required String spotId,
    required int createdAtMicros,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       spotId = Value(spotId),
       createdAtMicros = Value(createdAtMicros);
  static Insertable<FavoriteRow> custom({
    Expression<String>? userId,
    Expression<String>? spotId,
    Expression<int>? createdAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (spotId != null) 'spot_id': spotId,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? userId,
    Value<String>? spotId,
    Value<int>? createdAtMicros,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      userId: userId ?? this.userId,
      spotId: spotId ?? this.spotId,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (spotId.present) {
      map['spot_id'] = Variable<String>(spotId.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('userId: $userId, ')
          ..write('spotId: $spotId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PendingSpotsTable pendingSpots = $PendingSpotsTable(this);
  late final $SpotsTable spots = $SpotsTable(this);
  late final $SpotAuthorsTable spotAuthors = $SpotAuthorsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pendingSpots,
    spots,
    spotAuthors,
    favorites,
  ];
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
typedef $$SpotsTableCreateCompanionBuilder = SpotsCompanion Function({
  required String id,
  required String title,
  required String description,
  required String category,
  required String address,
  required double latitude,
  required double longitude,
  Value<String?> geohash,
  required String mediaJson,
  required String tagsJson,
  required String authorId,
  required int createdAtMicros,
  required double averageRating,
  required int ratingCount,
  required int favoriteCount,
  required int oneStar,
  required int twoStars,
  required int threeStars,
  required int fourStars,
  required int fiveStars,
  Value<int> rowid,
});
typedef $$SpotsTableUpdateCompanionBuilder = SpotsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> description,
  Value<String> category,
  Value<String> address,
  Value<double> latitude,
  Value<double> longitude,
  Value<String?> geohash,
  Value<String> mediaJson,
  Value<String> tagsJson,
  Value<String> authorId,
  Value<int> createdAtMicros,
  Value<double> averageRating,
  Value<int> ratingCount,
  Value<int> favoriteCount,
  Value<int> oneStar,
  Value<int> twoStars,
  Value<int> threeStars,
  Value<int> fourStars,
  Value<int> fiveStars,
  Value<int> rowid,
});

class $$SpotsTableFilterComposer extends Composer<_$AppDatabase, $SpotsTable> {
  $$SpotsTableFilterComposer({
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

  ColumnFilters<String> get geohash => $composableBuilder(
    column: $table.geohash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get averageRating => $composableBuilder(
    column: $table.averageRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratingCount => $composableBuilder(
    column: $table.ratingCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get favoriteCount => $composableBuilder(
    column: $table.favoriteCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oneStar => $composableBuilder(
    column: $table.oneStar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get twoStars => $composableBuilder(
    column: $table.twoStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threeStars => $composableBuilder(
    column: $table.threeStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fourStars => $composableBuilder(
    column: $table.fourStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fiveStars => $composableBuilder(
    column: $table.fiveStars,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpotsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpotsTable> {
  $$SpotsTableOrderingComposer({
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

  ColumnOrderings<String> get geohash => $composableBuilder(
    column: $table.geohash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get averageRating => $composableBuilder(
    column: $table.averageRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratingCount => $composableBuilder(
    column: $table.ratingCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favoriteCount => $composableBuilder(
    column: $table.favoriteCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oneStar => $composableBuilder(
    column: $table.oneStar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get twoStars => $composableBuilder(
    column: $table.twoStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threeStars => $composableBuilder(
    column: $table.threeStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fourStars => $composableBuilder(
    column: $table.fourStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fiveStars => $composableBuilder(
    column: $table.fiveStars,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpotsTable> {
  $$SpotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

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

  GeneratedColumn<String> get geohash =>
      $composableBuilder(column: $table.geohash, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<double> get averageRating => $composableBuilder(
    column: $table.averageRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratingCount => $composableBuilder(
    column: $table.ratingCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get favoriteCount => $composableBuilder(
    column: $table.favoriteCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get oneStar =>
      $composableBuilder(column: $table.oneStar, builder: (column) => column);

  GeneratedColumn<int> get twoStars =>
      $composableBuilder(column: $table.twoStars, builder: (column) => column);

  GeneratedColumn<int> get threeStars => $composableBuilder(
    column: $table.threeStars,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fourStars =>
      $composableBuilder(column: $table.fourStars, builder: (column) => column);

  GeneratedColumn<int> get fiveStars =>
      $composableBuilder(column: $table.fiveStars, builder: (column) => column);
}

class $$SpotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpotsTable,
          SpotRow,
          $$SpotsTableFilterComposer,
          $$SpotsTableOrderingComposer,
          $$SpotsTableAnnotationComposer,
          $$SpotsTableCreateCompanionBuilder,
          $$SpotsTableUpdateCompanionBuilder,
          (SpotRow, BaseReferences<_$AppDatabase, $SpotsTable, SpotRow>),
          SpotRow,
          PrefetchHooks Function()
        > {
  $$SpotsTableTableManager(_$AppDatabase db, $SpotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String?> geohash = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<double> averageRating = const Value.absent(),
                Value<int> ratingCount = const Value.absent(),
                Value<int> favoriteCount = const Value.absent(),
                Value<int> oneStar = const Value.absent(),
                Value<int> twoStars = const Value.absent(),
                Value<int> threeStars = const Value.absent(),
                Value<int> fourStars = const Value.absent(),
                Value<int> fiveStars = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpotsCompanion(
                id: id,
                title: title,
                description: description,
                category: category,
                address: address,
                latitude: latitude,
                longitude: longitude,
                geohash: geohash,
                mediaJson: mediaJson,
                tagsJson: tagsJson,
                authorId: authorId,
                createdAtMicros: createdAtMicros,
                averageRating: averageRating,
                ratingCount: ratingCount,
                favoriteCount: favoriteCount,
                oneStar: oneStar,
                twoStars: twoStars,
                threeStars: threeStars,
                fourStars: fourStars,
                fiveStars: fiveStars,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String description,
                required String category,
                required String address,
                required double latitude,
                required double longitude,
                Value<String?> geohash = const Value.absent(),
                required String mediaJson,
                required String tagsJson,
                required String authorId,
                required int createdAtMicros,
                required double averageRating,
                required int ratingCount,
                required int favoriteCount,
                required int oneStar,
                required int twoStars,
                required int threeStars,
                required int fourStars,
                required int fiveStars,
                Value<int> rowid = const Value.absent(),
              }) => SpotsCompanion.insert(
                id: id,
                title: title,
                description: description,
                category: category,
                address: address,
                latitude: latitude,
                longitude: longitude,
                geohash: geohash,
                mediaJson: mediaJson,
                tagsJson: tagsJson,
                authorId: authorId,
                createdAtMicros: createdAtMicros,
                averageRating: averageRating,
                ratingCount: ratingCount,
                favoriteCount: favoriteCount,
                oneStar: oneStar,
                twoStars: twoStars,
                threeStars: threeStars,
                fourStars: fourStars,
                fiveStars: fiveStars,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpotsTable,
      SpotRow,
      $$SpotsTableFilterComposer,
      $$SpotsTableOrderingComposer,
      $$SpotsTableAnnotationComposer,
      $$SpotsTableCreateCompanionBuilder,
      $$SpotsTableUpdateCompanionBuilder,
      (SpotRow, BaseReferences<_$AppDatabase, $SpotsTable, SpotRow>),
      SpotRow,
      PrefetchHooks Function()
    >;
typedef $$SpotAuthorsTableCreateCompanionBuilder =
    SpotAuthorsCompanion Function({
      required String id,
      required String displayName,
      Value<String?> avatarUrl,
      Value<int> rowid,
    });
typedef $$SpotAuthorsTableUpdateCompanionBuilder =
    SpotAuthorsCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String?> avatarUrl,
      Value<int> rowid,
    });

class $$SpotAuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $SpotAuthorsTable> {
  $$SpotAuthorsTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpotAuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpotAuthorsTable> {
  $$SpotAuthorsTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpotAuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpotAuthorsTable> {
  $$SpotAuthorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);
}

class $$SpotAuthorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpotAuthorsTable,
          SpotAuthorRow,
          $$SpotAuthorsTableFilterComposer,
          $$SpotAuthorsTableOrderingComposer,
          $$SpotAuthorsTableAnnotationComposer,
          $$SpotAuthorsTableCreateCompanionBuilder,
          $$SpotAuthorsTableUpdateCompanionBuilder,
          (
            SpotAuthorRow,
            BaseReferences<_$AppDatabase, $SpotAuthorsTable, SpotAuthorRow>,
          ),
          SpotAuthorRow,
          PrefetchHooks Function()
        > {
  $$SpotAuthorsTableTableManager(_$AppDatabase db, $SpotAuthorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpotAuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpotAuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpotAuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpotAuthorsCompanion(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String?> avatarUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpotAuthorsCompanion.insert(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpotAuthorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpotAuthorsTable,
      SpotAuthorRow,
      $$SpotAuthorsTableFilterComposer,
      $$SpotAuthorsTableOrderingComposer,
      $$SpotAuthorsTableAnnotationComposer,
      $$SpotAuthorsTableCreateCompanionBuilder,
      $$SpotAuthorsTableUpdateCompanionBuilder,
      (
        SpotAuthorRow,
        BaseReferences<_$AppDatabase, $SpotAuthorsTable, SpotAuthorRow>,
      ),
      SpotAuthorRow,
      PrefetchHooks Function()
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String userId,
  required String spotId,
  required int createdAtMicros,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> userId,
  Value<String> spotId,
  Value<int> createdAtMicros,
  Value<int> rowid,
});

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get spotId =>
      $composableBuilder(column: $table.spotId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          FavoriteRow,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (
            FavoriteRow,
            BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow>,
          ),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> spotId = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                userId: userId,
                spotId: spotId,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String spotId,
                required int createdAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                userId: userId,
                spotId: spotId,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      FavoriteRow,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (
        FavoriteRow,
        BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow>,
      ),
      FavoriteRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PendingSpotsTableTableManager get pendingSpots =>
      $$PendingSpotsTableTableManager(_db, _db.pendingSpots);
  $$SpotsTableTableManager get spots =>
      $$SpotsTableTableManager(_db, _db.spots);
  $$SpotAuthorsTableTableManager get spotAuthors =>
      $$SpotAuthorsTableTableManager(_db, _db.spotAuthors);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
}
