// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ItemRevisionsTable extends ItemRevisions
    with TableInfo<$ItemRevisionsTable, ItemRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    revision,
    effectiveFrom,
    json,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, revision};
  @override
  ItemRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRevisionRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $ItemRevisionsTable createAlias(String alias) {
    return $ItemRevisionsTable(attachedDatabase, alias);
  }
}

class ItemRevisionRow extends DataClass implements Insertable<ItemRevisionRow> {
  final String itemId;
  final int revision;
  final String effectiveFrom;
  final String json;
  final int createdAtUtc;
  const ItemRevisionRow({
    required this.itemId,
    required this.revision,
    required this.effectiveFrom,
    required this.json,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['revision'] = Variable<int>(revision);
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['json'] = Variable<String>(json);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    return map;
  }

  ItemRevisionsCompanion toCompanion(bool nullToAbsent) {
    return ItemRevisionsCompanion(
      itemId: Value(itemId),
      revision: Value(revision),
      effectiveFrom: Value(effectiveFrom),
      json: Value(json),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory ItemRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRevisionRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      revision: serializer.fromJson<int>(json['revision']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      json: serializer.fromJson<String>(json['json']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'revision': serializer.toJson<int>(revision),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'json': serializer.toJson<String>(json),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
    };
  }

  ItemRevisionRow copyWith({
    String? itemId,
    int? revision,
    String? effectiveFrom,
    String? json,
    int? createdAtUtc,
  }) => ItemRevisionRow(
    itemId: itemId ?? this.itemId,
    revision: revision ?? this.revision,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    json: json ?? this.json,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  ItemRevisionRow copyWithCompanion(ItemRevisionsCompanion data) {
    return ItemRevisionRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      revision: data.revision.present ? data.revision.value : this.revision,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      json: data.json.present ? data.json.value : this.json,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRevisionRow(')
          ..write('itemId: $itemId, ')
          ..write('revision: $revision, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('json: $json, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(itemId, revision, effectiveFrom, json, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRevisionRow &&
          other.itemId == this.itemId &&
          other.revision == this.revision &&
          other.effectiveFrom == this.effectiveFrom &&
          other.json == this.json &&
          other.createdAtUtc == this.createdAtUtc);
}

class ItemRevisionsCompanion extends UpdateCompanion<ItemRevisionRow> {
  final Value<String> itemId;
  final Value<int> revision;
  final Value<String> effectiveFrom;
  final Value<String> json;
  final Value<int> createdAtUtc;
  final Value<int> rowid;
  const ItemRevisionsCompanion({
    this.itemId = const Value.absent(),
    this.revision = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.json = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemRevisionsCompanion.insert({
    required String itemId,
    required int revision,
    required String effectiveFrom,
    required String json,
    required int createdAtUtc,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       revision = Value(revision),
       effectiveFrom = Value(effectiveFrom),
       json = Value(json),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<ItemRevisionRow> custom({
    Expression<String>? itemId,
    Expression<int>? revision,
    Expression<String>? effectiveFrom,
    Expression<String>? json,
    Expression<int>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (revision != null) 'revision': revision,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (json != null) 'json': json,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemRevisionsCompanion copyWith({
    Value<String>? itemId,
    Value<int>? revision,
    Value<String>? effectiveFrom,
    Value<String>? json,
    Value<int>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return ItemRevisionsCompanion(
      itemId: itemId ?? this.itemId,
      revision: revision ?? this.revision,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      json: json ?? this.json,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemRevisionsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('revision: $revision, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('json: $json, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mizanDayMeta = const VerificationMeta(
    'mizanDay',
  );
  @override
  late final GeneratedColumn<String> mizanDay = GeneratedColumn<String>(
    'mizan_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hijriMeta = const VerificationMeta('hijri');
  @override
  late final GeneratedColumn<String> hijri = GeneratedColumn<String>(
    'hijri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tzNameMeta = const VerificationMeta('tzName');
  @override
  late final GeneratedColumn<String> tzName = GeneratedColumn<String>(
    'tz_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refKeyMeta = const VerificationMeta('refKey');
  @override
  late final GeneratedColumn<String> refKey = GeneratedColumn<String>(
    'ref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    mizanDay,
    hijri,
    tzName,
    refKey,
    occurrenceKey,
    kind,
    amount,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('mizan_day')) {
      context.handle(
        _mizanDayMeta,
        mizanDay.isAcceptableOrUnknown(data['mizan_day']!, _mizanDayMeta),
      );
    } else if (isInserting) {
      context.missing(_mizanDayMeta);
    }
    if (data.containsKey('hijri')) {
      context.handle(
        _hijriMeta,
        hijri.isAcceptableOrUnknown(data['hijri']!, _hijriMeta),
      );
    } else if (isInserting) {
      context.missing(_hijriMeta);
    }
    if (data.containsKey('tz_name')) {
      context.handle(
        _tzNameMeta,
        tzName.isAcceptableOrUnknown(data['tz_name']!, _tzNameMeta),
      );
    } else if (isInserting) {
      context.missing(_tzNameMeta);
    }
    if (data.containsKey('ref_key')) {
      context.handle(
        _refKeyMeta,
        refKey.isAcceptableOrUnknown(data['ref_key']!, _refKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_refKeyMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      mizanDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mizan_day'],
      )!,
      hijri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hijri'],
      )!,
      tzName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tz_name'],
      )!,
      refKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_key'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String id;
  final int occurredAtUtc;
  final String mizanDay;
  final String hijri;
  final String tzName;
  final String refKey;
  final String? occurrenceKey;
  final String kind;
  final double? amount;
  final String payload;
  const EventRow({
    required this.id,
    required this.occurredAtUtc,
    required this.mizanDay,
    required this.hijri,
    required this.tzName,
    required this.refKey,
    this.occurrenceKey,
    required this.kind,
    this.amount,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['mizan_day'] = Variable<String>(mizanDay);
    map['hijri'] = Variable<String>(hijri);
    map['tz_name'] = Variable<String>(tzName);
    map['ref_key'] = Variable<String>(refKey);
    if (!nullToAbsent || occurrenceKey != null) {
      map['occurrence_key'] = Variable<String>(occurrenceKey);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    map['payload'] = Variable<String>(payload);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      mizanDay: Value(mizanDay),
      hijri: Value(hijri),
      tzName: Value(tzName),
      refKey: Value(refKey),
      occurrenceKey: occurrenceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceKey),
      kind: Value(kind),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      payload: Value(payload),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      mizanDay: serializer.fromJson<String>(json['mizanDay']),
      hijri: serializer.fromJson<String>(json['hijri']),
      tzName: serializer.fromJson<String>(json['tzName']),
      refKey: serializer.fromJson<String>(json['refKey']),
      occurrenceKey: serializer.fromJson<String?>(json['occurrenceKey']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<double?>(json['amount']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'mizanDay': serializer.toJson<String>(mizanDay),
      'hijri': serializer.toJson<String>(hijri),
      'tzName': serializer.toJson<String>(tzName),
      'refKey': serializer.toJson<String>(refKey),
      'occurrenceKey': serializer.toJson<String?>(occurrenceKey),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<double?>(amount),
      'payload': serializer.toJson<String>(payload),
    };
  }

  EventRow copyWith({
    String? id,
    int? occurredAtUtc,
    String? mizanDay,
    String? hijri,
    String? tzName,
    String? refKey,
    Value<String?> occurrenceKey = const Value.absent(),
    String? kind,
    Value<double?> amount = const Value.absent(),
    String? payload,
  }) => EventRow(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    mizanDay: mizanDay ?? this.mizanDay,
    hijri: hijri ?? this.hijri,
    tzName: tzName ?? this.tzName,
    refKey: refKey ?? this.refKey,
    occurrenceKey: occurrenceKey.present
        ? occurrenceKey.value
        : this.occurrenceKey,
    kind: kind ?? this.kind,
    amount: amount.present ? amount.value : this.amount,
    payload: payload ?? this.payload,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      mizanDay: data.mizanDay.present ? data.mizanDay.value : this.mizanDay,
      hijri: data.hijri.present ? data.hijri.value : this.hijri,
      tzName: data.tzName.present ? data.tzName.value : this.tzName,
      refKey: data.refKey.present ? data.refKey.value : this.refKey,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('mizanDay: $mizanDay, ')
          ..write('hijri: $hijri, ')
          ..write('tzName: $tzName, ')
          ..write('refKey: $refKey, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    mizanDay,
    hijri,
    tzName,
    refKey,
    occurrenceKey,
    kind,
    amount,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.mizanDay == this.mizanDay &&
          other.hijri == this.hijri &&
          other.tzName == this.tzName &&
          other.refKey == this.refKey &&
          other.occurrenceKey == this.occurrenceKey &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.payload == this.payload);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<String> mizanDay;
  final Value<String> hijri;
  final Value<String> tzName;
  final Value<String> refKey;
  final Value<String?> occurrenceKey;
  final Value<String> kind;
  final Value<double?> amount;
  final Value<String> payload;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.mizanDay = const Value.absent(),
    this.hijri = const Value.absent(),
    this.tzName = const Value.absent(),
    this.refKey = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required String mizanDay,
    required String hijri,
    required String tzName,
    required String refKey,
    this.occurrenceKey = const Value.absent(),
    required String kind,
    this.amount = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       mizanDay = Value(mizanDay),
       hijri = Value(hijri),
       tzName = Value(tzName),
       refKey = Value(refKey),
       kind = Value(kind),
       payload = Value(payload);
  static Insertable<EventRow> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<String>? mizanDay,
    Expression<String>? hijri,
    Expression<String>? tzName,
    Expression<String>? refKey,
    Expression<String>? occurrenceKey,
    Expression<String>? kind,
    Expression<double>? amount,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (mizanDay != null) 'mizan_day': mizanDay,
      if (hijri != null) 'hijri': hijri,
      if (tzName != null) 'tz_name': tzName,
      if (refKey != null) 'ref_key': refKey,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<String>? mizanDay,
    Value<String>? hijri,
    Value<String>? tzName,
    Value<String>? refKey,
    Value<String?>? occurrenceKey,
    Value<String>? kind,
    Value<double?>? amount,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      mizanDay: mizanDay ?? this.mizanDay,
      hijri: hijri ?? this.hijri,
      tzName: tzName ?? this.tzName,
      refKey: refKey ?? this.refKey,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (mizanDay.present) {
      map['mizan_day'] = Variable<String>(mizanDay.value);
    }
    if (hijri.present) {
      map['hijri'] = Variable<String>(hijri.value);
    }
    if (tzName.present) {
      map['tz_name'] = Variable<String>(tzName.value);
    }
    if (refKey.present) {
      map['ref_key'] = Variable<String>(refKey.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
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
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('mizanDay: $mizanDay, ')
          ..write('hijri: $hijri, ')
          ..write('tzName: $tzName, ')
          ..write('refKey: $refKey, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PathEnrollmentsTable extends PathEnrollments
    with TableInfo<$PathEnrollmentsTable, PathEnrollmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PathEnrollmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathIdMeta = const VerificationMeta('pathId');
  @override
  late final GeneratedColumn<String> pathId = GeneratedColumn<String>(
    'path_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<int> contentVersion = GeneratedColumn<int>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floorMeta = const VerificationMeta('floor');
  @override
  late final GeneratedColumn<double> floor = GeneratedColumn<double>(
    'floor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedOnMeta = const VerificationMeta(
    'startedOn',
  );
  @override
  late final GeneratedColumn<String> startedOn = GeneratedColumn<String>(
    'started_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    pathId,
    contentVersion,
    floor,
    startedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'path_enrollments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PathEnrollmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('path_id')) {
      context.handle(
        _pathIdMeta,
        pathId.isAcceptableOrUnknown(data['path_id']!, _pathIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pathIdMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    if (data.containsKey('floor')) {
      context.handle(
        _floorMeta,
        floor.isAcceptableOrUnknown(data['floor']!, _floorMeta),
      );
    } else if (isInserting) {
      context.missing(_floorMeta);
    }
    if (data.containsKey('started_on')) {
      context.handle(
        _startedOnMeta,
        startedOn.isAcceptableOrUnknown(data['started_on']!, _startedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  PathEnrollmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PathEnrollmentRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      pathId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path_id'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_version'],
      )!,
      floor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}floor'],
      )!,
      startedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_on'],
      )!,
    );
  }

  @override
  $PathEnrollmentsTable createAlias(String alias) {
    return $PathEnrollmentsTable(attachedDatabase, alias);
  }
}

class PathEnrollmentRow extends DataClass
    implements Insertable<PathEnrollmentRow> {
  final String itemId;
  final String pathId;
  final int contentVersion;
  final double floor;
  final String startedOn;
  const PathEnrollmentRow({
    required this.itemId,
    required this.pathId,
    required this.contentVersion,
    required this.floor,
    required this.startedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['path_id'] = Variable<String>(pathId);
    map['content_version'] = Variable<int>(contentVersion);
    map['floor'] = Variable<double>(floor);
    map['started_on'] = Variable<String>(startedOn);
    return map;
  }

  PathEnrollmentsCompanion toCompanion(bool nullToAbsent) {
    return PathEnrollmentsCompanion(
      itemId: Value(itemId),
      pathId: Value(pathId),
      contentVersion: Value(contentVersion),
      floor: Value(floor),
      startedOn: Value(startedOn),
    );
  }

  factory PathEnrollmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PathEnrollmentRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      pathId: serializer.fromJson<String>(json['pathId']),
      contentVersion: serializer.fromJson<int>(json['contentVersion']),
      floor: serializer.fromJson<double>(json['floor']),
      startedOn: serializer.fromJson<String>(json['startedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'pathId': serializer.toJson<String>(pathId),
      'contentVersion': serializer.toJson<int>(contentVersion),
      'floor': serializer.toJson<double>(floor),
      'startedOn': serializer.toJson<String>(startedOn),
    };
  }

  PathEnrollmentRow copyWith({
    String? itemId,
    String? pathId,
    int? contentVersion,
    double? floor,
    String? startedOn,
  }) => PathEnrollmentRow(
    itemId: itemId ?? this.itemId,
    pathId: pathId ?? this.pathId,
    contentVersion: contentVersion ?? this.contentVersion,
    floor: floor ?? this.floor,
    startedOn: startedOn ?? this.startedOn,
  );
  PathEnrollmentRow copyWithCompanion(PathEnrollmentsCompanion data) {
    return PathEnrollmentRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      pathId: data.pathId.present ? data.pathId.value : this.pathId,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
      floor: data.floor.present ? data.floor.value : this.floor,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PathEnrollmentRow(')
          ..write('itemId: $itemId, ')
          ..write('pathId: $pathId, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('floor: $floor, ')
          ..write('startedOn: $startedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(itemId, pathId, contentVersion, floor, startedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PathEnrollmentRow &&
          other.itemId == this.itemId &&
          other.pathId == this.pathId &&
          other.contentVersion == this.contentVersion &&
          other.floor == this.floor &&
          other.startedOn == this.startedOn);
}

class PathEnrollmentsCompanion extends UpdateCompanion<PathEnrollmentRow> {
  final Value<String> itemId;
  final Value<String> pathId;
  final Value<int> contentVersion;
  final Value<double> floor;
  final Value<String> startedOn;
  final Value<int> rowid;
  const PathEnrollmentsCompanion({
    this.itemId = const Value.absent(),
    this.pathId = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.floor = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PathEnrollmentsCompanion.insert({
    required String itemId,
    required String pathId,
    required int contentVersion,
    required double floor,
    required String startedOn,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       pathId = Value(pathId),
       contentVersion = Value(contentVersion),
       floor = Value(floor),
       startedOn = Value(startedOn);
  static Insertable<PathEnrollmentRow> custom({
    Expression<String>? itemId,
    Expression<String>? pathId,
    Expression<int>? contentVersion,
    Expression<double>? floor,
    Expression<String>? startedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (pathId != null) 'path_id': pathId,
      if (contentVersion != null) 'content_version': contentVersion,
      if (floor != null) 'floor': floor,
      if (startedOn != null) 'started_on': startedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PathEnrollmentsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? pathId,
    Value<int>? contentVersion,
    Value<double>? floor,
    Value<String>? startedOn,
    Value<int>? rowid,
  }) {
    return PathEnrollmentsCompanion(
      itemId: itemId ?? this.itemId,
      pathId: pathId ?? this.pathId,
      contentVersion: contentVersion ?? this.contentVersion,
      floor: floor ?? this.floor,
      startedOn: startedOn ?? this.startedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (pathId.present) {
      map['path_id'] = Variable<String>(pathId.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<int>(contentVersion.value);
    }
    if (floor.present) {
      map['floor'] = Variable<double>(floor.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(startedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PathEnrollmentsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('pathId: $pathId, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('floor: $floor, ')
          ..write('startedOn: $startedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsKvTable extends SettingsKv
    with TableInfo<$SettingsKvTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsKvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $SettingsKvTable createAlias(String alias) {
    return $SettingsKvTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String json;
  const SettingRow({required this.key, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['json'] = Variable<String>(json);
    return map;
  }

  SettingsKvCompanion toCompanion(bool nullToAbsent) {
    return SettingsKvCompanion(key: Value(key), json: Value(json));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'json': serializer.toJson<String>(json),
    };
  }

  SettingRow copyWith({String? key, String? json}) =>
      SettingRow(key: key ?? this.key, json: json ?? this.json);
  SettingRow copyWithCompanion(SettingsKvCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow && other.key == this.key && other.json == this.json);
}

class SettingsKvCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> json;
  final Value<int> rowid;
  const SettingsKvCompanion({
    this.key = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsKvCompanion.insert({
    required String key,
    required String json,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       json = Value(json);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsKvCompanion copyWith({
    Value<String>? key,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return SettingsKvCompanion(
      key: key ?? this.key,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsKvCompanion(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MizanDatabase extends GeneratedDatabase {
  _$MizanDatabase(QueryExecutor e) : super(e);
  $MizanDatabaseManager get managers => $MizanDatabaseManager(this);
  late final $ItemRevisionsTable itemRevisions = $ItemRevisionsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $PathEnrollmentsTable pathEnrollments = $PathEnrollmentsTable(
    this,
  );
  late final $SettingsKvTable settingsKv = $SettingsKvTable(this);
  late final Index eventsDay = Index(
    'events_day',
    'CREATE INDEX events_day ON events (mizan_day)',
  );
  late final Index eventsRefDay = Index(
    'events_ref_day',
    'CREATE INDEX events_ref_day ON events (ref_key, mizan_day)',
  );
  late final Index eventsOccurrence = Index(
    'events_occurrence',
    'CREATE INDEX events_occurrence ON events (occurrence_key)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    itemRevisions,
    events,
    pathEnrollments,
    settingsKv,
    eventsDay,
    eventsRefDay,
    eventsOccurrence,
  ];
}

typedef $$ItemRevisionsTableCreateCompanionBuilder =
    ItemRevisionsCompanion Function({
      required String itemId,
      required int revision,
      required String effectiveFrom,
      required String json,
      required int createdAtUtc,
      Value<int> rowid,
    });
typedef $$ItemRevisionsTableUpdateCompanionBuilder =
    ItemRevisionsCompanion Function({
      Value<String> itemId,
      Value<int> revision,
      Value<String> effectiveFrom,
      Value<String> json,
      Value<int> createdAtUtc,
      Value<int> rowid,
    });

class $$ItemRevisionsTableFilterComposer
    extends Composer<_$MizanDatabase, $ItemRevisionsTable> {
  $$ItemRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemRevisionsTableOrderingComposer
    extends Composer<_$MizanDatabase, $ItemRevisionsTable> {
  $$ItemRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemRevisionsTableAnnotationComposer
    extends Composer<_$MizanDatabase, $ItemRevisionsTable> {
  $$ItemRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$ItemRevisionsTableTableManager
    extends
        RootTableManager<
          _$MizanDatabase,
          $ItemRevisionsTable,
          ItemRevisionRow,
          $$ItemRevisionsTableFilterComposer,
          $$ItemRevisionsTableOrderingComposer,
          $$ItemRevisionsTableAnnotationComposer,
          $$ItemRevisionsTableCreateCompanionBuilder,
          $$ItemRevisionsTableUpdateCompanionBuilder,
          (
            ItemRevisionRow,
            BaseReferences<
              _$MizanDatabase,
              $ItemRevisionsTable,
              ItemRevisionRow
            >,
          ),
          ItemRevisionRow,
          PrefetchHooks Function()
        > {
  $$ItemRevisionsTableTableManager(
    _$MizanDatabase db,
    $ItemRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemRevisionsCompanion(
                itemId: itemId,
                revision: revision,
                effectiveFrom: effectiveFrom,
                json: json,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required int revision,
                required String effectiveFrom,
                required String json,
                required int createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => ItemRevisionsCompanion.insert(
                itemId: itemId,
                revision: revision,
                effectiveFrom: effectiveFrom,
                json: json,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$MizanDatabase,
      $ItemRevisionsTable,
      ItemRevisionRow,
      $$ItemRevisionsTableFilterComposer,
      $$ItemRevisionsTableOrderingComposer,
      $$ItemRevisionsTableAnnotationComposer,
      $$ItemRevisionsTableCreateCompanionBuilder,
      $$ItemRevisionsTableUpdateCompanionBuilder,
      (
        ItemRevisionRow,
        BaseReferences<_$MizanDatabase, $ItemRevisionsTable, ItemRevisionRow>,
      ),
      ItemRevisionRow,
      PrefetchHooks Function()
    >;
typedef $$EventsTableCreateCompanionBuilder =
    EventsCompanion Function({
      required String id,
      required int occurredAtUtc,
      required String mizanDay,
      required String hijri,
      required String tzName,
      required String refKey,
      Value<String?> occurrenceKey,
      required String kind,
      Value<double?> amount,
      required String payload,
      Value<int> rowid,
    });
typedef $$EventsTableUpdateCompanionBuilder =
    EventsCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<String> mizanDay,
      Value<String> hijri,
      Value<String> tzName,
      Value<String> refKey,
      Value<String?> occurrenceKey,
      Value<String> kind,
      Value<double?> amount,
      Value<String> payload,
      Value<int> rowid,
    });

class $$EventsTableFilterComposer
    extends Composer<_$MizanDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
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

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mizanDay => $composableBuilder(
    column: $table.mizanDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hijri => $composableBuilder(
    column: $table.hijri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tzName => $composableBuilder(
    column: $table.tzName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventsTableOrderingComposer
    extends Composer<_$MizanDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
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

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mizanDay => $composableBuilder(
    column: $table.mizanDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hijri => $composableBuilder(
    column: $table.hijri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tzName => $composableBuilder(
    column: $table.tzName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$MizanDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mizanDay =>
      $composableBuilder(column: $table.mizanDay, builder: (column) => column);

  GeneratedColumn<String> get hijri =>
      $composableBuilder(column: $table.hijri, builder: (column) => column);

  GeneratedColumn<String> get tzName =>
      $composableBuilder(column: $table.tzName, builder: (column) => column);

  GeneratedColumn<String> get refKey =>
      $composableBuilder(column: $table.refKey, builder: (column) => column);

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$MizanDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, BaseReferences<_$MizanDatabase, $EventsTable, EventRow>),
          EventRow,
          PrefetchHooks Function()
        > {
  $$EventsTableTableManager(_$MizanDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<String> mizanDay = const Value.absent(),
                Value<String> hijri = const Value.absent(),
                Value<String> tzName = const Value.absent(),
                Value<String> refKey = const Value.absent(),
                Value<String?> occurrenceKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                mizanDay: mizanDay,
                hijri: hijri,
                tzName: tzName,
                refKey: refKey,
                occurrenceKey: occurrenceKey,
                kind: kind,
                amount: amount,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required String mizanDay,
                required String hijri,
                required String tzName,
                required String refKey,
                Value<String?> occurrenceKey = const Value.absent(),
                required String kind,
                Value<double?> amount = const Value.absent(),
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                mizanDay: mizanDay,
                hijri: hijri,
                tzName: tzName,
                refKey: refKey,
                occurrenceKey: occurrenceKey,
                kind: kind,
                amount: amount,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$MizanDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, BaseReferences<_$MizanDatabase, $EventsTable, EventRow>),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$PathEnrollmentsTableCreateCompanionBuilder =
    PathEnrollmentsCompanion Function({
      required String itemId,
      required String pathId,
      required int contentVersion,
      required double floor,
      required String startedOn,
      Value<int> rowid,
    });
typedef $$PathEnrollmentsTableUpdateCompanionBuilder =
    PathEnrollmentsCompanion Function({
      Value<String> itemId,
      Value<String> pathId,
      Value<int> contentVersion,
      Value<double> floor,
      Value<String> startedOn,
      Value<int> rowid,
    });

class $$PathEnrollmentsTableFilterComposer
    extends Composer<_$MizanDatabase, $PathEnrollmentsTable> {
  $$PathEnrollmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pathId => $composableBuilder(
    column: $table.pathId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get floor => $composableBuilder(
    column: $table.floor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PathEnrollmentsTableOrderingComposer
    extends Composer<_$MizanDatabase, $PathEnrollmentsTable> {
  $$PathEnrollmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pathId => $composableBuilder(
    column: $table.pathId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get floor => $composableBuilder(
    column: $table.floor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PathEnrollmentsTableAnnotationComposer
    extends Composer<_$MizanDatabase, $PathEnrollmentsTable> {
  $$PathEnrollmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get pathId =>
      $composableBuilder(column: $table.pathId, builder: (column) => column);

  GeneratedColumn<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<double> get floor =>
      $composableBuilder(column: $table.floor, builder: (column) => column);

  GeneratedColumn<String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);
}

class $$PathEnrollmentsTableTableManager
    extends
        RootTableManager<
          _$MizanDatabase,
          $PathEnrollmentsTable,
          PathEnrollmentRow,
          $$PathEnrollmentsTableFilterComposer,
          $$PathEnrollmentsTableOrderingComposer,
          $$PathEnrollmentsTableAnnotationComposer,
          $$PathEnrollmentsTableCreateCompanionBuilder,
          $$PathEnrollmentsTableUpdateCompanionBuilder,
          (
            PathEnrollmentRow,
            BaseReferences<
              _$MizanDatabase,
              $PathEnrollmentsTable,
              PathEnrollmentRow
            >,
          ),
          PathEnrollmentRow,
          PrefetchHooks Function()
        > {
  $$PathEnrollmentsTableTableManager(
    _$MizanDatabase db,
    $PathEnrollmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PathEnrollmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PathEnrollmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PathEnrollmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> pathId = const Value.absent(),
                Value<int> contentVersion = const Value.absent(),
                Value<double> floor = const Value.absent(),
                Value<String> startedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PathEnrollmentsCompanion(
                itemId: itemId,
                pathId: pathId,
                contentVersion: contentVersion,
                floor: floor,
                startedOn: startedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String pathId,
                required int contentVersion,
                required double floor,
                required String startedOn,
                Value<int> rowid = const Value.absent(),
              }) => PathEnrollmentsCompanion.insert(
                itemId: itemId,
                pathId: pathId,
                contentVersion: contentVersion,
                floor: floor,
                startedOn: startedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PathEnrollmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$MizanDatabase,
      $PathEnrollmentsTable,
      PathEnrollmentRow,
      $$PathEnrollmentsTableFilterComposer,
      $$PathEnrollmentsTableOrderingComposer,
      $$PathEnrollmentsTableAnnotationComposer,
      $$PathEnrollmentsTableCreateCompanionBuilder,
      $$PathEnrollmentsTableUpdateCompanionBuilder,
      (
        PathEnrollmentRow,
        BaseReferences<
          _$MizanDatabase,
          $PathEnrollmentsTable,
          PathEnrollmentRow
        >,
      ),
      PathEnrollmentRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsKvTableCreateCompanionBuilder =
    SettingsKvCompanion Function({
      required String key,
      required String json,
      Value<int> rowid,
    });
typedef $$SettingsKvTableUpdateCompanionBuilder =
    SettingsKvCompanion Function({
      Value<String> key,
      Value<String> json,
      Value<int> rowid,
    });

class $$SettingsKvTableFilterComposer
    extends Composer<_$MizanDatabase, $SettingsKvTable> {
  $$SettingsKvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsKvTableOrderingComposer
    extends Composer<_$MizanDatabase, $SettingsKvTable> {
  $$SettingsKvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsKvTableAnnotationComposer
    extends Composer<_$MizanDatabase, $SettingsKvTable> {
  $$SettingsKvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$SettingsKvTableTableManager
    extends
        RootTableManager<
          _$MizanDatabase,
          $SettingsKvTable,
          SettingRow,
          $$SettingsKvTableFilterComposer,
          $$SettingsKvTableOrderingComposer,
          $$SettingsKvTableAnnotationComposer,
          $$SettingsKvTableCreateCompanionBuilder,
          $$SettingsKvTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$MizanDatabase, $SettingsKvTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsKvTableTableManager(_$MizanDatabase db, $SettingsKvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsKvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsKvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsKvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion(key: key, json: json, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion.insert(
                key: key,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsKvTableProcessedTableManager =
    ProcessedTableManager<
      _$MizanDatabase,
      $SettingsKvTable,
      SettingRow,
      $$SettingsKvTableFilterComposer,
      $$SettingsKvTableOrderingComposer,
      $$SettingsKvTableAnnotationComposer,
      $$SettingsKvTableCreateCompanionBuilder,
      $$SettingsKvTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$MizanDatabase, $SettingsKvTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $MizanDatabaseManager {
  final _$MizanDatabase _db;
  $MizanDatabaseManager(this._db);
  $$ItemRevisionsTableTableManager get itemRevisions =>
      $$ItemRevisionsTableTableManager(_db, _db.itemRevisions);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$PathEnrollmentsTableTableManager get pathEnrollments =>
      $$PathEnrollmentsTableTableManager(_db, _db.pathEnrollments);
  $$SettingsKvTableTableManager get settingsKv =>
      $$SettingsKvTableTableManager(_db, _db.settingsKv);
}
