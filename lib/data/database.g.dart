// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ArchivesTable extends Archives with TableInfo<$ArchivesTable, Archive> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArchivesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _completeMeta = const VerificationMeta(
    'complete',
  );
  @override
  late final GeneratedColumn<bool> complete = GeneratedColumn<bool>(
    'complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("complete" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    username,
    year,
    month,
    json,
    complete,
    fetchedAt,
    lastUsedAt,
    sizeBytes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'archives';
  @override
  VerificationContext validateIntegrity(
    Insertable<Archive> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('complete')) {
      context.handle(
        _completeMeta,
        complete.isAcceptableOrUnknown(data['complete']!, _completeMeta),
      );
    } else if (isInserting) {
      context.missing(_completeMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username, year, month};
  @override
  Archive map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Archive(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      complete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}complete'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
    );
  }

  @override
  $ArchivesTable createAlias(String alias) {
    return $ArchivesTable(attachedDatabase, alias);
  }
}

class Archive extends DataClass implements Insertable<Archive> {
  /// Lowercase chess.com username.
  final String username;
  final int year;
  final int month;
  final String json;

  /// True once the month is over: the archive can no longer change, so it is
  /// never fetched again.
  final bool complete;
  final DateTime fetchedAt;

  /// For least-recently-used removal (M8).
  final DateTime lastUsedAt;
  final int sizeBytes;
  const Archive({
    required this.username,
    required this.year,
    required this.month,
    required this.json,
    required this.complete,
    required this.fetchedAt,
    required this.lastUsedAt,
    required this.sizeBytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['username'] = Variable<String>(username);
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    map['json'] = Variable<String>(json);
    map['complete'] = Variable<bool>(complete);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    map['size_bytes'] = Variable<int>(sizeBytes);
    return map;
  }

  ArchivesCompanion toCompanion(bool nullToAbsent) {
    return ArchivesCompanion(
      username: Value(username),
      year: Value(year),
      month: Value(month),
      json: Value(json),
      complete: Value(complete),
      fetchedAt: Value(fetchedAt),
      lastUsedAt: Value(lastUsedAt),
      sizeBytes: Value(sizeBytes),
    );
  }

  factory Archive.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Archive(
      username: serializer.fromJson<String>(json['username']),
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      json: serializer.fromJson<String>(json['json']),
      complete: serializer.fromJson<bool>(json['complete']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'json': serializer.toJson<String>(json),
      'complete': serializer.toJson<bool>(complete),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
    };
  }

  Archive copyWith({
    String? username,
    int? year,
    int? month,
    String? json,
    bool? complete,
    DateTime? fetchedAt,
    DateTime? lastUsedAt,
    int? sizeBytes,
  }) => Archive(
    username: username ?? this.username,
    year: year ?? this.year,
    month: month ?? this.month,
    json: json ?? this.json,
    complete: complete ?? this.complete,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    sizeBytes: sizeBytes ?? this.sizeBytes,
  );
  Archive copyWithCompanion(ArchivesCompanion data) {
    return Archive(
      username: data.username.present ? data.username.value : this.username,
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      json: data.json.present ? data.json.value : this.json,
      complete: data.complete.present ? data.complete.value : this.complete,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Archive(')
          ..write('username: $username, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('json: $json, ')
          ..write('complete: $complete, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('sizeBytes: $sizeBytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    username,
    year,
    month,
    json,
    complete,
    fetchedAt,
    lastUsedAt,
    sizeBytes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Archive &&
          other.username == this.username &&
          other.year == this.year &&
          other.month == this.month &&
          other.json == this.json &&
          other.complete == this.complete &&
          other.fetchedAt == this.fetchedAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.sizeBytes == this.sizeBytes);
}

class ArchivesCompanion extends UpdateCompanion<Archive> {
  final Value<String> username;
  final Value<int> year;
  final Value<int> month;
  final Value<String> json;
  final Value<bool> complete;
  final Value<DateTime> fetchedAt;
  final Value<DateTime> lastUsedAt;
  final Value<int> sizeBytes;
  final Value<int> rowid;
  const ArchivesCompanion({
    this.username = const Value.absent(),
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.json = const Value.absent(),
    this.complete = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArchivesCompanion.insert({
    required String username,
    required int year,
    required int month,
    required String json,
    required bool complete,
    required DateTime fetchedAt,
    required DateTime lastUsedAt,
    required int sizeBytes,
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       year = Value(year),
       month = Value(month),
       json = Value(json),
       complete = Value(complete),
       fetchedAt = Value(fetchedAt),
       lastUsedAt = Value(lastUsedAt),
       sizeBytes = Value(sizeBytes);
  static Insertable<Archive> custom({
    Expression<String>? username,
    Expression<int>? year,
    Expression<int>? month,
    Expression<String>? json,
    Expression<bool>? complete,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? sizeBytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'username': username,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (json != null) 'json': json,
      if (complete != null) 'complete': complete,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArchivesCompanion copyWith({
    Value<String>? username,
    Value<int>? year,
    Value<int>? month,
    Value<String>? json,
    Value<bool>? complete,
    Value<DateTime>? fetchedAt,
    Value<DateTime>? lastUsedAt,
    Value<int>? sizeBytes,
    Value<int>? rowid,
  }) {
    return ArchivesCompanion(
      username: username ?? this.username,
      year: year ?? this.year,
      month: month ?? this.month,
      json: json ?? this.json,
      complete: complete ?? this.complete,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArchivesCompanion(')
          ..write('username: $username, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('json: $json, ')
          ..write('complete: $complete, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentUsersTable extends RecentUsers
    with TableInfo<$RecentUsersTable, RecentUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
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
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [username, displayName, lastUsedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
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
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username};
  @override
  RecentUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentUser(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $RecentUsersTable createAlias(String alias) {
    return $RecentUsersTable(attachedDatabase, alias);
  }
}

class RecentUser extends DataClass implements Insertable<RecentUser> {
  final String username;

  /// As the user typed it, for display.
  final String displayName;
  final DateTime lastUsedAt;
  const RecentUser({
    required this.username,
    required this.displayName,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['username'] = Variable<String>(username);
    map['display_name'] = Variable<String>(displayName);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    return map;
  }

  RecentUsersCompanion toCompanion(bool nullToAbsent) {
    return RecentUsersCompanion(
      username: Value(username),
      displayName: Value(displayName),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory RecentUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentUser(
      username: serializer.fromJson<String>(json['username']),
      displayName: serializer.fromJson<String>(json['displayName']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'displayName': serializer.toJson<String>(displayName),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
    };
  }

  RecentUser copyWith({
    String? username,
    String? displayName,
    DateTime? lastUsedAt,
  }) => RecentUser(
    username: username ?? this.username,
    displayName: displayName ?? this.displayName,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  RecentUser copyWithCompanion(RecentUsersCompanion data) {
    return RecentUser(
      username: data.username.present ? data.username.value : this.username,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentUser(')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(username, displayName, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentUser &&
          other.username == this.username &&
          other.displayName == this.displayName &&
          other.lastUsedAt == this.lastUsedAt);
}

class RecentUsersCompanion extends UpdateCompanion<RecentUser> {
  final Value<String> username;
  final Value<String> displayName;
  final Value<DateTime> lastUsedAt;
  final Value<int> rowid;
  const RecentUsersCompanion({
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentUsersCompanion.insert({
    required String username,
    required String displayName,
    required DateTime lastUsedAt,
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       displayName = Value(displayName),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<RecentUser> custom({
    Expression<String>? username,
    Expression<String>? displayName,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentUsersCompanion copyWith({
    Value<String>? username,
    Value<String>? displayName,
    Value<DateTime>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return RecentUsersCompanion(
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentUsersCompanion(')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ArchivesTable archives = $ArchivesTable(this);
  late final $RecentUsersTable recentUsers = $RecentUsersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [archives, recentUsers];
}

typedef $$ArchivesTableCreateCompanionBuilder = ArchivesCompanion Function({
  required String username,
  required int year,
  required int month,
  required String json,
  required bool complete,
  required DateTime fetchedAt,
  required DateTime lastUsedAt,
  required int sizeBytes,
  Value<int> rowid,
});
typedef $$ArchivesTableUpdateCompanionBuilder = ArchivesCompanion Function({
  Value<String> username,
  Value<int> year,
  Value<int> month,
  Value<String> json,
  Value<bool> complete,
  Value<DateTime> fetchedAt,
  Value<DateTime> lastUsedAt,
  Value<int> sizeBytes,
  Value<int> rowid,
});

class $$ArchivesTableFilterComposer
    extends Composer<_$AppDatabase, $ArchivesTable> {
  $$ArchivesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArchivesTableOrderingComposer
    extends Composer<_$AppDatabase, $ArchivesTable> {
  $$ArchivesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArchivesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArchivesTable> {
  $$ArchivesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<bool> get complete =>
      $composableBuilder(column: $table.complete, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);
}

class $$ArchivesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArchivesTable,
          Archive,
          $$ArchivesTableFilterComposer,
          $$ArchivesTableOrderingComposer,
          $$ArchivesTableAnnotationComposer,
          $$ArchivesTableCreateCompanionBuilder,
          $$ArchivesTableUpdateCompanionBuilder,
          (Archive, BaseReferences<_$AppDatabase, $ArchivesTable, Archive>),
          Archive,
          PrefetchHooks Function()
        > {
  $$ArchivesTableTableManager(_$AppDatabase db, $ArchivesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArchivesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArchivesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArchivesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<bool> complete = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchivesCompanion(
                username: username,
                year: year,
                month: month,
                json: json,
                complete: complete,
                fetchedAt: fetchedAt,
                lastUsedAt: lastUsedAt,
                sizeBytes: sizeBytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                required int year,
                required int month,
                required String json,
                required bool complete,
                required DateTime fetchedAt,
                required DateTime lastUsedAt,
                required int sizeBytes,
                Value<int> rowid = const Value.absent(),
              }) => ArchivesCompanion.insert(
                username: username,
                year: year,
                month: month,
                json: json,
                complete: complete,
                fetchedAt: fetchedAt,
                lastUsedAt: lastUsedAt,
                sizeBytes: sizeBytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArchivesTable, Archive>(table),
                  BaseReferences<_$AppDatabase, $ArchivesTable, Archive>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArchivesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArchivesTable,
      Archive,
      $$ArchivesTableFilterComposer,
      $$ArchivesTableOrderingComposer,
      $$ArchivesTableAnnotationComposer,
      $$ArchivesTableCreateCompanionBuilder,
      $$ArchivesTableUpdateCompanionBuilder,
      (Archive, BaseReferences<_$AppDatabase, $ArchivesTable, Archive>),
      Archive,
      PrefetchHooks Function()
    >;
typedef $$RecentUsersTableCreateCompanionBuilder =
    RecentUsersCompanion Function({
      required String username,
      required String displayName,
      required DateTime lastUsedAt,
      Value<int> rowid,
    });
typedef $$RecentUsersTableUpdateCompanionBuilder =
    RecentUsersCompanion Function({
      Value<String> username,
      Value<String> displayName,
      Value<DateTime> lastUsedAt,
      Value<int> rowid,
    });

class $$RecentUsersTableFilterComposer
    extends Composer<_$AppDatabase, $RecentUsersTable> {
  $$RecentUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentUsersTable> {
  $$RecentUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentUsersTable> {
  $$RecentUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );
}

class $$RecentUsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentUsersTable,
          RecentUser,
          $$RecentUsersTableFilterComposer,
          $$RecentUsersTableOrderingComposer,
          $$RecentUsersTableAnnotationComposer,
          $$RecentUsersTableCreateCompanionBuilder,
          $$RecentUsersTableUpdateCompanionBuilder,
          (
            RecentUser,
            BaseReferences<_$AppDatabase, $RecentUsersTable, RecentUser>,
          ),
          RecentUser,
          PrefetchHooks Function()
        > {
  $$RecentUsersTableTableManager(_$AppDatabase db, $RecentUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentUsersCompanion(
                username: username,
                displayName: displayName,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                required String displayName,
                required DateTime lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentUsersCompanion.insert(
                username: username,
                displayName: displayName,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentUsersTable, RecentUser>(table),
                  BaseReferences<_$AppDatabase, $RecentUsersTable, RecentUser>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentUsersTable,
      RecentUser,
      $$RecentUsersTableFilterComposer,
      $$RecentUsersTableOrderingComposer,
      $$RecentUsersTableAnnotationComposer,
      $$RecentUsersTableCreateCompanionBuilder,
      $$RecentUsersTableUpdateCompanionBuilder,
      (
        RecentUser,
        BaseReferences<_$AppDatabase, $RecentUsersTable, RecentUser>,
      ),
      RecentUser,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ArchivesTableTableManager get archives =>
      $$ArchivesTableTableManager(_db, _db.archives);
  $$RecentUsersTableTableManager get recentUsers =>
      $$RecentUsersTableTableManager(_db, _db.recentUsers);
}
