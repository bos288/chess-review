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

class $AnalysesTable extends Analyses
    with TableInfo<$AnalysesTable, AnalysisRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _gameJsonMeta = const VerificationMeta(
    'gameJson',
  );
  @override
  late final GeneratedColumn<String> gameJson = GeneratedColumn<String>(
    'game_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineIdMeta = const VerificationMeta(
    'engineId',
  );
  @override
  late final GeneratedColumn<String> engineId = GeneratedColumn<String>(
    'engine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nnueNameMeta = const VerificationMeta(
    'nnueName',
  );
  @override
  late final GeneratedColumn<String> nnueName = GeneratedColumn<String>(
    'nnue_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeBudgetMeta = const VerificationMeta(
    'nodeBudget',
  );
  @override
  late final GeneratedColumn<int> nodeBudget = GeneratedColumn<int>(
    'node_budget',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondPassNodeBudgetMeta =
      const VerificationMeta('secondPassNodeBudget');
  @override
  late final GeneratedColumn<int> secondPassNodeBudget = GeneratedColumn<int>(
    'second_pass_node_budget',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plyCountMeta = const VerificationMeta(
    'plyCount',
  );
  @override
  late final GeneratedColumn<int> plyCount = GeneratedColumn<int>(
    'ply_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _starredMeta = const VerificationMeta(
    'starred',
  );
  @override
  late final GeneratedColumn<bool> starred = GeneratedColumn<bool>(
    'starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("starred" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    gameId,
    username,
    gameJson,
    engineId,
    nnueName,
    nodeBudget,
    secondPassNodeBudget,
    plyCount,
    complete,
    starred,
    createdAt,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analyses';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('game_json')) {
      context.handle(
        _gameJsonMeta,
        gameJson.isAcceptableOrUnknown(data['game_json']!, _gameJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_gameJsonMeta);
    }
    if (data.containsKey('engine_id')) {
      context.handle(
        _engineIdMeta,
        engineId.isAcceptableOrUnknown(data['engine_id']!, _engineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_engineIdMeta);
    }
    if (data.containsKey('nnue_name')) {
      context.handle(
        _nnueNameMeta,
        nnueName.isAcceptableOrUnknown(data['nnue_name']!, _nnueNameMeta),
      );
    } else if (isInserting) {
      context.missing(_nnueNameMeta);
    }
    if (data.containsKey('node_budget')) {
      context.handle(
        _nodeBudgetMeta,
        nodeBudget.isAcceptableOrUnknown(data['node_budget']!, _nodeBudgetMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeBudgetMeta);
    }
    if (data.containsKey('second_pass_node_budget')) {
      context.handle(
        _secondPassNodeBudgetMeta,
        secondPassNodeBudget.isAcceptableOrUnknown(
          data['second_pass_node_budget']!,
          _secondPassNodeBudgetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondPassNodeBudgetMeta);
    }
    if (data.containsKey('ply_count')) {
      context.handle(
        _plyCountMeta,
        plyCount.isAcceptableOrUnknown(data['ply_count']!, _plyCountMeta),
      );
    } else if (isInserting) {
      context.missing(_plyCountMeta);
    }
    if (data.containsKey('complete')) {
      context.handle(
        _completeMeta,
        complete.isAcceptableOrUnknown(data['complete']!, _completeMeta),
      );
    }
    if (data.containsKey('starred')) {
      context.handle(
        _starredMeta,
        starred.isAcceptableOrUnknown(data['starred']!, _starredMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {gameId};
  @override
  AnalysisRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisRow(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      gameJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_json'],
      )!,
      engineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_id'],
      )!,
      nnueName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nnue_name'],
      )!,
      nodeBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}node_budget'],
      )!,
      secondPassNodeBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}second_pass_node_budget'],
      )!,
      plyCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply_count'],
      )!,
      complete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}complete'],
      )!,
      starred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}starred'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $AnalysesTable createAlias(String alias) {
    return $AnalysesTable(attachedDatabase, alias);
  }
}

class AnalysisRow extends DataClass implements Insertable<AnalysisRow> {
  /// [ChessComGame.id]: the number at the end of the game URL, prefixed
  /// `daily-` for daily games.
  final String gameId;

  /// Lowercase username the game was opened from (board orientation).
  final String username;

  /// The game's own chess.com JSON, so removing a cached archive never
  /// orphans an analysis.
  final String gameJson;
  final String engineId;
  final String nnueName;
  final int nodeBudget;
  final int secondPassNodeBudget;

  /// Number of moves (plies) in the game; there are plyCount + 1 positions.
  final int plyCount;
  final bool complete;
  final bool starred;
  final DateTime createdAt;
  final DateTime lastUsedAt;
  const AnalysisRow({
    required this.gameId,
    required this.username,
    required this.gameJson,
    required this.engineId,
    required this.nnueName,
    required this.nodeBudget,
    required this.secondPassNodeBudget,
    required this.plyCount,
    required this.complete,
    required this.starred,
    required this.createdAt,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['username'] = Variable<String>(username);
    map['game_json'] = Variable<String>(gameJson);
    map['engine_id'] = Variable<String>(engineId);
    map['nnue_name'] = Variable<String>(nnueName);
    map['node_budget'] = Variable<int>(nodeBudget);
    map['second_pass_node_budget'] = Variable<int>(secondPassNodeBudget);
    map['ply_count'] = Variable<int>(plyCount);
    map['complete'] = Variable<bool>(complete);
    map['starred'] = Variable<bool>(starred);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    return map;
  }

  AnalysesCompanion toCompanion(bool nullToAbsent) {
    return AnalysesCompanion(
      gameId: Value(gameId),
      username: Value(username),
      gameJson: Value(gameJson),
      engineId: Value(engineId),
      nnueName: Value(nnueName),
      nodeBudget: Value(nodeBudget),
      secondPassNodeBudget: Value(secondPassNodeBudget),
      plyCount: Value(plyCount),
      complete: Value(complete),
      starred: Value(starred),
      createdAt: Value(createdAt),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory AnalysisRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisRow(
      gameId: serializer.fromJson<String>(json['gameId']),
      username: serializer.fromJson<String>(json['username']),
      gameJson: serializer.fromJson<String>(json['gameJson']),
      engineId: serializer.fromJson<String>(json['engineId']),
      nnueName: serializer.fromJson<String>(json['nnueName']),
      nodeBudget: serializer.fromJson<int>(json['nodeBudget']),
      secondPassNodeBudget: serializer.fromJson<int>(
        json['secondPassNodeBudget'],
      ),
      plyCount: serializer.fromJson<int>(json['plyCount']),
      complete: serializer.fromJson<bool>(json['complete']),
      starred: serializer.fromJson<bool>(json['starred']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'username': serializer.toJson<String>(username),
      'gameJson': serializer.toJson<String>(gameJson),
      'engineId': serializer.toJson<String>(engineId),
      'nnueName': serializer.toJson<String>(nnueName),
      'nodeBudget': serializer.toJson<int>(nodeBudget),
      'secondPassNodeBudget': serializer.toJson<int>(secondPassNodeBudget),
      'plyCount': serializer.toJson<int>(plyCount),
      'complete': serializer.toJson<bool>(complete),
      'starred': serializer.toJson<bool>(starred),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
    };
  }

  AnalysisRow copyWith({
    String? gameId,
    String? username,
    String? gameJson,
    String? engineId,
    String? nnueName,
    int? nodeBudget,
    int? secondPassNodeBudget,
    int? plyCount,
    bool? complete,
    bool? starred,
    DateTime? createdAt,
    DateTime? lastUsedAt,
  }) => AnalysisRow(
    gameId: gameId ?? this.gameId,
    username: username ?? this.username,
    gameJson: gameJson ?? this.gameJson,
    engineId: engineId ?? this.engineId,
    nnueName: nnueName ?? this.nnueName,
    nodeBudget: nodeBudget ?? this.nodeBudget,
    secondPassNodeBudget: secondPassNodeBudget ?? this.secondPassNodeBudget,
    plyCount: plyCount ?? this.plyCount,
    complete: complete ?? this.complete,
    starred: starred ?? this.starred,
    createdAt: createdAt ?? this.createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  AnalysisRow copyWithCompanion(AnalysesCompanion data) {
    return AnalysisRow(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      username: data.username.present ? data.username.value : this.username,
      gameJson: data.gameJson.present ? data.gameJson.value : this.gameJson,
      engineId: data.engineId.present ? data.engineId.value : this.engineId,
      nnueName: data.nnueName.present ? data.nnueName.value : this.nnueName,
      nodeBudget: data.nodeBudget.present
          ? data.nodeBudget.value
          : this.nodeBudget,
      secondPassNodeBudget: data.secondPassNodeBudget.present
          ? data.secondPassNodeBudget.value
          : this.secondPassNodeBudget,
      plyCount: data.plyCount.present ? data.plyCount.value : this.plyCount,
      complete: data.complete.present ? data.complete.value : this.complete,
      starred: data.starred.present ? data.starred.value : this.starred,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisRow(')
          ..write('gameId: $gameId, ')
          ..write('username: $username, ')
          ..write('gameJson: $gameJson, ')
          ..write('engineId: $engineId, ')
          ..write('nnueName: $nnueName, ')
          ..write('nodeBudget: $nodeBudget, ')
          ..write('secondPassNodeBudget: $secondPassNodeBudget, ')
          ..write('plyCount: $plyCount, ')
          ..write('complete: $complete, ')
          ..write('starred: $starred, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gameId,
    username,
    gameJson,
    engineId,
    nnueName,
    nodeBudget,
    secondPassNodeBudget,
    plyCount,
    complete,
    starred,
    createdAt,
    lastUsedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisRow &&
          other.gameId == this.gameId &&
          other.username == this.username &&
          other.gameJson == this.gameJson &&
          other.engineId == this.engineId &&
          other.nnueName == this.nnueName &&
          other.nodeBudget == this.nodeBudget &&
          other.secondPassNodeBudget == this.secondPassNodeBudget &&
          other.plyCount == this.plyCount &&
          other.complete == this.complete &&
          other.starred == this.starred &&
          other.createdAt == this.createdAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class AnalysesCompanion extends UpdateCompanion<AnalysisRow> {
  final Value<String> gameId;
  final Value<String> username;
  final Value<String> gameJson;
  final Value<String> engineId;
  final Value<String> nnueName;
  final Value<int> nodeBudget;
  final Value<int> secondPassNodeBudget;
  final Value<int> plyCount;
  final Value<bool> complete;
  final Value<bool> starred;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastUsedAt;
  final Value<int> rowid;
  const AnalysesCompanion({
    this.gameId = const Value.absent(),
    this.username = const Value.absent(),
    this.gameJson = const Value.absent(),
    this.engineId = const Value.absent(),
    this.nnueName = const Value.absent(),
    this.nodeBudget = const Value.absent(),
    this.secondPassNodeBudget = const Value.absent(),
    this.plyCount = const Value.absent(),
    this.complete = const Value.absent(),
    this.starred = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysesCompanion.insert({
    required String gameId,
    required String username,
    required String gameJson,
    required String engineId,
    required String nnueName,
    required int nodeBudget,
    required int secondPassNodeBudget,
    required int plyCount,
    this.complete = const Value.absent(),
    this.starred = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastUsedAt,
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       username = Value(username),
       gameJson = Value(gameJson),
       engineId = Value(engineId),
       nnueName = Value(nnueName),
       nodeBudget = Value(nodeBudget),
       secondPassNodeBudget = Value(secondPassNodeBudget),
       plyCount = Value(plyCount),
       createdAt = Value(createdAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<AnalysisRow> custom({
    Expression<String>? gameId,
    Expression<String>? username,
    Expression<String>? gameJson,
    Expression<String>? engineId,
    Expression<String>? nnueName,
    Expression<int>? nodeBudget,
    Expression<int>? secondPassNodeBudget,
    Expression<int>? plyCount,
    Expression<bool>? complete,
    Expression<bool>? starred,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (username != null) 'username': username,
      if (gameJson != null) 'game_json': gameJson,
      if (engineId != null) 'engine_id': engineId,
      if (nnueName != null) 'nnue_name': nnueName,
      if (nodeBudget != null) 'node_budget': nodeBudget,
      if (secondPassNodeBudget != null)
        'second_pass_node_budget': secondPassNodeBudget,
      if (plyCount != null) 'ply_count': plyCount,
      if (complete != null) 'complete': complete,
      if (starred != null) 'starred': starred,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysesCompanion copyWith({
    Value<String>? gameId,
    Value<String>? username,
    Value<String>? gameJson,
    Value<String>? engineId,
    Value<String>? nnueName,
    Value<int>? nodeBudget,
    Value<int>? secondPassNodeBudget,
    Value<int>? plyCount,
    Value<bool>? complete,
    Value<bool>? starred,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return AnalysesCompanion(
      gameId: gameId ?? this.gameId,
      username: username ?? this.username,
      gameJson: gameJson ?? this.gameJson,
      engineId: engineId ?? this.engineId,
      nnueName: nnueName ?? this.nnueName,
      nodeBudget: nodeBudget ?? this.nodeBudget,
      secondPassNodeBudget: secondPassNodeBudget ?? this.secondPassNodeBudget,
      plyCount: plyCount ?? this.plyCount,
      complete: complete ?? this.complete,
      starred: starred ?? this.starred,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (gameJson.present) {
      map['game_json'] = Variable<String>(gameJson.value);
    }
    if (engineId.present) {
      map['engine_id'] = Variable<String>(engineId.value);
    }
    if (nnueName.present) {
      map['nnue_name'] = Variable<String>(nnueName.value);
    }
    if (nodeBudget.present) {
      map['node_budget'] = Variable<int>(nodeBudget.value);
    }
    if (secondPassNodeBudget.present) {
      map['second_pass_node_budget'] = Variable<int>(
        secondPassNodeBudget.value,
      );
    }
    if (plyCount.present) {
      map['ply_count'] = Variable<int>(plyCount.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (starred.present) {
      map['starred'] = Variable<bool>(starred.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('AnalysesCompanion(')
          ..write('gameId: $gameId, ')
          ..write('username: $username, ')
          ..write('gameJson: $gameJson, ')
          ..write('engineId: $engineId, ')
          ..write('nnueName: $nnueName, ')
          ..write('nodeBudget: $nodeBudget, ')
          ..write('secondPassNodeBudget: $secondPassNodeBudget, ')
          ..write('plyCount: $plyCount, ')
          ..write('complete: $complete, ')
          ..write('starred: $starred, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PositionEvalsTable extends PositionEvals
    with TableInfo<$PositionEvalsTable, PositionEval> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionEvalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _terminalMeta = const VerificationMeta(
    'terminal',
  );
  @override
  late final GeneratedColumn<String> terminal = GeneratedColumn<String>(
    'terminal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cpMeta = const VerificationMeta('cp');
  @override
  late final GeneratedColumn<int> cp = GeneratedColumn<int>(
    'cp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mateMeta = const VerificationMeta('mate');
  @override
  late final GeneratedColumn<int> mate = GeneratedColumn<int>(
    'mate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestMoveMeta = const VerificationMeta(
    'bestMove',
  );
  @override
  late final GeneratedColumn<String> bestMove = GeneratedColumn<String>(
    'best_move',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pvMeta = const VerificationMeta('pv');
  @override
  late final GeneratedColumn<String> pv = GeneratedColumn<String>(
    'pv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _depthMeta = const VerificationMeta('depth');
  @override
  late final GeneratedColumn<int> depth = GeneratedColumn<int>(
    'depth',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nodesMeta = const VerificationMeta('nodes');
  @override
  late final GeneratedColumn<int> nodes = GeneratedColumn<int>(
    'nodes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _secondDoneMeta = const VerificationMeta(
    'secondDone',
  );
  @override
  late final GeneratedColumn<bool> secondDone = GeneratedColumn<bool>(
    'second_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("second_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _secondMoveMeta = const VerificationMeta(
    'secondMove',
  );
  @override
  late final GeneratedColumn<String> secondMove = GeneratedColumn<String>(
    'second_move',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondCpMeta = const VerificationMeta(
    'secondCp',
  );
  @override
  late final GeneratedColumn<int> secondCp = GeneratedColumn<int>(
    'second_cp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondMateMeta = const VerificationMeta(
    'secondMate',
  );
  @override
  late final GeneratedColumn<int> secondMate = GeneratedColumn<int>(
    'second_mate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    gameId,
    ply,
    terminal,
    cp,
    mate,
    bestMove,
    pv,
    depth,
    nodes,
    secondDone,
    secondMove,
    secondCp,
    secondMate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position_evals';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionEval> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    if (data.containsKey('terminal')) {
      context.handle(
        _terminalMeta,
        terminal.isAcceptableOrUnknown(data['terminal']!, _terminalMeta),
      );
    }
    if (data.containsKey('cp')) {
      context.handle(_cpMeta, cp.isAcceptableOrUnknown(data['cp']!, _cpMeta));
    }
    if (data.containsKey('mate')) {
      context.handle(
        _mateMeta,
        mate.isAcceptableOrUnknown(data['mate']!, _mateMeta),
      );
    }
    if (data.containsKey('best_move')) {
      context.handle(
        _bestMoveMeta,
        bestMove.isAcceptableOrUnknown(data['best_move']!, _bestMoveMeta),
      );
    }
    if (data.containsKey('pv')) {
      context.handle(_pvMeta, pv.isAcceptableOrUnknown(data['pv']!, _pvMeta));
    }
    if (data.containsKey('depth')) {
      context.handle(
        _depthMeta,
        depth.isAcceptableOrUnknown(data['depth']!, _depthMeta),
      );
    }
    if (data.containsKey('nodes')) {
      context.handle(
        _nodesMeta,
        nodes.isAcceptableOrUnknown(data['nodes']!, _nodesMeta),
      );
    }
    if (data.containsKey('second_done')) {
      context.handle(
        _secondDoneMeta,
        secondDone.isAcceptableOrUnknown(data['second_done']!, _secondDoneMeta),
      );
    }
    if (data.containsKey('second_move')) {
      context.handle(
        _secondMoveMeta,
        secondMove.isAcceptableOrUnknown(data['second_move']!, _secondMoveMeta),
      );
    }
    if (data.containsKey('second_cp')) {
      context.handle(
        _secondCpMeta,
        secondCp.isAcceptableOrUnknown(data['second_cp']!, _secondCpMeta),
      );
    }
    if (data.containsKey('second_mate')) {
      context.handle(
        _secondMateMeta,
        secondMate.isAcceptableOrUnknown(data['second_mate']!, _secondMateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId, ply};
  @override
  PositionEval map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionEval(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
      terminal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}terminal'],
      ),
      cp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cp'],
      ),
      mate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mate'],
      ),
      bestMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}best_move'],
      ),
      pv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pv'],
      )!,
      depth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}depth'],
      )!,
      nodes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nodes'],
      )!,
      secondDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}second_done'],
      )!,
      secondMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}second_move'],
      ),
      secondCp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}second_cp'],
      ),
      secondMate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}second_mate'],
      ),
    );
  }

  @override
  $PositionEvalsTable createAlias(String alias) {
    return $PositionEvalsTable(attachedDatabase, alias);
  }
}

class PositionEval extends DataClass implements Insertable<PositionEval> {
  final String gameId;

  /// Index into the game's positions: 0 is the start, `plyCount` the end.
  final int ply;

  /// `checkmate` or `stalemate` for positions with no legal moves (scored
  /// without the engine); null otherwise.
  final String? terminal;
  final int? cp;
  final int? mate;
  final String? bestMove;

  /// Principal variation, space-separated UCI moves.
  final String pv;
  final int depth;
  final int nodes;
  final bool secondDone;
  final String? secondMove;
  final int? secondCp;
  final int? secondMate;
  const PositionEval({
    required this.gameId,
    required this.ply,
    this.terminal,
    this.cp,
    this.mate,
    this.bestMove,
    required this.pv,
    required this.depth,
    required this.nodes,
    required this.secondDone,
    this.secondMove,
    this.secondCp,
    this.secondMate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['ply'] = Variable<int>(ply);
    if (!nullToAbsent || terminal != null) {
      map['terminal'] = Variable<String>(terminal);
    }
    if (!nullToAbsent || cp != null) {
      map['cp'] = Variable<int>(cp);
    }
    if (!nullToAbsent || mate != null) {
      map['mate'] = Variable<int>(mate);
    }
    if (!nullToAbsent || bestMove != null) {
      map['best_move'] = Variable<String>(bestMove);
    }
    map['pv'] = Variable<String>(pv);
    map['depth'] = Variable<int>(depth);
    map['nodes'] = Variable<int>(nodes);
    map['second_done'] = Variable<bool>(secondDone);
    if (!nullToAbsent || secondMove != null) {
      map['second_move'] = Variable<String>(secondMove);
    }
    if (!nullToAbsent || secondCp != null) {
      map['second_cp'] = Variable<int>(secondCp);
    }
    if (!nullToAbsent || secondMate != null) {
      map['second_mate'] = Variable<int>(secondMate);
    }
    return map;
  }

  PositionEvalsCompanion toCompanion(bool nullToAbsent) {
    return PositionEvalsCompanion(
      gameId: Value(gameId),
      ply: Value(ply),
      terminal: terminal == null && nullToAbsent
          ? const Value.absent()
          : Value(terminal),
      cp: cp == null && nullToAbsent ? const Value.absent() : Value(cp),
      mate: mate == null && nullToAbsent ? const Value.absent() : Value(mate),
      bestMove: bestMove == null && nullToAbsent
          ? const Value.absent()
          : Value(bestMove),
      pv: Value(pv),
      depth: Value(depth),
      nodes: Value(nodes),
      secondDone: Value(secondDone),
      secondMove: secondMove == null && nullToAbsent
          ? const Value.absent()
          : Value(secondMove),
      secondCp: secondCp == null && nullToAbsent
          ? const Value.absent()
          : Value(secondCp),
      secondMate: secondMate == null && nullToAbsent
          ? const Value.absent()
          : Value(secondMate),
    );
  }

  factory PositionEval.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionEval(
      gameId: serializer.fromJson<String>(json['gameId']),
      ply: serializer.fromJson<int>(json['ply']),
      terminal: serializer.fromJson<String?>(json['terminal']),
      cp: serializer.fromJson<int?>(json['cp']),
      mate: serializer.fromJson<int?>(json['mate']),
      bestMove: serializer.fromJson<String?>(json['bestMove']),
      pv: serializer.fromJson<String>(json['pv']),
      depth: serializer.fromJson<int>(json['depth']),
      nodes: serializer.fromJson<int>(json['nodes']),
      secondDone: serializer.fromJson<bool>(json['secondDone']),
      secondMove: serializer.fromJson<String?>(json['secondMove']),
      secondCp: serializer.fromJson<int?>(json['secondCp']),
      secondMate: serializer.fromJson<int?>(json['secondMate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'ply': serializer.toJson<int>(ply),
      'terminal': serializer.toJson<String?>(terminal),
      'cp': serializer.toJson<int?>(cp),
      'mate': serializer.toJson<int?>(mate),
      'bestMove': serializer.toJson<String?>(bestMove),
      'pv': serializer.toJson<String>(pv),
      'depth': serializer.toJson<int>(depth),
      'nodes': serializer.toJson<int>(nodes),
      'secondDone': serializer.toJson<bool>(secondDone),
      'secondMove': serializer.toJson<String?>(secondMove),
      'secondCp': serializer.toJson<int?>(secondCp),
      'secondMate': serializer.toJson<int?>(secondMate),
    };
  }

  PositionEval copyWith({
    String? gameId,
    int? ply,
    Value<String?> terminal = const Value.absent(),
    Value<int?> cp = const Value.absent(),
    Value<int?> mate = const Value.absent(),
    Value<String?> bestMove = const Value.absent(),
    String? pv,
    int? depth,
    int? nodes,
    bool? secondDone,
    Value<String?> secondMove = const Value.absent(),
    Value<int?> secondCp = const Value.absent(),
    Value<int?> secondMate = const Value.absent(),
  }) => PositionEval(
    gameId: gameId ?? this.gameId,
    ply: ply ?? this.ply,
    terminal: terminal.present ? terminal.value : this.terminal,
    cp: cp.present ? cp.value : this.cp,
    mate: mate.present ? mate.value : this.mate,
    bestMove: bestMove.present ? bestMove.value : this.bestMove,
    pv: pv ?? this.pv,
    depth: depth ?? this.depth,
    nodes: nodes ?? this.nodes,
    secondDone: secondDone ?? this.secondDone,
    secondMove: secondMove.present ? secondMove.value : this.secondMove,
    secondCp: secondCp.present ? secondCp.value : this.secondCp,
    secondMate: secondMate.present ? secondMate.value : this.secondMate,
  );
  PositionEval copyWithCompanion(PositionEvalsCompanion data) {
    return PositionEval(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      ply: data.ply.present ? data.ply.value : this.ply,
      terminal: data.terminal.present ? data.terminal.value : this.terminal,
      cp: data.cp.present ? data.cp.value : this.cp,
      mate: data.mate.present ? data.mate.value : this.mate,
      bestMove: data.bestMove.present ? data.bestMove.value : this.bestMove,
      pv: data.pv.present ? data.pv.value : this.pv,
      depth: data.depth.present ? data.depth.value : this.depth,
      nodes: data.nodes.present ? data.nodes.value : this.nodes,
      secondDone: data.secondDone.present
          ? data.secondDone.value
          : this.secondDone,
      secondMove: data.secondMove.present
          ? data.secondMove.value
          : this.secondMove,
      secondCp: data.secondCp.present ? data.secondCp.value : this.secondCp,
      secondMate: data.secondMate.present
          ? data.secondMate.value
          : this.secondMate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionEval(')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('terminal: $terminal, ')
          ..write('cp: $cp, ')
          ..write('mate: $mate, ')
          ..write('bestMove: $bestMove, ')
          ..write('pv: $pv, ')
          ..write('depth: $depth, ')
          ..write('nodes: $nodes, ')
          ..write('secondDone: $secondDone, ')
          ..write('secondMove: $secondMove, ')
          ..write('secondCp: $secondCp, ')
          ..write('secondMate: $secondMate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gameId,
    ply,
    terminal,
    cp,
    mate,
    bestMove,
    pv,
    depth,
    nodes,
    secondDone,
    secondMove,
    secondCp,
    secondMate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionEval &&
          other.gameId == this.gameId &&
          other.ply == this.ply &&
          other.terminal == this.terminal &&
          other.cp == this.cp &&
          other.mate == this.mate &&
          other.bestMove == this.bestMove &&
          other.pv == this.pv &&
          other.depth == this.depth &&
          other.nodes == this.nodes &&
          other.secondDone == this.secondDone &&
          other.secondMove == this.secondMove &&
          other.secondCp == this.secondCp &&
          other.secondMate == this.secondMate);
}

class PositionEvalsCompanion extends UpdateCompanion<PositionEval> {
  final Value<String> gameId;
  final Value<int> ply;
  final Value<String?> terminal;
  final Value<int?> cp;
  final Value<int?> mate;
  final Value<String?> bestMove;
  final Value<String> pv;
  final Value<int> depth;
  final Value<int> nodes;
  final Value<bool> secondDone;
  final Value<String?> secondMove;
  final Value<int?> secondCp;
  final Value<int?> secondMate;
  final Value<int> rowid;
  const PositionEvalsCompanion({
    this.gameId = const Value.absent(),
    this.ply = const Value.absent(),
    this.terminal = const Value.absent(),
    this.cp = const Value.absent(),
    this.mate = const Value.absent(),
    this.bestMove = const Value.absent(),
    this.pv = const Value.absent(),
    this.depth = const Value.absent(),
    this.nodes = const Value.absent(),
    this.secondDone = const Value.absent(),
    this.secondMove = const Value.absent(),
    this.secondCp = const Value.absent(),
    this.secondMate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PositionEvalsCompanion.insert({
    required String gameId,
    required int ply,
    this.terminal = const Value.absent(),
    this.cp = const Value.absent(),
    this.mate = const Value.absent(),
    this.bestMove = const Value.absent(),
    this.pv = const Value.absent(),
    this.depth = const Value.absent(),
    this.nodes = const Value.absent(),
    this.secondDone = const Value.absent(),
    this.secondMove = const Value.absent(),
    this.secondCp = const Value.absent(),
    this.secondMate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       ply = Value(ply);
  static Insertable<PositionEval> custom({
    Expression<String>? gameId,
    Expression<int>? ply,
    Expression<String>? terminal,
    Expression<int>? cp,
    Expression<int>? mate,
    Expression<String>? bestMove,
    Expression<String>? pv,
    Expression<int>? depth,
    Expression<int>? nodes,
    Expression<bool>? secondDone,
    Expression<String>? secondMove,
    Expression<int>? secondCp,
    Expression<int>? secondMate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (ply != null) 'ply': ply,
      if (terminal != null) 'terminal': terminal,
      if (cp != null) 'cp': cp,
      if (mate != null) 'mate': mate,
      if (bestMove != null) 'best_move': bestMove,
      if (pv != null) 'pv': pv,
      if (depth != null) 'depth': depth,
      if (nodes != null) 'nodes': nodes,
      if (secondDone != null) 'second_done': secondDone,
      if (secondMove != null) 'second_move': secondMove,
      if (secondCp != null) 'second_cp': secondCp,
      if (secondMate != null) 'second_mate': secondMate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PositionEvalsCompanion copyWith({
    Value<String>? gameId,
    Value<int>? ply,
    Value<String?>? terminal,
    Value<int?>? cp,
    Value<int?>? mate,
    Value<String?>? bestMove,
    Value<String>? pv,
    Value<int>? depth,
    Value<int>? nodes,
    Value<bool>? secondDone,
    Value<String?>? secondMove,
    Value<int?>? secondCp,
    Value<int?>? secondMate,
    Value<int>? rowid,
  }) {
    return PositionEvalsCompanion(
      gameId: gameId ?? this.gameId,
      ply: ply ?? this.ply,
      terminal: terminal ?? this.terminal,
      cp: cp ?? this.cp,
      mate: mate ?? this.mate,
      bestMove: bestMove ?? this.bestMove,
      pv: pv ?? this.pv,
      depth: depth ?? this.depth,
      nodes: nodes ?? this.nodes,
      secondDone: secondDone ?? this.secondDone,
      secondMove: secondMove ?? this.secondMove,
      secondCp: secondCp ?? this.secondCp,
      secondMate: secondMate ?? this.secondMate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    if (terminal.present) {
      map['terminal'] = Variable<String>(terminal.value);
    }
    if (cp.present) {
      map['cp'] = Variable<int>(cp.value);
    }
    if (mate.present) {
      map['mate'] = Variable<int>(mate.value);
    }
    if (bestMove.present) {
      map['best_move'] = Variable<String>(bestMove.value);
    }
    if (pv.present) {
      map['pv'] = Variable<String>(pv.value);
    }
    if (depth.present) {
      map['depth'] = Variable<int>(depth.value);
    }
    if (nodes.present) {
      map['nodes'] = Variable<int>(nodes.value);
    }
    if (secondDone.present) {
      map['second_done'] = Variable<bool>(secondDone.value);
    }
    if (secondMove.present) {
      map['second_move'] = Variable<String>(secondMove.value);
    }
    if (secondCp.present) {
      map['second_cp'] = Variable<int>(secondCp.value);
    }
    if (secondMate.present) {
      map['second_mate'] = Variable<int>(secondMate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionEvalsCompanion(')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('terminal: $terminal, ')
          ..write('cp: $cp, ')
          ..write('mate: $mate, ')
          ..write('bestMove: $bestMove, ')
          ..write('pv: $pv, ')
          ..write('depth: $depth, ')
          ..write('nodes: $nodes, ')
          ..write('secondDone: $secondDone, ')
          ..write('secondMove: $secondMove, ')
          ..write('secondCp: $secondCp, ')
          ..write('secondMate: $secondMate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    username,
    avatarUrl,
    title,
    country,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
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
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  /// Lowercase.
  final String username;
  final String? avatarUrl;
  final String? title;
  final String? country;
  final DateTime fetchedAt;
  const Profile({
    required this.username,
    this.avatarUrl,
    this.title,
    this.country,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['username'] = Variable<String>(username);
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      username: Value(username),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      username: serializer.fromJson<String>(json['username']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      title: serializer.fromJson<String?>(json['title']),
      country: serializer.fromJson<String?>(json['country']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'title': serializer.toJson<String?>(title),
      'country': serializer.toJson<String?>(country),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  Profile copyWith({
    String? username,
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> country = const Value.absent(),
    DateTime? fetchedAt,
  }) => Profile(
    username: username ?? this.username,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    title: title.present ? title.value : this.title,
    country: country.present ? country.value : this.country,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      username: data.username.present ? data.username.value : this.username,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      title: data.title.present ? data.title.value : this.title,
      country: data.country.present ? data.country.value : this.country,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('username: $username, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('title: $title, ')
          ..write('country: $country, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(username, avatarUrl, title, country, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.username == this.username &&
          other.avatarUrl == this.avatarUrl &&
          other.title == this.title &&
          other.country == this.country &&
          other.fetchedAt == this.fetchedAt);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> username;
  final Value<String?> avatarUrl;
  final Value<String?> title;
  final Value<String?> country;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.username = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.country = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String username,
    this.avatarUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.country = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       fetchedAt = Value(fetchedAt);
  static Insertable<Profile> custom({
    Expression<String>? username,
    Expression<String>? avatarUrl,
    Expression<String>? title,
    Expression<String>? country,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'username': username,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (title != null) 'title': title,
      if (country != null) 'country': country,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? username,
    Value<String?>? avatarUrl,
    Value<String?>? title,
    Value<String?>? country,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      title: title ?? this.title,
      country: country ?? this.country,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('username: $username, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('title: $title, ')
          ..write('country: $country, ')
          ..write('fetchedAt: $fetchedAt, ')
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
  late final $AnalysesTable analyses = $AnalysesTable(this);
  late final $PositionEvalsTable positionEvals = $PositionEvalsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    archives,
    recentUsers,
    analyses,
    positionEvals,
    settings,
    profiles,
  ];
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
typedef $$AnalysesTableCreateCompanionBuilder = AnalysesCompanion Function({
  required String gameId,
  required String username,
  required String gameJson,
  required String engineId,
  required String nnueName,
  required int nodeBudget,
  required int secondPassNodeBudget,
  required int plyCount,
  Value<bool> complete,
  Value<bool> starred,
  required DateTime createdAt,
  required DateTime lastUsedAt,
  Value<int> rowid,
});
typedef $$AnalysesTableUpdateCompanionBuilder = AnalysesCompanion Function({
  Value<String> gameId,
  Value<String> username,
  Value<String> gameJson,
  Value<String> engineId,
  Value<String> nnueName,
  Value<int> nodeBudget,
  Value<int> secondPassNodeBudget,
  Value<int> plyCount,
  Value<bool> complete,
  Value<bool> starred,
  Value<DateTime> createdAt,
  Value<DateTime> lastUsedAt,
  Value<int> rowid,
});

class $$AnalysesTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysesTable> {
  $$AnalysesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameJson => $composableBuilder(
    column: $table.gameJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineId => $composableBuilder(
    column: $table.engineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nnueName => $composableBuilder(
    column: $table.nnueName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nodeBudget => $composableBuilder(
    column: $table.nodeBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondPassNodeBudget => $composableBuilder(
    column: $table.secondPassNodeBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plyCount => $composableBuilder(
    column: $table.plyCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnalysesTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysesTable> {
  $$AnalysesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameJson => $composableBuilder(
    column: $table.gameJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineId => $composableBuilder(
    column: $table.engineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nnueName => $composableBuilder(
    column: $table.nnueName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nodeBudget => $composableBuilder(
    column: $table.nodeBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondPassNodeBudget => $composableBuilder(
    column: $table.secondPassNodeBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plyCount => $composableBuilder(
    column: $table.plyCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnalysesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysesTable> {
  $$AnalysesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get gameJson =>
      $composableBuilder(column: $table.gameJson, builder: (column) => column);

  GeneratedColumn<String> get engineId =>
      $composableBuilder(column: $table.engineId, builder: (column) => column);

  GeneratedColumn<String> get nnueName =>
      $composableBuilder(column: $table.nnueName, builder: (column) => column);

  GeneratedColumn<int> get nodeBudget => $composableBuilder(
    column: $table.nodeBudget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondPassNodeBudget => $composableBuilder(
    column: $table.secondPassNodeBudget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plyCount =>
      $composableBuilder(column: $table.plyCount, builder: (column) => column);

  GeneratedColumn<bool> get complete =>
      $composableBuilder(column: $table.complete, builder: (column) => column);

  GeneratedColumn<bool> get starred =>
      $composableBuilder(column: $table.starred, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );
}

class $$AnalysesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysesTable,
          AnalysisRow,
          $$AnalysesTableFilterComposer,
          $$AnalysesTableOrderingComposer,
          $$AnalysesTableAnnotationComposer,
          $$AnalysesTableCreateCompanionBuilder,
          $$AnalysesTableUpdateCompanionBuilder,
          (
            AnalysisRow,
            BaseReferences<_$AppDatabase, $AnalysesTable, AnalysisRow>,
          ),
          AnalysisRow,
          PrefetchHooks Function()
        > {
  $$AnalysesTableTableManager(_$AppDatabase db, $AnalysesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> gameJson = const Value.absent(),
                Value<String> engineId = const Value.absent(),
                Value<String> nnueName = const Value.absent(),
                Value<int> nodeBudget = const Value.absent(),
                Value<int> secondPassNodeBudget = const Value.absent(),
                Value<int> plyCount = const Value.absent(),
                Value<bool> complete = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysesCompanion(
                gameId: gameId,
                username: username,
                gameJson: gameJson,
                engineId: engineId,
                nnueName: nnueName,
                nodeBudget: nodeBudget,
                secondPassNodeBudget: secondPassNodeBudget,
                plyCount: plyCount,
                complete: complete,
                starred: starred,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameId,
                required String username,
                required String gameJson,
                required String engineId,
                required String nnueName,
                required int nodeBudget,
                required int secondPassNodeBudget,
                required int plyCount,
                Value<bool> complete = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => AnalysesCompanion.insert(
                gameId: gameId,
                username: username,
                gameJson: gameJson,
                engineId: engineId,
                nnueName: nnueName,
                nodeBudget: nodeBudget,
                secondPassNodeBudget: secondPassNodeBudget,
                plyCount: plyCount,
                complete: complete,
                starred: starred,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysesTable, AnalysisRow>(table),
                  BaseReferences<_$AppDatabase, $AnalysesTable, AnalysisRow>(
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

typedef $$AnalysesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysesTable,
      AnalysisRow,
      $$AnalysesTableFilterComposer,
      $$AnalysesTableOrderingComposer,
      $$AnalysesTableAnnotationComposer,
      $$AnalysesTableCreateCompanionBuilder,
      $$AnalysesTableUpdateCompanionBuilder,
      (AnalysisRow, BaseReferences<_$AppDatabase, $AnalysesTable, AnalysisRow>),
      AnalysisRow,
      PrefetchHooks Function()
    >;
typedef $$PositionEvalsTableCreateCompanionBuilder =
    PositionEvalsCompanion Function({
      required String gameId,
      required int ply,
      Value<String?> terminal,
      Value<int?> cp,
      Value<int?> mate,
      Value<String?> bestMove,
      Value<String> pv,
      Value<int> depth,
      Value<int> nodes,
      Value<bool> secondDone,
      Value<String?> secondMove,
      Value<int?> secondCp,
      Value<int?> secondMate,
      Value<int> rowid,
    });
typedef $$PositionEvalsTableUpdateCompanionBuilder =
    PositionEvalsCompanion Function({
      Value<String> gameId,
      Value<int> ply,
      Value<String?> terminal,
      Value<int?> cp,
      Value<int?> mate,
      Value<String?> bestMove,
      Value<String> pv,
      Value<int> depth,
      Value<int> nodes,
      Value<bool> secondDone,
      Value<String?> secondMove,
      Value<int?> secondCp,
      Value<int?> secondMate,
      Value<int> rowid,
    });

class $$PositionEvalsTableFilterComposer
    extends Composer<_$AppDatabase, $PositionEvalsTable> {
  $$PositionEvalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get terminal => $composableBuilder(
    column: $table.terminal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cp => $composableBuilder(
    column: $table.cp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mate => $composableBuilder(
    column: $table.mate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bestMove => $composableBuilder(
    column: $table.bestMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pv => $composableBuilder(
    column: $table.pv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nodes => $composableBuilder(
    column: $table.nodes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get secondDone => $composableBuilder(
    column: $table.secondDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondMove => $composableBuilder(
    column: $table.secondMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondCp => $composableBuilder(
    column: $table.secondCp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondMate => $composableBuilder(
    column: $table.secondMate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PositionEvalsTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionEvalsTable> {
  $$PositionEvalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get terminal => $composableBuilder(
    column: $table.terminal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cp => $composableBuilder(
    column: $table.cp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mate => $composableBuilder(
    column: $table.mate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestMove => $composableBuilder(
    column: $table.bestMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pv => $composableBuilder(
    column: $table.pv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nodes => $composableBuilder(
    column: $table.nodes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get secondDone => $composableBuilder(
    column: $table.secondDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondMove => $composableBuilder(
    column: $table.secondMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondCp => $composableBuilder(
    column: $table.secondCp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondMate => $composableBuilder(
    column: $table.secondMate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PositionEvalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionEvalsTable> {
  $$PositionEvalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  GeneratedColumn<String> get terminal =>
      $composableBuilder(column: $table.terminal, builder: (column) => column);

  GeneratedColumn<int> get cp =>
      $composableBuilder(column: $table.cp, builder: (column) => column);

  GeneratedColumn<int> get mate =>
      $composableBuilder(column: $table.mate, builder: (column) => column);

  GeneratedColumn<String> get bestMove =>
      $composableBuilder(column: $table.bestMove, builder: (column) => column);

  GeneratedColumn<String> get pv =>
      $composableBuilder(column: $table.pv, builder: (column) => column);

  GeneratedColumn<int> get depth =>
      $composableBuilder(column: $table.depth, builder: (column) => column);

  GeneratedColumn<int> get nodes =>
      $composableBuilder(column: $table.nodes, builder: (column) => column);

  GeneratedColumn<bool> get secondDone => $composableBuilder(
    column: $table.secondDone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondMove => $composableBuilder(
    column: $table.secondMove,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondCp =>
      $composableBuilder(column: $table.secondCp, builder: (column) => column);

  GeneratedColumn<int> get secondMate => $composableBuilder(
    column: $table.secondMate,
    builder: (column) => column,
  );
}

class $$PositionEvalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionEvalsTable,
          PositionEval,
          $$PositionEvalsTableFilterComposer,
          $$PositionEvalsTableOrderingComposer,
          $$PositionEvalsTableAnnotationComposer,
          $$PositionEvalsTableCreateCompanionBuilder,
          $$PositionEvalsTableUpdateCompanionBuilder,
          (
            PositionEval,
            BaseReferences<_$AppDatabase, $PositionEvalsTable, PositionEval>,
          ),
          PositionEval,
          PrefetchHooks Function()
        > {
  $$PositionEvalsTableTableManager(_$AppDatabase db, $PositionEvalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionEvalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionEvalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionEvalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<int> ply = const Value.absent(),
                Value<String?> terminal = const Value.absent(),
                Value<int?> cp = const Value.absent(),
                Value<int?> mate = const Value.absent(),
                Value<String?> bestMove = const Value.absent(),
                Value<String> pv = const Value.absent(),
                Value<int> depth = const Value.absent(),
                Value<int> nodes = const Value.absent(),
                Value<bool> secondDone = const Value.absent(),
                Value<String?> secondMove = const Value.absent(),
                Value<int?> secondCp = const Value.absent(),
                Value<int?> secondMate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PositionEvalsCompanion(
                gameId: gameId,
                ply: ply,
                terminal: terminal,
                cp: cp,
                mate: mate,
                bestMove: bestMove,
                pv: pv,
                depth: depth,
                nodes: nodes,
                secondDone: secondDone,
                secondMove: secondMove,
                secondCp: secondCp,
                secondMate: secondMate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameId,
                required int ply,
                Value<String?> terminal = const Value.absent(),
                Value<int?> cp = const Value.absent(),
                Value<int?> mate = const Value.absent(),
                Value<String?> bestMove = const Value.absent(),
                Value<String> pv = const Value.absent(),
                Value<int> depth = const Value.absent(),
                Value<int> nodes = const Value.absent(),
                Value<bool> secondDone = const Value.absent(),
                Value<String?> secondMove = const Value.absent(),
                Value<int?> secondCp = const Value.absent(),
                Value<int?> secondMate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PositionEvalsCompanion.insert(
                gameId: gameId,
                ply: ply,
                terminal: terminal,
                cp: cp,
                mate: mate,
                bestMove: bestMove,
                pv: pv,
                depth: depth,
                nodes: nodes,
                secondDone: secondDone,
                secondMove: secondMove,
                secondCp: secondCp,
                secondMate: secondMate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionEvalsTable, PositionEval>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PositionEvalsTable,
                    PositionEval
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PositionEvalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionEvalsTable,
      PositionEval,
      $$PositionEvalsTableFilterComposer,
      $$PositionEvalsTableOrderingComposer,
      $$PositionEvalsTableAnnotationComposer,
      $$PositionEvalsTableCreateCompanionBuilder,
      $$PositionEvalsTableUpdateCompanionBuilder,
      (
        PositionEval,
        BaseReferences<_$AppDatabase, $PositionEvalsTable, PositionEval>,
      ),
      PositionEval,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String username,
  Value<String?> avatarUrl,
  Value<String?> title,
  Value<String?> country,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> username,
  Value<String?> avatarUrl,
  Value<String?> title,
  Value<String?> country,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                username: username,
                avatarUrl: avatarUrl,
                title: title,
                country: country,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> country = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                username: username,
                avatarUrl: avatarUrl,
                title: title,
                country: country,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, Profile>(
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

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ArchivesTableTableManager get archives =>
      $$ArchivesTableTableManager(_db, _db.archives);
  $$RecentUsersTableTableManager get recentUsers =>
      $$RecentUsersTableTableManager(_db, _db.recentUsers);
  $$AnalysesTableTableManager get analyses =>
      $$AnalysesTableTableManager(_db, _db.analyses);
  $$PositionEvalsTableTableManager get positionEvals =>
      $$PositionEvalsTableTableManager(_db, _db.positionEvals);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
}
