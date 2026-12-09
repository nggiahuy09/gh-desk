// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gd_database.dart';

// ignore_for_file: type=lint
class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object, String> value =
      GeneratedColumn<String>(
        'value',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Object>($SettingsTableTable.$convertervalue);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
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
      value: $SettingsTableTable.$convertervalue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}value'],
        )!,
      ),
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }

  static TypeConverter<Object, String> $convertervalue =
      const JsonValueConverter();
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final Object value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    {
      map['value'] = Variable<String>(
        $SettingsTableTable.$convertervalue.toSql(value),
      );
    }
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<Object>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<Object>(value),
    };
  }

  SettingRow copyWith({String? key, Object? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsTableCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<Object> value;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String key,
    required Object value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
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

  SettingsTableCompanion copyWith({
    Value<String>? key,
    Value<Object>? value,
    Value<int>? rowid,
  }) {
    return SettingsTableCompanion(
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
      map['value'] = Variable<String>(
        $SettingsTableTable.$convertervalue.toSql(value.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTableTable extends RemindersTable
    with TableInfo<$RemindersTableTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReminderType>($RemindersTableTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderRuleKind, String>
  ruleKind = GeneratedColumn<String>(
    'rule_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ReminderRuleKind>($RemindersTableTable.$converterruleKind);
  static const VerificationMeta _intervalMinutesMeta = const VerificationMeta(
    'intervalMinutes',
  );
  @override
  late final GeneratedColumn<int> intervalMinutes = GeneratedColumn<int>(
    'interval_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyAtMinuteMeta = const VerificationMeta(
    'dailyAtMinute',
  );
  @override
  late final GeneratedColumn<int> dailyAtMinute = GeneratedColumn<int>(
    'daily_at_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeFromMinuteMeta = const VerificationMeta(
    'activeFromMinute',
  );
  @override
  late final GeneratedColumn<int> activeFromMinute = GeneratedColumn<int>(
    'active_from_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeToMinuteMeta = const VerificationMeta(
    'activeToMinute',
  );
  @override
  late final GeneratedColumn<int> activeToMinute = GeneratedColumn<int>(
    'active_to_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _quietDuringFocusMeta = const VerificationMeta(
    'quietDuringFocus',
  );
  @override
  late final GeneratedColumn<bool> quietDuringFocus = GeneratedColumn<bool>(
    'quiet_during_focus',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet_during_focus" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    ruleKind,
    intervalMinutes,
    dailyAtMinute,
    activeFromMinute,
    activeToMinute,
    enabled,
    quietDuringFocus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('interval_minutes')) {
      context.handle(
        _intervalMinutesMeta,
        intervalMinutes.isAcceptableOrUnknown(
          data['interval_minutes']!,
          _intervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('daily_at_minute')) {
      context.handle(
        _dailyAtMinuteMeta,
        dailyAtMinute.isAcceptableOrUnknown(
          data['daily_at_minute']!,
          _dailyAtMinuteMeta,
        ),
      );
    }
    if (data.containsKey('active_from_minute')) {
      context.handle(
        _activeFromMinuteMeta,
        activeFromMinute.isAcceptableOrUnknown(
          data['active_from_minute']!,
          _activeFromMinuteMeta,
        ),
      );
    }
    if (data.containsKey('active_to_minute')) {
      context.handle(
        _activeToMinuteMeta,
        activeToMinute.isAcceptableOrUnknown(
          data['active_to_minute']!,
          _activeToMinuteMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('quiet_during_focus')) {
      context.handle(
        _quietDuringFocusMeta,
        quietDuringFocus.isAcceptableOrUnknown(
          data['quiet_during_focus']!,
          _quietDuringFocusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $RemindersTableTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      ruleKind: $RemindersTableTable.$converterruleKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rule_kind'],
        )!,
      ),
      intervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_minutes'],
      ),
      dailyAtMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_at_minute'],
      ),
      activeFromMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_from_minute'],
      ),
      activeToMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_to_minute'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      quietDuringFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet_during_focus'],
      )!,
    );
  }

  @override
  $RemindersTableTable createAlias(String alias) {
    return $RemindersTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderType, String, String> $convertertype =
      const EnumNameConverter<ReminderType>(ReminderType.values);
  static JsonTypeConverter2<ReminderRuleKind, String, String>
  $converterruleKind = const EnumNameConverter<ReminderRuleKind>(
    ReminderRuleKind.values,
  );
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final int id;
  final ReminderType type;
  final String? title;
  final ReminderRuleKind ruleKind;
  final int? intervalMinutes;
  final int? dailyAtMinute;
  final int? activeFromMinute;
  final int? activeToMinute;
  final bool enabled;
  final bool quietDuringFocus;
  const ReminderRow({
    required this.id,
    required this.type,
    this.title,
    required this.ruleKind,
    this.intervalMinutes,
    this.dailyAtMinute,
    this.activeFromMinute,
    this.activeToMinute,
    required this.enabled,
    required this.quietDuringFocus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $RemindersTableTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    {
      map['rule_kind'] = Variable<String>(
        $RemindersTableTable.$converterruleKind.toSql(ruleKind),
      );
    }
    if (!nullToAbsent || intervalMinutes != null) {
      map['interval_minutes'] = Variable<int>(intervalMinutes);
    }
    if (!nullToAbsent || dailyAtMinute != null) {
      map['daily_at_minute'] = Variable<int>(dailyAtMinute);
    }
    if (!nullToAbsent || activeFromMinute != null) {
      map['active_from_minute'] = Variable<int>(activeFromMinute);
    }
    if (!nullToAbsent || activeToMinute != null) {
      map['active_to_minute'] = Variable<int>(activeToMinute);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['quiet_during_focus'] = Variable<bool>(quietDuringFocus);
    return map;
  }

  RemindersTableCompanion toCompanion(bool nullToAbsent) {
    return RemindersTableCompanion(
      id: Value(id),
      type: Value(type),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      ruleKind: Value(ruleKind),
      intervalMinutes: intervalMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMinutes),
      dailyAtMinute: dailyAtMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyAtMinute),
      activeFromMinute: activeFromMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(activeFromMinute),
      activeToMinute: activeToMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(activeToMinute),
      enabled: Value(enabled),
      quietDuringFocus: Value(quietDuringFocus),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<int>(json['id']),
      type: $RemindersTableTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String?>(json['title']),
      ruleKind: $RemindersTableTable.$converterruleKind.fromJson(
        serializer.fromJson<String>(json['ruleKind']),
      ),
      intervalMinutes: serializer.fromJson<int?>(json['intervalMinutes']),
      dailyAtMinute: serializer.fromJson<int?>(json['dailyAtMinute']),
      activeFromMinute: serializer.fromJson<int?>(json['activeFromMinute']),
      activeToMinute: serializer.fromJson<int?>(json['activeToMinute']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      quietDuringFocus: serializer.fromJson<bool>(json['quietDuringFocus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $RemindersTableTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String?>(title),
      'ruleKind': serializer.toJson<String>(
        $RemindersTableTable.$converterruleKind.toJson(ruleKind),
      ),
      'intervalMinutes': serializer.toJson<int?>(intervalMinutes),
      'dailyAtMinute': serializer.toJson<int?>(dailyAtMinute),
      'activeFromMinute': serializer.toJson<int?>(activeFromMinute),
      'activeToMinute': serializer.toJson<int?>(activeToMinute),
      'enabled': serializer.toJson<bool>(enabled),
      'quietDuringFocus': serializer.toJson<bool>(quietDuringFocus),
    };
  }

  ReminderRow copyWith({
    int? id,
    ReminderType? type,
    Value<String?> title = const Value.absent(),
    ReminderRuleKind? ruleKind,
    Value<int?> intervalMinutes = const Value.absent(),
    Value<int?> dailyAtMinute = const Value.absent(),
    Value<int?> activeFromMinute = const Value.absent(),
    Value<int?> activeToMinute = const Value.absent(),
    bool? enabled,
    bool? quietDuringFocus,
  }) => ReminderRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title.present ? title.value : this.title,
    ruleKind: ruleKind ?? this.ruleKind,
    intervalMinutes: intervalMinutes.present
        ? intervalMinutes.value
        : this.intervalMinutes,
    dailyAtMinute: dailyAtMinute.present
        ? dailyAtMinute.value
        : this.dailyAtMinute,
    activeFromMinute: activeFromMinute.present
        ? activeFromMinute.value
        : this.activeFromMinute,
    activeToMinute: activeToMinute.present
        ? activeToMinute.value
        : this.activeToMinute,
    enabled: enabled ?? this.enabled,
    quietDuringFocus: quietDuringFocus ?? this.quietDuringFocus,
  );
  ReminderRow copyWithCompanion(RemindersTableCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      ruleKind: data.ruleKind.present ? data.ruleKind.value : this.ruleKind,
      intervalMinutes: data.intervalMinutes.present
          ? data.intervalMinutes.value
          : this.intervalMinutes,
      dailyAtMinute: data.dailyAtMinute.present
          ? data.dailyAtMinute.value
          : this.dailyAtMinute,
      activeFromMinute: data.activeFromMinute.present
          ? data.activeFromMinute.value
          : this.activeFromMinute,
      activeToMinute: data.activeToMinute.present
          ? data.activeToMinute.value
          : this.activeToMinute,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      quietDuringFocus: data.quietDuringFocus.present
          ? data.quietDuringFocus.value
          : this.quietDuringFocus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('ruleKind: $ruleKind, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('dailyAtMinute: $dailyAtMinute, ')
          ..write('activeFromMinute: $activeFromMinute, ')
          ..write('activeToMinute: $activeToMinute, ')
          ..write('enabled: $enabled, ')
          ..write('quietDuringFocus: $quietDuringFocus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    ruleKind,
    intervalMinutes,
    dailyAtMinute,
    activeFromMinute,
    activeToMinute,
    enabled,
    quietDuringFocus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.ruleKind == this.ruleKind &&
          other.intervalMinutes == this.intervalMinutes &&
          other.dailyAtMinute == this.dailyAtMinute &&
          other.activeFromMinute == this.activeFromMinute &&
          other.activeToMinute == this.activeToMinute &&
          other.enabled == this.enabled &&
          other.quietDuringFocus == this.quietDuringFocus);
}

class RemindersTableCompanion extends UpdateCompanion<ReminderRow> {
  final Value<int> id;
  final Value<ReminderType> type;
  final Value<String?> title;
  final Value<ReminderRuleKind> ruleKind;
  final Value<int?> intervalMinutes;
  final Value<int?> dailyAtMinute;
  final Value<int?> activeFromMinute;
  final Value<int?> activeToMinute;
  final Value<bool> enabled;
  final Value<bool> quietDuringFocus;
  const RemindersTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.ruleKind = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.dailyAtMinute = const Value.absent(),
    this.activeFromMinute = const Value.absent(),
    this.activeToMinute = const Value.absent(),
    this.enabled = const Value.absent(),
    this.quietDuringFocus = const Value.absent(),
  });
  RemindersTableCompanion.insert({
    this.id = const Value.absent(),
    required ReminderType type,
    this.title = const Value.absent(),
    required ReminderRuleKind ruleKind,
    this.intervalMinutes = const Value.absent(),
    this.dailyAtMinute = const Value.absent(),
    this.activeFromMinute = const Value.absent(),
    this.activeToMinute = const Value.absent(),
    this.enabled = const Value.absent(),
    this.quietDuringFocus = const Value.absent(),
  }) : type = Value(type),
       ruleKind = Value(ruleKind);
  static Insertable<ReminderRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? ruleKind,
    Expression<int>? intervalMinutes,
    Expression<int>? dailyAtMinute,
    Expression<int>? activeFromMinute,
    Expression<int>? activeToMinute,
    Expression<bool>? enabled,
    Expression<bool>? quietDuringFocus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (ruleKind != null) 'rule_kind': ruleKind,
      if (intervalMinutes != null) 'interval_minutes': intervalMinutes,
      if (dailyAtMinute != null) 'daily_at_minute': dailyAtMinute,
      if (activeFromMinute != null) 'active_from_minute': activeFromMinute,
      if (activeToMinute != null) 'active_to_minute': activeToMinute,
      if (enabled != null) 'enabled': enabled,
      if (quietDuringFocus != null) 'quiet_during_focus': quietDuringFocus,
    });
  }

  RemindersTableCompanion copyWith({
    Value<int>? id,
    Value<ReminderType>? type,
    Value<String?>? title,
    Value<ReminderRuleKind>? ruleKind,
    Value<int?>? intervalMinutes,
    Value<int?>? dailyAtMinute,
    Value<int?>? activeFromMinute,
    Value<int?>? activeToMinute,
    Value<bool>? enabled,
    Value<bool>? quietDuringFocus,
  }) {
    return RemindersTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      ruleKind: ruleKind ?? this.ruleKind,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      dailyAtMinute: dailyAtMinute ?? this.dailyAtMinute,
      activeFromMinute: activeFromMinute ?? this.activeFromMinute,
      activeToMinute: activeToMinute ?? this.activeToMinute,
      enabled: enabled ?? this.enabled,
      quietDuringFocus: quietDuringFocus ?? this.quietDuringFocus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $RemindersTableTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (ruleKind.present) {
      map['rule_kind'] = Variable<String>(
        $RemindersTableTable.$converterruleKind.toSql(ruleKind.value),
      );
    }
    if (intervalMinutes.present) {
      map['interval_minutes'] = Variable<int>(intervalMinutes.value);
    }
    if (dailyAtMinute.present) {
      map['daily_at_minute'] = Variable<int>(dailyAtMinute.value);
    }
    if (activeFromMinute.present) {
      map['active_from_minute'] = Variable<int>(activeFromMinute.value);
    }
    if (activeToMinute.present) {
      map['active_to_minute'] = Variable<int>(activeToMinute.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (quietDuringFocus.present) {
      map['quiet_during_focus'] = Variable<bool>(quietDuringFocus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('ruleKind: $ruleKind, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('dailyAtMinute: $dailyAtMinute, ')
          ..write('activeFromMinute: $activeFromMinute, ')
          ..write('activeToMinute: $activeToMinute, ')
          ..write('enabled: $enabled, ')
          ..write('quietDuringFocus: $quietDuringFocus')
          ..write(')'))
        .toString();
  }
}

class $ReminderLogsTableTable extends ReminderLogsTable
    with TableInfo<$ReminderLogsTableTable, ReminderLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<int> reminderId = GeneratedColumn<int>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _firedAtMeta = const VerificationMeta(
    'firedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firedAt = GeneratedColumn<DateTime>(
    'fired_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderOutcome?, String>
  outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ReminderOutcome?>($ReminderLogsTableTable.$converteroutcomen);
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reminderId,
    firedAt,
    outcome,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('fired_at')) {
      context.handle(
        _firedAtMeta,
        firedAt.isAcceptableOrUnknown(data['fired_at']!, _firedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_firedAtMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_id'],
      )!,
      firedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fired_at'],
      )!,
      outcome: $ReminderLogsTableTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        ),
      ),
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  $ReminderLogsTableTable createAlias(String alias) {
    return $ReminderLogsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderOutcome, String, String> $converteroutcome =
      const EnumNameConverter<ReminderOutcome>(ReminderOutcome.values);
  static JsonTypeConverter2<ReminderOutcome?, String?, String?>
  $converteroutcomen = JsonTypeConverter2.asNullable($converteroutcome);
}

class ReminderLogRow extends DataClass implements Insertable<ReminderLogRow> {
  final int id;
  final int reminderId;
  final DateTime firedAt;
  final ReminderOutcome? outcome;
  final DateTime? resolvedAt;
  const ReminderLogRow({
    required this.id,
    required this.reminderId,
    required this.firedAt,
    this.outcome,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reminder_id'] = Variable<int>(reminderId);
    map['fired_at'] = Variable<DateTime>(firedAt);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(
        $ReminderLogsTableTable.$converteroutcomen.toSql(outcome),
      );
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  ReminderLogsTableCompanion toCompanion(bool nullToAbsent) {
    return ReminderLogsTableCompanion(
      id: Value(id),
      reminderId: Value(reminderId),
      firedAt: Value(firedAt),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory ReminderLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderLogRow(
      id: serializer.fromJson<int>(json['id']),
      reminderId: serializer.fromJson<int>(json['reminderId']),
      firedAt: serializer.fromJson<DateTime>(json['firedAt']),
      outcome: $ReminderLogsTableTable.$converteroutcomen.fromJson(
        serializer.fromJson<String?>(json['outcome']),
      ),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reminderId': serializer.toJson<int>(reminderId),
      'firedAt': serializer.toJson<DateTime>(firedAt),
      'outcome': serializer.toJson<String?>(
        $ReminderLogsTableTable.$converteroutcomen.toJson(outcome),
      ),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  ReminderLogRow copyWith({
    int? id,
    int? reminderId,
    DateTime? firedAt,
    Value<ReminderOutcome?> outcome = const Value.absent(),
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => ReminderLogRow(
    id: id ?? this.id,
    reminderId: reminderId ?? this.reminderId,
    firedAt: firedAt ?? this.firedAt,
    outcome: outcome.present ? outcome.value : this.outcome,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  ReminderLogRow copyWithCompanion(ReminderLogsTableCompanion data) {
    return ReminderLogRow(
      id: data.id.present ? data.id.value : this.id,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      firedAt: data.firedAt.present ? data.firedAt.value : this.firedAt,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderLogRow(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('firedAt: $firedAt, ')
          ..write('outcome: $outcome, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, reminderId, firedAt, outcome, resolvedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderLogRow &&
          other.id == this.id &&
          other.reminderId == this.reminderId &&
          other.firedAt == this.firedAt &&
          other.outcome == this.outcome &&
          other.resolvedAt == this.resolvedAt);
}

class ReminderLogsTableCompanion extends UpdateCompanion<ReminderLogRow> {
  final Value<int> id;
  final Value<int> reminderId;
  final Value<DateTime> firedAt;
  final Value<ReminderOutcome?> outcome;
  final Value<DateTime?> resolvedAt;
  const ReminderLogsTableCompanion({
    this.id = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.firedAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  });
  ReminderLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int reminderId,
    required DateTime firedAt,
    this.outcome = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  }) : reminderId = Value(reminderId),
       firedAt = Value(firedAt);
  static Insertable<ReminderLogRow> custom({
    Expression<int>? id,
    Expression<int>? reminderId,
    Expression<DateTime>? firedAt,
    Expression<String>? outcome,
    Expression<DateTime>? resolvedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reminderId != null) 'reminder_id': reminderId,
      if (firedAt != null) 'fired_at': firedAt,
      if (outcome != null) 'outcome': outcome,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
    });
  }

  ReminderLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? reminderId,
    Value<DateTime>? firedAt,
    Value<ReminderOutcome?>? outcome,
    Value<DateTime?>? resolvedAt,
  }) {
    return ReminderLogsTableCompanion(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      firedAt: firedAt ?? this.firedAt,
      outcome: outcome ?? this.outcome,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<int>(reminderId.value);
    }
    if (firedAt.present) {
      map['fired_at'] = Variable<DateTime>(firedAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $ReminderLogsTableTable.$converteroutcomen.toSql(outcome.value),
      );
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('firedAt: $firedAt, ')
          ..write('outcome: $outcome, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTableTable extends WaterLogsTable
    with TableInfo<$WaterLogsTableTable, WaterLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  @override
  late final GeneratedColumn<int> ml = GeneratedColumn<int>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ml, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ml'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $WaterLogsTableTable createAlias(String alias) {
    return $WaterLogsTableTable(attachedDatabase, alias);
  }
}

class WaterLogRow extends DataClass implements Insertable<WaterLogRow> {
  final int id;
  final int ml;
  final DateTime at;
  const WaterLogRow({required this.id, required this.ml, required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ml'] = Variable<int>(ml);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  WaterLogsTableCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsTableCompanion(id: Value(id), ml: Value(ml), at: Value(at));
  }

  factory WaterLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLogRow(
      id: serializer.fromJson<int>(json['id']),
      ml: serializer.fromJson<int>(json['ml']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ml': serializer.toJson<int>(ml),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  WaterLogRow copyWith({int? id, int? ml, DateTime? at}) =>
      WaterLogRow(id: id ?? this.id, ml: ml ?? this.ml, at: at ?? this.at);
  WaterLogRow copyWithCompanion(WaterLogsTableCompanion data) {
    return WaterLogRow(
      id: data.id.present ? data.id.value : this.id,
      ml: data.ml.present ? data.ml.value : this.ml,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogRow(')
          ..write('id: $id, ')
          ..write('ml: $ml, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ml, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLogRow &&
          other.id == this.id &&
          other.ml == this.ml &&
          other.at == this.at);
}

class WaterLogsTableCompanion extends UpdateCompanion<WaterLogRow> {
  final Value<int> id;
  final Value<int> ml;
  final Value<DateTime> at;
  const WaterLogsTableCompanion({
    this.id = const Value.absent(),
    this.ml = const Value.absent(),
    this.at = const Value.absent(),
  });
  WaterLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int ml,
    required DateTime at,
  }) : ml = Value(ml),
       at = Value(at);
  static Insertable<WaterLogRow> custom({
    Expression<int>? id,
    Expression<int>? ml,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ml != null) 'ml': ml,
      if (at != null) 'at': at,
    });
  }

  WaterLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? ml,
    Value<DateTime>? at,
  }) {
    return WaterLogsTableCompanion(
      id: id ?? this.id,
      ml: ml ?? this.ml,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ml.present) {
      map['ml'] = Variable<int>(ml.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('ml: $ml, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $NotifEventsTableTable extends NotifEventsTable
    with TableInfo<$NotifEventsTableTable, NotifEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotifEventsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _packageMeta = const VerificationMeta(
    'package',
  );
  @override
  late final GeneratedColumn<String> package = GeneratedColumn<String>(
    'package',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postedAtMeta = const VerificationMeta(
    'postedAt',
  );
  @override
  late final GeneratedColumn<DateTime> postedAt = GeneratedColumn<DateTime>(
    'posted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceKey,
    package,
    title,
    body,
    postedAt,
    seen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notif_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotifEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('package')) {
      context.handle(
        _packageMeta,
        package.isAcceptableOrUnknown(data['package']!, _packageMeta),
      );
    } else if (isInserting) {
      context.missing(_packageMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('posted_at')) {
      context.handle(
        _postedAtMeta,
        postedAt.isAcceptableOrUnknown(data['posted_at']!, _postedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_postedAtMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotifEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotifEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      package: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      postedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}posted_at'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $NotifEventsTableTable createAlias(String alias) {
    return $NotifEventsTableTable(attachedDatabase, alias);
  }
}

class NotifEventRow extends DataClass implements Insertable<NotifEventRow> {
  final int id;
  final String sourceKey;
  final String package;
  final String? title;
  final String? body;
  final DateTime postedAt;
  final bool seen;
  const NotifEventRow({
    required this.id,
    required this.sourceKey,
    required this.package,
    this.title,
    this.body,
    required this.postedAt,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_key'] = Variable<String>(sourceKey);
    map['package'] = Variable<String>(package);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    map['posted_at'] = Variable<DateTime>(postedAt);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  NotifEventsTableCompanion toCompanion(bool nullToAbsent) {
    return NotifEventsTableCompanion(
      id: Value(id),
      sourceKey: Value(sourceKey),
      package: Value(package),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      postedAt: Value(postedAt),
      seen: Value(seen),
    );
  }

  factory NotifEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotifEventRow(
      id: serializer.fromJson<int>(json['id']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      package: serializer.fromJson<String>(json['package']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      postedAt: serializer.fromJson<DateTime>(json['postedAt']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'package': serializer.toJson<String>(package),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String?>(body),
      'postedAt': serializer.toJson<DateTime>(postedAt),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  NotifEventRow copyWith({
    int? id,
    String? sourceKey,
    String? package,
    Value<String?> title = const Value.absent(),
    Value<String?> body = const Value.absent(),
    DateTime? postedAt,
    bool? seen,
  }) => NotifEventRow(
    id: id ?? this.id,
    sourceKey: sourceKey ?? this.sourceKey,
    package: package ?? this.package,
    title: title.present ? title.value : this.title,
    body: body.present ? body.value : this.body,
    postedAt: postedAt ?? this.postedAt,
    seen: seen ?? this.seen,
  );
  NotifEventRow copyWithCompanion(NotifEventsTableCompanion data) {
    return NotifEventRow(
      id: data.id.present ? data.id.value : this.id,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      package: data.package.present ? data.package.value : this.package,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      postedAt: data.postedAt.present ? data.postedAt.value : this.postedAt,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotifEventRow(')
          ..write('id: $id, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('package: $package, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('postedAt: $postedAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sourceKey, package, title, body, postedAt, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotifEventRow &&
          other.id == this.id &&
          other.sourceKey == this.sourceKey &&
          other.package == this.package &&
          other.title == this.title &&
          other.body == this.body &&
          other.postedAt == this.postedAt &&
          other.seen == this.seen);
}

class NotifEventsTableCompanion extends UpdateCompanion<NotifEventRow> {
  final Value<int> id;
  final Value<String> sourceKey;
  final Value<String> package;
  final Value<String?> title;
  final Value<String?> body;
  final Value<DateTime> postedAt;
  final Value<bool> seen;
  const NotifEventsTableCompanion({
    this.id = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.package = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.postedAt = const Value.absent(),
    this.seen = const Value.absent(),
  });
  NotifEventsTableCompanion.insert({
    this.id = const Value.absent(),
    required String sourceKey,
    required String package,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    required DateTime postedAt,
    this.seen = const Value.absent(),
  }) : sourceKey = Value(sourceKey),
       package = Value(package),
       postedAt = Value(postedAt);
  static Insertable<NotifEventRow> custom({
    Expression<int>? id,
    Expression<String>? sourceKey,
    Expression<String>? package,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? postedAt,
    Expression<bool>? seen,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceKey != null) 'source_key': sourceKey,
      if (package != null) 'package': package,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (postedAt != null) 'posted_at': postedAt,
      if (seen != null) 'seen': seen,
    });
  }

  NotifEventsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceKey,
    Value<String>? package,
    Value<String?>? title,
    Value<String?>? body,
    Value<DateTime>? postedAt,
    Value<bool>? seen,
  }) {
    return NotifEventsTableCompanion(
      id: id ?? this.id,
      sourceKey: sourceKey ?? this.sourceKey,
      package: package ?? this.package,
      title: title ?? this.title,
      body: body ?? this.body,
      postedAt: postedAt ?? this.postedAt,
      seen: seen ?? this.seen,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (package.present) {
      map['package'] = Variable<String>(package.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (postedAt.present) {
      map['posted_at'] = Variable<DateTime>(postedAt.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotifEventsTableCompanion(')
          ..write('id: $id, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('package: $package, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('postedAt: $postedAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }
}

class $CacheItemsTableTable extends CacheItemsTable
    with TableInfo<$CacheItemsTableTable, CacheItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object, String> json =
      GeneratedColumn<String>(
        'json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Object>($CacheItemsTableTable.$converterjson);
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
  late final GeneratedColumnWithTypeConverter<Duration, int> ttl =
      GeneratedColumn<int>(
        'ttl_seconds',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Duration>($CacheItemsTableTable.$converterttl);
  @override
  List<GeneratedColumn> get $columns => [key, json, fetchedAt, ttl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CacheItemRow> instance, {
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CacheItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheItemRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      json: $CacheItemsTableTable.$converterjson.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}json'],
        )!,
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      ttl: $CacheItemsTableTable.$converterttl.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ttl_seconds'],
        )!,
      ),
    );
  }

  @override
  $CacheItemsTableTable createAlias(String alias) {
    return $CacheItemsTableTable(attachedDatabase, alias);
  }

  static TypeConverter<Object, String> $converterjson =
      const JsonValueConverter();
  static TypeConverter<Duration, int> $converterttl =
      const DurationSecondsConverter();
}

class CacheItemRow extends DataClass implements Insertable<CacheItemRow> {
  final String key;
  final Object json;
  final DateTime fetchedAt;
  final Duration ttl;
  const CacheItemRow({
    required this.key,
    required this.json,
    required this.fetchedAt,
    required this.ttl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    {
      map['json'] = Variable<String>(
        $CacheItemsTableTable.$converterjson.toSql(json),
      );
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    {
      map['ttl_seconds'] = Variable<int>(
        $CacheItemsTableTable.$converterttl.toSql(ttl),
      );
    }
    return map;
  }

  CacheItemsTableCompanion toCompanion(bool nullToAbsent) {
    return CacheItemsTableCompanion(
      key: Value(key),
      json: Value(json),
      fetchedAt: Value(fetchedAt),
      ttl: Value(ttl),
    );
  }

  factory CacheItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheItemRow(
      key: serializer.fromJson<String>(json['key']),
      json: serializer.fromJson<Object>(json['json']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      ttl: serializer.fromJson<Duration>(json['ttl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'json': serializer.toJson<Object>(json),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'ttl': serializer.toJson<Duration>(ttl),
    };
  }

  CacheItemRow copyWith({
    String? key,
    Object? json,
    DateTime? fetchedAt,
    Duration? ttl,
  }) => CacheItemRow(
    key: key ?? this.key,
    json: json ?? this.json,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    ttl: ttl ?? this.ttl,
  );
  CacheItemRow copyWithCompanion(CacheItemsTableCompanion data) {
    return CacheItemRow(
      key: data.key.present ? data.key.value : this.key,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      ttl: data.ttl.present ? data.ttl.value : this.ttl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheItemRow(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttl: $ttl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, json, fetchedAt, ttl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheItemRow &&
          other.key == this.key &&
          other.json == this.json &&
          other.fetchedAt == this.fetchedAt &&
          other.ttl == this.ttl);
}

class CacheItemsTableCompanion extends UpdateCompanion<CacheItemRow> {
  final Value<String> key;
  final Value<Object> json;
  final Value<DateTime> fetchedAt;
  final Value<Duration> ttl;
  final Value<int> rowid;
  const CacheItemsTableCompanion({
    this.key = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.ttl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheItemsTableCompanion.insert({
    required String key,
    required Object json,
    required DateTime fetchedAt,
    required Duration ttl,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       json = Value(json),
       fetchedAt = Value(fetchedAt),
       ttl = Value(ttl);
  static Insertable<CacheItemRow> custom({
    Expression<String>? key,
    Expression<String>? json,
    Expression<DateTime>? fetchedAt,
    Expression<int>? ttl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (ttl != null) 'ttl_seconds': ttl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheItemsTableCompanion copyWith({
    Value<String>? key,
    Value<Object>? json,
    Value<DateTime>? fetchedAt,
    Value<Duration>? ttl,
    Value<int>? rowid,
  }) {
    return CacheItemsTableCompanion(
      key: key ?? this.key,
      json: json ?? this.json,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      ttl: ttl ?? this.ttl,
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
      map['json'] = Variable<String>(
        $CacheItemsTableTable.$converterjson.toSql(json.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (ttl.present) {
      map['ttl_seconds'] = Variable<int>(
        $CacheItemsTableTable.$converterttl.toSql(ttl.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheItemsTableCompanion(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttl: $ttl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GDDatabase extends GeneratedDatabase {
  _$GDDatabase(QueryExecutor e) : super(e);
  $GDDatabaseManager get managers => $GDDatabaseManager(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $RemindersTableTable remindersTable = $RemindersTableTable(this);
  late final $ReminderLogsTableTable reminderLogsTable =
      $ReminderLogsTableTable(this);
  late final $WaterLogsTableTable waterLogsTable = $WaterLogsTableTable(this);
  late final $NotifEventsTableTable notifEventsTable = $NotifEventsTableTable(
    this,
  );
  late final $CacheItemsTableTable cacheItemsTable = $CacheItemsTableTable(
    this,
  );
  late final Index reminderLogsReminderId = Index(
    'reminder_logs_reminder_id',
    'CREATE INDEX reminder_logs_reminder_id ON reminder_logs (reminder_id)',
  );
  late final SettingsDao settingsDao = SettingsDao(this as GDDatabase);
  late final RemindersDao remindersDao = RemindersDao(this as GDDatabase);
  late final WaterLogsDao waterLogsDao = WaterLogsDao(this as GDDatabase);
  late final NotifEventsDao notifEventsDao = NotifEventsDao(this as GDDatabase);
  late final CacheItemsDao cacheItemsDao = CacheItemsDao(this as GDDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsTable,
    remindersTable,
    reminderLogsTable,
    waterLogsTable,
    notifEventsTable,
    cacheItemsTable,
    reminderLogsReminderId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_logs', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      required String key,
      required Object value,
      Value<int> rowid,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> key,
      Value<Object> value,
      Value<int> rowid,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$GDDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Object, Object, String> get value =>
      $composableBuilder(
        column: $table.value,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$GDDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object, String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $SettingsTableTable,
          SettingRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$GDDatabase, $SettingsTableTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$GDDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<Object> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  SettingsTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required Object value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $SettingsTableTable,
      SettingRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$GDDatabase, $SettingsTableTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableTableCreateCompanionBuilder =
    RemindersTableCompanion Function({
      Value<int> id,
      required ReminderType type,
      Value<String?> title,
      required ReminderRuleKind ruleKind,
      Value<int?> intervalMinutes,
      Value<int?> dailyAtMinute,
      Value<int?> activeFromMinute,
      Value<int?> activeToMinute,
      Value<bool> enabled,
      Value<bool> quietDuringFocus,
    });
typedef $$RemindersTableTableUpdateCompanionBuilder =
    RemindersTableCompanion Function({
      Value<int> id,
      Value<ReminderType> type,
      Value<String?> title,
      Value<ReminderRuleKind> ruleKind,
      Value<int?> intervalMinutes,
      Value<int?> dailyAtMinute,
      Value<int?> activeFromMinute,
      Value<int?> activeToMinute,
      Value<bool> enabled,
      Value<bool> quietDuringFocus,
    });

final class $$RemindersTableTableReferences
    extends BaseReferences<_$GDDatabase, $RemindersTableTable, ReminderRow> {
  $$RemindersTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ReminderLogsTableTable, List<ReminderLogRow>>
  _reminderLogsTableRefsTable(_$GDDatabase db) => MultiTypedResultKey.fromTable(
    db.reminderLogsTable,
    aliasName: $_aliasNameGenerator(
      db.remindersTable.id,
      db.reminderLogsTable.reminderId,
    ),
  );

  $$ReminderLogsTableTableProcessedTableManager get reminderLogsTableRefs {
    final manager = $$ReminderLogsTableTableTableManager(
      $_db,
      $_db.reminderLogsTable,
    ).filter((f) => f.reminderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderLogsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RemindersTableTableFilterComposer
    extends Composer<_$GDDatabase, $RemindersTableTable> {
  $$RemindersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderType, ReminderType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderRuleKind, ReminderRuleKind, String>
  get ruleKind => $composableBuilder(
    column: $table.ruleKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyAtMinute => $composableBuilder(
    column: $table.dailyAtMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeFromMinute => $composableBuilder(
    column: $table.activeFromMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeToMinute => $composableBuilder(
    column: $table.activeToMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quietDuringFocus => $composableBuilder(
    column: $table.quietDuringFocus,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reminderLogsTableRefs(
    Expression<bool> Function($$ReminderLogsTableTableFilterComposer f) f,
  ) {
    final $$ReminderLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderLogsTable,
      getReferencedColumn: (t) => t.reminderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.reminderLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemindersTableTableOrderingComposer
    extends Composer<_$GDDatabase, $RemindersTableTable> {
  $$RemindersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleKind => $composableBuilder(
    column: $table.ruleKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyAtMinute => $composableBuilder(
    column: $table.dailyAtMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeFromMinute => $composableBuilder(
    column: $table.activeFromMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeToMinute => $composableBuilder(
    column: $table.activeToMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quietDuringFocus => $composableBuilder(
    column: $table.quietDuringFocus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $RemindersTableTable> {
  $$RemindersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderRuleKind, String> get ruleKind =>
      $composableBuilder(column: $table.ruleKind, builder: (column) => column);

  GeneratedColumn<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyAtMinute => $composableBuilder(
    column: $table.dailyAtMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeFromMinute => $composableBuilder(
    column: $table.activeFromMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeToMinute => $composableBuilder(
    column: $table.activeToMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get quietDuringFocus => $composableBuilder(
    column: $table.quietDuringFocus,
    builder: (column) => column,
  );

  Expression<T> reminderLogsTableRefs<T extends Object>(
    Expression<T> Function($$ReminderLogsTableTableAnnotationComposer a) f,
  ) {
    final $$ReminderLogsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderLogsTable,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderLogsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderLogsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RemindersTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $RemindersTableTable,
          ReminderRow,
          $$RemindersTableTableFilterComposer,
          $$RemindersTableTableOrderingComposer,
          $$RemindersTableTableAnnotationComposer,
          $$RemindersTableTableCreateCompanionBuilder,
          $$RemindersTableTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool reminderLogsTableRefs})
        > {
  $$RemindersTableTableTableManager(_$GDDatabase db, $RemindersTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ReminderType> type = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<ReminderRuleKind> ruleKind = const Value.absent(),
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int?> dailyAtMinute = const Value.absent(),
                Value<int?> activeFromMinute = const Value.absent(),
                Value<int?> activeToMinute = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> quietDuringFocus = const Value.absent(),
              }) => RemindersTableCompanion(
                id: id,
                type: type,
                title: title,
                ruleKind: ruleKind,
                intervalMinutes: intervalMinutes,
                dailyAtMinute: dailyAtMinute,
                activeFromMinute: activeFromMinute,
                activeToMinute: activeToMinute,
                enabled: enabled,
                quietDuringFocus: quietDuringFocus,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ReminderType type,
                Value<String?> title = const Value.absent(),
                required ReminderRuleKind ruleKind,
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int?> dailyAtMinute = const Value.absent(),
                Value<int?> activeFromMinute = const Value.absent(),
                Value<int?> activeToMinute = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> quietDuringFocus = const Value.absent(),
              }) => RemindersTableCompanion.insert(
                id: id,
                type: type,
                title: title,
                ruleKind: ruleKind,
                intervalMinutes: intervalMinutes,
                dailyAtMinute: dailyAtMinute,
                activeFromMinute: activeFromMinute,
                activeToMinute: activeToMinute,
                enabled: enabled,
                quietDuringFocus: quietDuringFocus,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RemindersTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderLogsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (reminderLogsTableRefs) db.reminderLogsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reminderLogsTableRefs)
                    await $_getPrefetchedData<
                      ReminderRow,
                      $RemindersTableTable,
                      ReminderLogRow
                    >(
                      currentTable: table,
                      referencedTable: $$RemindersTableTableReferences
                          ._reminderLogsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RemindersTableTableReferences(
                            db,
                            table,
                            p0,
                          ).reminderLogsTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.reminderId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RemindersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $RemindersTableTable,
      ReminderRow,
      $$RemindersTableTableFilterComposer,
      $$RemindersTableTableOrderingComposer,
      $$RemindersTableTableAnnotationComposer,
      $$RemindersTableTableCreateCompanionBuilder,
      $$RemindersTableTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool reminderLogsTableRefs})
    >;
typedef $$ReminderLogsTableTableCreateCompanionBuilder =
    ReminderLogsTableCompanion Function({
      Value<int> id,
      required int reminderId,
      required DateTime firedAt,
      Value<ReminderOutcome?> outcome,
      Value<DateTime?> resolvedAt,
    });
typedef $$ReminderLogsTableTableUpdateCompanionBuilder =
    ReminderLogsTableCompanion Function({
      Value<int> id,
      Value<int> reminderId,
      Value<DateTime> firedAt,
      Value<ReminderOutcome?> outcome,
      Value<DateTime?> resolvedAt,
    });

final class $$ReminderLogsTableTableReferences
    extends
        BaseReferences<_$GDDatabase, $ReminderLogsTableTable, ReminderLogRow> {
  $$ReminderLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RemindersTableTable _reminderIdTable(_$GDDatabase db) =>
      db.remindersTable.createAlias(
        $_aliasNameGenerator(
          db.reminderLogsTable.reminderId,
          db.remindersTable.id,
        ),
      );

  $$RemindersTableTableProcessedTableManager get reminderId {
    final $_column = $_itemColumn<int>('reminder_id')!;

    final manager = $$RemindersTableTableTableManager(
      $_db,
      $_db.remindersTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reminderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderLogsTableTableFilterComposer
    extends Composer<_$GDDatabase, $ReminderLogsTableTable> {
  $$ReminderLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firedAt => $composableBuilder(
    column: $table.firedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderOutcome?, ReminderOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RemindersTableTableFilterComposer get reminderId {
    final $$RemindersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.remindersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableTableFilterComposer(
            $db: $db,
            $table: $db.remindersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderLogsTableTableOrderingComposer
    extends Composer<_$GDDatabase, $ReminderLogsTableTable> {
  $$ReminderLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firedAt => $composableBuilder(
    column: $table.firedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemindersTableTableOrderingComposer get reminderId {
    final $$RemindersTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.remindersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableTableOrderingComposer(
            $db: $db,
            $table: $db.remindersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderLogsTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $ReminderLogsTableTable> {
  $$ReminderLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get firedAt =>
      $composableBuilder(column: $table.firedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderOutcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  $$RemindersTableTableAnnotationComposer get reminderId {
    final $$RemindersTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.remindersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableTableAnnotationComposer(
            $db: $db,
            $table: $db.remindersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderLogsTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $ReminderLogsTableTable,
          ReminderLogRow,
          $$ReminderLogsTableTableFilterComposer,
          $$ReminderLogsTableTableOrderingComposer,
          $$ReminderLogsTableTableAnnotationComposer,
          $$ReminderLogsTableTableCreateCompanionBuilder,
          $$ReminderLogsTableTableUpdateCompanionBuilder,
          (ReminderLogRow, $$ReminderLogsTableTableReferences),
          ReminderLogRow,
          PrefetchHooks Function({bool reminderId})
        > {
  $$ReminderLogsTableTableTableManager(
    _$GDDatabase db,
    $ReminderLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reminderId = const Value.absent(),
                Value<DateTime> firedAt = const Value.absent(),
                Value<ReminderOutcome?> outcome = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => ReminderLogsTableCompanion(
                id: id,
                reminderId: reminderId,
                firedAt: firedAt,
                outcome: outcome,
                resolvedAt: resolvedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reminderId,
                required DateTime firedAt,
                Value<ReminderOutcome?> outcome = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => ReminderLogsTableCompanion.insert(
                id: id,
                reminderId: reminderId,
                firedAt: firedAt,
                outcome: outcome,
                resolvedAt: resolvedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReminderLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reminderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.reminderId,
                                referencedTable:
                                    $$ReminderLogsTableTableReferences
                                        ._reminderIdTable(db),
                                referencedColumn:
                                    $$ReminderLogsTableTableReferences
                                        ._reminderIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $ReminderLogsTableTable,
      ReminderLogRow,
      $$ReminderLogsTableTableFilterComposer,
      $$ReminderLogsTableTableOrderingComposer,
      $$ReminderLogsTableTableAnnotationComposer,
      $$ReminderLogsTableTableCreateCompanionBuilder,
      $$ReminderLogsTableTableUpdateCompanionBuilder,
      (ReminderLogRow, $$ReminderLogsTableTableReferences),
      ReminderLogRow,
      PrefetchHooks Function({bool reminderId})
    >;
typedef $$WaterLogsTableTableCreateCompanionBuilder =
    WaterLogsTableCompanion Function({
      Value<int> id,
      required int ml,
      required DateTime at,
    });
typedef $$WaterLogsTableTableUpdateCompanionBuilder =
    WaterLogsTableCompanion Function({
      Value<int> id,
      Value<int> ml,
      Value<DateTime> at,
    });

class $$WaterLogsTableTableFilterComposer
    extends Composer<_$GDDatabase, $WaterLogsTableTable> {
  $$WaterLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterLogsTableTableOrderingComposer
    extends Composer<_$GDDatabase, $WaterLogsTableTable> {
  $$WaterLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterLogsTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $WaterLogsTableTable> {
  $$WaterLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ml =>
      $composableBuilder(column: $table.ml, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$WaterLogsTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $WaterLogsTableTable,
          WaterLogRow,
          $$WaterLogsTableTableFilterComposer,
          $$WaterLogsTableTableOrderingComposer,
          $$WaterLogsTableTableAnnotationComposer,
          $$WaterLogsTableTableCreateCompanionBuilder,
          $$WaterLogsTableTableUpdateCompanionBuilder,
          (
            WaterLogRow,
            BaseReferences<_$GDDatabase, $WaterLogsTableTable, WaterLogRow>,
          ),
          WaterLogRow,
          PrefetchHooks Function()
        > {
  $$WaterLogsTableTableTableManager(_$GDDatabase db, $WaterLogsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterLogsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ml = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => WaterLogsTableCompanion(id: id, ml: ml, at: at),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ml,
                required DateTime at,
              }) => WaterLogsTableCompanion.insert(id: id, ml: ml, at: at),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $WaterLogsTableTable,
      WaterLogRow,
      $$WaterLogsTableTableFilterComposer,
      $$WaterLogsTableTableOrderingComposer,
      $$WaterLogsTableTableAnnotationComposer,
      $$WaterLogsTableTableCreateCompanionBuilder,
      $$WaterLogsTableTableUpdateCompanionBuilder,
      (
        WaterLogRow,
        BaseReferences<_$GDDatabase, $WaterLogsTableTable, WaterLogRow>,
      ),
      WaterLogRow,
      PrefetchHooks Function()
    >;
typedef $$NotifEventsTableTableCreateCompanionBuilder =
    NotifEventsTableCompanion Function({
      Value<int> id,
      required String sourceKey,
      required String package,
      Value<String?> title,
      Value<String?> body,
      required DateTime postedAt,
      Value<bool> seen,
    });
typedef $$NotifEventsTableTableUpdateCompanionBuilder =
    NotifEventsTableCompanion Function({
      Value<int> id,
      Value<String> sourceKey,
      Value<String> package,
      Value<String?> title,
      Value<String?> body,
      Value<DateTime> postedAt,
      Value<bool> seen,
    });

class $$NotifEventsTableTableFilterComposer
    extends Composer<_$GDDatabase, $NotifEventsTableTable> {
  $$NotifEventsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get package => $composableBuilder(
    column: $table.package,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotifEventsTableTableOrderingComposer
    extends Composer<_$GDDatabase, $NotifEventsTableTable> {
  $$NotifEventsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get package => $composableBuilder(
    column: $table.package,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotifEventsTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $NotifEventsTableTable> {
  $$NotifEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<String> get package =>
      $composableBuilder(column: $table.package, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get postedAt =>
      $composableBuilder(column: $table.postedAt, builder: (column) => column);

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);
}

class $$NotifEventsTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $NotifEventsTableTable,
          NotifEventRow,
          $$NotifEventsTableTableFilterComposer,
          $$NotifEventsTableTableOrderingComposer,
          $$NotifEventsTableTableAnnotationComposer,
          $$NotifEventsTableTableCreateCompanionBuilder,
          $$NotifEventsTableTableUpdateCompanionBuilder,
          (
            NotifEventRow,
            BaseReferences<_$GDDatabase, $NotifEventsTableTable, NotifEventRow>,
          ),
          NotifEventRow,
          PrefetchHooks Function()
        > {
  $$NotifEventsTableTableTableManager(
    _$GDDatabase db,
    $NotifEventsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotifEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotifEventsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotifEventsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<String> package = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<DateTime> postedAt = const Value.absent(),
                Value<bool> seen = const Value.absent(),
              }) => NotifEventsTableCompanion(
                id: id,
                sourceKey: sourceKey,
                package: package,
                title: title,
                body: body,
                postedAt: postedAt,
                seen: seen,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceKey,
                required String package,
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                required DateTime postedAt,
                Value<bool> seen = const Value.absent(),
              }) => NotifEventsTableCompanion.insert(
                id: id,
                sourceKey: sourceKey,
                package: package,
                title: title,
                body: body,
                postedAt: postedAt,
                seen: seen,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotifEventsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $NotifEventsTableTable,
      NotifEventRow,
      $$NotifEventsTableTableFilterComposer,
      $$NotifEventsTableTableOrderingComposer,
      $$NotifEventsTableTableAnnotationComposer,
      $$NotifEventsTableTableCreateCompanionBuilder,
      $$NotifEventsTableTableUpdateCompanionBuilder,
      (
        NotifEventRow,
        BaseReferences<_$GDDatabase, $NotifEventsTableTable, NotifEventRow>,
      ),
      NotifEventRow,
      PrefetchHooks Function()
    >;
typedef $$CacheItemsTableTableCreateCompanionBuilder =
    CacheItemsTableCompanion Function({
      required String key,
      required Object json,
      required DateTime fetchedAt,
      required Duration ttl,
      Value<int> rowid,
    });
typedef $$CacheItemsTableTableUpdateCompanionBuilder =
    CacheItemsTableCompanion Function({
      Value<String> key,
      Value<Object> json,
      Value<DateTime> fetchedAt,
      Value<Duration> ttl,
      Value<int> rowid,
    });

class $$CacheItemsTableTableFilterComposer
    extends Composer<_$GDDatabase, $CacheItemsTableTable> {
  $$CacheItemsTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Object, Object, String> get json =>
      $composableBuilder(
        column: $table.json,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Duration, Duration, int> get ttl =>
      $composableBuilder(
        column: $table.ttl,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CacheItemsTableTableOrderingComposer
    extends Composer<_$GDDatabase, $CacheItemsTableTable> {
  $$CacheItemsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttl => $composableBuilder(
    column: $table.ttl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CacheItemsTableTableAnnotationComposer
    extends Composer<_$GDDatabase, $CacheItemsTableTable> {
  $$CacheItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object, String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Duration, int> get ttl =>
      $composableBuilder(column: $table.ttl, builder: (column) => column);
}

class $$CacheItemsTableTableTableManager
    extends
        RootTableManager<
          _$GDDatabase,
          $CacheItemsTableTable,
          CacheItemRow,
          $$CacheItemsTableTableFilterComposer,
          $$CacheItemsTableTableOrderingComposer,
          $$CacheItemsTableTableAnnotationComposer,
          $$CacheItemsTableTableCreateCompanionBuilder,
          $$CacheItemsTableTableUpdateCompanionBuilder,
          (
            CacheItemRow,
            BaseReferences<_$GDDatabase, $CacheItemsTableTable, CacheItemRow>,
          ),
          CacheItemRow,
          PrefetchHooks Function()
        > {
  $$CacheItemsTableTableTableManager(
    _$GDDatabase db,
    $CacheItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheItemsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<Object> json = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<Duration> ttl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheItemsTableCompanion(
                key: key,
                json: json,
                fetchedAt: fetchedAt,
                ttl: ttl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required Object json,
                required DateTime fetchedAt,
                required Duration ttl,
                Value<int> rowid = const Value.absent(),
              }) => CacheItemsTableCompanion.insert(
                key: key,
                json: json,
                fetchedAt: fetchedAt,
                ttl: ttl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CacheItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GDDatabase,
      $CacheItemsTableTable,
      CacheItemRow,
      $$CacheItemsTableTableFilterComposer,
      $$CacheItemsTableTableOrderingComposer,
      $$CacheItemsTableTableAnnotationComposer,
      $$CacheItemsTableTableCreateCompanionBuilder,
      $$CacheItemsTableTableUpdateCompanionBuilder,
      (
        CacheItemRow,
        BaseReferences<_$GDDatabase, $CacheItemsTableTable, CacheItemRow>,
      ),
      CacheItemRow,
      PrefetchHooks Function()
    >;

class $GDDatabaseManager {
  final _$GDDatabase _db;
  $GDDatabaseManager(this._db);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$RemindersTableTableTableManager get remindersTable =>
      $$RemindersTableTableTableManager(_db, _db.remindersTable);
  $$ReminderLogsTableTableTableManager get reminderLogsTable =>
      $$ReminderLogsTableTableTableManager(_db, _db.reminderLogsTable);
  $$WaterLogsTableTableTableManager get waterLogsTable =>
      $$WaterLogsTableTableTableManager(_db, _db.waterLogsTable);
  $$NotifEventsTableTableTableManager get notifEventsTable =>
      $$NotifEventsTableTableTableManager(_db, _db.notifEventsTable);
  $$CacheItemsTableTableTableManager get cacheItemsTable =>
      $$CacheItemsTableTableTableManager(_db, _db.cacheItemsTable);
}
