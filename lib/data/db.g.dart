// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $LedgersTable extends Ledgers with TableInfo<$LedgersTable, Ledger> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CNY'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('personal'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _myRoleMeta = const VerificationMeta('myRole');
  @override
  late final GeneratedColumn<String> myRole = GeneratedColumn<String>(
      'my_role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('owner'));
  static const VerificationMeta _memberCountMeta =
      const VerificationMeta('memberCount');
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
      'member_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _isSharedMeta =
      const VerificationMeta('isShared');
  @override
  late final GeneratedColumn<bool> isShared = GeneratedColumn<bool>(
      'is_shared', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_shared" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _ownerUserIdMeta =
      const VerificationMeta('ownerUserId');
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
      'owner_user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _monthStartDayMeta =
      const VerificationMeta('monthStartDay');
  @override
  late final GeneratedColumn<int> monthStartDay = GeneratedColumn<int>(
      'month_start_day', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        currency,
        type,
        createdAt,
        syncId,
        myRole,
        memberCount,
        isShared,
        ownerUserId,
        monthStartDay
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledgers';
  @override
  VerificationContext validateIntegrity(Insertable<Ledger> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('my_role')) {
      context.handle(_myRoleMeta,
          myRole.isAcceptableOrUnknown(data['my_role']!, _myRoleMeta));
    }
    if (data.containsKey('member_count')) {
      context.handle(
          _memberCountMeta,
          memberCount.isAcceptableOrUnknown(
              data['member_count']!, _memberCountMeta));
    }
    if (data.containsKey('is_shared')) {
      context.handle(_isSharedMeta,
          isShared.isAcceptableOrUnknown(data['is_shared']!, _isSharedMeta));
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
          _ownerUserIdMeta,
          ownerUserId.isAcceptableOrUnknown(
              data['owner_user_id']!, _ownerUserIdMeta));
    }
    if (data.containsKey('month_start_day')) {
      context.handle(
          _monthStartDayMeta,
          monthStartDay.isAcceptableOrUnknown(
              data['month_start_day']!, _monthStartDayMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ledger map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ledger(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      myRole: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}my_role'])!,
      memberCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_count'])!,
      isShared: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_shared'])!,
      ownerUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_user_id']),
      monthStartDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}month_start_day'])!,
    );
  }

  @override
  $LedgersTable createAlias(String alias) {
    return $LedgersTable(attachedDatabase, alias);
  }
}

class Ledger extends DataClass implements Insertable<Ledger> {
  final int id;
  final String name;
  final String currency;
  final String type;
  final DateTime createdAt;
  final String? syncId;
  final String myRole;
  final int memberCount;
  final bool isShared;
  final String? ownerUserId;
  final int monthStartDay;
  const Ledger(
      {required this.id,
      required this.name,
      required this.currency,
      required this.type,
      required this.createdAt,
      this.syncId,
      required this.myRole,
      required this.memberCount,
      required this.isShared,
      this.ownerUserId,
      required this.monthStartDay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['currency'] = Variable<String>(currency);
    map['type'] = Variable<String>(type);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['my_role'] = Variable<String>(myRole);
    map['member_count'] = Variable<int>(memberCount);
    map['is_shared'] = Variable<bool>(isShared);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['month_start_day'] = Variable<int>(monthStartDay);
    return map;
  }

  LedgersCompanion toCompanion(bool nullToAbsent) {
    return LedgersCompanion(
      id: Value(id),
      name: Value(name),
      currency: Value(currency),
      type: Value(type),
      createdAt: Value(createdAt),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      myRole: Value(myRole),
      memberCount: Value(memberCount),
      isShared: Value(isShared),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      monthStartDay: Value(monthStartDay),
    );
  }

  factory Ledger.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ledger(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      currency: serializer.fromJson<String>(json['currency']),
      type: serializer.fromJson<String>(json['type']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      myRole: serializer.fromJson<String>(json['myRole']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      isShared: serializer.fromJson<bool>(json['isShared']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      monthStartDay: serializer.fromJson<int>(json['monthStartDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'currency': serializer.toJson<String>(currency),
      'type': serializer.toJson<String>(type),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncId': serializer.toJson<String?>(syncId),
      'myRole': serializer.toJson<String>(myRole),
      'memberCount': serializer.toJson<int>(memberCount),
      'isShared': serializer.toJson<bool>(isShared),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'monthStartDay': serializer.toJson<int>(monthStartDay),
    };
  }

  Ledger copyWith(
          {int? id,
          String? name,
          String? currency,
          String? type,
          DateTime? createdAt,
          Value<String?> syncId = const Value.absent(),
          String? myRole,
          int? memberCount,
          bool? isShared,
          Value<String?> ownerUserId = const Value.absent(),
          int? monthStartDay}) =>
      Ledger(
        id: id ?? this.id,
        name: name ?? this.name,
        currency: currency ?? this.currency,
        type: type ?? this.type,
        createdAt: createdAt ?? this.createdAt,
        syncId: syncId.present ? syncId.value : this.syncId,
        myRole: myRole ?? this.myRole,
        memberCount: memberCount ?? this.memberCount,
        isShared: isShared ?? this.isShared,
        ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
        monthStartDay: monthStartDay ?? this.monthStartDay,
      );
  Ledger copyWithCompanion(LedgersCompanion data) {
    return Ledger(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      currency: data.currency.present ? data.currency.value : this.currency,
      type: data.type.present ? data.type.value : this.type,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      myRole: data.myRole.present ? data.myRole.value : this.myRole,
      memberCount:
          data.memberCount.present ? data.memberCount.value : this.memberCount,
      isShared: data.isShared.present ? data.isShared.value : this.isShared,
      ownerUserId:
          data.ownerUserId.present ? data.ownerUserId.value : this.ownerUserId,
      monthStartDay: data.monthStartDay.present
          ? data.monthStartDay.value
          : this.monthStartDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ledger(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncId: $syncId, ')
          ..write('myRole: $myRole, ')
          ..write('memberCount: $memberCount, ')
          ..write('isShared: $isShared, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('monthStartDay: $monthStartDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, currency, type, createdAt, syncId,
      myRole, memberCount, isShared, ownerUserId, monthStartDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ledger &&
          other.id == this.id &&
          other.name == this.name &&
          other.currency == this.currency &&
          other.type == this.type &&
          other.createdAt == this.createdAt &&
          other.syncId == this.syncId &&
          other.myRole == this.myRole &&
          other.memberCount == this.memberCount &&
          other.isShared == this.isShared &&
          other.ownerUserId == this.ownerUserId &&
          other.monthStartDay == this.monthStartDay);
}

class LedgersCompanion extends UpdateCompanion<Ledger> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> currency;
  final Value<String> type;
  final Value<DateTime> createdAt;
  final Value<String?> syncId;
  final Value<String> myRole;
  final Value<int> memberCount;
  final Value<bool> isShared;
  final Value<String?> ownerUserId;
  final Value<int> monthStartDay;
  const LedgersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.currency = const Value.absent(),
    this.type = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncId = const Value.absent(),
    this.myRole = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.isShared = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.monthStartDay = const Value.absent(),
  });
  LedgersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.currency = const Value.absent(),
    this.type = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncId = const Value.absent(),
    this.myRole = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.isShared = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.monthStartDay = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Ledger> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? currency,
    Expression<String>? type,
    Expression<DateTime>? createdAt,
    Expression<String>? syncId,
    Expression<String>? myRole,
    Expression<int>? memberCount,
    Expression<bool>? isShared,
    Expression<String>? ownerUserId,
    Expression<int>? monthStartDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
      if (type != null) 'type': type,
      if (createdAt != null) 'created_at': createdAt,
      if (syncId != null) 'sync_id': syncId,
      if (myRole != null) 'my_role': myRole,
      if (memberCount != null) 'member_count': memberCount,
      if (isShared != null) 'is_shared': isShared,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (monthStartDay != null) 'month_start_day': monthStartDay,
    });
  }

  LedgersCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? currency,
      Value<String>? type,
      Value<DateTime>? createdAt,
      Value<String?>? syncId,
      Value<String>? myRole,
      Value<int>? memberCount,
      Value<bool>? isShared,
      Value<String?>? ownerUserId,
      Value<int>? monthStartDay}) {
    return LedgersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      syncId: syncId ?? this.syncId,
      myRole: myRole ?? this.myRole,
      memberCount: memberCount ?? this.memberCount,
      isShared: isShared ?? this.isShared,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      monthStartDay: monthStartDay ?? this.monthStartDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (myRole.present) {
      map['my_role'] = Variable<String>(myRole.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (isShared.present) {
      map['is_shared'] = Variable<bool>(isShared.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (monthStartDay.present) {
      map['month_start_day'] = Variable<int>(monthStartDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncId: $syncId, ')
          ..write('myRole: $myRole, ')
          ..write('memberCount: $memberCount, ')
          ..write('isShared: $isShared, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('monthStartDay: $monthStartDay')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CNY'));
  static const VerificationMeta _initialBalanceMeta =
      const VerificationMeta('initialBalance');
  @override
  late final GeneratedColumn<double> initialBalance = GeneratedColumn<double>(
      'initial_balance', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _billingDayMeta =
      const VerificationMeta('billingDay');
  @override
  late final GeneratedColumn<int> billingDay = GeneratedColumn<int>(
      'billing_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _paymentDueDayMeta =
      const VerificationMeta('paymentDueDay');
  @override
  late final GeneratedColumn<int> paymentDueDay = GeneratedColumn<int>(
      'payment_due_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bank_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardLastFourMeta =
      const VerificationMeta('cardLastFour');
  @override
  late final GeneratedColumn<String> cardLastFour = GeneratedColumn<String>(
      'card_last_four', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
      'hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("hidden" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _excludeFromTotalMeta =
      const VerificationMeta('excludeFromTotal');
  @override
  late final GeneratedColumn<bool> excludeFromTotal = GeneratedColumn<bool>(
      'exclude_from_total', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("exclude_from_total" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ledgerId,
        name,
        type,
        currency,
        initialBalance,
        createdAt,
        updatedAt,
        sortOrder,
        creditLimit,
        billingDay,
        paymentDueDay,
        bankName,
        cardLastFour,
        note,
        syncId,
        hidden,
        excludeFromTotal
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(Insertable<Account> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('initial_balance')) {
      context.handle(
          _initialBalanceMeta,
          initialBalance.isAcceptableOrUnknown(
              data['initial_balance']!, _initialBalanceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('billing_day')) {
      context.handle(
          _billingDayMeta,
          billingDay.isAcceptableOrUnknown(
              data['billing_day']!, _billingDayMeta));
    }
    if (data.containsKey('payment_due_day')) {
      context.handle(
          _paymentDueDayMeta,
          paymentDueDay.isAcceptableOrUnknown(
              data['payment_due_day']!, _paymentDueDayMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta));
    }
    if (data.containsKey('card_last_four')) {
      context.handle(
          _cardLastFourMeta,
          cardLastFour.isAcceptableOrUnknown(
              data['card_last_four']!, _cardLastFourMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('hidden')) {
      context.handle(_hiddenMeta,
          hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta));
    }
    if (data.containsKey('exclude_from_total')) {
      context.handle(
          _excludeFromTotalMeta,
          excludeFromTotal.isAcceptableOrUnknown(
              data['exclude_from_total']!, _excludeFromTotalMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      initialBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}initial_balance'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit']),
      billingDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}billing_day']),
      paymentDueDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}payment_due_day']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_name']),
      cardLastFour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_last_four']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      hidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden'])!,
      excludeFromTotal: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}exclude_from_total'])!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final int ledgerId;
  final String name;
  final String type;
  final String currency;
  final double initialBalance;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int sortOrder;
  final double? creditLimit;
  final int? billingDay;
  final int? paymentDueDay;
  final String? bankName;
  final String? cardLastFour;
  final String? note;
  final String? syncId;

  /// 隐藏:true 时该账户不再出现在记账/转账/周期选择器,账户管理页移入「已隐藏」分区。
  /// 仍计入账户余额、净资产、资产构成、净值趋势(.docs/account-archive/01 §二 D1)。
  final bool hidden;

  /// 不计入总资产:true 时该账户余额不进净资产、总资产/总负债、资产构成、
  /// 净值趋势(#651)。账户本身照常可记账/转账、显示余额,与 [hidden] 相互独立。
  final bool excludeFromTotal;
  const Account(
      {required this.id,
      required this.ledgerId,
      required this.name,
      required this.type,
      required this.currency,
      required this.initialBalance,
      this.createdAt,
      this.updatedAt,
      required this.sortOrder,
      this.creditLimit,
      this.billingDay,
      this.paymentDueDay,
      this.bankName,
      this.cardLastFour,
      this.note,
      this.syncId,
      required this.hidden,
      required this.excludeFromTotal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ledger_id'] = Variable<int>(ledgerId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['currency'] = Variable<String>(currency);
    map['initial_balance'] = Variable<double>(initialBalance);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<double>(creditLimit);
    }
    if (!nullToAbsent || billingDay != null) {
      map['billing_day'] = Variable<int>(billingDay);
    }
    if (!nullToAbsent || paymentDueDay != null) {
      map['payment_due_day'] = Variable<int>(paymentDueDay);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || cardLastFour != null) {
      map['card_last_four'] = Variable<String>(cardLastFour);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['hidden'] = Variable<bool>(hidden);
    map['exclude_from_total'] = Variable<bool>(excludeFromTotal);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      ledgerId: Value(ledgerId),
      name: Value(name),
      type: Value(type),
      currency: Value(currency),
      initialBalance: Value(initialBalance),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      sortOrder: Value(sortOrder),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      billingDay: billingDay == null && nullToAbsent
          ? const Value.absent()
          : Value(billingDay),
      paymentDueDay: paymentDueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentDueDay),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      cardLastFour: cardLastFour == null && nullToAbsent
          ? const Value.absent()
          : Value(cardLastFour),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      hidden: Value(hidden),
      excludeFromTotal: Value(excludeFromTotal),
    );
  }

  factory Account.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      currency: serializer.fromJson<String>(json['currency']),
      initialBalance: serializer.fromJson<double>(json['initialBalance']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      creditLimit: serializer.fromJson<double?>(json['creditLimit']),
      billingDay: serializer.fromJson<int?>(json['billingDay']),
      paymentDueDay: serializer.fromJson<int?>(json['paymentDueDay']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      cardLastFour: serializer.fromJson<String?>(json['cardLastFour']),
      note: serializer.fromJson<String?>(json['note']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      excludeFromTotal: serializer.fromJson<bool>(json['excludeFromTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'currency': serializer.toJson<String>(currency),
      'initialBalance': serializer.toJson<double>(initialBalance),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'creditLimit': serializer.toJson<double?>(creditLimit),
      'billingDay': serializer.toJson<int?>(billingDay),
      'paymentDueDay': serializer.toJson<int?>(paymentDueDay),
      'bankName': serializer.toJson<String?>(bankName),
      'cardLastFour': serializer.toJson<String?>(cardLastFour),
      'note': serializer.toJson<String?>(note),
      'syncId': serializer.toJson<String?>(syncId),
      'hidden': serializer.toJson<bool>(hidden),
      'excludeFromTotal': serializer.toJson<bool>(excludeFromTotal),
    };
  }

  Account copyWith(
          {int? id,
          int? ledgerId,
          String? name,
          String? type,
          String? currency,
          double? initialBalance,
          Value<DateTime?> createdAt = const Value.absent(),
          Value<DateTime?> updatedAt = const Value.absent(),
          int? sortOrder,
          Value<double?> creditLimit = const Value.absent(),
          Value<int?> billingDay = const Value.absent(),
          Value<int?> paymentDueDay = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> cardLastFour = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> syncId = const Value.absent(),
          bool? hidden,
          bool? excludeFromTotal}) =>
      Account(
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        name: name ?? this.name,
        type: type ?? this.type,
        currency: currency ?? this.currency,
        initialBalance: initialBalance ?? this.initialBalance,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        sortOrder: sortOrder ?? this.sortOrder,
        creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
        billingDay: billingDay.present ? billingDay.value : this.billingDay,
        paymentDueDay:
            paymentDueDay.present ? paymentDueDay.value : this.paymentDueDay,
        bankName: bankName.present ? bankName.value : this.bankName,
        cardLastFour:
            cardLastFour.present ? cardLastFour.value : this.cardLastFour,
        note: note.present ? note.value : this.note,
        syncId: syncId.present ? syncId.value : this.syncId,
        hidden: hidden ?? this.hidden,
        excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
      );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      initialBalance: data.initialBalance.present
          ? data.initialBalance.value
          : this.initialBalance,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      billingDay:
          data.billingDay.present ? data.billingDay.value : this.billingDay,
      paymentDueDay: data.paymentDueDay.present
          ? data.paymentDueDay.value
          : this.paymentDueDay,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      cardLastFour: data.cardLastFour.present
          ? data.cardLastFour.value
          : this.cardLastFour,
      note: data.note.present ? data.note.value : this.note,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      excludeFromTotal: data.excludeFromTotal.present
          ? data.excludeFromTotal.value
          : this.excludeFromTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('billingDay: $billingDay, ')
          ..write('paymentDueDay: $paymentDueDay, ')
          ..write('bankName: $bankName, ')
          ..write('cardLastFour: $cardLastFour, ')
          ..write('note: $note, ')
          ..write('syncId: $syncId, ')
          ..write('hidden: $hidden, ')
          ..write('excludeFromTotal: $excludeFromTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      ledgerId,
      name,
      type,
      currency,
      initialBalance,
      createdAt,
      updatedAt,
      sortOrder,
      creditLimit,
      billingDay,
      paymentDueDay,
      bankName,
      cardLastFour,
      note,
      syncId,
      hidden,
      excludeFromTotal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.name == this.name &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.initialBalance == this.initialBalance &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.sortOrder == this.sortOrder &&
          other.creditLimit == this.creditLimit &&
          other.billingDay == this.billingDay &&
          other.paymentDueDay == this.paymentDueDay &&
          other.bankName == this.bankName &&
          other.cardLastFour == this.cardLastFour &&
          other.note == this.note &&
          other.syncId == this.syncId &&
          other.hidden == this.hidden &&
          other.excludeFromTotal == this.excludeFromTotal);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<int> ledgerId;
  final Value<String> name;
  final Value<String> type;
  final Value<String> currency;
  final Value<double> initialBalance;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> sortOrder;
  final Value<double?> creditLimit;
  final Value<int?> billingDay;
  final Value<int?> paymentDueDay;
  final Value<String?> bankName;
  final Value<String?> cardLastFour;
  final Value<String?> note;
  final Value<String?> syncId;
  final Value<bool> hidden;
  final Value<bool> excludeFromTotal;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.billingDay = const Value.absent(),
    this.paymentDueDay = const Value.absent(),
    this.bankName = const Value.absent(),
    this.cardLastFour = const Value.absent(),
    this.note = const Value.absent(),
    this.syncId = const Value.absent(),
    this.hidden = const Value.absent(),
    this.excludeFromTotal = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required int ledgerId,
    required String name,
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.billingDay = const Value.absent(),
    this.paymentDueDay = const Value.absent(),
    this.bankName = const Value.absent(),
    this.cardLastFour = const Value.absent(),
    this.note = const Value.absent(),
    this.syncId = const Value.absent(),
    this.hidden = const Value.absent(),
    this.excludeFromTotal = const Value.absent(),
  })  : ledgerId = Value(ledgerId),
        name = Value(name);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<double>? initialBalance,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? sortOrder,
    Expression<double>? creditLimit,
    Expression<int>? billingDay,
    Expression<int>? paymentDueDay,
    Expression<String>? bankName,
    Expression<String>? cardLastFour,
    Expression<String>? note,
    Expression<String>? syncId,
    Expression<bool>? hidden,
    Expression<bool>? excludeFromTotal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (initialBalance != null) 'initial_balance': initialBalance,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (billingDay != null) 'billing_day': billingDay,
      if (paymentDueDay != null) 'payment_due_day': paymentDueDay,
      if (bankName != null) 'bank_name': bankName,
      if (cardLastFour != null) 'card_last_four': cardLastFour,
      if (note != null) 'note': note,
      if (syncId != null) 'sync_id': syncId,
      if (hidden != null) 'hidden': hidden,
      if (excludeFromTotal != null) 'exclude_from_total': excludeFromTotal,
    });
  }

  AccountsCompanion copyWith(
      {Value<int>? id,
      Value<int>? ledgerId,
      Value<String>? name,
      Value<String>? type,
      Value<String>? currency,
      Value<double>? initialBalance,
      Value<DateTime?>? createdAt,
      Value<DateTime?>? updatedAt,
      Value<int>? sortOrder,
      Value<double?>? creditLimit,
      Value<int?>? billingDay,
      Value<int?>? paymentDueDay,
      Value<String?>? bankName,
      Value<String?>? cardLastFour,
      Value<String?>? note,
      Value<String?>? syncId,
      Value<bool>? hidden,
      Value<bool>? excludeFromTotal}) {
    return AccountsCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      initialBalance: initialBalance ?? this.initialBalance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      creditLimit: creditLimit ?? this.creditLimit,
      billingDay: billingDay ?? this.billingDay,
      paymentDueDay: paymentDueDay ?? this.paymentDueDay,
      bankName: bankName ?? this.bankName,
      cardLastFour: cardLastFour ?? this.cardLastFour,
      note: note ?? this.note,
      syncId: syncId ?? this.syncId,
      hidden: hidden ?? this.hidden,
      excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (initialBalance.present) {
      map['initial_balance'] = Variable<double>(initialBalance.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (billingDay.present) {
      map['billing_day'] = Variable<int>(billingDay.value);
    }
    if (paymentDueDay.present) {
      map['payment_due_day'] = Variable<int>(paymentDueDay.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (cardLastFour.present) {
      map['card_last_four'] = Variable<String>(cardLastFour.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (excludeFromTotal.present) {
      map['exclude_from_total'] = Variable<bool>(excludeFromTotal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('billingDay: $billingDay, ')
          ..write('paymentDueDay: $paymentDueDay, ')
          ..write('bankName: $bankName, ')
          ..write('cardLastFour: $cardLastFour, ')
          ..write('note: $note, ')
          ..write('syncId: $syncId, ')
          ..write('hidden: $hidden, ')
          ..write('excludeFromTotal: $excludeFromTotal')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
      'level', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _iconTypeMeta =
      const VerificationMeta('iconType');
  @override
  late final GeneratedColumn<String> iconType = GeneratedColumn<String>(
      'icon_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('material'));
  static const VerificationMeta _customIconPathMeta =
      const VerificationMeta('customIconPath');
  @override
  late final GeneratedColumn<String> customIconPath = GeneratedColumn<String>(
      'custom_icon_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _communityIconIdMeta =
      const VerificationMeta('communityIconId');
  @override
  late final GeneratedColumn<String> communityIconId = GeneratedColumn<String>(
      'community_icon_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        kind,
        icon,
        sortOrder,
        parentId,
        level,
        iconType,
        customIconPath,
        communityIconId,
        syncId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<Category> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    }
    if (data.containsKey('icon_type')) {
      context.handle(_iconTypeMeta,
          iconType.isAcceptableOrUnknown(data['icon_type']!, _iconTypeMeta));
    }
    if (data.containsKey('custom_icon_path')) {
      context.handle(
          _customIconPathMeta,
          customIconPath.isAcceptableOrUnknown(
              data['custom_icon_path']!, _customIconPathMeta));
    }
    if (data.containsKey('community_icon_id')) {
      context.handle(
          _communityIconIdMeta,
          communityIconId.isAcceptableOrUnknown(
              data['community_icon_id']!, _communityIconIdMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}parent_id']),
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}level'])!,
      iconType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_type'])!,
      customIconPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}custom_icon_path']),
      communityIconId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}community_icon_id']),
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final String kind;
  final String? icon;
  final int sortOrder;
  final int? parentId;
  final int level;
  final String iconType;
  final String? customIconPath;
  final String? communityIconId;
  final String? syncId;
  const Category(
      {required this.id,
      required this.name,
      required this.kind,
      this.icon,
      required this.sortOrder,
      this.parentId,
      required this.level,
      required this.iconType,
      this.customIconPath,
      this.communityIconId,
      this.syncId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['level'] = Variable<int>(level);
    map['icon_type'] = Variable<String>(iconType);
    if (!nullToAbsent || customIconPath != null) {
      map['custom_icon_path'] = Variable<String>(customIconPath);
    }
    if (!nullToAbsent || communityIconId != null) {
      map['community_icon_id'] = Variable<String>(communityIconId);
    }
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      sortOrder: Value(sortOrder),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      level: Value(level),
      iconType: Value(iconType),
      customIconPath: customIconPath == null && nullToAbsent
          ? const Value.absent()
          : Value(customIconPath),
      communityIconId: communityIconId == null && nullToAbsent
          ? const Value.absent()
          : Value(communityIconId),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
    );
  }

  factory Category.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      icon: serializer.fromJson<String?>(json['icon']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      level: serializer.fromJson<int>(json['level']),
      iconType: serializer.fromJson<String>(json['iconType']),
      customIconPath: serializer.fromJson<String?>(json['customIconPath']),
      communityIconId: serializer.fromJson<String?>(json['communityIconId']),
      syncId: serializer.fromJson<String?>(json['syncId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'icon': serializer.toJson<String?>(icon),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'parentId': serializer.toJson<int?>(parentId),
      'level': serializer.toJson<int>(level),
      'iconType': serializer.toJson<String>(iconType),
      'customIconPath': serializer.toJson<String?>(customIconPath),
      'communityIconId': serializer.toJson<String?>(communityIconId),
      'syncId': serializer.toJson<String?>(syncId),
    };
  }

  Category copyWith(
          {int? id,
          String? name,
          String? kind,
          Value<String?> icon = const Value.absent(),
          int? sortOrder,
          Value<int?> parentId = const Value.absent(),
          int? level,
          String? iconType,
          Value<String?> customIconPath = const Value.absent(),
          Value<String?> communityIconId = const Value.absent(),
          Value<String?> syncId = const Value.absent()}) =>
      Category(
        id: id ?? this.id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        icon: icon.present ? icon.value : this.icon,
        sortOrder: sortOrder ?? this.sortOrder,
        parentId: parentId.present ? parentId.value : this.parentId,
        level: level ?? this.level,
        iconType: iconType ?? this.iconType,
        customIconPath:
            customIconPath.present ? customIconPath.value : this.customIconPath,
        communityIconId: communityIconId.present
            ? communityIconId.value
            : this.communityIconId,
        syncId: syncId.present ? syncId.value : this.syncId,
      );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      icon: data.icon.present ? data.icon.value : this.icon,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      level: data.level.present ? data.level.value : this.level,
      iconType: data.iconType.present ? data.iconType.value : this.iconType,
      customIconPath: data.customIconPath.present
          ? data.customIconPath.value
          : this.customIconPath,
      communityIconId: data.communityIconId.present
          ? data.communityIconId.value
          : this.communityIconId,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('iconType: $iconType, ')
          ..write('customIconPath: $customIconPath, ')
          ..write('communityIconId: $communityIconId, ')
          ..write('syncId: $syncId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, icon, sortOrder, parentId,
      level, iconType, customIconPath, communityIconId, syncId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.icon == this.icon &&
          other.sortOrder == this.sortOrder &&
          other.parentId == this.parentId &&
          other.level == this.level &&
          other.iconType == this.iconType &&
          other.customIconPath == this.customIconPath &&
          other.communityIconId == this.communityIconId &&
          other.syncId == this.syncId);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String?> icon;
  final Value<int> sortOrder;
  final Value<int?> parentId;
  final Value<int> level;
  final Value<String> iconType;
  final Value<String?> customIconPath;
  final Value<String?> communityIconId;
  final Value<String?> syncId;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.parentId = const Value.absent(),
    this.level = const Value.absent(),
    this.iconType = const Value.absent(),
    this.customIconPath = const Value.absent(),
    this.communityIconId = const Value.absent(),
    this.syncId = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String kind,
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.parentId = const Value.absent(),
    this.level = const Value.absent(),
    this.iconType = const Value.absent(),
    this.customIconPath = const Value.absent(),
    this.communityIconId = const Value.absent(),
    this.syncId = const Value.absent(),
  })  : name = Value(name),
        kind = Value(kind);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? icon,
    Expression<int>? sortOrder,
    Expression<int>? parentId,
    Expression<int>? level,
    Expression<String>? iconType,
    Expression<String>? customIconPath,
    Expression<String>? communityIconId,
    Expression<String>? syncId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (icon != null) 'icon': icon,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (parentId != null) 'parent_id': parentId,
      if (level != null) 'level': level,
      if (iconType != null) 'icon_type': iconType,
      if (customIconPath != null) 'custom_icon_path': customIconPath,
      if (communityIconId != null) 'community_icon_id': communityIconId,
      if (syncId != null) 'sync_id': syncId,
    });
  }

  CategoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? kind,
      Value<String?>? icon,
      Value<int>? sortOrder,
      Value<int?>? parentId,
      Value<int>? level,
      Value<String>? iconType,
      Value<String?>? customIconPath,
      Value<String?>? communityIconId,
      Value<String?>? syncId}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      iconType: iconType ?? this.iconType,
      customIconPath: customIconPath ?? this.customIconPath,
      communityIconId: communityIconId ?? this.communityIconId,
      syncId: syncId ?? this.syncId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (iconType.present) {
      map['icon_type'] = Variable<String>(iconType.value);
    }
    if (customIconPath.present) {
      map['custom_icon_path'] = Variable<String>(customIconPath.value);
    }
    if (communityIconId.present) {
      map['community_icon_id'] = Variable<String>(communityIconId.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('iconType: $iconType, ')
          ..write('customIconPath: $customIconPath, ')
          ..write('communityIconId: $communityIconId, ')
          ..write('syncId: $syncId')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
      'account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
      'to_account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _happenedAtMeta =
      const VerificationMeta('happenedAt');
  @override
  late final GeneratedColumn<DateTime> happenedAt = GeneratedColumn<DateTime>(
      'happened_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recurringIdMeta =
      const VerificationMeta('recurringId');
  @override
  late final GeneratedColumn<int> recurringId = GeneratedColumn<int>(
      'recurring_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdByUserIdMeta =
      const VerificationMeta('createdByUserId');
  @override
  late final GeneratedColumn<String> createdByUserId = GeneratedColumn<String>(
      'created_by_user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastEditedByUserIdMeta =
      const VerificationMeta('lastEditedByUserId');
  @override
  late final GeneratedColumn<String> lastEditedByUserId =
      GeneratedColumn<String>('last_edited_by_user_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categorySyncIdOverrideMeta =
      const VerificationMeta('categorySyncIdOverride');
  @override
  late final GeneratedColumn<String> categorySyncIdOverride =
      GeneratedColumn<String>('category_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountSyncIdOverrideMeta =
      const VerificationMeta('accountSyncIdOverride');
  @override
  late final GeneratedColumn<String> accountSyncIdOverride =
      GeneratedColumn<String>('account_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toAccountSyncIdOverrideMeta =
      const VerificationMeta('toAccountSyncIdOverride');
  @override
  late final GeneratedColumn<String> toAccountSyncIdOverride =
      GeneratedColumn<String>('to_account_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagSyncIdsOverrideMeta =
      const VerificationMeta('tagSyncIdsOverride');
  @override
  late final GeneratedColumn<String> tagSyncIdsOverride =
      GeneratedColumn<String>('tag_sync_ids_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _excludeFromStatsMeta =
      const VerificationMeta('excludeFromStats');
  @override
  late final GeneratedColumn<bool> excludeFromStats = GeneratedColumn<bool>(
      'exclude_from_stats', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("exclude_from_stats" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _excludeFromBudgetMeta =
      const VerificationMeta('excludeFromBudget');
  @override
  late final GeneratedColumn<bool> excludeFromBudget = GeneratedColumn<bool>(
      'exclude_from_budget', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("exclude_from_budget" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nativeAmountMeta =
      const VerificationMeta('nativeAmount');
  @override
  late final GeneratedColumn<double> nativeAmount = GeneratedColumn<double>(
      'native_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ledgerId,
        type,
        amount,
        categoryId,
        accountId,
        toAccountId,
        happenedAt,
        note,
        recurringId,
        syncId,
        createdByUserId,
        lastEditedByUserId,
        categorySyncIdOverride,
        accountSyncIdOverride,
        toAccountSyncIdOverride,
        tagSyncIdsOverride,
        excludeFromStats,
        excludeFromBudget,
        currencyCode,
        nativeAmount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<Transaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('happened_at')) {
      context.handle(
          _happenedAtMeta,
          happenedAt.isAcceptableOrUnknown(
              data['happened_at']!, _happenedAtMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
          _recurringIdMeta,
          recurringId.isAcceptableOrUnknown(
              data['recurring_id']!, _recurringIdMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('created_by_user_id')) {
      context.handle(
          _createdByUserIdMeta,
          createdByUserId.isAcceptableOrUnknown(
              data['created_by_user_id']!, _createdByUserIdMeta));
    }
    if (data.containsKey('last_edited_by_user_id')) {
      context.handle(
          _lastEditedByUserIdMeta,
          lastEditedByUserId.isAcceptableOrUnknown(
              data['last_edited_by_user_id']!, _lastEditedByUserIdMeta));
    }
    if (data.containsKey('category_sync_id_override')) {
      context.handle(
          _categorySyncIdOverrideMeta,
          categorySyncIdOverride.isAcceptableOrUnknown(
              data['category_sync_id_override']!, _categorySyncIdOverrideMeta));
    }
    if (data.containsKey('account_sync_id_override')) {
      context.handle(
          _accountSyncIdOverrideMeta,
          accountSyncIdOverride.isAcceptableOrUnknown(
              data['account_sync_id_override']!, _accountSyncIdOverrideMeta));
    }
    if (data.containsKey('to_account_sync_id_override')) {
      context.handle(
          _toAccountSyncIdOverrideMeta,
          toAccountSyncIdOverride.isAcceptableOrUnknown(
              data['to_account_sync_id_override']!,
              _toAccountSyncIdOverrideMeta));
    }
    if (data.containsKey('tag_sync_ids_override')) {
      context.handle(
          _tagSyncIdsOverrideMeta,
          tagSyncIdsOverride.isAcceptableOrUnknown(
              data['tag_sync_ids_override']!, _tagSyncIdsOverrideMeta));
    }
    if (data.containsKey('exclude_from_stats')) {
      context.handle(
          _excludeFromStatsMeta,
          excludeFromStats.isAcceptableOrUnknown(
              data['exclude_from_stats']!, _excludeFromStatsMeta));
    }
    if (data.containsKey('exclude_from_budget')) {
      context.handle(
          _excludeFromBudgetMeta,
          excludeFromBudget.isAcceptableOrUnknown(
              data['exclude_from_budget']!, _excludeFromBudgetMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('native_amount')) {
      context.handle(
          _nativeAmountMeta,
          nativeAmount.isAcceptableOrUnknown(
              data['native_amount']!, _nativeAmountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}account_id']),
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}to_account_id']),
      happenedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}happened_at'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      recurringId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}recurring_id']),
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      createdByUserId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}created_by_user_id']),
      lastEditedByUserId: attachedDatabase.typeMapping.read(DriftSqlType.string,
          data['${effectivePrefix}last_edited_by_user_id']),
      categorySyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category_sync_id_override']),
      accountSyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}account_sync_id_override']),
      toAccountSyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to_account_sync_id_override']),
      tagSyncIdsOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}tag_sync_ids_override']),
      excludeFromStats: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}exclude_from_stats'])!,
      excludeFromBudget: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}exclude_from_budget'])!,
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code']),
      nativeAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}native_amount']),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;
  final int ledgerId;
  final String type;
  final double amount;
  final int? categoryId;
  final int? accountId;
  final int? toAccountId;
  final DateTime happenedAt;
  final String? note;
  final int? recurringId;
  final String? syncId;
  final String? createdByUserId;
  final String? lastEditedByUserId;
  final String? categorySyncIdOverride;
  final String? accountSyncIdOverride;
  final String? toAccountSyncIdOverride;
  final String? tagSyncIdsOverride;

  /// 不计入收支:true 时从收支统计/图表/月年汇总剔除,但仍计入账户余额、净资产、
  /// 账单列表(.docs/transaction-flags/01 §二 D1)。
  final bool excludeFromStats;

  /// 不计入预算:true 时从预算用量剔除。与 excludeFromStats 完全独立(D2)。
  final bool excludeFromBudget;

  /// v30 交易级多币种(.docs/multi-currency-ledger):交易币种(ISO 大写)。
  /// 有账户 → 恒等于账户 currency(账户内不混币);无账户 → 用户所选(L12,
  /// 默认账本本位币)。显式存让交易自包含(同步/统计不必每次 join 账户)。
  final String? currencyCode;

  /// v30:折算到账本本位币的金额快照(按记账时汇率,保存即定,不随汇率重算)。
  /// 单币种/未折算 == amount(隐含汇率 1.0)。账本维度统计读本列(?? amount),
  /// 账户维度(余额等)仍读 amount。
  final double? nativeAmount;
  const Transaction(
      {required this.id,
      required this.ledgerId,
      required this.type,
      required this.amount,
      this.categoryId,
      this.accountId,
      this.toAccountId,
      required this.happenedAt,
      this.note,
      this.recurringId,
      this.syncId,
      this.createdByUserId,
      this.lastEditedByUserId,
      this.categorySyncIdOverride,
      this.accountSyncIdOverride,
      this.toAccountSyncIdOverride,
      this.tagSyncIdsOverride,
      required this.excludeFromStats,
      required this.excludeFromBudget,
      this.currencyCode,
      this.nativeAmount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ledger_id'] = Variable<int>(ledgerId);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<int>(toAccountId);
    }
    map['happened_at'] = Variable<DateTime>(happenedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || recurringId != null) {
      map['recurring_id'] = Variable<int>(recurringId);
    }
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    if (!nullToAbsent || createdByUserId != null) {
      map['created_by_user_id'] = Variable<String>(createdByUserId);
    }
    if (!nullToAbsent || lastEditedByUserId != null) {
      map['last_edited_by_user_id'] = Variable<String>(lastEditedByUserId);
    }
    if (!nullToAbsent || categorySyncIdOverride != null) {
      map['category_sync_id_override'] =
          Variable<String>(categorySyncIdOverride);
    }
    if (!nullToAbsent || accountSyncIdOverride != null) {
      map['account_sync_id_override'] = Variable<String>(accountSyncIdOverride);
    }
    if (!nullToAbsent || toAccountSyncIdOverride != null) {
      map['to_account_sync_id_override'] =
          Variable<String>(toAccountSyncIdOverride);
    }
    if (!nullToAbsent || tagSyncIdsOverride != null) {
      map['tag_sync_ids_override'] = Variable<String>(tagSyncIdsOverride);
    }
    map['exclude_from_stats'] = Variable<bool>(excludeFromStats);
    map['exclude_from_budget'] = Variable<bool>(excludeFromBudget);
    if (!nullToAbsent || currencyCode != null) {
      map['currency_code'] = Variable<String>(currencyCode);
    }
    if (!nullToAbsent || nativeAmount != null) {
      map['native_amount'] = Variable<double>(nativeAmount);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      ledgerId: Value(ledgerId),
      type: Value(type),
      amount: Value(amount),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      happenedAt: Value(happenedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recurringId: recurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringId),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      createdByUserId: createdByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByUserId),
      lastEditedByUserId: lastEditedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEditedByUserId),
      categorySyncIdOverride: categorySyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySyncIdOverride),
      accountSyncIdOverride: accountSyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(accountSyncIdOverride),
      toAccountSyncIdOverride: toAccountSyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountSyncIdOverride),
      tagSyncIdsOverride: tagSyncIdsOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(tagSyncIdsOverride),
      excludeFromStats: Value(excludeFromStats),
      excludeFromBudget: Value(excludeFromBudget),
      currencyCode: currencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyCode),
      nativeAmount: nativeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeAmount),
    );
  }

  factory Transaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      toAccountId: serializer.fromJson<int?>(json['toAccountId']),
      happenedAt: serializer.fromJson<DateTime>(json['happenedAt']),
      note: serializer.fromJson<String?>(json['note']),
      recurringId: serializer.fromJson<int?>(json['recurringId']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      createdByUserId: serializer.fromJson<String?>(json['createdByUserId']),
      lastEditedByUserId:
          serializer.fromJson<String?>(json['lastEditedByUserId']),
      categorySyncIdOverride:
          serializer.fromJson<String?>(json['categorySyncIdOverride']),
      accountSyncIdOverride:
          serializer.fromJson<String?>(json['accountSyncIdOverride']),
      toAccountSyncIdOverride:
          serializer.fromJson<String?>(json['toAccountSyncIdOverride']),
      tagSyncIdsOverride:
          serializer.fromJson<String?>(json['tagSyncIdsOverride']),
      excludeFromStats: serializer.fromJson<bool>(json['excludeFromStats']),
      excludeFromBudget: serializer.fromJson<bool>(json['excludeFromBudget']),
      currencyCode: serializer.fromJson<String?>(json['currencyCode']),
      nativeAmount: serializer.fromJson<double?>(json['nativeAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'categoryId': serializer.toJson<int?>(categoryId),
      'accountId': serializer.toJson<int?>(accountId),
      'toAccountId': serializer.toJson<int?>(toAccountId),
      'happenedAt': serializer.toJson<DateTime>(happenedAt),
      'note': serializer.toJson<String?>(note),
      'recurringId': serializer.toJson<int?>(recurringId),
      'syncId': serializer.toJson<String?>(syncId),
      'createdByUserId': serializer.toJson<String?>(createdByUserId),
      'lastEditedByUserId': serializer.toJson<String?>(lastEditedByUserId),
      'categorySyncIdOverride':
          serializer.toJson<String?>(categorySyncIdOverride),
      'accountSyncIdOverride':
          serializer.toJson<String?>(accountSyncIdOverride),
      'toAccountSyncIdOverride':
          serializer.toJson<String?>(toAccountSyncIdOverride),
      'tagSyncIdsOverride': serializer.toJson<String?>(tagSyncIdsOverride),
      'excludeFromStats': serializer.toJson<bool>(excludeFromStats),
      'excludeFromBudget': serializer.toJson<bool>(excludeFromBudget),
      'currencyCode': serializer.toJson<String?>(currencyCode),
      'nativeAmount': serializer.toJson<double?>(nativeAmount),
    };
  }

  Transaction copyWith(
          {int? id,
          int? ledgerId,
          String? type,
          double? amount,
          Value<int?> categoryId = const Value.absent(),
          Value<int?> accountId = const Value.absent(),
          Value<int?> toAccountId = const Value.absent(),
          DateTime? happenedAt,
          Value<String?> note = const Value.absent(),
          Value<int?> recurringId = const Value.absent(),
          Value<String?> syncId = const Value.absent(),
          Value<String?> createdByUserId = const Value.absent(),
          Value<String?> lastEditedByUserId = const Value.absent(),
          Value<String?> categorySyncIdOverride = const Value.absent(),
          Value<String?> accountSyncIdOverride = const Value.absent(),
          Value<String?> toAccountSyncIdOverride = const Value.absent(),
          Value<String?> tagSyncIdsOverride = const Value.absent(),
          bool? excludeFromStats,
          bool? excludeFromBudget,
          Value<String?> currencyCode = const Value.absent(),
          Value<double?> nativeAmount = const Value.absent()}) =>
      Transaction(
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        accountId: accountId.present ? accountId.value : this.accountId,
        toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
        happenedAt: happenedAt ?? this.happenedAt,
        note: note.present ? note.value : this.note,
        recurringId: recurringId.present ? recurringId.value : this.recurringId,
        syncId: syncId.present ? syncId.value : this.syncId,
        createdByUserId: createdByUserId.present
            ? createdByUserId.value
            : this.createdByUserId,
        lastEditedByUserId: lastEditedByUserId.present
            ? lastEditedByUserId.value
            : this.lastEditedByUserId,
        categorySyncIdOverride: categorySyncIdOverride.present
            ? categorySyncIdOverride.value
            : this.categorySyncIdOverride,
        accountSyncIdOverride: accountSyncIdOverride.present
            ? accountSyncIdOverride.value
            : this.accountSyncIdOverride,
        toAccountSyncIdOverride: toAccountSyncIdOverride.present
            ? toAccountSyncIdOverride.value
            : this.toAccountSyncIdOverride,
        tagSyncIdsOverride: tagSyncIdsOverride.present
            ? tagSyncIdsOverride.value
            : this.tagSyncIdsOverride,
        excludeFromStats: excludeFromStats ?? this.excludeFromStats,
        excludeFromBudget: excludeFromBudget ?? this.excludeFromBudget,
        currencyCode:
            currencyCode.present ? currencyCode.value : this.currencyCode,
        nativeAmount:
            nativeAmount.present ? nativeAmount.value : this.nativeAmount,
      );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      happenedAt:
          data.happenedAt.present ? data.happenedAt.value : this.happenedAt,
      note: data.note.present ? data.note.value : this.note,
      recurringId:
          data.recurringId.present ? data.recurringId.value : this.recurringId,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      createdByUserId: data.createdByUserId.present
          ? data.createdByUserId.value
          : this.createdByUserId,
      lastEditedByUserId: data.lastEditedByUserId.present
          ? data.lastEditedByUserId.value
          : this.lastEditedByUserId,
      categorySyncIdOverride: data.categorySyncIdOverride.present
          ? data.categorySyncIdOverride.value
          : this.categorySyncIdOverride,
      accountSyncIdOverride: data.accountSyncIdOverride.present
          ? data.accountSyncIdOverride.value
          : this.accountSyncIdOverride,
      toAccountSyncIdOverride: data.toAccountSyncIdOverride.present
          ? data.toAccountSyncIdOverride.value
          : this.toAccountSyncIdOverride,
      tagSyncIdsOverride: data.tagSyncIdsOverride.present
          ? data.tagSyncIdsOverride.value
          : this.tagSyncIdsOverride,
      excludeFromStats: data.excludeFromStats.present
          ? data.excludeFromStats.value
          : this.excludeFromStats,
      excludeFromBudget: data.excludeFromBudget.present
          ? data.excludeFromBudget.value
          : this.excludeFromBudget,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      nativeAmount: data.nativeAmount.present
          ? data.nativeAmount.value
          : this.nativeAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('note: $note, ')
          ..write('recurringId: $recurringId, ')
          ..write('syncId: $syncId, ')
          ..write('createdByUserId: $createdByUserId, ')
          ..write('lastEditedByUserId: $lastEditedByUserId, ')
          ..write('categorySyncIdOverride: $categorySyncIdOverride, ')
          ..write('accountSyncIdOverride: $accountSyncIdOverride, ')
          ..write('toAccountSyncIdOverride: $toAccountSyncIdOverride, ')
          ..write('tagSyncIdsOverride: $tagSyncIdsOverride, ')
          ..write('excludeFromStats: $excludeFromStats, ')
          ..write('excludeFromBudget: $excludeFromBudget, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('nativeAmount: $nativeAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        ledgerId,
        type,
        amount,
        categoryId,
        accountId,
        toAccountId,
        happenedAt,
        note,
        recurringId,
        syncId,
        createdByUserId,
        lastEditedByUserId,
        categorySyncIdOverride,
        accountSyncIdOverride,
        toAccountSyncIdOverride,
        tagSyncIdsOverride,
        excludeFromStats,
        excludeFromBudget,
        currencyCode,
        nativeAmount
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.happenedAt == this.happenedAt &&
          other.note == this.note &&
          other.recurringId == this.recurringId &&
          other.syncId == this.syncId &&
          other.createdByUserId == this.createdByUserId &&
          other.lastEditedByUserId == this.lastEditedByUserId &&
          other.categorySyncIdOverride == this.categorySyncIdOverride &&
          other.accountSyncIdOverride == this.accountSyncIdOverride &&
          other.toAccountSyncIdOverride == this.toAccountSyncIdOverride &&
          other.tagSyncIdsOverride == this.tagSyncIdsOverride &&
          other.excludeFromStats == this.excludeFromStats &&
          other.excludeFromBudget == this.excludeFromBudget &&
          other.currencyCode == this.currencyCode &&
          other.nativeAmount == this.nativeAmount);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<int> ledgerId;
  final Value<String> type;
  final Value<double> amount;
  final Value<int?> categoryId;
  final Value<int?> accountId;
  final Value<int?> toAccountId;
  final Value<DateTime> happenedAt;
  final Value<String?> note;
  final Value<int?> recurringId;
  final Value<String?> syncId;
  final Value<String?> createdByUserId;
  final Value<String?> lastEditedByUserId;
  final Value<String?> categorySyncIdOverride;
  final Value<String?> accountSyncIdOverride;
  final Value<String?> toAccountSyncIdOverride;
  final Value<String?> tagSyncIdsOverride;
  final Value<bool> excludeFromStats;
  final Value<bool> excludeFromBudget;
  final Value<String?> currencyCode;
  final Value<double?> nativeAmount;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.syncId = const Value.absent(),
    this.createdByUserId = const Value.absent(),
    this.lastEditedByUserId = const Value.absent(),
    this.categorySyncIdOverride = const Value.absent(),
    this.accountSyncIdOverride = const Value.absent(),
    this.toAccountSyncIdOverride = const Value.absent(),
    this.tagSyncIdsOverride = const Value.absent(),
    this.excludeFromStats = const Value.absent(),
    this.excludeFromBudget = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.nativeAmount = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int ledgerId,
    required String type,
    required double amount,
    this.categoryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.syncId = const Value.absent(),
    this.createdByUserId = const Value.absent(),
    this.lastEditedByUserId = const Value.absent(),
    this.categorySyncIdOverride = const Value.absent(),
    this.accountSyncIdOverride = const Value.absent(),
    this.toAccountSyncIdOverride = const Value.absent(),
    this.tagSyncIdsOverride = const Value.absent(),
    this.excludeFromStats = const Value.absent(),
    this.excludeFromBudget = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.nativeAmount = const Value.absent(),
  })  : ledgerId = Value(ledgerId),
        type = Value(type),
        amount = Value(amount);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<int>? categoryId,
    Expression<int>? accountId,
    Expression<int>? toAccountId,
    Expression<DateTime>? happenedAt,
    Expression<String>? note,
    Expression<int>? recurringId,
    Expression<String>? syncId,
    Expression<String>? createdByUserId,
    Expression<String>? lastEditedByUserId,
    Expression<String>? categorySyncIdOverride,
    Expression<String>? accountSyncIdOverride,
    Expression<String>? toAccountSyncIdOverride,
    Expression<String>? tagSyncIdsOverride,
    Expression<bool>? excludeFromStats,
    Expression<bool>? excludeFromBudget,
    Expression<String>? currencyCode,
    Expression<double>? nativeAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (note != null) 'note': note,
      if (recurringId != null) 'recurring_id': recurringId,
      if (syncId != null) 'sync_id': syncId,
      if (createdByUserId != null) 'created_by_user_id': createdByUserId,
      if (lastEditedByUserId != null)
        'last_edited_by_user_id': lastEditedByUserId,
      if (categorySyncIdOverride != null)
        'category_sync_id_override': categorySyncIdOverride,
      if (accountSyncIdOverride != null)
        'account_sync_id_override': accountSyncIdOverride,
      if (toAccountSyncIdOverride != null)
        'to_account_sync_id_override': toAccountSyncIdOverride,
      if (tagSyncIdsOverride != null)
        'tag_sync_ids_override': tagSyncIdsOverride,
      if (excludeFromStats != null) 'exclude_from_stats': excludeFromStats,
      if (excludeFromBudget != null) 'exclude_from_budget': excludeFromBudget,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (nativeAmount != null) 'native_amount': nativeAmount,
    });
  }

  TransactionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? ledgerId,
      Value<String>? type,
      Value<double>? amount,
      Value<int?>? categoryId,
      Value<int?>? accountId,
      Value<int?>? toAccountId,
      Value<DateTime>? happenedAt,
      Value<String?>? note,
      Value<int?>? recurringId,
      Value<String?>? syncId,
      Value<String?>? createdByUserId,
      Value<String?>? lastEditedByUserId,
      Value<String?>? categorySyncIdOverride,
      Value<String?>? accountSyncIdOverride,
      Value<String?>? toAccountSyncIdOverride,
      Value<String?>? tagSyncIdsOverride,
      Value<bool>? excludeFromStats,
      Value<bool>? excludeFromBudget,
      Value<String?>? currencyCode,
      Value<double?>? nativeAmount}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      happenedAt: happenedAt ?? this.happenedAt,
      note: note ?? this.note,
      recurringId: recurringId ?? this.recurringId,
      syncId: syncId ?? this.syncId,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      lastEditedByUserId: lastEditedByUserId ?? this.lastEditedByUserId,
      categorySyncIdOverride:
          categorySyncIdOverride ?? this.categorySyncIdOverride,
      accountSyncIdOverride:
          accountSyncIdOverride ?? this.accountSyncIdOverride,
      toAccountSyncIdOverride:
          toAccountSyncIdOverride ?? this.toAccountSyncIdOverride,
      tagSyncIdsOverride: tagSyncIdsOverride ?? this.tagSyncIdsOverride,
      excludeFromStats: excludeFromStats ?? this.excludeFromStats,
      excludeFromBudget: excludeFromBudget ?? this.excludeFromBudget,
      currencyCode: currencyCode ?? this.currencyCode,
      nativeAmount: nativeAmount ?? this.nativeAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<DateTime>(happenedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<int>(recurringId.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (createdByUserId.present) {
      map['created_by_user_id'] = Variable<String>(createdByUserId.value);
    }
    if (lastEditedByUserId.present) {
      map['last_edited_by_user_id'] =
          Variable<String>(lastEditedByUserId.value);
    }
    if (categorySyncIdOverride.present) {
      map['category_sync_id_override'] =
          Variable<String>(categorySyncIdOverride.value);
    }
    if (accountSyncIdOverride.present) {
      map['account_sync_id_override'] =
          Variable<String>(accountSyncIdOverride.value);
    }
    if (toAccountSyncIdOverride.present) {
      map['to_account_sync_id_override'] =
          Variable<String>(toAccountSyncIdOverride.value);
    }
    if (tagSyncIdsOverride.present) {
      map['tag_sync_ids_override'] = Variable<String>(tagSyncIdsOverride.value);
    }
    if (excludeFromStats.present) {
      map['exclude_from_stats'] = Variable<bool>(excludeFromStats.value);
    }
    if (excludeFromBudget.present) {
      map['exclude_from_budget'] = Variable<bool>(excludeFromBudget.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (nativeAmount.present) {
      map['native_amount'] = Variable<double>(nativeAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('note: $note, ')
          ..write('recurringId: $recurringId, ')
          ..write('syncId: $syncId, ')
          ..write('createdByUserId: $createdByUserId, ')
          ..write('lastEditedByUserId: $lastEditedByUserId, ')
          ..write('categorySyncIdOverride: $categorySyncIdOverride, ')
          ..write('accountSyncIdOverride: $accountSyncIdOverride, ')
          ..write('toAccountSyncIdOverride: $toAccountSyncIdOverride, ')
          ..write('tagSyncIdsOverride: $tagSyncIdsOverride, ')
          ..write('excludeFromStats: $excludeFromStats, ')
          ..write('excludeFromBudget: $excludeFromBudget, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('nativeAmount: $nativeAmount')
          ..write(')'))
        .toString();
  }
}

class $RecurringTransactionsTable extends RecurringTransactions
    with TableInfo<$RecurringTransactionsTable, RecurringTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cloudHandoffKeyMeta =
      const VerificationMeta('cloudHandoffKey');
  @override
  late final GeneratedColumn<String> cloudHandoffKey = GeneratedColumn<String>(
      'cloud_handoff_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cloudHandoffScopeMeta =
      const VerificationMeta('cloudHandoffScope');
  @override
  late final GeneratedColumn<String> cloudHandoffScope =
      GeneratedColumn<String>('cloud_handoff_scope', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cloudHandoffIssueMeta =
      const VerificationMeta('cloudHandoffIssue');
  @override
  late final GeneratedColumn<String> cloudHandoffIssue =
      GeneratedColumn<String>('cloud_handoff_issue', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cloudRuleIdMeta =
      const VerificationMeta('cloudRuleId');
  @override
  late final GeneratedColumn<String> cloudRuleId = GeneratedColumn<String>(
      'cloud_rule_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
      'account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
      'to_account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagSyncIdsJsonMeta =
      const VerificationMeta('tagSyncIdsJson');
  @override
  late final GeneratedColumn<String> tagSyncIdsJson = GeneratedColumn<String>(
      'tag_sync_ids_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _intervalMeta =
      const VerificationMeta('interval');
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
      'interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _dayOfMonthMeta =
      const VerificationMeta('dayOfMonth');
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
      'day_of_month', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _dayOfWeekMeta =
      const VerificationMeta('dayOfWeek');
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
      'day_of_week', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _monthOfYearMeta =
      const VerificationMeta('monthOfYear');
  @override
  late final GeneratedColumn<int> monthOfYear = GeneratedColumn<int>(
      'month_of_year', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastGeneratedDateMeta =
      const VerificationMeta('lastGeneratedDate');
  @override
  late final GeneratedColumn<DateTime> lastGeneratedDate =
      GeneratedColumn<DateTime>('last_generated_date', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        cloudHandoffKey,
        cloudHandoffScope,
        cloudHandoffIssue,
        cloudRuleId,
        id,
        ledgerId,
        type,
        amount,
        categoryId,
        accountId,
        toAccountId,
        note,
        tagSyncIdsJson,
        currencyCode,
        frequency,
        interval,
        dayOfMonth,
        dayOfWeek,
        monthOfYear,
        startDate,
        endDate,
        lastGeneratedDate,
        enabled,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecurringTransaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cloud_handoff_key')) {
      context.handle(
          _cloudHandoffKeyMeta,
          cloudHandoffKey.isAcceptableOrUnknown(
              data['cloud_handoff_key']!, _cloudHandoffKeyMeta));
    }
    if (data.containsKey('cloud_handoff_scope')) {
      context.handle(
          _cloudHandoffScopeMeta,
          cloudHandoffScope.isAcceptableOrUnknown(
              data['cloud_handoff_scope']!, _cloudHandoffScopeMeta));
    }
    if (data.containsKey('cloud_handoff_issue')) {
      context.handle(
          _cloudHandoffIssueMeta,
          cloudHandoffIssue.isAcceptableOrUnknown(
              data['cloud_handoff_issue']!, _cloudHandoffIssueMeta));
    }
    if (data.containsKey('cloud_rule_id')) {
      context.handle(
          _cloudRuleIdMeta,
          cloudRuleId.isAcceptableOrUnknown(
              data['cloud_rule_id']!, _cloudRuleIdMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('tag_sync_ids_json')) {
      context.handle(
          _tagSyncIdsJsonMeta,
          tagSyncIdsJson.isAcceptableOrUnknown(
              data['tag_sync_ids_json']!, _tagSyncIdsJsonMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('interval')) {
      context.handle(_intervalMeta,
          interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta));
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
          _dayOfMonthMeta,
          dayOfMonth.isAcceptableOrUnknown(
              data['day_of_month']!, _dayOfMonthMeta));
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
          _dayOfWeekMeta,
          dayOfWeek.isAcceptableOrUnknown(
              data['day_of_week']!, _dayOfWeekMeta));
    }
    if (data.containsKey('month_of_year')) {
      context.handle(
          _monthOfYearMeta,
          monthOfYear.isAcceptableOrUnknown(
              data['month_of_year']!, _monthOfYearMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('last_generated_date')) {
      context.handle(
          _lastGeneratedDateMeta,
          lastGeneratedDate.isAcceptableOrUnknown(
              data['last_generated_date']!, _lastGeneratedDateMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTransaction(
      cloudHandoffKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}cloud_handoff_key']),
      cloudHandoffScope: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}cloud_handoff_scope']),
      cloudHandoffIssue: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}cloud_handoff_issue']),
      cloudRuleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cloud_rule_id']),
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}account_id']),
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}to_account_id']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      tagSyncIdsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}tag_sync_ids_json']),
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code']),
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      interval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval'])!,
      dayOfMonth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_of_month']),
      dayOfWeek: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_of_week']),
      monthOfYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}month_of_year']),
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']),
      lastGeneratedDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_generated_date']),
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RecurringTransactionsTable createAlias(String alias) {
    return $RecurringTransactionsTable(attachedDatabase, alias);
  }
}

class RecurringTransaction extends DataClass
    implements Insertable<RecurringTransaction> {
  /// A persisted handoff freezes this local template before the first network request.
  final String? cloudHandoffKey;
  final String? cloudHandoffScope;
  final String? cloudHandoffIssue;
  final String? cloudRuleId;
  final int id;
  final int ledgerId;
  final String type;
  final double amount;
  final int? categoryId;
  final int? accountId;
  final int? toAccountId;
  final String? note;
  final String? tagSyncIdsJson;

  /// v32 周期账单币种(issue #444):模板币种(ISO 大写)。
  /// NULL = 账本本位币(存量语义);挂了账户时生成仍以账户币种为准(账户内不混币)。
  /// 汇率不锁在模板上 —— 每次生成按当日有效汇率折算 nativeAmount。
  final String? currencyCode;
  final String frequency;
  final int interval;
  final int? dayOfMonth;
  final int? dayOfWeek;
  final int? monthOfYear;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? lastGeneratedDate;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RecurringTransaction(
      {this.cloudHandoffKey,
      this.cloudHandoffScope,
      this.cloudHandoffIssue,
      this.cloudRuleId,
      required this.id,
      required this.ledgerId,
      required this.type,
      required this.amount,
      this.categoryId,
      this.accountId,
      this.toAccountId,
      this.note,
      this.tagSyncIdsJson,
      this.currencyCode,
      required this.frequency,
      required this.interval,
      this.dayOfMonth,
      this.dayOfWeek,
      this.monthOfYear,
      required this.startDate,
      this.endDate,
      this.lastGeneratedDate,
      required this.enabled,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || cloudHandoffKey != null) {
      map['cloud_handoff_key'] = Variable<String>(cloudHandoffKey);
    }
    if (!nullToAbsent || cloudHandoffScope != null) {
      map['cloud_handoff_scope'] = Variable<String>(cloudHandoffScope);
    }
    if (!nullToAbsent || cloudHandoffIssue != null) {
      map['cloud_handoff_issue'] = Variable<String>(cloudHandoffIssue);
    }
    if (!nullToAbsent || cloudRuleId != null) {
      map['cloud_rule_id'] = Variable<String>(cloudRuleId);
    }
    map['id'] = Variable<int>(id);
    map['ledger_id'] = Variable<int>(ledgerId);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<int>(toAccountId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || tagSyncIdsJson != null) {
      map['tag_sync_ids_json'] = Variable<String>(tagSyncIdsJson);
    }
    if (!nullToAbsent || currencyCode != null) {
      map['currency_code'] = Variable<String>(currencyCode);
    }
    map['frequency'] = Variable<String>(frequency);
    map['interval'] = Variable<int>(interval);
    if (!nullToAbsent || dayOfMonth != null) {
      map['day_of_month'] = Variable<int>(dayOfMonth);
    }
    if (!nullToAbsent || dayOfWeek != null) {
      map['day_of_week'] = Variable<int>(dayOfWeek);
    }
    if (!nullToAbsent || monthOfYear != null) {
      map['month_of_year'] = Variable<int>(monthOfYear);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || lastGeneratedDate != null) {
      map['last_generated_date'] = Variable<DateTime>(lastGeneratedDate);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RecurringTransactionsCompanion toCompanion(bool nullToAbsent) {
    return RecurringTransactionsCompanion(
      cloudHandoffKey: cloudHandoffKey == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudHandoffKey),
      cloudHandoffScope: cloudHandoffScope == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudHandoffScope),
      cloudHandoffIssue: cloudHandoffIssue == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudHandoffIssue),
      cloudRuleId: cloudRuleId == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudRuleId),
      id: Value(id),
      ledgerId: Value(ledgerId),
      type: Value(type),
      amount: Value(amount),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      tagSyncIdsJson: tagSyncIdsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tagSyncIdsJson),
      currencyCode: currencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyCode),
      frequency: Value(frequency),
      interval: Value(interval),
      dayOfMonth: dayOfMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(dayOfMonth),
      dayOfWeek: dayOfWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(dayOfWeek),
      monthOfYear: monthOfYear == null && nullToAbsent
          ? const Value.absent()
          : Value(monthOfYear),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      lastGeneratedDate: lastGeneratedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGeneratedDate),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RecurringTransaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTransaction(
      cloudHandoffKey: serializer.fromJson<String?>(json['cloudHandoffKey']),
      cloudHandoffScope:
          serializer.fromJson<String?>(json['cloudHandoffScope']),
      cloudHandoffIssue:
          serializer.fromJson<String?>(json['cloudHandoffIssue']),
      cloudRuleId: serializer.fromJson<String?>(json['cloudRuleId']),
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      toAccountId: serializer.fromJson<int?>(json['toAccountId']),
      note: serializer.fromJson<String?>(json['note']),
      tagSyncIdsJson: serializer.fromJson<String?>(json['tagSyncIdsJson']),
      currencyCode: serializer.fromJson<String?>(json['currencyCode']),
      frequency: serializer.fromJson<String>(json['frequency']),
      interval: serializer.fromJson<int>(json['interval']),
      dayOfMonth: serializer.fromJson<int?>(json['dayOfMonth']),
      dayOfWeek: serializer.fromJson<int?>(json['dayOfWeek']),
      monthOfYear: serializer.fromJson<int?>(json['monthOfYear']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      lastGeneratedDate:
          serializer.fromJson<DateTime?>(json['lastGeneratedDate']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cloudHandoffKey': serializer.toJson<String?>(cloudHandoffKey),
      'cloudHandoffScope': serializer.toJson<String?>(cloudHandoffScope),
      'cloudHandoffIssue': serializer.toJson<String?>(cloudHandoffIssue),
      'cloudRuleId': serializer.toJson<String?>(cloudRuleId),
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'categoryId': serializer.toJson<int?>(categoryId),
      'accountId': serializer.toJson<int?>(accountId),
      'toAccountId': serializer.toJson<int?>(toAccountId),
      'note': serializer.toJson<String?>(note),
      'tagSyncIdsJson': serializer.toJson<String?>(tagSyncIdsJson),
      'currencyCode': serializer.toJson<String?>(currencyCode),
      'frequency': serializer.toJson<String>(frequency),
      'interval': serializer.toJson<int>(interval),
      'dayOfMonth': serializer.toJson<int?>(dayOfMonth),
      'dayOfWeek': serializer.toJson<int?>(dayOfWeek),
      'monthOfYear': serializer.toJson<int?>(monthOfYear),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'lastGeneratedDate': serializer.toJson<DateTime?>(lastGeneratedDate),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RecurringTransaction copyWith(
          {Value<String?> cloudHandoffKey = const Value.absent(),
          Value<String?> cloudHandoffScope = const Value.absent(),
          Value<String?> cloudHandoffIssue = const Value.absent(),
          Value<String?> cloudRuleId = const Value.absent(),
          int? id,
          int? ledgerId,
          String? type,
          double? amount,
          Value<int?> categoryId = const Value.absent(),
          Value<int?> accountId = const Value.absent(),
          Value<int?> toAccountId = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> tagSyncIdsJson = const Value.absent(),
          Value<String?> currencyCode = const Value.absent(),
          String? frequency,
          int? interval,
          Value<int?> dayOfMonth = const Value.absent(),
          Value<int?> dayOfWeek = const Value.absent(),
          Value<int?> monthOfYear = const Value.absent(),
          DateTime? startDate,
          Value<DateTime?> endDate = const Value.absent(),
          Value<DateTime?> lastGeneratedDate = const Value.absent(),
          bool? enabled,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      RecurringTransaction(
        cloudHandoffKey: cloudHandoffKey.present
            ? cloudHandoffKey.value
            : this.cloudHandoffKey,
        cloudHandoffScope: cloudHandoffScope.present
            ? cloudHandoffScope.value
            : this.cloudHandoffScope,
        cloudHandoffIssue: cloudHandoffIssue.present
            ? cloudHandoffIssue.value
            : this.cloudHandoffIssue,
        cloudRuleId: cloudRuleId.present ? cloudRuleId.value : this.cloudRuleId,
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        accountId: accountId.present ? accountId.value : this.accountId,
        toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
        note: note.present ? note.value : this.note,
        tagSyncIdsJson:
            tagSyncIdsJson.present ? tagSyncIdsJson.value : this.tagSyncIdsJson,
        currencyCode:
            currencyCode.present ? currencyCode.value : this.currencyCode,
        frequency: frequency ?? this.frequency,
        interval: interval ?? this.interval,
        dayOfMonth: dayOfMonth.present ? dayOfMonth.value : this.dayOfMonth,
        dayOfWeek: dayOfWeek.present ? dayOfWeek.value : this.dayOfWeek,
        monthOfYear: monthOfYear.present ? monthOfYear.value : this.monthOfYear,
        startDate: startDate ?? this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        lastGeneratedDate: lastGeneratedDate.present
            ? lastGeneratedDate.value
            : this.lastGeneratedDate,
        enabled: enabled ?? this.enabled,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RecurringTransaction copyWithCompanion(RecurringTransactionsCompanion data) {
    return RecurringTransaction(
      cloudHandoffKey: data.cloudHandoffKey.present
          ? data.cloudHandoffKey.value
          : this.cloudHandoffKey,
      cloudHandoffScope: data.cloudHandoffScope.present
          ? data.cloudHandoffScope.value
          : this.cloudHandoffScope,
      cloudHandoffIssue: data.cloudHandoffIssue.present
          ? data.cloudHandoffIssue.value
          : this.cloudHandoffIssue,
      cloudRuleId:
          data.cloudRuleId.present ? data.cloudRuleId.value : this.cloudRuleId,
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      note: data.note.present ? data.note.value : this.note,
      tagSyncIdsJson: data.tagSyncIdsJson.present
          ? data.tagSyncIdsJson.value
          : this.tagSyncIdsJson,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      interval: data.interval.present ? data.interval.value : this.interval,
      dayOfMonth:
          data.dayOfMonth.present ? data.dayOfMonth.value : this.dayOfMonth,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      monthOfYear:
          data.monthOfYear.present ? data.monthOfYear.value : this.monthOfYear,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      lastGeneratedDate: data.lastGeneratedDate.present
          ? data.lastGeneratedDate.value
          : this.lastGeneratedDate,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransaction(')
          ..write('cloudHandoffKey: $cloudHandoffKey, ')
          ..write('cloudHandoffScope: $cloudHandoffScope, ')
          ..write('cloudHandoffIssue: $cloudHandoffIssue, ')
          ..write('cloudRuleId: $cloudRuleId, ')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('note: $note, ')
          ..write('tagSyncIdsJson: $tagSyncIdsJson, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('frequency: $frequency, ')
          ..write('interval: $interval, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('monthOfYear: $monthOfYear, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('lastGeneratedDate: $lastGeneratedDate, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        cloudHandoffKey,
        cloudHandoffScope,
        cloudHandoffIssue,
        cloudRuleId,
        id,
        ledgerId,
        type,
        amount,
        categoryId,
        accountId,
        toAccountId,
        note,
        tagSyncIdsJson,
        currencyCode,
        frequency,
        interval,
        dayOfMonth,
        dayOfWeek,
        monthOfYear,
        startDate,
        endDate,
        lastGeneratedDate,
        enabled,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTransaction &&
          other.cloudHandoffKey == this.cloudHandoffKey &&
          other.cloudHandoffScope == this.cloudHandoffScope &&
          other.cloudHandoffIssue == this.cloudHandoffIssue &&
          other.cloudRuleId == this.cloudRuleId &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.note == this.note &&
          other.tagSyncIdsJson == this.tagSyncIdsJson &&
          other.currencyCode == this.currencyCode &&
          other.frequency == this.frequency &&
          other.interval == this.interval &&
          other.dayOfMonth == this.dayOfMonth &&
          other.dayOfWeek == this.dayOfWeek &&
          other.monthOfYear == this.monthOfYear &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.lastGeneratedDate == this.lastGeneratedDate &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RecurringTransactionsCompanion
    extends UpdateCompanion<RecurringTransaction> {
  final Value<String?> cloudHandoffKey;
  final Value<String?> cloudHandoffScope;
  final Value<String?> cloudHandoffIssue;
  final Value<String?> cloudRuleId;
  final Value<int> id;
  final Value<int> ledgerId;
  final Value<String> type;
  final Value<double> amount;
  final Value<int?> categoryId;
  final Value<int?> accountId;
  final Value<int?> toAccountId;
  final Value<String?> note;
  final Value<String?> tagSyncIdsJson;
  final Value<String?> currencyCode;
  final Value<String> frequency;
  final Value<int> interval;
  final Value<int?> dayOfMonth;
  final Value<int?> dayOfWeek;
  final Value<int?> monthOfYear;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<DateTime?> lastGeneratedDate;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RecurringTransactionsCompanion({
    this.cloudHandoffKey = const Value.absent(),
    this.cloudHandoffScope = const Value.absent(),
    this.cloudHandoffIssue = const Value.absent(),
    this.cloudRuleId = const Value.absent(),
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.note = const Value.absent(),
    this.tagSyncIdsJson = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.frequency = const Value.absent(),
    this.interval = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.monthOfYear = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.lastGeneratedDate = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RecurringTransactionsCompanion.insert({
    this.cloudHandoffKey = const Value.absent(),
    this.cloudHandoffScope = const Value.absent(),
    this.cloudHandoffIssue = const Value.absent(),
    this.cloudRuleId = const Value.absent(),
    this.id = const Value.absent(),
    required int ledgerId,
    required String type,
    required double amount,
    this.categoryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.note = const Value.absent(),
    this.tagSyncIdsJson = const Value.absent(),
    this.currencyCode = const Value.absent(),
    required String frequency,
    this.interval = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.monthOfYear = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.lastGeneratedDate = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : ledgerId = Value(ledgerId),
        type = Value(type),
        amount = Value(amount),
        frequency = Value(frequency),
        startDate = Value(startDate);
  static Insertable<RecurringTransaction> custom({
    Expression<String>? cloudHandoffKey,
    Expression<String>? cloudHandoffScope,
    Expression<String>? cloudHandoffIssue,
    Expression<String>? cloudRuleId,
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<int>? categoryId,
    Expression<int>? accountId,
    Expression<int>? toAccountId,
    Expression<String>? note,
    Expression<String>? tagSyncIdsJson,
    Expression<String>? currencyCode,
    Expression<String>? frequency,
    Expression<int>? interval,
    Expression<int>? dayOfMonth,
    Expression<int>? dayOfWeek,
    Expression<int>? monthOfYear,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? lastGeneratedDate,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (cloudHandoffKey != null) 'cloud_handoff_key': cloudHandoffKey,
      if (cloudHandoffScope != null) 'cloud_handoff_scope': cloudHandoffScope,
      if (cloudHandoffIssue != null) 'cloud_handoff_issue': cloudHandoffIssue,
      if (cloudRuleId != null) 'cloud_rule_id': cloudRuleId,
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (note != null) 'note': note,
      if (tagSyncIdsJson != null) 'tag_sync_ids_json': tagSyncIdsJson,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (frequency != null) 'frequency': frequency,
      if (interval != null) 'interval': interval,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (monthOfYear != null) 'month_of_year': monthOfYear,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (lastGeneratedDate != null) 'last_generated_date': lastGeneratedDate,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RecurringTransactionsCompanion copyWith(
      {Value<String?>? cloudHandoffKey,
      Value<String?>? cloudHandoffScope,
      Value<String?>? cloudHandoffIssue,
      Value<String?>? cloudRuleId,
      Value<int>? id,
      Value<int>? ledgerId,
      Value<String>? type,
      Value<double>? amount,
      Value<int?>? categoryId,
      Value<int?>? accountId,
      Value<int?>? toAccountId,
      Value<String?>? note,
      Value<String?>? tagSyncIdsJson,
      Value<String?>? currencyCode,
      Value<String>? frequency,
      Value<int>? interval,
      Value<int?>? dayOfMonth,
      Value<int?>? dayOfWeek,
      Value<int?>? monthOfYear,
      Value<DateTime>? startDate,
      Value<DateTime?>? endDate,
      Value<DateTime?>? lastGeneratedDate,
      Value<bool>? enabled,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return RecurringTransactionsCompanion(
      cloudHandoffKey: cloudHandoffKey ?? this.cloudHandoffKey,
      cloudHandoffScope: cloudHandoffScope ?? this.cloudHandoffScope,
      cloudHandoffIssue: cloudHandoffIssue ?? this.cloudHandoffIssue,
      cloudRuleId: cloudRuleId ?? this.cloudRuleId,
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      note: note ?? this.note,
      tagSyncIdsJson: tagSyncIdsJson ?? this.tagSyncIdsJson,
      currencyCode: currencyCode ?? this.currencyCode,
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      monthOfYear: monthOfYear ?? this.monthOfYear,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      lastGeneratedDate: lastGeneratedDate ?? this.lastGeneratedDate,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cloudHandoffKey.present) {
      map['cloud_handoff_key'] = Variable<String>(cloudHandoffKey.value);
    }
    if (cloudHandoffScope.present) {
      map['cloud_handoff_scope'] = Variable<String>(cloudHandoffScope.value);
    }
    if (cloudHandoffIssue.present) {
      map['cloud_handoff_issue'] = Variable<String>(cloudHandoffIssue.value);
    }
    if (cloudRuleId.present) {
      map['cloud_rule_id'] = Variable<String>(cloudRuleId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (tagSyncIdsJson.present) {
      map['tag_sync_ids_json'] = Variable<String>(tagSyncIdsJson.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (interval.present) {
      map['interval'] = Variable<int>(interval.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (monthOfYear.present) {
      map['month_of_year'] = Variable<int>(monthOfYear.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (lastGeneratedDate.present) {
      map['last_generated_date'] = Variable<DateTime>(lastGeneratedDate.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransactionsCompanion(')
          ..write('cloudHandoffKey: $cloudHandoffKey, ')
          ..write('cloudHandoffScope: $cloudHandoffScope, ')
          ..write('cloudHandoffIssue: $cloudHandoffIssue, ')
          ..write('cloudRuleId: $cloudRuleId, ')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('note: $note, ')
          ..write('tagSyncIdsJson: $tagSyncIdsJson, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('frequency: $frequency, ')
          ..write('interval: $interval, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('monthOfYear: $monthOfYear, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('lastGeneratedDate: $lastGeneratedDate, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, Conversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('AI对话'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, ledgerId, title, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(Insertable<Conversation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class Conversation extends DataClass implements Insertable<Conversation> {
  final int id;

  /// Older global conversations are adopted on first access.
  final int? ledgerId;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Conversation(
      {required this.id,
      this.ledgerId,
      required this.title,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<int>(ledgerId);
    }
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Conversation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversation(
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int?>(json['ledgerId']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int?>(ledgerId),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Conversation copyWith(
          {int? id,
          Value<int?> ledgerId = const Value.absent(),
          String? title,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Conversation(
        id: id ?? this.id,
        ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
        title: title ?? this.title,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Conversation copyWithCompanion(ConversationsCompanion data) {
    return Conversation(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversation(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ledgerId, title, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversation &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConversationsCompanion extends UpdateCompanion<Conversation> {
  final Value<int> id;
  final Value<int?> ledgerId;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ConversationsCompanion.insert({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<Conversation> custom({
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ConversationsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? ledgerId,
      Value<String>? title,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ConversationsCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _conversationIdMeta =
      const VerificationMeta('conversationId');
  @override
  late final GeneratedColumn<int> conversationId = GeneratedColumn<int>(
      'conversation_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageTypeMeta =
      const VerificationMeta('messageType');
  @override
  late final GeneratedColumn<String> messageType = GeneratedColumn<String>(
      'message_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _metadataMeta =
      const VerificationMeta('metadata');
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
      'metadata', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        conversationId,
        role,
        content,
        messageType,
        metadata,
        transactionId,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(Insertable<Message> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
          _conversationIdMeta,
          conversationId.isAcceptableOrUnknown(
              data['conversation_id']!, _conversationIdMeta));
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('message_type')) {
      context.handle(
          _messageTypeMeta,
          messageType.isAcceptableOrUnknown(
              data['message_type']!, _messageTypeMeta));
    } else if (isInserting) {
      context.missing(_messageTypeMeta);
    }
    if (data.containsKey('metadata')) {
      context.handle(_metadataMeta,
          metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      conversationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}conversation_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      messageType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_type'])!,
      metadata: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata']),
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}transaction_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final int id;
  final int conversationId;
  final String role;
  final String content;
  final String messageType;
  final String? metadata;
  final int? transactionId;
  final DateTime createdAt;
  const Message(
      {required this.id,
      required this.conversationId,
      required this.role,
      required this.content,
      required this.messageType,
      this.metadata,
      this.transactionId,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['conversation_id'] = Variable<int>(conversationId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['message_type'] = Variable<String>(messageType);
    if (!nullToAbsent || metadata != null) {
      map['metadata'] = Variable<String>(metadata);
    }
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      role: Value(role),
      content: Value(content),
      messageType: Value(messageType),
      metadata: metadata == null && nullToAbsent
          ? const Value.absent()
          : Value(metadata),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      createdAt: Value(createdAt),
    );
  }

  factory Message.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<int>(json['id']),
      conversationId: serializer.fromJson<int>(json['conversationId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      messageType: serializer.fromJson<String>(json['messageType']),
      metadata: serializer.fromJson<String?>(json['metadata']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'conversationId': serializer.toJson<int>(conversationId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'messageType': serializer.toJson<String>(messageType),
      'metadata': serializer.toJson<String?>(metadata),
      'transactionId': serializer.toJson<int?>(transactionId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Message copyWith(
          {int? id,
          int? conversationId,
          String? role,
          String? content,
          String? messageType,
          Value<String?> metadata = const Value.absent(),
          Value<int?> transactionId = const Value.absent(),
          DateTime? createdAt}) =>
      Message(
        id: id ?? this.id,
        conversationId: conversationId ?? this.conversationId,
        role: role ?? this.role,
        content: content ?? this.content,
        messageType: messageType ?? this.messageType,
        metadata: metadata.present ? metadata.value : this.metadata,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        createdAt: createdAt ?? this.createdAt,
      );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      messageType:
          data.messageType.present ? data.messageType.value : this.messageType,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('messageType: $messageType, ')
          ..write('metadata: $metadata, ')
          ..write('transactionId: $transactionId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, conversationId, role, content,
      messageType, metadata, transactionId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.role == this.role &&
          other.content == this.content &&
          other.messageType == this.messageType &&
          other.metadata == this.metadata &&
          other.transactionId == this.transactionId &&
          other.createdAt == this.createdAt);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<int> id;
  final Value<int> conversationId;
  final Value<String> role;
  final Value<String> content;
  final Value<String> messageType;
  final Value<String?> metadata;
  final Value<int?> transactionId;
  final Value<DateTime> createdAt;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.messageType = const Value.absent(),
    this.metadata = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MessagesCompanion.insert({
    this.id = const Value.absent(),
    required int conversationId,
    required String role,
    required String content,
    required String messageType,
    this.metadata = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : conversationId = Value(conversationId),
        role = Value(role),
        content = Value(content),
        messageType = Value(messageType);
  static Insertable<Message> custom({
    Expression<int>? id,
    Expression<int>? conversationId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? messageType,
    Expression<String>? metadata,
    Expression<int>? transactionId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (messageType != null) 'message_type': messageType,
      if (metadata != null) 'metadata': metadata,
      if (transactionId != null) 'transaction_id': transactionId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MessagesCompanion copyWith(
      {Value<int>? id,
      Value<int>? conversationId,
      Value<String>? role,
      Value<String>? content,
      Value<String>? messageType,
      Value<String?>? metadata,
      Value<int?>? transactionId,
      Value<DateTime>? createdAt}) {
    return MessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      metadata: metadata ?? this.metadata,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<int>(conversationId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(messageType.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('messageType: $messageType, ')
          ..write('metadata: $metadata, ')
          ..write('transactionId: $transactionId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AgentMemoriesTable extends AgentMemories
    with TableInfo<$AgentMemoriesTable, AgentMemory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentMemoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _keywordsMeta =
      const VerificationMeta('keywords');
  @override
  late final GeneratedColumn<String> keywords = GeneratedColumn<String>(
      'keywords', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceMessageIdMeta =
      const VerificationMeta('sourceMessageId');
  @override
  late final GeneratedColumn<int> sourceMessageId = GeneratedColumn<int>(
      'source_message_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ledgerId,
        kind,
        content,
        keywords,
        sourceMessageId,
        status,
        expiresAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_memories';
  @override
  VerificationContext validateIntegrity(Insertable<AgentMemory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('keywords')) {
      context.handle(_keywordsMeta,
          keywords.isAcceptableOrUnknown(data['keywords']!, _keywordsMeta));
    }
    if (data.containsKey('source_message_id')) {
      context.handle(
          _sourceMessageIdMeta,
          sourceMessageId.isAcceptableOrUnknown(
              data['source_message_id']!, _sourceMessageIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentMemory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentMemory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      keywords: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}keywords']),
      sourceMessageId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}source_message_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AgentMemoriesTable createAlias(String alias) {
    return $AgentMemoriesTable(attachedDatabase, alias);
  }
}

class AgentMemory extends DataClass implements Insertable<AgentMemory> {
  final int id;
  final int? ledgerId;
  final String kind;
  final String content;
  final String? keywords;
  final int? sourceMessageId;
  final String status;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AgentMemory(
      {required this.id,
      this.ledgerId,
      required this.kind,
      required this.content,
      this.keywords,
      this.sourceMessageId,
      required this.status,
      this.expiresAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<int>(ledgerId);
    }
    map['kind'] = Variable<String>(kind);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || keywords != null) {
      map['keywords'] = Variable<String>(keywords);
    }
    if (!nullToAbsent || sourceMessageId != null) {
      map['source_message_id'] = Variable<int>(sourceMessageId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AgentMemoriesCompanion toCompanion(bool nullToAbsent) {
    return AgentMemoriesCompanion(
      id: Value(id),
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      kind: Value(kind),
      content: Value(content),
      keywords: keywords == null && nullToAbsent
          ? const Value.absent()
          : Value(keywords),
      sourceMessageId: sourceMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceMessageId),
      status: Value(status),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AgentMemory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentMemory(
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int?>(json['ledgerId']),
      kind: serializer.fromJson<String>(json['kind']),
      content: serializer.fromJson<String>(json['content']),
      keywords: serializer.fromJson<String?>(json['keywords']),
      sourceMessageId: serializer.fromJson<int?>(json['sourceMessageId']),
      status: serializer.fromJson<String>(json['status']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int?>(ledgerId),
      'kind': serializer.toJson<String>(kind),
      'content': serializer.toJson<String>(content),
      'keywords': serializer.toJson<String?>(keywords),
      'sourceMessageId': serializer.toJson<int?>(sourceMessageId),
      'status': serializer.toJson<String>(status),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AgentMemory copyWith(
          {int? id,
          Value<int?> ledgerId = const Value.absent(),
          String? kind,
          String? content,
          Value<String?> keywords = const Value.absent(),
          Value<int?> sourceMessageId = const Value.absent(),
          String? status,
          Value<DateTime?> expiresAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      AgentMemory(
        id: id ?? this.id,
        ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
        kind: kind ?? this.kind,
        content: content ?? this.content,
        keywords: keywords.present ? keywords.value : this.keywords,
        sourceMessageId: sourceMessageId.present
            ? sourceMessageId.value
            : this.sourceMessageId,
        status: status ?? this.status,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AgentMemory copyWithCompanion(AgentMemoriesCompanion data) {
    return AgentMemory(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      content: data.content.present ? data.content.value : this.content,
      keywords: data.keywords.present ? data.keywords.value : this.keywords,
      sourceMessageId: data.sourceMessageId.present
          ? data.sourceMessageId.value
          : this.sourceMessageId,
      status: data.status.present ? data.status.value : this.status,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentMemory(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('keywords: $keywords, ')
          ..write('sourceMessageId: $sourceMessageId, ')
          ..write('status: $status, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ledgerId, kind, content, keywords,
      sourceMessageId, status, expiresAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentMemory &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.kind == this.kind &&
          other.content == this.content &&
          other.keywords == this.keywords &&
          other.sourceMessageId == this.sourceMessageId &&
          other.status == this.status &&
          other.expiresAt == this.expiresAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AgentMemoriesCompanion extends UpdateCompanion<AgentMemory> {
  final Value<int> id;
  final Value<int?> ledgerId;
  final Value<String> kind;
  final Value<String> content;
  final Value<String?> keywords;
  final Value<int?> sourceMessageId;
  final Value<String> status;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AgentMemoriesCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.content = const Value.absent(),
    this.keywords = const Value.absent(),
    this.sourceMessageId = const Value.absent(),
    this.status = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AgentMemoriesCompanion.insert({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    required String kind,
    required String content,
    this.keywords = const Value.absent(),
    this.sourceMessageId = const Value.absent(),
    this.status = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : kind = Value(kind),
        content = Value(content);
  static Insertable<AgentMemory> custom({
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<String>? kind,
    Expression<String>? content,
    Expression<String>? keywords,
    Expression<int>? sourceMessageId,
    Expression<String>? status,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (kind != null) 'kind': kind,
      if (content != null) 'content': content,
      if (keywords != null) 'keywords': keywords,
      if (sourceMessageId != null) 'source_message_id': sourceMessageId,
      if (status != null) 'status': status,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AgentMemoriesCompanion copyWith(
      {Value<int>? id,
      Value<int?>? ledgerId,
      Value<String>? kind,
      Value<String>? content,
      Value<String?>? keywords,
      Value<int?>? sourceMessageId,
      Value<String>? status,
      Value<DateTime?>? expiresAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return AgentMemoriesCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      keywords: keywords ?? this.keywords,
      sourceMessageId: sourceMessageId ?? this.sourceMessageId,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (keywords.present) {
      map['keywords'] = Variable<String>(keywords.value);
    }
    if (sourceMessageId.present) {
      map['source_message_id'] = Variable<int>(sourceMessageId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentMemoriesCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('keywords: $keywords, ')
          ..write('sourceMessageId: $sourceMessageId, ')
          ..write('status: $status, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AgentConversationSummariesTable extends AgentConversationSummaries
    with TableInfo<$AgentConversationSummariesTable, AgentConversationSummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentConversationSummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _conversationIdMeta =
      const VerificationMeta('conversationId');
  @override
  late final GeneratedColumn<int> conversationId = GeneratedColumn<int>(
      'conversation_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, ledgerId, conversationId, content, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_conversation_summaries';
  @override
  VerificationContext validateIntegrity(
      Insertable<AgentConversationSummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
          _conversationIdMeta,
          conversationId.isAcceptableOrUnknown(
              data['conversation_id']!, _conversationIdMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentConversationSummary map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentConversationSummary(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id']),
      conversationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}conversation_id']),
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AgentConversationSummariesTable createAlias(String alias) {
    return $AgentConversationSummariesTable(attachedDatabase, alias);
  }
}

class AgentConversationSummary extends DataClass
    implements Insertable<AgentConversationSummary> {
  final int id;
  final int? ledgerId;
  final int? conversationId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AgentConversationSummary(
      {required this.id,
      this.ledgerId,
      this.conversationId,
      required this.content,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<int>(ledgerId);
    }
    if (!nullToAbsent || conversationId != null) {
      map['conversation_id'] = Variable<int>(conversationId);
    }
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AgentConversationSummariesCompanion toCompanion(bool nullToAbsent) {
    return AgentConversationSummariesCompanion(
      id: Value(id),
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      conversationId: conversationId == null && nullToAbsent
          ? const Value.absent()
          : Value(conversationId),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AgentConversationSummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentConversationSummary(
      id: serializer.fromJson<int>(json['id']),
      ledgerId: serializer.fromJson<int?>(json['ledgerId']),
      conversationId: serializer.fromJson<int?>(json['conversationId']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ledgerId': serializer.toJson<int?>(ledgerId),
      'conversationId': serializer.toJson<int?>(conversationId),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AgentConversationSummary copyWith(
          {int? id,
          Value<int?> ledgerId = const Value.absent(),
          Value<int?> conversationId = const Value.absent(),
          String? content,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      AgentConversationSummary(
        id: id ?? this.id,
        ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
        conversationId:
            conversationId.present ? conversationId.value : this.conversationId,
        content: content ?? this.content,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AgentConversationSummary copyWithCompanion(
      AgentConversationSummariesCompanion data) {
    return AgentConversationSummary(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentConversationSummary(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('conversationId: $conversationId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ledgerId, conversationId, content, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentConversationSummary &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.conversationId == this.conversationId &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AgentConversationSummariesCompanion
    extends UpdateCompanion<AgentConversationSummary> {
  final Value<int> id;
  final Value<int?> ledgerId;
  final Value<int?> conversationId;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AgentConversationSummariesCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AgentConversationSummariesCompanion.insert({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.conversationId = const Value.absent(),
    required String content,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : content = Value(content);
  static Insertable<AgentConversationSummary> custom({
    Expression<int>? id,
    Expression<int>? ledgerId,
    Expression<int>? conversationId,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AgentConversationSummariesCompanion copyWith(
      {Value<int>? id,
      Value<int?>? ledgerId,
      Value<int?>? conversationId,
      Value<String>? content,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return AgentConversationSummariesCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      conversationId: conversationId ?? this.conversationId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<int>(conversationId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentConversationSummariesCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('conversationId: $conversationId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AgentRunsTable extends AgentRuns
    with TableInfo<$AgentRunsTable, AgentRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
      'run_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userMessageMeta =
      const VerificationMeta('userMessage');
  @override
  late final GeneratedColumn<String> userMessage = GeneratedColumn<String>(
      'user_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        runId,
        ledgerId,
        status,
        userMessage,
        errorMessage,
        startedAt,
        finishedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_runs';
  @override
  VerificationContext validateIntegrity(Insertable<AgentRun> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('run_id')) {
      context.handle(
          _runIdMeta, runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta));
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('user_message')) {
      context.handle(
          _userMessageMeta,
          userMessage.isAcceptableOrUnknown(
              data['user_message']!, _userMessageMeta));
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {runId};
  @override
  AgentRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentRun(
      runId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}run_id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      userMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_message']),
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}finished_at']),
    );
  }

  @override
  $AgentRunsTable createAlias(String alias) {
    return $AgentRunsTable(attachedDatabase, alias);
  }
}

class AgentRun extends DataClass implements Insertable<AgentRun> {
  final String runId;
  final int? ledgerId;
  final String status;
  final String? userMessage;
  final String? errorMessage;
  final DateTime startedAt;
  final DateTime? finishedAt;
  const AgentRun(
      {required this.runId,
      this.ledgerId,
      required this.status,
      this.userMessage,
      this.errorMessage,
      required this.startedAt,
      this.finishedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['run_id'] = Variable<String>(runId);
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<int>(ledgerId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || userMessage != null) {
      map['user_message'] = Variable<String>(userMessage);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  AgentRunsCompanion toCompanion(bool nullToAbsent) {
    return AgentRunsCompanion(
      runId: Value(runId),
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      status: Value(status),
      userMessage: userMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(userMessage),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory AgentRun.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentRun(
      runId: serializer.fromJson<String>(json['runId']),
      ledgerId: serializer.fromJson<int?>(json['ledgerId']),
      status: serializer.fromJson<String>(json['status']),
      userMessage: serializer.fromJson<String?>(json['userMessage']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'runId': serializer.toJson<String>(runId),
      'ledgerId': serializer.toJson<int?>(ledgerId),
      'status': serializer.toJson<String>(status),
      'userMessage': serializer.toJson<String?>(userMessage),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  AgentRun copyWith(
          {String? runId,
          Value<int?> ledgerId = const Value.absent(),
          String? status,
          Value<String?> userMessage = const Value.absent(),
          Value<String?> errorMessage = const Value.absent(),
          DateTime? startedAt,
          Value<DateTime?> finishedAt = const Value.absent()}) =>
      AgentRun(
        runId: runId ?? this.runId,
        ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
        status: status ?? this.status,
        userMessage: userMessage.present ? userMessage.value : this.userMessage,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        startedAt: startedAt ?? this.startedAt,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
      );
  AgentRun copyWithCompanion(AgentRunsCompanion data) {
    return AgentRun(
      runId: data.runId.present ? data.runId.value : this.runId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      status: data.status.present ? data.status.value : this.status,
      userMessage:
          data.userMessage.present ? data.userMessage.value : this.userMessage,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentRun(')
          ..write('runId: $runId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('status: $status, ')
          ..write('userMessage: $userMessage, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(runId, ledgerId, status, userMessage,
      errorMessage, startedAt, finishedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentRun &&
          other.runId == this.runId &&
          other.ledgerId == this.ledgerId &&
          other.status == this.status &&
          other.userMessage == this.userMessage &&
          other.errorMessage == this.errorMessage &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt);
}

class AgentRunsCompanion extends UpdateCompanion<AgentRun> {
  final Value<String> runId;
  final Value<int?> ledgerId;
  final Value<String> status;
  final Value<String?> userMessage;
  final Value<String?> errorMessage;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> rowid;
  const AgentRunsCompanion({
    this.runId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.status = const Value.absent(),
    this.userMessage = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AgentRunsCompanion.insert({
    required String runId,
    this.ledgerId = const Value.absent(),
    required String status,
    this.userMessage = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : runId = Value(runId),
        status = Value(status);
  static Insertable<AgentRun> custom({
    Expression<String>? runId,
    Expression<int>? ledgerId,
    Expression<String>? status,
    Expression<String>? userMessage,
    Expression<String>? errorMessage,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (runId != null) 'run_id': runId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (status != null) 'status': status,
      if (userMessage != null) 'user_message': userMessage,
      if (errorMessage != null) 'error_message': errorMessage,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AgentRunsCompanion copyWith(
      {Value<String>? runId,
      Value<int?>? ledgerId,
      Value<String>? status,
      Value<String?>? userMessage,
      Value<String?>? errorMessage,
      Value<DateTime>? startedAt,
      Value<DateTime?>? finishedAt,
      Value<int>? rowid}) {
    return AgentRunsCompanion(
      runId: runId ?? this.runId,
      ledgerId: ledgerId ?? this.ledgerId,
      status: status ?? this.status,
      userMessage: userMessage ?? this.userMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (userMessage.present) {
      map['user_message'] = Variable<String>(userMessage.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentRunsCompanion(')
          ..write('runId: $runId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('status: $status, ')
          ..write('userMessage: $userMessage, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AgentToolCallsTable extends AgentToolCalls
    with TableInfo<$AgentToolCallsTable, AgentToolCall> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentToolCallsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
      'run_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _callIdMeta = const VerificationMeta('callId');
  @override
  late final GeneratedColumn<String> callId = GeneratedColumn<String>(
      'call_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toolNameMeta =
      const VerificationMeta('toolName');
  @override
  late final GeneratedColumn<String> toolName = GeneratedColumn<String>(
      'tool_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
      'detail', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, runId, callId, toolName, status, detail, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_tool_calls';
  @override
  VerificationContext validateIntegrity(Insertable<AgentToolCall> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('run_id')) {
      context.handle(
          _runIdMeta, runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta));
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('call_id')) {
      context.handle(_callIdMeta,
          callId.isAcceptableOrUnknown(data['call_id']!, _callIdMeta));
    } else if (isInserting) {
      context.missing(_callIdMeta);
    }
    if (data.containsKey('tool_name')) {
      context.handle(_toolNameMeta,
          toolName.isAcceptableOrUnknown(data['tool_name']!, _toolNameMeta));
    } else if (isInserting) {
      context.missing(_toolNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta,
          detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentToolCall map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentToolCall(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      runId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}run_id'])!,
      callId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}call_id'])!,
      toolName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tool_name'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      detail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AgentToolCallsTable createAlias(String alias) {
    return $AgentToolCallsTable(attachedDatabase, alias);
  }
}

class AgentToolCall extends DataClass implements Insertable<AgentToolCall> {
  final int id;
  final String runId;
  final String callId;
  final String toolName;
  final String status;
  final String? detail;
  final DateTime createdAt;
  const AgentToolCall(
      {required this.id,
      required this.runId,
      required this.callId,
      required this.toolName,
      required this.status,
      this.detail,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['run_id'] = Variable<String>(runId);
    map['call_id'] = Variable<String>(callId);
    map['tool_name'] = Variable<String>(toolName);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AgentToolCallsCompanion toCompanion(bool nullToAbsent) {
    return AgentToolCallsCompanion(
      id: Value(id),
      runId: Value(runId),
      callId: Value(callId),
      toolName: Value(toolName),
      status: Value(status),
      detail:
          detail == null && nullToAbsent ? const Value.absent() : Value(detail),
      createdAt: Value(createdAt),
    );
  }

  factory AgentToolCall.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentToolCall(
      id: serializer.fromJson<int>(json['id']),
      runId: serializer.fromJson<String>(json['runId']),
      callId: serializer.fromJson<String>(json['callId']),
      toolName: serializer.fromJson<String>(json['toolName']),
      status: serializer.fromJson<String>(json['status']),
      detail: serializer.fromJson<String?>(json['detail']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'runId': serializer.toJson<String>(runId),
      'callId': serializer.toJson<String>(callId),
      'toolName': serializer.toJson<String>(toolName),
      'status': serializer.toJson<String>(status),
      'detail': serializer.toJson<String?>(detail),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AgentToolCall copyWith(
          {int? id,
          String? runId,
          String? callId,
          String? toolName,
          String? status,
          Value<String?> detail = const Value.absent(),
          DateTime? createdAt}) =>
      AgentToolCall(
        id: id ?? this.id,
        runId: runId ?? this.runId,
        callId: callId ?? this.callId,
        toolName: toolName ?? this.toolName,
        status: status ?? this.status,
        detail: detail.present ? detail.value : this.detail,
        createdAt: createdAt ?? this.createdAt,
      );
  AgentToolCall copyWithCompanion(AgentToolCallsCompanion data) {
    return AgentToolCall(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      callId: data.callId.present ? data.callId.value : this.callId,
      toolName: data.toolName.present ? data.toolName.value : this.toolName,
      status: data.status.present ? data.status.value : this.status,
      detail: data.detail.present ? data.detail.value : this.detail,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentToolCall(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('callId: $callId, ')
          ..write('toolName: $toolName, ')
          ..write('status: $status, ')
          ..write('detail: $detail, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, runId, callId, toolName, status, detail, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentToolCall &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.callId == this.callId &&
          other.toolName == this.toolName &&
          other.status == this.status &&
          other.detail == this.detail &&
          other.createdAt == this.createdAt);
}

class AgentToolCallsCompanion extends UpdateCompanion<AgentToolCall> {
  final Value<int> id;
  final Value<String> runId;
  final Value<String> callId;
  final Value<String> toolName;
  final Value<String> status;
  final Value<String?> detail;
  final Value<DateTime> createdAt;
  const AgentToolCallsCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.callId = const Value.absent(),
    this.toolName = const Value.absent(),
    this.status = const Value.absent(),
    this.detail = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AgentToolCallsCompanion.insert({
    this.id = const Value.absent(),
    required String runId,
    required String callId,
    required String toolName,
    required String status,
    this.detail = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : runId = Value(runId),
        callId = Value(callId),
        toolName = Value(toolName),
        status = Value(status);
  static Insertable<AgentToolCall> custom({
    Expression<int>? id,
    Expression<String>? runId,
    Expression<String>? callId,
    Expression<String>? toolName,
    Expression<String>? status,
    Expression<String>? detail,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'run_id': runId,
      if (callId != null) 'call_id': callId,
      if (toolName != null) 'tool_name': toolName,
      if (status != null) 'status': status,
      if (detail != null) 'detail': detail,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AgentToolCallsCompanion copyWith(
      {Value<int>? id,
      Value<String>? runId,
      Value<String>? callId,
      Value<String>? toolName,
      Value<String>? status,
      Value<String?>? detail,
      Value<DateTime>? createdAt}) {
    return AgentToolCallsCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      callId: callId ?? this.callId,
      toolName: toolName ?? this.toolName,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (callId.present) {
      map['call_id'] = Variable<String>(callId.value);
    }
    if (toolName.present) {
      map['tool_name'] = Variable<String>(toolName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentToolCallsCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('callId: $callId, ')
          ..write('toolName: $toolName, ')
          ..write('status: $status, ')
          ..write('detail: $detail, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, color, sortOrder, createdAt, syncId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(Insertable<Tag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final int id;
  final String name;
  final String? color;
  final int sortOrder;
  final DateTime createdAt;
  final String? syncId;
  const Tag(
      {required this.id,
      required this.name,
      this.color,
      required this.sortOrder,
      required this.createdAt,
      this.syncId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
    );
  }

  factory Tag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncId: serializer.fromJson<String?>(json['syncId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncId': serializer.toJson<String?>(syncId),
    };
  }

  Tag copyWith(
          {int? id,
          String? name,
          Value<String?> color = const Value.absent(),
          int? sortOrder,
          DateTime? createdAt,
          Value<String?> syncId = const Value.absent()}) =>
      Tag(
        id: id ?? this.id,
        name: name ?? this.name,
        color: color.present ? color.value : this.color,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        syncId: syncId.present ? syncId.value : this.syncId,
      );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncId: $syncId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, color, sortOrder, createdAt, syncId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.syncId == this.syncId);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> color;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<String?> syncId;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncId = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncId = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Tag> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<String>? syncId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (syncId != null) 'sync_id': syncId,
    });
  }

  TagsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? color,
      Value<int>? sortOrder,
      Value<DateTime>? createdAt,
      Value<String?>? syncId}) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      syncId: syncId ?? this.syncId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncId: $syncId')
          ..write(')'))
        .toString();
  }
}

class $TransactionTagsTable extends TransactionTags
    with TableInfo<$TransactionTagsTable, TransactionTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
      'tag_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, transactionId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_tags';
  @override
  VerificationContext validateIntegrity(Insertable<TransactionTag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
          _tagIdMeta, tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta));
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionTag(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}transaction_id'])!,
      tagId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tag_id'])!,
    );
  }

  @override
  $TransactionTagsTable createAlias(String alias) {
    return $TransactionTagsTable(attachedDatabase, alias);
  }
}

class TransactionTag extends DataClass implements Insertable<TransactionTag> {
  final int id;
  final int transactionId;
  final int tagId;
  const TransactionTag(
      {required this.id, required this.transactionId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_id'] = Variable<int>(transactionId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  TransactionTagsCompanion toCompanion(bool nullToAbsent) {
    return TransactionTagsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      tagId: Value(tagId),
    );
  }

  factory TransactionTag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionTag(
      id: serializer.fromJson<int>(json['id']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionId': serializer.toJson<int>(transactionId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  TransactionTag copyWith({int? id, int? transactionId, int? tagId}) =>
      TransactionTag(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        tagId: tagId ?? this.tagId,
      );
  TransactionTag copyWithCompanion(TransactionTagsCompanion data) {
    return TransactionTag(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionTag(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionTag &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.tagId == this.tagId);
}

class TransactionTagsCompanion extends UpdateCompanion<TransactionTag> {
  final Value<int> id;
  final Value<int> transactionId;
  final Value<int> tagId;
  const TransactionTagsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.tagId = const Value.absent(),
  });
  TransactionTagsCompanion.insert({
    this.id = const Value.absent(),
    required int transactionId,
    required int tagId,
  })  : transactionId = Value(transactionId),
        tagId = Value(tagId);
  static Insertable<TransactionTag> custom({
    Expression<int>? id,
    Expression<int>? transactionId,
    Expression<int>? tagId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (tagId != null) 'tag_id': tagId,
    });
  }

  TransactionTagsCompanion copyWith(
      {Value<int>? id, Value<int>? transactionId, Value<int>? tagId}) {
    return TransactionTagsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      tagId: tagId ?? this.tagId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionTagsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('total'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
      'period', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _startDayMeta =
      const VerificationMeta('startDay');
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
      'start_day', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        syncId,
        ledgerId,
        type,
        categoryId,
        amount,
        period,
        startDay,
        enabled,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<Budget> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('period')) {
      context.handle(_periodMeta,
          period.isAcceptableOrUnknown(data['period']!, _periodMeta));
    }
    if (data.containsKey('start_day')) {
      context.handle(_startDayMeta,
          startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      period: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period'])!,
      startDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_day'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final int id;

  /// 跨设备同步 syncId(UUID)。v22 新增,migration 给老行补 UUID;之后每次 create
  /// 都必须填。server 端按此做 entity_sync_id,跨设备 LWW 合并。
  final String? syncId;

  /// 关联账本ID
  final int ledgerId;

  /// 预算类型：total-总预算, category-分类预算
  final String type;

  /// 关联分类ID（仅分类预算有值）
  final int? categoryId;

  /// 预算金额
  final double amount;

  /// 预算周期：monthly-月度, weekly-周度, yearly-年度
  final String period;

  /// 周期起始日（1-31，月度预算；1-7，周度预算）
  final int startDay;

  /// 是否启用
  final bool enabled;

  /// 创建时间
  final DateTime createdAt;

  /// 更新时间
  final DateTime updatedAt;
  const Budget(
      {required this.id,
      this.syncId,
      required this.ledgerId,
      required this.type,
      this.categoryId,
      required this.amount,
      required this.period,
      required this.startDay,
      required this.enabled,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['ledger_id'] = Variable<int>(ledgerId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['amount'] = Variable<double>(amount);
    map['period'] = Variable<String>(period);
    map['start_day'] = Variable<int>(startDay);
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      ledgerId: Value(ledgerId),
      type: Value(type),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      amount: Value(amount),
      period: Value(period),
      startDay: Value(startDay),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Budget.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      amount: serializer.fromJson<double>(json['amount']),
      period: serializer.fromJson<String>(json['period']),
      startDay: serializer.fromJson<int>(json['startDay']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<int?>(categoryId),
      'amount': serializer.toJson<double>(amount),
      'period': serializer.toJson<String>(period),
      'startDay': serializer.toJson<int>(startDay),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Budget copyWith(
          {int? id,
          Value<String?> syncId = const Value.absent(),
          int? ledgerId,
          String? type,
          Value<int?> categoryId = const Value.absent(),
          double? amount,
          String? period,
          int? startDay,
          bool? enabled,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Budget(
        id: id ?? this.id,
        syncId: syncId.present ? syncId.value : this.syncId,
        ledgerId: ledgerId ?? this.ledgerId,
        type: type ?? this.type,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        amount: amount ?? this.amount,
        period: period ?? this.period,
        startDay: startDay ?? this.startDay,
        enabled: enabled ?? this.enabled,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      type: data.type.present ? data.type.value : this.type,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      period: data.period.present ? data.period.value : this.period,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('period: $period, ')
          ..write('startDay: $startDay, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncId, ledgerId, type, categoryId,
      amount, period, startDay, enabled, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.ledgerId == this.ledgerId &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.amount == this.amount &&
          other.period == this.period &&
          other.startDay == this.startDay &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<int> ledgerId;
  final Value<String> type;
  final Value<int?> categoryId;
  final Value<double> amount;
  final Value<String> period;
  final Value<int> startDay;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.period = const Value.absent(),
    this.startDay = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required int ledgerId,
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    required double amount,
    this.period = const Value.absent(),
    this.startDay = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : ledgerId = Value(ledgerId),
        amount = Value(amount);
  static Insertable<Budget> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<int>? ledgerId,
    Expression<String>? type,
    Expression<int>? categoryId,
    Expression<double>? amount,
    Expression<String>? period,
    Expression<int>? startDay,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (amount != null) 'amount': amount,
      if (period != null) 'period': period,
      if (startDay != null) 'start_day': startDay,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BudgetsCompanion copyWith(
      {Value<int>? id,
      Value<String?>? syncId,
      Value<int>? ledgerId,
      Value<String>? type,
      Value<int?>? categoryId,
      Value<double>? amount,
      Value<String>? period,
      Value<int>? startDay,
      Value<bool>? enabled,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return BudgetsCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      ledgerId: ledgerId ?? this.ledgerId,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      startDay: startDay ?? this.startDay,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('period: $period, ')
          ..write('startDay: $startDay, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionAttachmentsTable extends TransactionAttachments
    with TableInfo<$TransactionAttachmentsTable, TransactionAttachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fileNameMeta =
      const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
      'file_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _originalNameMeta =
      const VerificationMeta('originalName');
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
      'original_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileSizeMeta =
      const VerificationMeta('fileSize');
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
      'file_size', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
      'width', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
      'height', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _cloudFileIdMeta =
      const VerificationMeta('cloudFileId');
  @override
  late final GeneratedColumn<String> cloudFileId = GeneratedColumn<String>(
      'cloud_file_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cloudSha256Meta =
      const VerificationMeta('cloudSha256');
  @override
  late final GeneratedColumn<String> cloudSha256 = GeneratedColumn<String>(
      'cloud_sha256', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        transactionId,
        fileName,
        originalName,
        fileSize,
        width,
        height,
        sortOrder,
        cloudFileId,
        cloudSha256,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_attachments';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionAttachment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta,
          fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
          _originalNameMeta,
          originalName.isAcceptableOrUnknown(
              data['original_name']!, _originalNameMeta));
    }
    if (data.containsKey('file_size')) {
      context.handle(_fileSizeMeta,
          fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta));
    }
    if (data.containsKey('width')) {
      context.handle(
          _widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta,
          height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('cloud_file_id')) {
      context.handle(
          _cloudFileIdMeta,
          cloudFileId.isAcceptableOrUnknown(
              data['cloud_file_id']!, _cloudFileIdMeta));
    }
    if (data.containsKey('cloud_sha256')) {
      context.handle(
          _cloudSha256Meta,
          cloudSha256.isAcceptableOrUnknown(
              data['cloud_sha256']!, _cloudSha256Meta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionAttachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionAttachment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}transaction_id'])!,
      fileName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      originalName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}original_name']),
      fileSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_size']),
      width: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}width']),
      height: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}height']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      cloudFileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cloud_file_id']),
      cloudSha256: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cloud_sha256']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TransactionAttachmentsTable createAlias(String alias) {
    return $TransactionAttachmentsTable(attachedDatabase, alias);
  }
}

class TransactionAttachment extends DataClass
    implements Insertable<TransactionAttachment> {
  final int id;
  final int transactionId;
  final String fileName;
  final String? originalName;
  final int? fileSize;
  final int? width;
  final int? height;
  final int sortOrder;
  final String? cloudFileId;
  final String? cloudSha256;
  final DateTime createdAt;
  const TransactionAttachment(
      {required this.id,
      required this.transactionId,
      required this.fileName,
      this.originalName,
      this.fileSize,
      this.width,
      this.height,
      required this.sortOrder,
      this.cloudFileId,
      this.cloudSha256,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_id'] = Variable<int>(transactionId);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || originalName != null) {
      map['original_name'] = Variable<String>(originalName);
    }
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || cloudFileId != null) {
      map['cloud_file_id'] = Variable<String>(cloudFileId);
    }
    if (!nullToAbsent || cloudSha256 != null) {
      map['cloud_sha256'] = Variable<String>(cloudSha256);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return TransactionAttachmentsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      fileName: Value(fileName),
      originalName: originalName == null && nullToAbsent
          ? const Value.absent()
          : Value(originalName),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      width:
          width == null && nullToAbsent ? const Value.absent() : Value(width),
      height:
          height == null && nullToAbsent ? const Value.absent() : Value(height),
      sortOrder: Value(sortOrder),
      cloudFileId: cloudFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudFileId),
      cloudSha256: cloudSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudSha256),
      createdAt: Value(createdAt),
    );
  }

  factory TransactionAttachment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionAttachment(
      id: serializer.fromJson<int>(json['id']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      originalName: serializer.fromJson<String?>(json['originalName']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      cloudFileId: serializer.fromJson<String?>(json['cloudFileId']),
      cloudSha256: serializer.fromJson<String?>(json['cloudSha256']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionId': serializer.toJson<int>(transactionId),
      'fileName': serializer.toJson<String>(fileName),
      'originalName': serializer.toJson<String?>(originalName),
      'fileSize': serializer.toJson<int?>(fileSize),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'cloudFileId': serializer.toJson<String?>(cloudFileId),
      'cloudSha256': serializer.toJson<String?>(cloudSha256),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TransactionAttachment copyWith(
          {int? id,
          int? transactionId,
          String? fileName,
          Value<String?> originalName = const Value.absent(),
          Value<int?> fileSize = const Value.absent(),
          Value<int?> width = const Value.absent(),
          Value<int?> height = const Value.absent(),
          int? sortOrder,
          Value<String?> cloudFileId = const Value.absent(),
          Value<String?> cloudSha256 = const Value.absent(),
          DateTime? createdAt}) =>
      TransactionAttachment(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        fileName: fileName ?? this.fileName,
        originalName:
            originalName.present ? originalName.value : this.originalName,
        fileSize: fileSize.present ? fileSize.value : this.fileSize,
        width: width.present ? width.value : this.width,
        height: height.present ? height.value : this.height,
        sortOrder: sortOrder ?? this.sortOrder,
        cloudFileId: cloudFileId.present ? cloudFileId.value : this.cloudFileId,
        cloudSha256: cloudSha256.present ? cloudSha256.value : this.cloudSha256,
        createdAt: createdAt ?? this.createdAt,
      );
  TransactionAttachment copyWithCompanion(
      TransactionAttachmentsCompanion data) {
    return TransactionAttachment(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      cloudFileId:
          data.cloudFileId.present ? data.cloudFileId.value : this.cloudFileId,
      cloudSha256:
          data.cloudSha256.present ? data.cloudSha256.value : this.cloudSha256,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAttachment(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('fileName: $fileName, ')
          ..write('originalName: $originalName, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cloudFileId: $cloudFileId, ')
          ..write('cloudSha256: $cloudSha256, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, fileName, originalName,
      fileSize, width, height, sortOrder, cloudFileId, cloudSha256, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionAttachment &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.fileName == this.fileName &&
          other.originalName == this.originalName &&
          other.fileSize == this.fileSize &&
          other.width == this.width &&
          other.height == this.height &&
          other.sortOrder == this.sortOrder &&
          other.cloudFileId == this.cloudFileId &&
          other.cloudSha256 == this.cloudSha256 &&
          other.createdAt == this.createdAt);
}

class TransactionAttachmentsCompanion
    extends UpdateCompanion<TransactionAttachment> {
  final Value<int> id;
  final Value<int> transactionId;
  final Value<String> fileName;
  final Value<String?> originalName;
  final Value<int?> fileSize;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int> sortOrder;
  final Value<String?> cloudFileId;
  final Value<String?> cloudSha256;
  final Value<DateTime> createdAt;
  const TransactionAttachmentsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.originalName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.cloudFileId = const Value.absent(),
    this.cloudSha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransactionAttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required int transactionId,
    required String fileName,
    this.originalName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.cloudFileId = const Value.absent(),
    this.cloudSha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : transactionId = Value(transactionId),
        fileName = Value(fileName);
  static Insertable<TransactionAttachment> custom({
    Expression<int>? id,
    Expression<int>? transactionId,
    Expression<String>? fileName,
    Expression<String>? originalName,
    Expression<int>? fileSize,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sortOrder,
    Expression<String>? cloudFileId,
    Expression<String>? cloudSha256,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (fileName != null) 'file_name': fileName,
      if (originalName != null) 'original_name': originalName,
      if (fileSize != null) 'file_size': fileSize,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (cloudFileId != null) 'cloud_file_id': cloudFileId,
      if (cloudSha256 != null) 'cloud_sha256': cloudSha256,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransactionAttachmentsCompanion copyWith(
      {Value<int>? id,
      Value<int>? transactionId,
      Value<String>? fileName,
      Value<String?>? originalName,
      Value<int?>? fileSize,
      Value<int?>? width,
      Value<int?>? height,
      Value<int>? sortOrder,
      Value<String?>? cloudFileId,
      Value<String?>? cloudSha256,
      Value<DateTime>? createdAt}) {
    return TransactionAttachmentsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      fileName: fileName ?? this.fileName,
      originalName: originalName ?? this.originalName,
      fileSize: fileSize ?? this.fileSize,
      width: width ?? this.width,
      height: height ?? this.height,
      sortOrder: sortOrder ?? this.sortOrder,
      cloudFileId: cloudFileId ?? this.cloudFileId,
      cloudSha256: cloudSha256 ?? this.cloudSha256,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (cloudFileId.present) {
      map['cloud_file_id'] = Variable<String>(cloudFileId.value);
    }
    if (cloudSha256.present) {
      map['cloud_sha256'] = Variable<String>(cloudSha256.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('fileName: $fileName, ')
          ..write('originalName: $originalName, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cloudFileId: $cloudFileId, ')
          ..write('cloudSha256: $cloudSha256, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LocalChangesTable extends LocalChanges
    with TableInfo<$LocalChangesTable, LocalChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _entitySyncIdMeta =
      const VerificationMeta('entitySyncId');
  @override
  late final GeneratedColumn<String> entitySyncId = GeneratedColumn<String>(
      'entity_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _writeMicrosMeta =
      const VerificationMeta('writeMicros');
  @override
  late final GeneratedColumn<int> writeMicros = GeneratedColumn<int>(
      'write_micros', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _wireJsonMeta =
      const VerificationMeta('wireJson');
  @override
  late final GeneratedColumn<String> wireJson = GeneratedColumn<String>(
      'wire_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deferredJsonMeta =
      const VerificationMeta('deferredJson');
  @override
  late final GeneratedColumn<String> deferredJson = GeneratedColumn<String>(
      'deferred_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _confirmedChangeIdMeta =
      const VerificationMeta('confirmedChangeId');
  @override
  late final GeneratedColumn<int> confirmedChangeId = GeneratedColumn<int>(
      'confirmed_change_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _receiptScopeMeta =
      const VerificationMeta('receiptScope');
  @override
  late final GeneratedColumn<String> receiptScope = GeneratedColumn<String>(
      'receipt_scope', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _pushedAtMeta =
      const VerificationMeta('pushedAt');
  @override
  late final GeneratedColumn<DateTime> pushedAt = GeneratedColumn<DateTime>(
      'pushed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        entitySyncId,
        ledgerId,
        action,
        payloadJson,
        operationId,
        writeMicros,
        wireJson,
        deferredJson,
        confirmedChangeId,
        receiptScope,
        createdAt,
        pushedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_changes';
  @override
  VerificationContext validateIntegrity(Insertable<LocalChange> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('entity_sync_id')) {
      context.handle(
          _entitySyncIdMeta,
          entitySyncId.isAcceptableOrUnknown(
              data['entity_sync_id']!, _entitySyncIdMeta));
    } else if (isInserting) {
      context.missing(_entitySyncIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    }
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    }
    if (data.containsKey('write_micros')) {
      context.handle(
          _writeMicrosMeta,
          writeMicros.isAcceptableOrUnknown(
              data['write_micros']!, _writeMicrosMeta));
    }
    if (data.containsKey('wire_json')) {
      context.handle(_wireJsonMeta,
          wireJson.isAcceptableOrUnknown(data['wire_json']!, _wireJsonMeta));
    }
    if (data.containsKey('deferred_json')) {
      context.handle(
          _deferredJsonMeta,
          deferredJson.isAcceptableOrUnknown(
              data['deferred_json']!, _deferredJsonMeta));
    }
    if (data.containsKey('confirmed_change_id')) {
      context.handle(
          _confirmedChangeIdMeta,
          confirmedChangeId.isAcceptableOrUnknown(
              data['confirmed_change_id']!, _confirmedChangeIdMeta));
    }
    if (data.containsKey('receipt_scope')) {
      context.handle(
          _receiptScopeMeta,
          receiptScope.isAcceptableOrUnknown(
              data['receipt_scope']!, _receiptScopeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('pushed_at')) {
      context.handle(_pushedAtMeta,
          pushedAt.isAcceptableOrUnknown(data['pushed_at']!, _pushedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChange(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entity_id'])!,
      entitySyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_sync_id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json']),
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id']),
      writeMicros: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}write_micros']),
      wireJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wire_json']),
      deferredJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deferred_json']),
      confirmedChangeId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}confirmed_change_id']),
      receiptScope: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receipt_scope']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      pushedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}pushed_at']),
    );
  }

  @override
  $LocalChangesTable createAlias(String alias) {
    return $LocalChangesTable(attachedDatabase, alias);
  }
}

class LocalChange extends DataClass implements Insertable<LocalChange> {
  final int id;
  final String entityType;
  final int entityId;
  final String entitySyncId;
  final int ledgerId;
  final String action;
  final String? payloadJson;
  final String? operationId;
  final int? writeMicros;
  final String? wireJson;
  final String? deferredJson;
  final int? confirmedChangeId;
  final String? receiptScope;
  final DateTime createdAt;
  final DateTime? pushedAt;
  const LocalChange(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.entitySyncId,
      required this.ledgerId,
      required this.action,
      this.payloadJson,
      this.operationId,
      this.writeMicros,
      this.wireJson,
      this.deferredJson,
      this.confirmedChangeId,
      this.receiptScope,
      required this.createdAt,
      this.pushedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<int>(entityId);
    map['entity_sync_id'] = Variable<String>(entitySyncId);
    map['ledger_id'] = Variable<int>(ledgerId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || payloadJson != null) {
      map['payload_json'] = Variable<String>(payloadJson);
    }
    if (!nullToAbsent || operationId != null) {
      map['operation_id'] = Variable<String>(operationId);
    }
    if (!nullToAbsent || writeMicros != null) {
      map['write_micros'] = Variable<int>(writeMicros);
    }
    if (!nullToAbsent || wireJson != null) {
      map['wire_json'] = Variable<String>(wireJson);
    }
    if (!nullToAbsent || deferredJson != null) {
      map['deferred_json'] = Variable<String>(deferredJson);
    }
    if (!nullToAbsent || confirmedChangeId != null) {
      map['confirmed_change_id'] = Variable<int>(confirmedChangeId);
    }
    if (!nullToAbsent || receiptScope != null) {
      map['receipt_scope'] = Variable<String>(receiptScope);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || pushedAt != null) {
      map['pushed_at'] = Variable<DateTime>(pushedAt);
    }
    return map;
  }

  LocalChangesCompanion toCompanion(bool nullToAbsent) {
    return LocalChangesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      entitySyncId: Value(entitySyncId),
      ledgerId: Value(ledgerId),
      action: Value(action),
      payloadJson: payloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadJson),
      operationId: operationId == null && nullToAbsent
          ? const Value.absent()
          : Value(operationId),
      writeMicros: writeMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(writeMicros),
      wireJson: wireJson == null && nullToAbsent
          ? const Value.absent()
          : Value(wireJson),
      deferredJson: deferredJson == null && nullToAbsent
          ? const Value.absent()
          : Value(deferredJson),
      confirmedChangeId: confirmedChangeId == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedChangeId),
      receiptScope: receiptScope == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptScope),
      createdAt: Value(createdAt),
      pushedAt: pushedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pushedAt),
    );
  }

  factory LocalChange.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChange(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<int>(json['entityId']),
      entitySyncId: serializer.fromJson<String>(json['entitySyncId']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      action: serializer.fromJson<String>(json['action']),
      payloadJson: serializer.fromJson<String?>(json['payloadJson']),
      operationId: serializer.fromJson<String?>(json['operationId']),
      writeMicros: serializer.fromJson<int?>(json['writeMicros']),
      wireJson: serializer.fromJson<String?>(json['wireJson']),
      deferredJson: serializer.fromJson<String?>(json['deferredJson']),
      confirmedChangeId: serializer.fromJson<int?>(json['confirmedChangeId']),
      receiptScope: serializer.fromJson<String?>(json['receiptScope']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      pushedAt: serializer.fromJson<DateTime?>(json['pushedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<int>(entityId),
      'entitySyncId': serializer.toJson<String>(entitySyncId),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'action': serializer.toJson<String>(action),
      'payloadJson': serializer.toJson<String?>(payloadJson),
      'operationId': serializer.toJson<String?>(operationId),
      'writeMicros': serializer.toJson<int?>(writeMicros),
      'wireJson': serializer.toJson<String?>(wireJson),
      'deferredJson': serializer.toJson<String?>(deferredJson),
      'confirmedChangeId': serializer.toJson<int?>(confirmedChangeId),
      'receiptScope': serializer.toJson<String?>(receiptScope),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'pushedAt': serializer.toJson<DateTime?>(pushedAt),
    };
  }

  LocalChange copyWith(
          {int? id,
          String? entityType,
          int? entityId,
          String? entitySyncId,
          int? ledgerId,
          String? action,
          Value<String?> payloadJson = const Value.absent(),
          Value<String?> operationId = const Value.absent(),
          Value<int?> writeMicros = const Value.absent(),
          Value<String?> wireJson = const Value.absent(),
          Value<String?> deferredJson = const Value.absent(),
          Value<int?> confirmedChangeId = const Value.absent(),
          Value<String?> receiptScope = const Value.absent(),
          DateTime? createdAt,
          Value<DateTime?> pushedAt = const Value.absent()}) =>
      LocalChange(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        entitySyncId: entitySyncId ?? this.entitySyncId,
        ledgerId: ledgerId ?? this.ledgerId,
        action: action ?? this.action,
        payloadJson: payloadJson.present ? payloadJson.value : this.payloadJson,
        operationId: operationId.present ? operationId.value : this.operationId,
        writeMicros: writeMicros.present ? writeMicros.value : this.writeMicros,
        wireJson: wireJson.present ? wireJson.value : this.wireJson,
        deferredJson:
            deferredJson.present ? deferredJson.value : this.deferredJson,
        confirmedChangeId: confirmedChangeId.present
            ? confirmedChangeId.value
            : this.confirmedChangeId,
        receiptScope:
            receiptScope.present ? receiptScope.value : this.receiptScope,
        createdAt: createdAt ?? this.createdAt,
        pushedAt: pushedAt.present ? pushedAt.value : this.pushedAt,
      );
  LocalChange copyWithCompanion(LocalChangesCompanion data) {
    return LocalChange(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      entitySyncId: data.entitySyncId.present
          ? data.entitySyncId.value
          : this.entitySyncId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      action: data.action.present ? data.action.value : this.action,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      writeMicros:
          data.writeMicros.present ? data.writeMicros.value : this.writeMicros,
      wireJson: data.wireJson.present ? data.wireJson.value : this.wireJson,
      deferredJson: data.deferredJson.present
          ? data.deferredJson.value
          : this.deferredJson,
      confirmedChangeId: data.confirmedChangeId.present
          ? data.confirmedChangeId.value
          : this.confirmedChangeId,
      receiptScope: data.receiptScope.present
          ? data.receiptScope.value
          : this.receiptScope,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      pushedAt: data.pushedAt.present ? data.pushedAt.value : this.pushedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChange(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('entitySyncId: $entitySyncId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('operationId: $operationId, ')
          ..write('writeMicros: $writeMicros, ')
          ..write('wireJson: $wireJson, ')
          ..write('deferredJson: $deferredJson, ')
          ..write('confirmedChangeId: $confirmedChangeId, ')
          ..write('receiptScope: $receiptScope, ')
          ..write('createdAt: $createdAt, ')
          ..write('pushedAt: $pushedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entityType,
      entityId,
      entitySyncId,
      ledgerId,
      action,
      payloadJson,
      operationId,
      writeMicros,
      wireJson,
      deferredJson,
      confirmedChangeId,
      receiptScope,
      createdAt,
      pushedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChange &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.entitySyncId == this.entitySyncId &&
          other.ledgerId == this.ledgerId &&
          other.action == this.action &&
          other.payloadJson == this.payloadJson &&
          other.operationId == this.operationId &&
          other.writeMicros == this.writeMicros &&
          other.wireJson == this.wireJson &&
          other.deferredJson == this.deferredJson &&
          other.confirmedChangeId == this.confirmedChangeId &&
          other.receiptScope == this.receiptScope &&
          other.createdAt == this.createdAt &&
          other.pushedAt == this.pushedAt);
}

class LocalChangesCompanion extends UpdateCompanion<LocalChange> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<int> entityId;
  final Value<String> entitySyncId;
  final Value<int> ledgerId;
  final Value<String> action;
  final Value<String?> payloadJson;
  final Value<String?> operationId;
  final Value<int?> writeMicros;
  final Value<String?> wireJson;
  final Value<String?> deferredJson;
  final Value<int?> confirmedChangeId;
  final Value<String?> receiptScope;
  final Value<DateTime> createdAt;
  final Value<DateTime?> pushedAt;
  const LocalChangesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.entitySyncId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.action = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.operationId = const Value.absent(),
    this.writeMicros = const Value.absent(),
    this.wireJson = const Value.absent(),
    this.deferredJson = const Value.absent(),
    this.confirmedChangeId = const Value.absent(),
    this.receiptScope = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.pushedAt = const Value.absent(),
  });
  LocalChangesCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required int ledgerId,
    required String action,
    this.payloadJson = const Value.absent(),
    this.operationId = const Value.absent(),
    this.writeMicros = const Value.absent(),
    this.wireJson = const Value.absent(),
    this.deferredJson = const Value.absent(),
    this.confirmedChangeId = const Value.absent(),
    this.receiptScope = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.pushedAt = const Value.absent(),
  })  : entityType = Value(entityType),
        entityId = Value(entityId),
        entitySyncId = Value(entitySyncId),
        ledgerId = Value(ledgerId),
        action = Value(action);
  static Insertable<LocalChange> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<int>? entityId,
    Expression<String>? entitySyncId,
    Expression<int>? ledgerId,
    Expression<String>? action,
    Expression<String>? payloadJson,
    Expression<String>? operationId,
    Expression<int>? writeMicros,
    Expression<String>? wireJson,
    Expression<String>? deferredJson,
    Expression<int>? confirmedChangeId,
    Expression<String>? receiptScope,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? pushedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (entitySyncId != null) 'entity_sync_id': entitySyncId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (action != null) 'action': action,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (operationId != null) 'operation_id': operationId,
      if (writeMicros != null) 'write_micros': writeMicros,
      if (wireJson != null) 'wire_json': wireJson,
      if (deferredJson != null) 'deferred_json': deferredJson,
      if (confirmedChangeId != null) 'confirmed_change_id': confirmedChangeId,
      if (receiptScope != null) 'receipt_scope': receiptScope,
      if (createdAt != null) 'created_at': createdAt,
      if (pushedAt != null) 'pushed_at': pushedAt,
    });
  }

  LocalChangesCompanion copyWith(
      {Value<int>? id,
      Value<String>? entityType,
      Value<int>? entityId,
      Value<String>? entitySyncId,
      Value<int>? ledgerId,
      Value<String>? action,
      Value<String?>? payloadJson,
      Value<String?>? operationId,
      Value<int?>? writeMicros,
      Value<String?>? wireJson,
      Value<String?>? deferredJson,
      Value<int?>? confirmedChangeId,
      Value<String?>? receiptScope,
      Value<DateTime>? createdAt,
      Value<DateTime?>? pushedAt}) {
    return LocalChangesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      entitySyncId: entitySyncId ?? this.entitySyncId,
      ledgerId: ledgerId ?? this.ledgerId,
      action: action ?? this.action,
      payloadJson: payloadJson ?? this.payloadJson,
      operationId: operationId ?? this.operationId,
      writeMicros: writeMicros ?? this.writeMicros,
      wireJson: wireJson ?? this.wireJson,
      deferredJson: deferredJson ?? this.deferredJson,
      confirmedChangeId: confirmedChangeId ?? this.confirmedChangeId,
      receiptScope: receiptScope ?? this.receiptScope,
      createdAt: createdAt ?? this.createdAt,
      pushedAt: pushedAt ?? this.pushedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (entitySyncId.present) {
      map['entity_sync_id'] = Variable<String>(entitySyncId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (writeMicros.present) {
      map['write_micros'] = Variable<int>(writeMicros.value);
    }
    if (wireJson.present) {
      map['wire_json'] = Variable<String>(wireJson.value);
    }
    if (deferredJson.present) {
      map['deferred_json'] = Variable<String>(deferredJson.value);
    }
    if (confirmedChangeId.present) {
      map['confirmed_change_id'] = Variable<int>(confirmedChangeId.value);
    }
    if (receiptScope.present) {
      map['receipt_scope'] = Variable<String>(receiptScope.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (pushedAt.present) {
      map['pushed_at'] = Variable<DateTime>(pushedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChangesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('entitySyncId: $entitySyncId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('operationId: $operationId, ')
          ..write('writeMicros: $writeMicros, ')
          ..write('wireJson: $wireJson, ')
          ..write('deferredJson: $deferredJson, ')
          ..write('confirmedChangeId: $confirmedChangeId, ')
          ..write('receiptScope: $receiptScope, ')
          ..write('createdAt: $createdAt, ')
          ..write('pushedAt: $pushedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _providerTypeMeta =
      const VerificationMeta('providerType');
  @override
  late final GeneratedColumn<String> providerType = GeneratedColumn<String>(
      'provider_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('beecount_cloud'));
  static const VerificationMeta _serverCursorMeta =
      const VerificationMeta('serverCursor');
  @override
  late final GeneratedColumn<int> serverCursor = GeneratedColumn<int>(
      'server_cursor', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastPushAtMeta =
      const VerificationMeta('lastPushAt');
  @override
  late final GeneratedColumn<DateTime> lastPushAt = GeneratedColumn<DateTime>(
      'last_push_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastPullAtMeta =
      const VerificationMeta('lastPullAt');
  @override
  late final GeneratedColumn<DateTime> lastPullAt = GeneratedColumn<DateTime>(
      'last_pull_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, deviceId, providerType, serverCursor, lastPushAt, lastPullAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('provider_type')) {
      context.handle(
          _providerTypeMeta,
          providerType.isAcceptableOrUnknown(
              data['provider_type']!, _providerTypeMeta));
    }
    if (data.containsKey('server_cursor')) {
      context.handle(
          _serverCursorMeta,
          serverCursor.isAcceptableOrUnknown(
              data['server_cursor']!, _serverCursorMeta));
    }
    if (data.containsKey('last_push_at')) {
      context.handle(
          _lastPushAtMeta,
          lastPushAt.isAcceptableOrUnknown(
              data['last_push_at']!, _lastPushAtMeta));
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
          _lastPullAtMeta,
          lastPullAt.isAcceptableOrUnknown(
              data['last_pull_at']!, _lastPullAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      providerType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}provider_type'])!,
      serverCursor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}server_cursor'])!,
      lastPushAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_push_at']),
      lastPullAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_pull_at']),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final int id;
  final String deviceId;
  final String providerType;
  final int serverCursor;
  final DateTime? lastPushAt;
  final DateTime? lastPullAt;
  const SyncStateData(
      {required this.id,
      required this.deviceId,
      required this.providerType,
      required this.serverCursor,
      this.lastPushAt,
      this.lastPullAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['provider_type'] = Variable<String>(providerType);
    map['server_cursor'] = Variable<int>(serverCursor);
    if (!nullToAbsent || lastPushAt != null) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt);
    }
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      providerType: Value(providerType),
      serverCursor: Value(serverCursor),
      lastPushAt: lastPushAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushAt),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
    );
  }

  factory SyncStateData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      providerType: serializer.fromJson<String>(json['providerType']),
      serverCursor: serializer.fromJson<int>(json['serverCursor']),
      lastPushAt: serializer.fromJson<DateTime?>(json['lastPushAt']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'providerType': serializer.toJson<String>(providerType),
      'serverCursor': serializer.toJson<int>(serverCursor),
      'lastPushAt': serializer.toJson<DateTime?>(lastPushAt),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
    };
  }

  SyncStateData copyWith(
          {int? id,
          String? deviceId,
          String? providerType,
          int? serverCursor,
          Value<DateTime?> lastPushAt = const Value.absent(),
          Value<DateTime?> lastPullAt = const Value.absent()}) =>
      SyncStateData(
        id: id ?? this.id,
        deviceId: deviceId ?? this.deviceId,
        providerType: providerType ?? this.providerType,
        serverCursor: serverCursor ?? this.serverCursor,
        lastPushAt: lastPushAt.present ? lastPushAt.value : this.lastPushAt,
        lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
      );
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      providerType: data.providerType.present
          ? data.providerType.value
          : this.providerType,
      serverCursor: data.serverCursor.present
          ? data.serverCursor.value
          : this.serverCursor,
      lastPushAt:
          data.lastPushAt.present ? data.lastPushAt.value : this.lastPushAt,
      lastPullAt:
          data.lastPullAt.present ? data.lastPullAt.value : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('providerType: $providerType, ')
          ..write('serverCursor: $serverCursor, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, deviceId, providerType, serverCursor, lastPushAt, lastPullAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.providerType == this.providerType &&
          other.serverCursor == this.serverCursor &&
          other.lastPushAt == this.lastPushAt &&
          other.lastPullAt == this.lastPullAt);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<String> providerType;
  final Value<int> serverCursor;
  final Value<DateTime?> lastPushAt;
  final Value<DateTime?> lastPullAt;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.providerType = const Value.absent(),
    this.serverCursor = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    this.providerType = const Value.absent(),
    this.serverCursor = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
  }) : deviceId = Value(deviceId);
  static Insertable<SyncStateData> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? providerType,
    Expression<int>? serverCursor,
    Expression<DateTime>? lastPushAt,
    Expression<DateTime>? lastPullAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (providerType != null) 'provider_type': providerType,
      if (serverCursor != null) 'server_cursor': serverCursor,
      if (lastPushAt != null) 'last_push_at': lastPushAt,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
    });
  }

  SyncStateCompanion copyWith(
      {Value<int>? id,
      Value<String>? deviceId,
      Value<String>? providerType,
      Value<int>? serverCursor,
      Value<DateTime?>? lastPushAt,
      Value<DateTime?>? lastPullAt}) {
    return SyncStateCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      providerType: providerType ?? this.providerType,
      serverCursor: serverCursor ?? this.serverCursor,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastPullAt: lastPullAt ?? this.lastPullAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (providerType.present) {
      map['provider_type'] = Variable<String>(providerType.value);
    }
    if (serverCursor.present) {
      map['server_cursor'] = Variable<int>(serverCursor.value);
    }
    if (lastPushAt.present) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('providerType: $providerType, ')
          ..write('serverCursor: $serverCursor, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }
}

class $LedgerMembersTable extends LedgerMembers
    with TableInfo<$LedgerMembersTable, LedgerMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ledgerSyncIdMeta =
      const VerificationMeta('ledgerSyncId');
  @override
  late final GeneratedColumn<String> ledgerSyncId = GeneratedColumn<String>(
      'ledger_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _avatarUrlMeta =
      const VerificationMeta('avatarUrl');
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
      'avatar_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _joinedAtMeta =
      const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
      'joined_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        ledgerSyncId,
        userId,
        email,
        displayName,
        avatarUrl,
        role,
        joinedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_members';
  @override
  VerificationContext validateIntegrity(Insertable<LedgerMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ledger_sync_id')) {
      context.handle(
          _ledgerSyncIdMeta,
          ledgerSyncId.isAcceptableOrUnknown(
              data['ledger_sync_id']!, _ledgerSyncIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerSyncIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('avatar_url')) {
      context.handle(_avatarUrlMeta,
          avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(_joinedAtMeta,
          joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta));
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ledgerSyncId, userId};
  @override
  LedgerMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerMember(
      ledgerSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_sync_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name']),
      avatarUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar_url']),
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      joinedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}joined_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LedgerMembersTable createAlias(String alias) {
    return $LedgerMembersTable(attachedDatabase, alias);
  }
}

class LedgerMember extends DataClass implements Insertable<LedgerMember> {
  final String ledgerSyncId;
  final String userId;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final String role;
  final DateTime joinedAt;
  final DateTime updatedAt;
  const LedgerMember(
      {required this.ledgerSyncId,
      required this.userId,
      this.email,
      this.displayName,
      this.avatarUrl,
      required this.role,
      required this.joinedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ledger_sync_id'] = Variable<String>(ledgerSyncId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['role'] = Variable<String>(role);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LedgerMembersCompanion toCompanion(bool nullToAbsent) {
    return LedgerMembersCompanion(
      ledgerSyncId: Value(ledgerSyncId),
      userId: Value(userId),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      role: Value(role),
      joinedAt: Value(joinedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LedgerMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerMember(
      ledgerSyncId: serializer.fromJson<String>(json['ledgerSyncId']),
      userId: serializer.fromJson<String>(json['userId']),
      email: serializer.fromJson<String?>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      role: serializer.fromJson<String>(json['role']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ledgerSyncId': serializer.toJson<String>(ledgerSyncId),
      'userId': serializer.toJson<String>(userId),
      'email': serializer.toJson<String?>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'role': serializer.toJson<String>(role),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LedgerMember copyWith(
          {String? ledgerSyncId,
          String? userId,
          Value<String?> email = const Value.absent(),
          Value<String?> displayName = const Value.absent(),
          Value<String?> avatarUrl = const Value.absent(),
          String? role,
          DateTime? joinedAt,
          DateTime? updatedAt}) =>
      LedgerMember(
        ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
        userId: userId ?? this.userId,
        email: email.present ? email.value : this.email,
        displayName: displayName.present ? displayName.value : this.displayName,
        avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
        role: role ?? this.role,
        joinedAt: joinedAt ?? this.joinedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LedgerMember copyWithCompanion(LedgerMembersCompanion data) {
    return LedgerMember(
      ledgerSyncId: data.ledgerSyncId.present
          ? data.ledgerSyncId.value
          : this.ledgerSyncId,
      userId: data.userId.present ? data.userId.value : this.userId,
      email: data.email.present ? data.email.value : this.email,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      role: data.role.present ? data.role.value : this.role,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerMember(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('userId: $userId, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ledgerSyncId, userId, email, displayName,
      avatarUrl, role, joinedAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerMember &&
          other.ledgerSyncId == this.ledgerSyncId &&
          other.userId == this.userId &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.role == this.role &&
          other.joinedAt == this.joinedAt &&
          other.updatedAt == this.updatedAt);
}

class LedgerMembersCompanion extends UpdateCompanion<LedgerMember> {
  final Value<String> ledgerSyncId;
  final Value<String> userId;
  final Value<String?> email;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<String> role;
  final Value<DateTime> joinedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LedgerMembersCompanion({
    this.ledgerSyncId = const Value.absent(),
    this.userId = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.role = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerMembersCompanion.insert({
    required String ledgerSyncId,
    required String userId,
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    required String role,
    required DateTime joinedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : ledgerSyncId = Value(ledgerSyncId),
        userId = Value(userId),
        role = Value(role),
        joinedAt = Value(joinedAt),
        updatedAt = Value(updatedAt);
  static Insertable<LedgerMember> custom({
    Expression<String>? ledgerSyncId,
    Expression<String>? userId,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? role,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ledgerSyncId != null) 'ledger_sync_id': ledgerSyncId,
      if (userId != null) 'user_id': userId,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (role != null) 'role': role,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerMembersCompanion copyWith(
      {Value<String>? ledgerSyncId,
      Value<String>? userId,
      Value<String?>? email,
      Value<String?>? displayName,
      Value<String?>? avatarUrl,
      Value<String>? role,
      Value<DateTime>? joinedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LedgerMembersCompanion(
      ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ledgerSyncId.present) {
      map['ledger_sync_id'] = Variable<String>(ledgerSyncId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerMembersCompanion(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('userId: $userId, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedLedgerCategoriesTable extends SharedLedgerCategories
    with TableInfo<$SharedLedgerCategoriesTable, SharedLedgerCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedLedgerCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ledgerSyncIdMeta =
      const VerificationMeta('ledgerSyncId');
  @override
  late final GeneratedColumn<String> ledgerSyncId = GeneratedColumn<String>(
      'ledger_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _iconTypeMeta =
      const VerificationMeta('iconType');
  @override
  late final GeneratedColumn<String> iconType = GeneratedColumn<String>(
      'icon_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('material'));
  static const VerificationMeta _iconCloudFileIdMeta =
      const VerificationMeta('iconCloudFileId');
  @override
  late final GeneratedColumn<String> iconCloudFileId = GeneratedColumn<String>(
      'icon_cloud_file_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _iconCloudSha256Meta =
      const VerificationMeta('iconCloudSha256');
  @override
  late final GeneratedColumn<String> iconCloudSha256 = GeneratedColumn<String>(
      'icon_cloud_sha256', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
      'level', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _parentNameMeta =
      const VerificationMeta('parentName');
  @override
  late final GeneratedColumn<String> parentName = GeneratedColumn<String>(
      'parent_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _parentSyncIdMeta =
      const VerificationMeta('parentSyncId');
  @override
  late final GeneratedColumn<String> parentSyncId = GeneratedColumn<String>(
      'parent_sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        ledgerSyncId,
        syncId,
        name,
        kind,
        icon,
        iconType,
        iconCloudFileId,
        iconCloudSha256,
        color,
        sortOrder,
        level,
        parentName,
        parentSyncId,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_ledger_categories';
  @override
  VerificationContext validateIntegrity(
      Insertable<SharedLedgerCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ledger_sync_id')) {
      context.handle(
          _ledgerSyncIdMeta,
          ledgerSyncId.isAcceptableOrUnknown(
              data['ledger_sync_id']!, _ledgerSyncIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerSyncIdMeta);
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('icon_type')) {
      context.handle(_iconTypeMeta,
          iconType.isAcceptableOrUnknown(data['icon_type']!, _iconTypeMeta));
    }
    if (data.containsKey('icon_cloud_file_id')) {
      context.handle(
          _iconCloudFileIdMeta,
          iconCloudFileId.isAcceptableOrUnknown(
              data['icon_cloud_file_id']!, _iconCloudFileIdMeta));
    }
    if (data.containsKey('icon_cloud_sha256')) {
      context.handle(
          _iconCloudSha256Meta,
          iconCloudSha256.isAcceptableOrUnknown(
              data['icon_cloud_sha256']!, _iconCloudSha256Meta));
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    }
    if (data.containsKey('parent_name')) {
      context.handle(
          _parentNameMeta,
          parentName.isAcceptableOrUnknown(
              data['parent_name']!, _parentNameMeta));
    }
    if (data.containsKey('parent_sync_id')) {
      context.handle(
          _parentSyncIdMeta,
          parentSyncId.isAcceptableOrUnknown(
              data['parent_sync_id']!, _parentSyncIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ledgerSyncId, syncId};
  @override
  SharedLedgerCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedLedgerCategory(
      ledgerSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_sync_id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon']),
      iconType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_type'])!,
      iconCloudFileId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}icon_cloud_file_id']),
      iconCloudSha256: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}icon_cloud_sha256']),
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}level'])!,
      parentName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_name']),
      parentSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_sync_id']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SharedLedgerCategoriesTable createAlias(String alias) {
    return $SharedLedgerCategoriesTable(attachedDatabase, alias);
  }
}

class SharedLedgerCategory extends DataClass
    implements Insertable<SharedLedgerCategory> {
  final String ledgerSyncId;
  final String syncId;
  final String name;
  final String kind;
  final String? icon;
  final String iconType;
  final String? iconCloudFileId;
  final String? iconCloudSha256;
  final String? color;
  final int sortOrder;
  final int level;
  final String? parentName;
  final String? parentSyncId;
  final DateTime updatedAt;
  const SharedLedgerCategory(
      {required this.ledgerSyncId,
      required this.syncId,
      required this.name,
      required this.kind,
      this.icon,
      required this.iconType,
      this.iconCloudFileId,
      this.iconCloudSha256,
      this.color,
      required this.sortOrder,
      required this.level,
      this.parentName,
      this.parentSyncId,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ledger_sync_id'] = Variable<String>(ledgerSyncId);
    map['sync_id'] = Variable<String>(syncId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['icon_type'] = Variable<String>(iconType);
    if (!nullToAbsent || iconCloudFileId != null) {
      map['icon_cloud_file_id'] = Variable<String>(iconCloudFileId);
    }
    if (!nullToAbsent || iconCloudSha256 != null) {
      map['icon_cloud_sha256'] = Variable<String>(iconCloudSha256);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['level'] = Variable<int>(level);
    if (!nullToAbsent || parentName != null) {
      map['parent_name'] = Variable<String>(parentName);
    }
    if (!nullToAbsent || parentSyncId != null) {
      map['parent_sync_id'] = Variable<String>(parentSyncId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SharedLedgerCategoriesCompanion toCompanion(bool nullToAbsent) {
    return SharedLedgerCategoriesCompanion(
      ledgerSyncId: Value(ledgerSyncId),
      syncId: Value(syncId),
      name: Value(name),
      kind: Value(kind),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      iconType: Value(iconType),
      iconCloudFileId: iconCloudFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(iconCloudFileId),
      iconCloudSha256: iconCloudSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(iconCloudSha256),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      sortOrder: Value(sortOrder),
      level: Value(level),
      parentName: parentName == null && nullToAbsent
          ? const Value.absent()
          : Value(parentName),
      parentSyncId: parentSyncId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentSyncId),
      updatedAt: Value(updatedAt),
    );
  }

  factory SharedLedgerCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedLedgerCategory(
      ledgerSyncId: serializer.fromJson<String>(json['ledgerSyncId']),
      syncId: serializer.fromJson<String>(json['syncId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      icon: serializer.fromJson<String?>(json['icon']),
      iconType: serializer.fromJson<String>(json['iconType']),
      iconCloudFileId: serializer.fromJson<String?>(json['iconCloudFileId']),
      iconCloudSha256: serializer.fromJson<String?>(json['iconCloudSha256']),
      color: serializer.fromJson<String?>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      level: serializer.fromJson<int>(json['level']),
      parentName: serializer.fromJson<String?>(json['parentName']),
      parentSyncId: serializer.fromJson<String?>(json['parentSyncId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ledgerSyncId': serializer.toJson<String>(ledgerSyncId),
      'syncId': serializer.toJson<String>(syncId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'icon': serializer.toJson<String?>(icon),
      'iconType': serializer.toJson<String>(iconType),
      'iconCloudFileId': serializer.toJson<String?>(iconCloudFileId),
      'iconCloudSha256': serializer.toJson<String?>(iconCloudSha256),
      'color': serializer.toJson<String?>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'level': serializer.toJson<int>(level),
      'parentName': serializer.toJson<String?>(parentName),
      'parentSyncId': serializer.toJson<String?>(parentSyncId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SharedLedgerCategory copyWith(
          {String? ledgerSyncId,
          String? syncId,
          String? name,
          String? kind,
          Value<String?> icon = const Value.absent(),
          String? iconType,
          Value<String?> iconCloudFileId = const Value.absent(),
          Value<String?> iconCloudSha256 = const Value.absent(),
          Value<String?> color = const Value.absent(),
          int? sortOrder,
          int? level,
          Value<String?> parentName = const Value.absent(),
          Value<String?> parentSyncId = const Value.absent(),
          DateTime? updatedAt}) =>
      SharedLedgerCategory(
        ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
        syncId: syncId ?? this.syncId,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        icon: icon.present ? icon.value : this.icon,
        iconType: iconType ?? this.iconType,
        iconCloudFileId: iconCloudFileId.present
            ? iconCloudFileId.value
            : this.iconCloudFileId,
        iconCloudSha256: iconCloudSha256.present
            ? iconCloudSha256.value
            : this.iconCloudSha256,
        color: color.present ? color.value : this.color,
        sortOrder: sortOrder ?? this.sortOrder,
        level: level ?? this.level,
        parentName: parentName.present ? parentName.value : this.parentName,
        parentSyncId:
            parentSyncId.present ? parentSyncId.value : this.parentSyncId,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SharedLedgerCategory copyWithCompanion(SharedLedgerCategoriesCompanion data) {
    return SharedLedgerCategory(
      ledgerSyncId: data.ledgerSyncId.present
          ? data.ledgerSyncId.value
          : this.ledgerSyncId,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      icon: data.icon.present ? data.icon.value : this.icon,
      iconType: data.iconType.present ? data.iconType.value : this.iconType,
      iconCloudFileId: data.iconCloudFileId.present
          ? data.iconCloudFileId.value
          : this.iconCloudFileId,
      iconCloudSha256: data.iconCloudSha256.present
          ? data.iconCloudSha256.value
          : this.iconCloudSha256,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      level: data.level.present ? data.level.value : this.level,
      parentName:
          data.parentName.present ? data.parentName.value : this.parentName,
      parentSyncId: data.parentSyncId.present
          ? data.parentSyncId.value
          : this.parentSyncId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerCategory(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('iconType: $iconType, ')
          ..write('iconCloudFileId: $iconCloudFileId, ')
          ..write('iconCloudSha256: $iconCloudSha256, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('level: $level, ')
          ..write('parentName: $parentName, ')
          ..write('parentSyncId: $parentSyncId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      ledgerSyncId,
      syncId,
      name,
      kind,
      icon,
      iconType,
      iconCloudFileId,
      iconCloudSha256,
      color,
      sortOrder,
      level,
      parentName,
      parentSyncId,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedLedgerCategory &&
          other.ledgerSyncId == this.ledgerSyncId &&
          other.syncId == this.syncId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.icon == this.icon &&
          other.iconType == this.iconType &&
          other.iconCloudFileId == this.iconCloudFileId &&
          other.iconCloudSha256 == this.iconCloudSha256 &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder &&
          other.level == this.level &&
          other.parentName == this.parentName &&
          other.parentSyncId == this.parentSyncId &&
          other.updatedAt == this.updatedAt);
}

class SharedLedgerCategoriesCompanion
    extends UpdateCompanion<SharedLedgerCategory> {
  final Value<String> ledgerSyncId;
  final Value<String> syncId;
  final Value<String> name;
  final Value<String> kind;
  final Value<String?> icon;
  final Value<String> iconType;
  final Value<String?> iconCloudFileId;
  final Value<String?> iconCloudSha256;
  final Value<String?> color;
  final Value<int> sortOrder;
  final Value<int> level;
  final Value<String?> parentName;
  final Value<String?> parentSyncId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SharedLedgerCategoriesCompanion({
    this.ledgerSyncId = const Value.absent(),
    this.syncId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.icon = const Value.absent(),
    this.iconType = const Value.absent(),
    this.iconCloudFileId = const Value.absent(),
    this.iconCloudSha256 = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.level = const Value.absent(),
    this.parentName = const Value.absent(),
    this.parentSyncId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedLedgerCategoriesCompanion.insert({
    required String ledgerSyncId,
    required String syncId,
    required String name,
    required String kind,
    this.icon = const Value.absent(),
    this.iconType = const Value.absent(),
    this.iconCloudFileId = const Value.absent(),
    this.iconCloudSha256 = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.level = const Value.absent(),
    this.parentName = const Value.absent(),
    this.parentSyncId = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : ledgerSyncId = Value(ledgerSyncId),
        syncId = Value(syncId),
        name = Value(name),
        kind = Value(kind),
        updatedAt = Value(updatedAt);
  static Insertable<SharedLedgerCategory> custom({
    Expression<String>? ledgerSyncId,
    Expression<String>? syncId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? icon,
    Expression<String>? iconType,
    Expression<String>? iconCloudFileId,
    Expression<String>? iconCloudSha256,
    Expression<String>? color,
    Expression<int>? sortOrder,
    Expression<int>? level,
    Expression<String>? parentName,
    Expression<String>? parentSyncId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ledgerSyncId != null) 'ledger_sync_id': ledgerSyncId,
      if (syncId != null) 'sync_id': syncId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (icon != null) 'icon': icon,
      if (iconType != null) 'icon_type': iconType,
      if (iconCloudFileId != null) 'icon_cloud_file_id': iconCloudFileId,
      if (iconCloudSha256 != null) 'icon_cloud_sha256': iconCloudSha256,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (level != null) 'level': level,
      if (parentName != null) 'parent_name': parentName,
      if (parentSyncId != null) 'parent_sync_id': parentSyncId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedLedgerCategoriesCompanion copyWith(
      {Value<String>? ledgerSyncId,
      Value<String>? syncId,
      Value<String>? name,
      Value<String>? kind,
      Value<String?>? icon,
      Value<String>? iconType,
      Value<String?>? iconCloudFileId,
      Value<String?>? iconCloudSha256,
      Value<String?>? color,
      Value<int>? sortOrder,
      Value<int>? level,
      Value<String?>? parentName,
      Value<String?>? parentSyncId,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SharedLedgerCategoriesCompanion(
      ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
      syncId: syncId ?? this.syncId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      icon: icon ?? this.icon,
      iconType: iconType ?? this.iconType,
      iconCloudFileId: iconCloudFileId ?? this.iconCloudFileId,
      iconCloudSha256: iconCloudSha256 ?? this.iconCloudSha256,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      level: level ?? this.level,
      parentName: parentName ?? this.parentName,
      parentSyncId: parentSyncId ?? this.parentSyncId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ledgerSyncId.present) {
      map['ledger_sync_id'] = Variable<String>(ledgerSyncId.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (iconType.present) {
      map['icon_type'] = Variable<String>(iconType.value);
    }
    if (iconCloudFileId.present) {
      map['icon_cloud_file_id'] = Variable<String>(iconCloudFileId.value);
    }
    if (iconCloudSha256.present) {
      map['icon_cloud_sha256'] = Variable<String>(iconCloudSha256.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (parentName.present) {
      map['parent_name'] = Variable<String>(parentName.value);
    }
    if (parentSyncId.present) {
      map['parent_sync_id'] = Variable<String>(parentSyncId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerCategoriesCompanion(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('iconType: $iconType, ')
          ..write('iconCloudFileId: $iconCloudFileId, ')
          ..write('iconCloudSha256: $iconCloudSha256, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('level: $level, ')
          ..write('parentName: $parentName, ')
          ..write('parentSyncId: $parentSyncId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedLedgerAccountsTable extends SharedLedgerAccounts
    with TableInfo<$SharedLedgerAccountsTable, SharedLedgerAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedLedgerAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ledgerSyncIdMeta =
      const VerificationMeta('ledgerSyncId');
  @override
  late final GeneratedColumn<String> ledgerSyncId = GeneratedColumn<String>(
      'ledger_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountTypeMeta =
      const VerificationMeta('accountType');
  @override
  late final GeneratedColumn<String> accountType = GeneratedColumn<String>(
      'account_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CNY'));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _initialBalanceMeta =
      const VerificationMeta('initialBalance');
  @override
  late final GeneratedColumn<double> initialBalance = GeneratedColumn<double>(
      'initial_balance', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _billingDayMeta =
      const VerificationMeta('billingDay');
  @override
  late final GeneratedColumn<int> billingDay = GeneratedColumn<int>(
      'billing_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _paymentDueDayMeta =
      const VerificationMeta('paymentDueDay');
  @override
  late final GeneratedColumn<int> paymentDueDay = GeneratedColumn<int>(
      'payment_due_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bank_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardLastFourMeta =
      const VerificationMeta('cardLastFour');
  @override
  late final GeneratedColumn<String> cardLastFour = GeneratedColumn<String>(
      'card_last_four', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
      'hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("hidden" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _excludeFromTotalMeta =
      const VerificationMeta('excludeFromTotal');
  @override
  late final GeneratedColumn<bool> excludeFromTotal = GeneratedColumn<bool>(
      'exclude_from_total', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("exclude_from_total" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        ledgerSyncId,
        syncId,
        name,
        accountType,
        currency,
        note,
        initialBalance,
        creditLimit,
        billingDay,
        paymentDueDay,
        bankName,
        cardLastFour,
        hidden,
        excludeFromTotal,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_ledger_accounts';
  @override
  VerificationContext validateIntegrity(
      Insertable<SharedLedgerAccount> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ledger_sync_id')) {
      context.handle(
          _ledgerSyncIdMeta,
          ledgerSyncId.isAcceptableOrUnknown(
              data['ledger_sync_id']!, _ledgerSyncIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerSyncIdMeta);
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('account_type')) {
      context.handle(
          _accountTypeMeta,
          accountType.isAcceptableOrUnknown(
              data['account_type']!, _accountTypeMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('initial_balance')) {
      context.handle(
          _initialBalanceMeta,
          initialBalance.isAcceptableOrUnknown(
              data['initial_balance']!, _initialBalanceMeta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('billing_day')) {
      context.handle(
          _billingDayMeta,
          billingDay.isAcceptableOrUnknown(
              data['billing_day']!, _billingDayMeta));
    }
    if (data.containsKey('payment_due_day')) {
      context.handle(
          _paymentDueDayMeta,
          paymentDueDay.isAcceptableOrUnknown(
              data['payment_due_day']!, _paymentDueDayMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta));
    }
    if (data.containsKey('card_last_four')) {
      context.handle(
          _cardLastFourMeta,
          cardLastFour.isAcceptableOrUnknown(
              data['card_last_four']!, _cardLastFourMeta));
    }
    if (data.containsKey('hidden')) {
      context.handle(_hiddenMeta,
          hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta));
    }
    if (data.containsKey('exclude_from_total')) {
      context.handle(
          _excludeFromTotalMeta,
          excludeFromTotal.isAcceptableOrUnknown(
              data['exclude_from_total']!, _excludeFromTotalMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ledgerSyncId, syncId};
  @override
  SharedLedgerAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedLedgerAccount(
      ledgerSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_sync_id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      accountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_type'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      initialBalance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}initial_balance']),
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit']),
      billingDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}billing_day']),
      paymentDueDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}payment_due_day']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_name']),
      cardLastFour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_last_four']),
      hidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden'])!,
      excludeFromTotal: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}exclude_from_total'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SharedLedgerAccountsTable createAlias(String alias) {
    return $SharedLedgerAccountsTable(attachedDatabase, alias);
  }
}

class SharedLedgerAccount extends DataClass
    implements Insertable<SharedLedgerAccount> {
  final String ledgerSyncId;
  final String syncId;
  final String name;
  final String accountType;
  final String currency;
  final String? note;
  final double? initialBalance;
  final double? creditLimit;
  final int? billingDay;
  final int? paymentDueDay;
  final String? bankName;
  final String? cardLastFour;
  final bool hidden;
  final bool excludeFromTotal;
  final DateTime updatedAt;
  const SharedLedgerAccount(
      {required this.ledgerSyncId,
      required this.syncId,
      required this.name,
      required this.accountType,
      required this.currency,
      this.note,
      this.initialBalance,
      this.creditLimit,
      this.billingDay,
      this.paymentDueDay,
      this.bankName,
      this.cardLastFour,
      required this.hidden,
      required this.excludeFromTotal,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ledger_sync_id'] = Variable<String>(ledgerSyncId);
    map['sync_id'] = Variable<String>(syncId);
    map['name'] = Variable<String>(name);
    map['account_type'] = Variable<String>(accountType);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || initialBalance != null) {
      map['initial_balance'] = Variable<double>(initialBalance);
    }
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<double>(creditLimit);
    }
    if (!nullToAbsent || billingDay != null) {
      map['billing_day'] = Variable<int>(billingDay);
    }
    if (!nullToAbsent || paymentDueDay != null) {
      map['payment_due_day'] = Variable<int>(paymentDueDay);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || cardLastFour != null) {
      map['card_last_four'] = Variable<String>(cardLastFour);
    }
    map['hidden'] = Variable<bool>(hidden);
    map['exclude_from_total'] = Variable<bool>(excludeFromTotal);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SharedLedgerAccountsCompanion toCompanion(bool nullToAbsent) {
    return SharedLedgerAccountsCompanion(
      ledgerSyncId: Value(ledgerSyncId),
      syncId: Value(syncId),
      name: Value(name),
      accountType: Value(accountType),
      currency: Value(currency),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      initialBalance: initialBalance == null && nullToAbsent
          ? const Value.absent()
          : Value(initialBalance),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      billingDay: billingDay == null && nullToAbsent
          ? const Value.absent()
          : Value(billingDay),
      paymentDueDay: paymentDueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentDueDay),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      cardLastFour: cardLastFour == null && nullToAbsent
          ? const Value.absent()
          : Value(cardLastFour),
      hidden: Value(hidden),
      excludeFromTotal: Value(excludeFromTotal),
      updatedAt: Value(updatedAt),
    );
  }

  factory SharedLedgerAccount.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedLedgerAccount(
      ledgerSyncId: serializer.fromJson<String>(json['ledgerSyncId']),
      syncId: serializer.fromJson<String>(json['syncId']),
      name: serializer.fromJson<String>(json['name']),
      accountType: serializer.fromJson<String>(json['accountType']),
      currency: serializer.fromJson<String>(json['currency']),
      note: serializer.fromJson<String?>(json['note']),
      initialBalance: serializer.fromJson<double?>(json['initialBalance']),
      creditLimit: serializer.fromJson<double?>(json['creditLimit']),
      billingDay: serializer.fromJson<int?>(json['billingDay']),
      paymentDueDay: serializer.fromJson<int?>(json['paymentDueDay']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      cardLastFour: serializer.fromJson<String?>(json['cardLastFour']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      excludeFromTotal: serializer.fromJson<bool>(json['excludeFromTotal']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ledgerSyncId': serializer.toJson<String>(ledgerSyncId),
      'syncId': serializer.toJson<String>(syncId),
      'name': serializer.toJson<String>(name),
      'accountType': serializer.toJson<String>(accountType),
      'currency': serializer.toJson<String>(currency),
      'note': serializer.toJson<String?>(note),
      'initialBalance': serializer.toJson<double?>(initialBalance),
      'creditLimit': serializer.toJson<double?>(creditLimit),
      'billingDay': serializer.toJson<int?>(billingDay),
      'paymentDueDay': serializer.toJson<int?>(paymentDueDay),
      'bankName': serializer.toJson<String?>(bankName),
      'cardLastFour': serializer.toJson<String?>(cardLastFour),
      'hidden': serializer.toJson<bool>(hidden),
      'excludeFromTotal': serializer.toJson<bool>(excludeFromTotal),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SharedLedgerAccount copyWith(
          {String? ledgerSyncId,
          String? syncId,
          String? name,
          String? accountType,
          String? currency,
          Value<String?> note = const Value.absent(),
          Value<double?> initialBalance = const Value.absent(),
          Value<double?> creditLimit = const Value.absent(),
          Value<int?> billingDay = const Value.absent(),
          Value<int?> paymentDueDay = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> cardLastFour = const Value.absent(),
          bool? hidden,
          bool? excludeFromTotal,
          DateTime? updatedAt}) =>
      SharedLedgerAccount(
        ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
        syncId: syncId ?? this.syncId,
        name: name ?? this.name,
        accountType: accountType ?? this.accountType,
        currency: currency ?? this.currency,
        note: note.present ? note.value : this.note,
        initialBalance:
            initialBalance.present ? initialBalance.value : this.initialBalance,
        creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
        billingDay: billingDay.present ? billingDay.value : this.billingDay,
        paymentDueDay:
            paymentDueDay.present ? paymentDueDay.value : this.paymentDueDay,
        bankName: bankName.present ? bankName.value : this.bankName,
        cardLastFour:
            cardLastFour.present ? cardLastFour.value : this.cardLastFour,
        hidden: hidden ?? this.hidden,
        excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SharedLedgerAccount copyWithCompanion(SharedLedgerAccountsCompanion data) {
    return SharedLedgerAccount(
      ledgerSyncId: data.ledgerSyncId.present
          ? data.ledgerSyncId.value
          : this.ledgerSyncId,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      name: data.name.present ? data.name.value : this.name,
      accountType:
          data.accountType.present ? data.accountType.value : this.accountType,
      currency: data.currency.present ? data.currency.value : this.currency,
      note: data.note.present ? data.note.value : this.note,
      initialBalance: data.initialBalance.present
          ? data.initialBalance.value
          : this.initialBalance,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      billingDay:
          data.billingDay.present ? data.billingDay.value : this.billingDay,
      paymentDueDay: data.paymentDueDay.present
          ? data.paymentDueDay.value
          : this.paymentDueDay,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      cardLastFour: data.cardLastFour.present
          ? data.cardLastFour.value
          : this.cardLastFour,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      excludeFromTotal: data.excludeFromTotal.present
          ? data.excludeFromTotal.value
          : this.excludeFromTotal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerAccount(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('accountType: $accountType, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('billingDay: $billingDay, ')
          ..write('paymentDueDay: $paymentDueDay, ')
          ..write('bankName: $bankName, ')
          ..write('cardLastFour: $cardLastFour, ')
          ..write('hidden: $hidden, ')
          ..write('excludeFromTotal: $excludeFromTotal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      ledgerSyncId,
      syncId,
      name,
      accountType,
      currency,
      note,
      initialBalance,
      creditLimit,
      billingDay,
      paymentDueDay,
      bankName,
      cardLastFour,
      hidden,
      excludeFromTotal,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedLedgerAccount &&
          other.ledgerSyncId == this.ledgerSyncId &&
          other.syncId == this.syncId &&
          other.name == this.name &&
          other.accountType == this.accountType &&
          other.currency == this.currency &&
          other.note == this.note &&
          other.initialBalance == this.initialBalance &&
          other.creditLimit == this.creditLimit &&
          other.billingDay == this.billingDay &&
          other.paymentDueDay == this.paymentDueDay &&
          other.bankName == this.bankName &&
          other.cardLastFour == this.cardLastFour &&
          other.hidden == this.hidden &&
          other.excludeFromTotal == this.excludeFromTotal &&
          other.updatedAt == this.updatedAt);
}

class SharedLedgerAccountsCompanion
    extends UpdateCompanion<SharedLedgerAccount> {
  final Value<String> ledgerSyncId;
  final Value<String> syncId;
  final Value<String> name;
  final Value<String> accountType;
  final Value<String> currency;
  final Value<String?> note;
  final Value<double?> initialBalance;
  final Value<double?> creditLimit;
  final Value<int?> billingDay;
  final Value<int?> paymentDueDay;
  final Value<String?> bankName;
  final Value<String?> cardLastFour;
  final Value<bool> hidden;
  final Value<bool> excludeFromTotal;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SharedLedgerAccountsCompanion({
    this.ledgerSyncId = const Value.absent(),
    this.syncId = const Value.absent(),
    this.name = const Value.absent(),
    this.accountType = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.billingDay = const Value.absent(),
    this.paymentDueDay = const Value.absent(),
    this.bankName = const Value.absent(),
    this.cardLastFour = const Value.absent(),
    this.hidden = const Value.absent(),
    this.excludeFromTotal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedLedgerAccountsCompanion.insert({
    required String ledgerSyncId,
    required String syncId,
    required String name,
    this.accountType = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.billingDay = const Value.absent(),
    this.paymentDueDay = const Value.absent(),
    this.bankName = const Value.absent(),
    this.cardLastFour = const Value.absent(),
    this.hidden = const Value.absent(),
    this.excludeFromTotal = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : ledgerSyncId = Value(ledgerSyncId),
        syncId = Value(syncId),
        name = Value(name),
        updatedAt = Value(updatedAt);
  static Insertable<SharedLedgerAccount> custom({
    Expression<String>? ledgerSyncId,
    Expression<String>? syncId,
    Expression<String>? name,
    Expression<String>? accountType,
    Expression<String>? currency,
    Expression<String>? note,
    Expression<double>? initialBalance,
    Expression<double>? creditLimit,
    Expression<int>? billingDay,
    Expression<int>? paymentDueDay,
    Expression<String>? bankName,
    Expression<String>? cardLastFour,
    Expression<bool>? hidden,
    Expression<bool>? excludeFromTotal,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ledgerSyncId != null) 'ledger_sync_id': ledgerSyncId,
      if (syncId != null) 'sync_id': syncId,
      if (name != null) 'name': name,
      if (accountType != null) 'account_type': accountType,
      if (currency != null) 'currency': currency,
      if (note != null) 'note': note,
      if (initialBalance != null) 'initial_balance': initialBalance,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (billingDay != null) 'billing_day': billingDay,
      if (paymentDueDay != null) 'payment_due_day': paymentDueDay,
      if (bankName != null) 'bank_name': bankName,
      if (cardLastFour != null) 'card_last_four': cardLastFour,
      if (hidden != null) 'hidden': hidden,
      if (excludeFromTotal != null) 'exclude_from_total': excludeFromTotal,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedLedgerAccountsCompanion copyWith(
      {Value<String>? ledgerSyncId,
      Value<String>? syncId,
      Value<String>? name,
      Value<String>? accountType,
      Value<String>? currency,
      Value<String?>? note,
      Value<double?>? initialBalance,
      Value<double?>? creditLimit,
      Value<int?>? billingDay,
      Value<int?>? paymentDueDay,
      Value<String?>? bankName,
      Value<String?>? cardLastFour,
      Value<bool>? hidden,
      Value<bool>? excludeFromTotal,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SharedLedgerAccountsCompanion(
      ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
      syncId: syncId ?? this.syncId,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      initialBalance: initialBalance ?? this.initialBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      billingDay: billingDay ?? this.billingDay,
      paymentDueDay: paymentDueDay ?? this.paymentDueDay,
      bankName: bankName ?? this.bankName,
      cardLastFour: cardLastFour ?? this.cardLastFour,
      hidden: hidden ?? this.hidden,
      excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ledgerSyncId.present) {
      map['ledger_sync_id'] = Variable<String>(ledgerSyncId.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (accountType.present) {
      map['account_type'] = Variable<String>(accountType.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (initialBalance.present) {
      map['initial_balance'] = Variable<double>(initialBalance.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (billingDay.present) {
      map['billing_day'] = Variable<int>(billingDay.value);
    }
    if (paymentDueDay.present) {
      map['payment_due_day'] = Variable<int>(paymentDueDay.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (cardLastFour.present) {
      map['card_last_four'] = Variable<String>(cardLastFour.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (excludeFromTotal.present) {
      map['exclude_from_total'] = Variable<bool>(excludeFromTotal.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerAccountsCompanion(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('accountType: $accountType, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('billingDay: $billingDay, ')
          ..write('paymentDueDay: $paymentDueDay, ')
          ..write('bankName: $bankName, ')
          ..write('cardLastFour: $cardLastFour, ')
          ..write('hidden: $hidden, ')
          ..write('excludeFromTotal: $excludeFromTotal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedLedgerTagsTable extends SharedLedgerTags
    with TableInfo<$SharedLedgerTagsTable, SharedLedgerTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedLedgerTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ledgerSyncIdMeta =
      const VerificationMeta('ledgerSyncId');
  @override
  late final GeneratedColumn<String> ledgerSyncId = GeneratedColumn<String>(
      'ledger_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [ledgerSyncId, syncId, name, color, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_ledger_tags';
  @override
  VerificationContext validateIntegrity(Insertable<SharedLedgerTag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ledger_sync_id')) {
      context.handle(
          _ledgerSyncIdMeta,
          ledgerSyncId.isAcceptableOrUnknown(
              data['ledger_sync_id']!, _ledgerSyncIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerSyncIdMeta);
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ledgerSyncId, syncId};
  @override
  SharedLedgerTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedLedgerTag(
      ledgerSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_sync_id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SharedLedgerTagsTable createAlias(String alias) {
    return $SharedLedgerTagsTable(attachedDatabase, alias);
  }
}

class SharedLedgerTag extends DataClass implements Insertable<SharedLedgerTag> {
  final String ledgerSyncId;
  final String syncId;
  final String name;
  final String? color;
  final DateTime updatedAt;
  const SharedLedgerTag(
      {required this.ledgerSyncId,
      required this.syncId,
      required this.name,
      this.color,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ledger_sync_id'] = Variable<String>(ledgerSyncId);
    map['sync_id'] = Variable<String>(syncId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SharedLedgerTagsCompanion toCompanion(bool nullToAbsent) {
    return SharedLedgerTagsCompanion(
      ledgerSyncId: Value(ledgerSyncId),
      syncId: Value(syncId),
      name: Value(name),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      updatedAt: Value(updatedAt),
    );
  }

  factory SharedLedgerTag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedLedgerTag(
      ledgerSyncId: serializer.fromJson<String>(json['ledgerSyncId']),
      syncId: serializer.fromJson<String>(json['syncId']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ledgerSyncId': serializer.toJson<String>(ledgerSyncId),
      'syncId': serializer.toJson<String>(syncId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SharedLedgerTag copyWith(
          {String? ledgerSyncId,
          String? syncId,
          String? name,
          Value<String?> color = const Value.absent(),
          DateTime? updatedAt}) =>
      SharedLedgerTag(
        ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
        syncId: syncId ?? this.syncId,
        name: name ?? this.name,
        color: color.present ? color.value : this.color,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SharedLedgerTag copyWithCompanion(SharedLedgerTagsCompanion data) {
    return SharedLedgerTag(
      ledgerSyncId: data.ledgerSyncId.present
          ? data.ledgerSyncId.value
          : this.ledgerSyncId,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerTag(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ledgerSyncId, syncId, name, color, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedLedgerTag &&
          other.ledgerSyncId == this.ledgerSyncId &&
          other.syncId == this.syncId &&
          other.name == this.name &&
          other.color == this.color &&
          other.updatedAt == this.updatedAt);
}

class SharedLedgerTagsCompanion extends UpdateCompanion<SharedLedgerTag> {
  final Value<String> ledgerSyncId;
  final Value<String> syncId;
  final Value<String> name;
  final Value<String?> color;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SharedLedgerTagsCompanion({
    this.ledgerSyncId = const Value.absent(),
    this.syncId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedLedgerTagsCompanion.insert({
    required String ledgerSyncId,
    required String syncId,
    required String name,
    this.color = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : ledgerSyncId = Value(ledgerSyncId),
        syncId = Value(syncId),
        name = Value(name),
        updatedAt = Value(updatedAt);
  static Insertable<SharedLedgerTag> custom({
    Expression<String>? ledgerSyncId,
    Expression<String>? syncId,
    Expression<String>? name,
    Expression<String>? color,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ledgerSyncId != null) 'ledger_sync_id': ledgerSyncId,
      if (syncId != null) 'sync_id': syncId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedLedgerTagsCompanion copyWith(
      {Value<String>? ledgerSyncId,
      Value<String>? syncId,
      Value<String>? name,
      Value<String?>? color,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SharedLedgerTagsCompanion(
      ledgerSyncId: ledgerSyncId ?? this.ledgerSyncId,
      syncId: syncId ?? this.syncId,
      name: name ?? this.name,
      color: color ?? this.color,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ledgerSyncId.present) {
      map['ledger_sync_id'] = Variable<String>(ledgerSyncId.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerTagsCompanion(')
          ..write('ledgerSyncId: $ledgerSyncId, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionTagOverridesTable extends TransactionTagOverrides
    with TableInfo<$TransactionTagOverridesTable, TransactionTagOverride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionTagOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionSyncIdMeta =
      const VerificationMeta('transactionSyncId');
  @override
  late final GeneratedColumn<String> transactionSyncId =
      GeneratedColumn<String>('transaction_sync_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tagSyncIdMeta =
      const VerificationMeta('tagSyncId');
  @override
  late final GeneratedColumn<String> tagSyncId = GeneratedColumn<String>(
      'tag_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [transactionSyncId, tagSyncId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_tag_overrides';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionTagOverride> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_sync_id')) {
      context.handle(
          _transactionSyncIdMeta,
          transactionSyncId.isAcceptableOrUnknown(
              data['transaction_sync_id']!, _transactionSyncIdMeta));
    } else if (isInserting) {
      context.missing(_transactionSyncIdMeta);
    }
    if (data.containsKey('tag_sync_id')) {
      context.handle(
          _tagSyncIdMeta,
          tagSyncId.isAcceptableOrUnknown(
              data['tag_sync_id']!, _tagSyncIdMeta));
    } else if (isInserting) {
      context.missing(_tagSyncIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionSyncId, tagSyncId};
  @override
  TransactionTagOverride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionTagOverride(
      transactionSyncId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transaction_sync_id'])!,
      tagSyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag_sync_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TransactionTagOverridesTable createAlias(String alias) {
    return $TransactionTagOverridesTable(attachedDatabase, alias);
  }
}

class TransactionTagOverride extends DataClass
    implements Insertable<TransactionTagOverride> {
  final String transactionSyncId;
  final String tagSyncId;
  final DateTime createdAt;
  const TransactionTagOverride(
      {required this.transactionSyncId,
      required this.tagSyncId,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_sync_id'] = Variable<String>(transactionSyncId);
    map['tag_sync_id'] = Variable<String>(tagSyncId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionTagOverridesCompanion toCompanion(bool nullToAbsent) {
    return TransactionTagOverridesCompanion(
      transactionSyncId: Value(transactionSyncId),
      tagSyncId: Value(tagSyncId),
      createdAt: Value(createdAt),
    );
  }

  factory TransactionTagOverride.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionTagOverride(
      transactionSyncId: serializer.fromJson<String>(json['transactionSyncId']),
      tagSyncId: serializer.fromJson<String>(json['tagSyncId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionSyncId': serializer.toJson<String>(transactionSyncId),
      'tagSyncId': serializer.toJson<String>(tagSyncId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TransactionTagOverride copyWith(
          {String? transactionSyncId,
          String? tagSyncId,
          DateTime? createdAt}) =>
      TransactionTagOverride(
        transactionSyncId: transactionSyncId ?? this.transactionSyncId,
        tagSyncId: tagSyncId ?? this.tagSyncId,
        createdAt: createdAt ?? this.createdAt,
      );
  TransactionTagOverride copyWithCompanion(
      TransactionTagOverridesCompanion data) {
    return TransactionTagOverride(
      transactionSyncId: data.transactionSyncId.present
          ? data.transactionSyncId.value
          : this.transactionSyncId,
      tagSyncId: data.tagSyncId.present ? data.tagSyncId.value : this.tagSyncId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionTagOverride(')
          ..write('transactionSyncId: $transactionSyncId, ')
          ..write('tagSyncId: $tagSyncId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionSyncId, tagSyncId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionTagOverride &&
          other.transactionSyncId == this.transactionSyncId &&
          other.tagSyncId == this.tagSyncId &&
          other.createdAt == this.createdAt);
}

class TransactionTagOverridesCompanion
    extends UpdateCompanion<TransactionTagOverride> {
  final Value<String> transactionSyncId;
  final Value<String> tagSyncId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TransactionTagOverridesCompanion({
    this.transactionSyncId = const Value.absent(),
    this.tagSyncId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionTagOverridesCompanion.insert({
    required String transactionSyncId,
    required String tagSyncId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : transactionSyncId = Value(transactionSyncId),
        tagSyncId = Value(tagSyncId),
        createdAt = Value(createdAt);
  static Insertable<TransactionTagOverride> custom({
    Expression<String>? transactionSyncId,
    Expression<String>? tagSyncId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionSyncId != null) 'transaction_sync_id': transactionSyncId,
      if (tagSyncId != null) 'tag_sync_id': tagSyncId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionTagOverridesCompanion copyWith(
      {Value<String>? transactionSyncId,
      Value<String>? tagSyncId,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return TransactionTagOverridesCompanion(
      transactionSyncId: transactionSyncId ?? this.transactionSyncId,
      tagSyncId: tagSyncId ?? this.tagSyncId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionSyncId.present) {
      map['transaction_sync_id'] = Variable<String>(transactionSyncId.value);
    }
    if (tagSyncId.present) {
      map['tag_sync_id'] = Variable<String>(tagSyncId.value);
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
    return (StringBuffer('TransactionTagOverridesCompanion(')
          ..write('transactionSyncId: $transactionSyncId, ')
          ..write('tagSyncId: $tagSyncId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncPullErrorsTable extends SyncPullErrors
    with TableInfo<$SyncPullErrorsTable, SyncPullError> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncPullErrorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _changeIdMeta =
      const VerificationMeta('changeId');
  @override
  late final GeneratedColumn<int> changeId = GeneratedColumn<int>(
      'change_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _ledgerExternalIdMeta =
      const VerificationMeta('ledgerExternalId');
  @override
  late final GeneratedColumn<String> ledgerExternalId = GeneratedColumn<String>(
      'ledger_external_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entitySyncIdMeta =
      const VerificationMeta('entitySyncId');
  @override
  late final GeneratedColumn<String> entitySyncId = GeneratedColumn<String>(
      'entity_sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rawChangeJsonMeta =
      const VerificationMeta('rawChangeJson');
  @override
  late final GeneratedColumn<String> rawChangeJson = GeneratedColumn<String>(
      'raw_change_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _errorClassMeta =
      const VerificationMeta('errorClass');
  @override
  late final GeneratedColumn<String> errorClass = GeneratedColumn<String>(
      'error_class', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stackTraceMeta =
      const VerificationMeta('stackTrace');
  @override
  late final GeneratedColumn<String> stackTrace = GeneratedColumn<String>(
      'stack_trace', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _firstSeenAtMeta =
      const VerificationMeta('firstSeenAt');
  @override
  late final GeneratedColumn<DateTime> firstSeenAt = GeneratedColumn<DateTime>(
      'first_seen_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>('last_attempt_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _attemptCountMeta =
      const VerificationMeta('attemptCount');
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
      'attempt_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _userActionMeta =
      const VerificationMeta('userAction');
  @override
  late final GeneratedColumn<String> userAction = GeneratedColumn<String>(
      'user_action', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _resolvedAtMeta =
      const VerificationMeta('resolvedAt');
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
      'resolved_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        changeId,
        ledgerExternalId,
        entityType,
        entitySyncId,
        action,
        rawChangeJson,
        errorClass,
        errorMessage,
        stackTrace,
        firstSeenAt,
        lastAttemptAt,
        attemptCount,
        userAction,
        resolvedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_pull_errors';
  @override
  VerificationContext validateIntegrity(Insertable<SyncPullError> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('change_id')) {
      context.handle(_changeIdMeta,
          changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta));
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('ledger_external_id')) {
      context.handle(
          _ledgerExternalIdMeta,
          ledgerExternalId.isAcceptableOrUnknown(
              data['ledger_external_id']!, _ledgerExternalIdMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_sync_id')) {
      context.handle(
          _entitySyncIdMeta,
          entitySyncId.isAcceptableOrUnknown(
              data['entity_sync_id']!, _entitySyncIdMeta));
    } else if (isInserting) {
      context.missing(_entitySyncIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('raw_change_json')) {
      context.handle(
          _rawChangeJsonMeta,
          rawChangeJson.isAcceptableOrUnknown(
              data['raw_change_json']!, _rawChangeJsonMeta));
    } else if (isInserting) {
      context.missing(_rawChangeJsonMeta);
    }
    if (data.containsKey('error_class')) {
      context.handle(
          _errorClassMeta,
          errorClass.isAcceptableOrUnknown(
              data['error_class']!, _errorClassMeta));
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('stack_trace')) {
      context.handle(
          _stackTraceMeta,
          stackTrace.isAcceptableOrUnknown(
              data['stack_trace']!, _stackTraceMeta));
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
          _firstSeenAtMeta,
          firstSeenAt.isAcceptableOrUnknown(
              data['first_seen_at']!, _firstSeenAtMeta));
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    } else if (isInserting) {
      context.missing(_lastAttemptAtMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
          _attemptCountMeta,
          attemptCount.isAcceptableOrUnknown(
              data['attempt_count']!, _attemptCountMeta));
    }
    if (data.containsKey('user_action')) {
      context.handle(
          _userActionMeta,
          userAction.isAcceptableOrUnknown(
              data['user_action']!, _userActionMeta));
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
          _resolvedAtMeta,
          resolvedAt.isAcceptableOrUnknown(
              data['resolved_at']!, _resolvedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncPullError map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPullError(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      changeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}change_id'])!,
      ledgerExternalId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}ledger_external_id']),
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entitySyncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_sync_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      rawChangeJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}raw_change_json'])!,
      errorClass: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_class']),
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      stackTrace: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stack_trace']),
      firstSeenAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}first_seen_at'])!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_at'])!,
      attemptCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempt_count'])!,
      userAction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_action']),
      resolvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}resolved_at']),
    );
  }

  @override
  $SyncPullErrorsTable createAlias(String alias) {
    return $SyncPullErrorsTable(attachedDatabase, alias);
  }
}

class SyncPullError extends DataClass implements Insertable<SyncPullError> {
  final int id;
  final int changeId;
  final String? ledgerExternalId;
  final String entityType;
  final String entitySyncId;
  final String action;
  final String rawChangeJson;
  final String? errorClass;
  final String? errorMessage;
  final String? stackTrace;
  final DateTime firstSeenAt;
  final DateTime lastAttemptAt;
  final int attemptCount;
  final String? userAction;
  final DateTime? resolvedAt;
  const SyncPullError(
      {required this.id,
      required this.changeId,
      this.ledgerExternalId,
      required this.entityType,
      required this.entitySyncId,
      required this.action,
      required this.rawChangeJson,
      this.errorClass,
      this.errorMessage,
      this.stackTrace,
      required this.firstSeenAt,
      required this.lastAttemptAt,
      required this.attemptCount,
      this.userAction,
      this.resolvedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['change_id'] = Variable<int>(changeId);
    if (!nullToAbsent || ledgerExternalId != null) {
      map['ledger_external_id'] = Variable<String>(ledgerExternalId);
    }
    map['entity_type'] = Variable<String>(entityType);
    map['entity_sync_id'] = Variable<String>(entitySyncId);
    map['action'] = Variable<String>(action);
    map['raw_change_json'] = Variable<String>(rawChangeJson);
    if (!nullToAbsent || errorClass != null) {
      map['error_class'] = Variable<String>(errorClass);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || stackTrace != null) {
      map['stack_trace'] = Variable<String>(stackTrace);
    }
    map['first_seen_at'] = Variable<DateTime>(firstSeenAt);
    map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || userAction != null) {
      map['user_action'] = Variable<String>(userAction);
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  SyncPullErrorsCompanion toCompanion(bool nullToAbsent) {
    return SyncPullErrorsCompanion(
      id: Value(id),
      changeId: Value(changeId),
      ledgerExternalId: ledgerExternalId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerExternalId),
      entityType: Value(entityType),
      entitySyncId: Value(entitySyncId),
      action: Value(action),
      rawChangeJson: Value(rawChangeJson),
      errorClass: errorClass == null && nullToAbsent
          ? const Value.absent()
          : Value(errorClass),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      stackTrace: stackTrace == null && nullToAbsent
          ? const Value.absent()
          : Value(stackTrace),
      firstSeenAt: Value(firstSeenAt),
      lastAttemptAt: Value(lastAttemptAt),
      attemptCount: Value(attemptCount),
      userAction: userAction == null && nullToAbsent
          ? const Value.absent()
          : Value(userAction),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory SyncPullError.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPullError(
      id: serializer.fromJson<int>(json['id']),
      changeId: serializer.fromJson<int>(json['changeId']),
      ledgerExternalId: serializer.fromJson<String?>(json['ledgerExternalId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entitySyncId: serializer.fromJson<String>(json['entitySyncId']),
      action: serializer.fromJson<String>(json['action']),
      rawChangeJson: serializer.fromJson<String>(json['rawChangeJson']),
      errorClass: serializer.fromJson<String?>(json['errorClass']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      stackTrace: serializer.fromJson<String?>(json['stackTrace']),
      firstSeenAt: serializer.fromJson<DateTime>(json['firstSeenAt']),
      lastAttemptAt: serializer.fromJson<DateTime>(json['lastAttemptAt']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      userAction: serializer.fromJson<String?>(json['userAction']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'changeId': serializer.toJson<int>(changeId),
      'ledgerExternalId': serializer.toJson<String?>(ledgerExternalId),
      'entityType': serializer.toJson<String>(entityType),
      'entitySyncId': serializer.toJson<String>(entitySyncId),
      'action': serializer.toJson<String>(action),
      'rawChangeJson': serializer.toJson<String>(rawChangeJson),
      'errorClass': serializer.toJson<String?>(errorClass),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'stackTrace': serializer.toJson<String?>(stackTrace),
      'firstSeenAt': serializer.toJson<DateTime>(firstSeenAt),
      'lastAttemptAt': serializer.toJson<DateTime>(lastAttemptAt),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'userAction': serializer.toJson<String?>(userAction),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  SyncPullError copyWith(
          {int? id,
          int? changeId,
          Value<String?> ledgerExternalId = const Value.absent(),
          String? entityType,
          String? entitySyncId,
          String? action,
          String? rawChangeJson,
          Value<String?> errorClass = const Value.absent(),
          Value<String?> errorMessage = const Value.absent(),
          Value<String?> stackTrace = const Value.absent(),
          DateTime? firstSeenAt,
          DateTime? lastAttemptAt,
          int? attemptCount,
          Value<String?> userAction = const Value.absent(),
          Value<DateTime?> resolvedAt = const Value.absent()}) =>
      SyncPullError(
        id: id ?? this.id,
        changeId: changeId ?? this.changeId,
        ledgerExternalId: ledgerExternalId.present
            ? ledgerExternalId.value
            : this.ledgerExternalId,
        entityType: entityType ?? this.entityType,
        entitySyncId: entitySyncId ?? this.entitySyncId,
        action: action ?? this.action,
        rawChangeJson: rawChangeJson ?? this.rawChangeJson,
        errorClass: errorClass.present ? errorClass.value : this.errorClass,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        stackTrace: stackTrace.present ? stackTrace.value : this.stackTrace,
        firstSeenAt: firstSeenAt ?? this.firstSeenAt,
        lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
        attemptCount: attemptCount ?? this.attemptCount,
        userAction: userAction.present ? userAction.value : this.userAction,
        resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
      );
  SyncPullError copyWithCompanion(SyncPullErrorsCompanion data) {
    return SyncPullError(
      id: data.id.present ? data.id.value : this.id,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      ledgerExternalId: data.ledgerExternalId.present
          ? data.ledgerExternalId.value
          : this.ledgerExternalId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entitySyncId: data.entitySyncId.present
          ? data.entitySyncId.value
          : this.entitySyncId,
      action: data.action.present ? data.action.value : this.action,
      rawChangeJson: data.rawChangeJson.present
          ? data.rawChangeJson.value
          : this.rawChangeJson,
      errorClass:
          data.errorClass.present ? data.errorClass.value : this.errorClass,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      stackTrace:
          data.stackTrace.present ? data.stackTrace.value : this.stackTrace,
      firstSeenAt:
          data.firstSeenAt.present ? data.firstSeenAt.value : this.firstSeenAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      userAction:
          data.userAction.present ? data.userAction.value : this.userAction,
      resolvedAt:
          data.resolvedAt.present ? data.resolvedAt.value : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncPullError(')
          ..write('id: $id, ')
          ..write('changeId: $changeId, ')
          ..write('ledgerExternalId: $ledgerExternalId, ')
          ..write('entityType: $entityType, ')
          ..write('entitySyncId: $entitySyncId, ')
          ..write('action: $action, ')
          ..write('rawChangeJson: $rawChangeJson, ')
          ..write('errorClass: $errorClass, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('stackTrace: $stackTrace, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('userAction: $userAction, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      changeId,
      ledgerExternalId,
      entityType,
      entitySyncId,
      action,
      rawChangeJson,
      errorClass,
      errorMessage,
      stackTrace,
      firstSeenAt,
      lastAttemptAt,
      attemptCount,
      userAction,
      resolvedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncPullError &&
          other.id == this.id &&
          other.changeId == this.changeId &&
          other.ledgerExternalId == this.ledgerExternalId &&
          other.entityType == this.entityType &&
          other.entitySyncId == this.entitySyncId &&
          other.action == this.action &&
          other.rawChangeJson == this.rawChangeJson &&
          other.errorClass == this.errorClass &&
          other.errorMessage == this.errorMessage &&
          other.stackTrace == this.stackTrace &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.attemptCount == this.attemptCount &&
          other.userAction == this.userAction &&
          other.resolvedAt == this.resolvedAt);
}

class SyncPullErrorsCompanion extends UpdateCompanion<SyncPullError> {
  final Value<int> id;
  final Value<int> changeId;
  final Value<String?> ledgerExternalId;
  final Value<String> entityType;
  final Value<String> entitySyncId;
  final Value<String> action;
  final Value<String> rawChangeJson;
  final Value<String?> errorClass;
  final Value<String?> errorMessage;
  final Value<String?> stackTrace;
  final Value<DateTime> firstSeenAt;
  final Value<DateTime> lastAttemptAt;
  final Value<int> attemptCount;
  final Value<String?> userAction;
  final Value<DateTime?> resolvedAt;
  const SyncPullErrorsCompanion({
    this.id = const Value.absent(),
    this.changeId = const Value.absent(),
    this.ledgerExternalId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entitySyncId = const Value.absent(),
    this.action = const Value.absent(),
    this.rawChangeJson = const Value.absent(),
    this.errorClass = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.stackTrace = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.userAction = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  });
  SyncPullErrorsCompanion.insert({
    this.id = const Value.absent(),
    required int changeId,
    this.ledgerExternalId = const Value.absent(),
    required String entityType,
    required String entitySyncId,
    required String action,
    required String rawChangeJson,
    this.errorClass = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.stackTrace = const Value.absent(),
    required DateTime firstSeenAt,
    required DateTime lastAttemptAt,
    this.attemptCount = const Value.absent(),
    this.userAction = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  })  : changeId = Value(changeId),
        entityType = Value(entityType),
        entitySyncId = Value(entitySyncId),
        action = Value(action),
        rawChangeJson = Value(rawChangeJson),
        firstSeenAt = Value(firstSeenAt),
        lastAttemptAt = Value(lastAttemptAt);
  static Insertable<SyncPullError> custom({
    Expression<int>? id,
    Expression<int>? changeId,
    Expression<String>? ledgerExternalId,
    Expression<String>? entityType,
    Expression<String>? entitySyncId,
    Expression<String>? action,
    Expression<String>? rawChangeJson,
    Expression<String>? errorClass,
    Expression<String>? errorMessage,
    Expression<String>? stackTrace,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<int>? attemptCount,
    Expression<String>? userAction,
    Expression<DateTime>? resolvedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (changeId != null) 'change_id': changeId,
      if (ledgerExternalId != null) 'ledger_external_id': ledgerExternalId,
      if (entityType != null) 'entity_type': entityType,
      if (entitySyncId != null) 'entity_sync_id': entitySyncId,
      if (action != null) 'action': action,
      if (rawChangeJson != null) 'raw_change_json': rawChangeJson,
      if (errorClass != null) 'error_class': errorClass,
      if (errorMessage != null) 'error_message': errorMessage,
      if (stackTrace != null) 'stack_trace': stackTrace,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (userAction != null) 'user_action': userAction,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
    });
  }

  SyncPullErrorsCompanion copyWith(
      {Value<int>? id,
      Value<int>? changeId,
      Value<String?>? ledgerExternalId,
      Value<String>? entityType,
      Value<String>? entitySyncId,
      Value<String>? action,
      Value<String>? rawChangeJson,
      Value<String?>? errorClass,
      Value<String?>? errorMessage,
      Value<String?>? stackTrace,
      Value<DateTime>? firstSeenAt,
      Value<DateTime>? lastAttemptAt,
      Value<int>? attemptCount,
      Value<String?>? userAction,
      Value<DateTime?>? resolvedAt}) {
    return SyncPullErrorsCompanion(
      id: id ?? this.id,
      changeId: changeId ?? this.changeId,
      ledgerExternalId: ledgerExternalId ?? this.ledgerExternalId,
      entityType: entityType ?? this.entityType,
      entitySyncId: entitySyncId ?? this.entitySyncId,
      action: action ?? this.action,
      rawChangeJson: rawChangeJson ?? this.rawChangeJson,
      errorClass: errorClass ?? this.errorClass,
      errorMessage: errorMessage ?? this.errorMessage,
      stackTrace: stackTrace ?? this.stackTrace,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      attemptCount: attemptCount ?? this.attemptCount,
      userAction: userAction ?? this.userAction,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<int>(changeId.value);
    }
    if (ledgerExternalId.present) {
      map['ledger_external_id'] = Variable<String>(ledgerExternalId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entitySyncId.present) {
      map['entity_sync_id'] = Variable<String>(entitySyncId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (rawChangeJson.present) {
      map['raw_change_json'] = Variable<String>(rawChangeJson.value);
    }
    if (errorClass.present) {
      map['error_class'] = Variable<String>(errorClass.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (stackTrace.present) {
      map['stack_trace'] = Variable<String>(stackTrace.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (userAction.present) {
      map['user_action'] = Variable<String>(userAction.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPullErrorsCompanion(')
          ..write('id: $id, ')
          ..write('changeId: $changeId, ')
          ..write('ledgerExternalId: $ledgerExternalId, ')
          ..write('entityType: $entityType, ')
          ..write('entitySyncId: $entitySyncId, ')
          ..write('action: $action, ')
          ..write('rawChangeJson: $rawChangeJson, ')
          ..write('errorClass: $errorClass, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('stackTrace: $stackTrace, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('userAction: $userAction, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }
}

class $PendingTransactionMovesTable extends PendingTransactionMoves
    with TableInfo<$PendingTransactionMovesTable, PendingTransactionMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingTransactionMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
      'scope', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [operationId, scope, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_transaction_moves';
  @override
  VerificationContext validateIntegrity(
      Insertable<PendingTransactionMove> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
          _scopeMeta, scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta));
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  PendingTransactionMove map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingTransactionMove(
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      scope: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scope'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
    );
  }

  @override
  $PendingTransactionMovesTable createAlias(String alias) {
    return $PendingTransactionMovesTable(attachedDatabase, alias);
  }
}

class PendingTransactionMove extends DataClass
    implements Insertable<PendingTransactionMove> {
  final String operationId;
  final String scope;
  final String payload;
  const PendingTransactionMove(
      {required this.operationId, required this.scope, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['scope'] = Variable<String>(scope);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  PendingTransactionMovesCompanion toCompanion(bool nullToAbsent) {
    return PendingTransactionMovesCompanion(
      operationId: Value(operationId),
      scope: Value(scope),
      payload: Value(payload),
    );
  }

  factory PendingTransactionMove.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingTransactionMove(
      operationId: serializer.fromJson<String>(json['operationId']),
      scope: serializer.fromJson<String>(json['scope']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'scope': serializer.toJson<String>(scope),
      'payload': serializer.toJson<String>(payload),
    };
  }

  PendingTransactionMove copyWith(
          {String? operationId, String? scope, String? payload}) =>
      PendingTransactionMove(
        operationId: operationId ?? this.operationId,
        scope: scope ?? this.scope,
        payload: payload ?? this.payload,
      );
  PendingTransactionMove copyWithCompanion(
      PendingTransactionMovesCompanion data) {
    return PendingTransactionMove(
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      scope: data.scope.present ? data.scope.value : this.scope,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingTransactionMove(')
          ..write('operationId: $operationId, ')
          ..write('scope: $scope, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, scope, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingTransactionMove &&
          other.operationId == this.operationId &&
          other.scope == this.scope &&
          other.payload == this.payload);
}

class PendingTransactionMovesCompanion
    extends UpdateCompanion<PendingTransactionMove> {
  final Value<String> operationId;
  final Value<String> scope;
  final Value<String> payload;
  final Value<int> rowid;
  const PendingTransactionMovesCompanion({
    this.operationId = const Value.absent(),
    this.scope = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingTransactionMovesCompanion.insert({
    required String operationId,
    required String scope,
    required String payload,
    this.rowid = const Value.absent(),
  })  : operationId = Value(operationId),
        scope = Value(scope),
        payload = Value(payload);
  static Insertable<PendingTransactionMove> custom({
    Expression<String>? operationId,
    Expression<String>? scope,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (scope != null) 'scope': scope,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingTransactionMovesCompanion copyWith(
      {Value<String>? operationId,
      Value<String>? scope,
      Value<String>? payload,
      Value<int>? rowid}) {
    return PendingTransactionMovesCompanion(
      operationId: operationId ?? this.operationId,
      scope: scope ?? this.scope,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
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
    return (StringBuffer('PendingTransactionMovesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('scope: $scope, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRatesTable extends ExchangeRates
    with TableInfo<$ExchangeRatesTable, ExchangeRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quoteCurrencyMeta =
      const VerificationMeta('quoteCurrency');
  @override
  late final GeneratedColumn<String> quoteCurrency = GeneratedColumn<String>(
      'quote_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateDateMeta =
      const VerificationMeta('rateDate');
  @override
  late final GeneratedColumn<String> rateDate = GeneratedColumn<String>(
      'rate_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<String> rate = GeneratedColumn<String>(
      'rate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [baseCurrency, quoteCurrency, rateDate, rate, source, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rates';
  @override
  VerificationContext validateIntegrity(Insertable<ExchangeRate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    } else if (isInserting) {
      context.missing(_baseCurrencyMeta);
    }
    if (data.containsKey('quote_currency')) {
      context.handle(
          _quoteCurrencyMeta,
          quoteCurrency.isAcceptableOrUnknown(
              data['quote_currency']!, _quoteCurrencyMeta));
    } else if (isInserting) {
      context.missing(_quoteCurrencyMeta);
    }
    if (data.containsKey('rate_date')) {
      context.handle(_rateDateMeta,
          rateDate.isAcceptableOrUnknown(data['rate_date']!, _rateDateMeta));
    } else if (isInserting) {
      context.missing(_rateDateMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey =>
      {baseCurrency, quoteCurrency, rateDate};
  @override
  ExchangeRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRate(
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      quoteCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quote_currency'])!,
      rateDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rate_date'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rate'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $ExchangeRatesTable createAlias(String alias) {
    return $ExchangeRatesTable(attachedDatabase, alias);
  }
}

class ExchangeRate extends DataClass implements Insertable<ExchangeRate> {
  final String baseCurrency;
  final String quoteCurrency;
  final String rateDate;
  final String rate;
  final String source;
  final DateTime fetchedAt;
  const ExchangeRate(
      {required this.baseCurrency,
      required this.quoteCurrency,
      required this.rateDate,
      required this.rate,
      required this.source,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base_currency'] = Variable<String>(baseCurrency);
    map['quote_currency'] = Variable<String>(quoteCurrency);
    map['rate_date'] = Variable<String>(rateDate);
    map['rate'] = Variable<String>(rate);
    map['source'] = Variable<String>(source);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ExchangeRatesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRatesCompanion(
      baseCurrency: Value(baseCurrency),
      quoteCurrency: Value(quoteCurrency),
      rateDate: Value(rateDate),
      rate: Value(rate),
      source: Value(source),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ExchangeRate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRate(
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      quoteCurrency: serializer.fromJson<String>(json['quoteCurrency']),
      rateDate: serializer.fromJson<String>(json['rateDate']),
      rate: serializer.fromJson<String>(json['rate']),
      source: serializer.fromJson<String>(json['source']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'quoteCurrency': serializer.toJson<String>(quoteCurrency),
      'rateDate': serializer.toJson<String>(rateDate),
      'rate': serializer.toJson<String>(rate),
      'source': serializer.toJson<String>(source),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ExchangeRate copyWith(
          {String? baseCurrency,
          String? quoteCurrency,
          String? rateDate,
          String? rate,
          String? source,
          DateTime? fetchedAt}) =>
      ExchangeRate(
        baseCurrency: baseCurrency ?? this.baseCurrency,
        quoteCurrency: quoteCurrency ?? this.quoteCurrency,
        rateDate: rateDate ?? this.rateDate,
        rate: rate ?? this.rate,
        source: source ?? this.source,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  ExchangeRate copyWithCompanion(ExchangeRatesCompanion data) {
    return ExchangeRate(
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      quoteCurrency: data.quoteCurrency.present
          ? data.quoteCurrency.value
          : this.quoteCurrency,
      rateDate: data.rateDate.present ? data.rateDate.value : this.rateDate,
      rate: data.rate.present ? data.rate.value : this.rate,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRate(')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      baseCurrency, quoteCurrency, rateDate, rate, source, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRate &&
          other.baseCurrency == this.baseCurrency &&
          other.quoteCurrency == this.quoteCurrency &&
          other.rateDate == this.rateDate &&
          other.rate == this.rate &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt);
}

class ExchangeRatesCompanion extends UpdateCompanion<ExchangeRate> {
  final Value<String> baseCurrency;
  final Value<String> quoteCurrency;
  final Value<String> rateDate;
  final Value<String> rate;
  final Value<String> source;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.baseCurrency = const Value.absent(),
    this.quoteCurrency = const Value.absent(),
    this.rateDate = const Value.absent(),
    this.rate = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required String baseCurrency,
    required String quoteCurrency,
    required String rateDate,
    required String rate,
    required String source,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : baseCurrency = Value(baseCurrency),
        quoteCurrency = Value(quoteCurrency),
        rateDate = Value(rateDate),
        rate = Value(rate),
        source = Value(source),
        fetchedAt = Value(fetchedAt);
  static Insertable<ExchangeRate> custom({
    Expression<String>? baseCurrency,
    Expression<String>? quoteCurrency,
    Expression<String>? rateDate,
    Expression<String>? rate,
    Expression<String>? source,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (quoteCurrency != null) 'quote_currency': quoteCurrency,
      if (rateDate != null) 'rate_date': rateDate,
      if (rate != null) 'rate': rate,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith(
      {Value<String>? baseCurrency,
      Value<String>? quoteCurrency,
      Value<String>? rateDate,
      Value<String>? rate,
      Value<String>? source,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return ExchangeRatesCompanion(
      baseCurrency: baseCurrency ?? this.baseCurrency,
      quoteCurrency: quoteCurrency ?? this.quoteCurrency,
      rateDate: rateDate ?? this.rateDate,
      rate: rate ?? this.rate,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (quoteCurrency.present) {
      map['quote_currency'] = Variable<String>(quoteCurrency.value);
    }
    if (rateDate.present) {
      map['rate_date'] = Variable<String>(rateDate.value);
    }
    if (rate.present) {
      map['rate'] = Variable<String>(rate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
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
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRateOverridesTable extends ExchangeRateOverrides
    with TableInfo<$ExchangeRateOverridesTable, ExchangeRateOverride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRateOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quoteCurrencyMeta =
      const VerificationMeta('quoteCurrency');
  @override
  late final GeneratedColumn<String> quoteCurrency = GeneratedColumn<String>(
      'quote_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<String> rate = GeneratedColumn<String>(
      'rate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, syncId, baseCurrency, quoteCurrency, rate, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rate_overrides';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExchangeRateOverride> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    } else if (isInserting) {
      context.missing(_baseCurrencyMeta);
    }
    if (data.containsKey('quote_currency')) {
      context.handle(
          _quoteCurrencyMeta,
          quoteCurrency.isAcceptableOrUnknown(
              data['quote_currency']!, _quoteCurrencyMeta));
    } else if (isInserting) {
      context.missing(_quoteCurrencyMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExchangeRateOverride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRateOverride(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      quoteCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quote_currency'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rate'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $ExchangeRateOverridesTable createAlias(String alias) {
    return $ExchangeRateOverridesTable(attachedDatabase, alias);
  }
}

class ExchangeRateOverride extends DataClass
    implements Insertable<ExchangeRateOverride> {
  final int id;
  final String? syncId;
  final String baseCurrency;
  final String quoteCurrency;
  final String rate;
  final DateTime? updatedAt;
  const ExchangeRateOverride(
      {required this.id,
      this.syncId,
      required this.baseCurrency,
      required this.quoteCurrency,
      required this.rate,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['base_currency'] = Variable<String>(baseCurrency);
    map['quote_currency'] = Variable<String>(quoteCurrency);
    map['rate'] = Variable<String>(rate);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ExchangeRateOverridesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRateOverridesCompanion(
      id: Value(id),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      baseCurrency: Value(baseCurrency),
      quoteCurrency: Value(quoteCurrency),
      rate: Value(rate),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ExchangeRateOverride.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRateOverride(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      quoteCurrency: serializer.fromJson<String>(json['quoteCurrency']),
      rate: serializer.fromJson<String>(json['rate']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'quoteCurrency': serializer.toJson<String>(quoteCurrency),
      'rate': serializer.toJson<String>(rate),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ExchangeRateOverride copyWith(
          {int? id,
          Value<String?> syncId = const Value.absent(),
          String? baseCurrency,
          String? quoteCurrency,
          String? rate,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      ExchangeRateOverride(
        id: id ?? this.id,
        syncId: syncId.present ? syncId.value : this.syncId,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        quoteCurrency: quoteCurrency ?? this.quoteCurrency,
        rate: rate ?? this.rate,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  ExchangeRateOverride copyWithCompanion(ExchangeRateOverridesCompanion data) {
    return ExchangeRateOverride(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      quoteCurrency: data.quoteCurrency.present
          ? data.quoteCurrency.value
          : this.quoteCurrency,
      rate: data.rate.present ? data.rate.value : this.rate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateOverride(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rate: $rate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, syncId, baseCurrency, quoteCurrency, rate, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRateOverride &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.baseCurrency == this.baseCurrency &&
          other.quoteCurrency == this.quoteCurrency &&
          other.rate == this.rate &&
          other.updatedAt == this.updatedAt);
}

class ExchangeRateOverridesCompanion
    extends UpdateCompanion<ExchangeRateOverride> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<String> baseCurrency;
  final Value<String> quoteCurrency;
  final Value<String> rate;
  final Value<DateTime?> updatedAt;
  const ExchangeRateOverridesCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.quoteCurrency = const Value.absent(),
    this.rate = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExchangeRateOverridesCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required String baseCurrency,
    required String quoteCurrency,
    required String rate,
    this.updatedAt = const Value.absent(),
  })  : baseCurrency = Value(baseCurrency),
        quoteCurrency = Value(quoteCurrency),
        rate = Value(rate);
  static Insertable<ExchangeRateOverride> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? baseCurrency,
    Expression<String>? quoteCurrency,
    Expression<String>? rate,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (quoteCurrency != null) 'quote_currency': quoteCurrency,
      if (rate != null) 'rate': rate,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExchangeRateOverridesCompanion copyWith(
      {Value<int>? id,
      Value<String?>? syncId,
      Value<String>? baseCurrency,
      Value<String>? quoteCurrency,
      Value<String>? rate,
      Value<DateTime?>? updatedAt}) {
    return ExchangeRateOverridesCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      quoteCurrency: quoteCurrency ?? this.quoteCurrency,
      rate: rate ?? this.rate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (quoteCurrency.present) {
      map['quote_currency'] = Variable<String>(quoteCurrency.value);
    }
    if (rate.present) {
      map['rate'] = Variable<String>(rate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateOverridesCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rate: $rate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AiRecognitionTasksTable extends AiRecognitionTasks
    with TableInfo<$AiRecognitionTasksTable, AiRecognitionTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiRecognitionTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceTypeMeta =
      const VerificationMeta('sourceType');
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
      'source_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
      'stage', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _landingModeMeta =
      const VerificationMeta('landingMode');
  @override
  late final GeneratedColumn<String> landingMode = GeneratedColumn<String>(
      'landing_mode', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetLedgerIdMeta =
      const VerificationMeta('targetLedgerId');
  @override
  late final GeneratedColumn<int> targetLedgerId = GeneratedColumn<int>(
      'target_ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _targetLedgerNameMeta =
      const VerificationMeta('targetLedgerName');
  @override
  late final GeneratedColumn<String> targetLedgerName = GeneratedColumn<String>(
      'target_ledger_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _autoAddAttachmentMeta =
      const VerificationMeta('autoAddAttachment');
  @override
  late final GeneratedColumn<bool> autoAddAttachment = GeneratedColumn<bool>(
      'auto_add_attachment', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_add_attachment" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _keepOriginalMeta =
      const VerificationMeta('keepOriginal');
  @override
  late final GeneratedColumn<bool> keepOriginal = GeneratedColumn<bool>(
      'keep_original', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("keep_original" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _stagedMediaPathMeta =
      const VerificationMeta('stagedMediaPath');
  @override
  late final GeneratedColumn<String> stagedMediaPath = GeneratedColumn<String>(
      'staged_media_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recognitionMediaPathMeta =
      const VerificationMeta('recognitionMediaPath');
  @override
  late final GeneratedColumn<String> recognitionMediaPath =
      GeneratedColumn<String>('recognition_media_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _rawTextMeta =
      const VerificationMeta('rawText');
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
      'raw_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _billingTypesJsonMeta =
      const VerificationMeta('billingTypesJson');
  @override
  late final GeneratedColumn<String> billingTypesJson = GeneratedColumn<String>(
      'billing_types_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _providerLabelMeta =
      const VerificationMeta('providerLabel');
  @override
  late final GeneratedColumn<String> providerLabel = GeneratedColumn<String>(
      'provider_label', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _elapsedMsMeta =
      const VerificationMeta('elapsedMs');
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
      'elapsed_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _errorCodeMeta =
      const VerificationMeta('errorCode');
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
      'error_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sourceType,
        status,
        stage,
        landingMode,
        targetLedgerId,
        targetLedgerName,
        autoAddAttachment,
        keepOriginal,
        stagedMediaPath,
        recognitionMediaPath,
        rawText,
        billingTypesJson,
        providerLabel,
        elapsedMs,
        errorCode,
        errorMessage,
        retryCount,
        createdAt,
        startedAt,
        finishedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_recognition_tasks';
  @override
  VerificationContext validateIntegrity(Insertable<AiRecognitionTask> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
          _sourceTypeMeta,
          sourceType.isAcceptableOrUnknown(
              data['source_type']!, _sourceTypeMeta));
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
          _stageMeta, stage.isAcceptableOrUnknown(data['stage']!, _stageMeta));
    }
    if (data.containsKey('landing_mode')) {
      context.handle(
          _landingModeMeta,
          landingMode.isAcceptableOrUnknown(
              data['landing_mode']!, _landingModeMeta));
    } else if (isInserting) {
      context.missing(_landingModeMeta);
    }
    if (data.containsKey('target_ledger_id')) {
      context.handle(
          _targetLedgerIdMeta,
          targetLedgerId.isAcceptableOrUnknown(
              data['target_ledger_id']!, _targetLedgerIdMeta));
    } else if (isInserting) {
      context.missing(_targetLedgerIdMeta);
    }
    if (data.containsKey('target_ledger_name')) {
      context.handle(
          _targetLedgerNameMeta,
          targetLedgerName.isAcceptableOrUnknown(
              data['target_ledger_name']!, _targetLedgerNameMeta));
    }
    if (data.containsKey('auto_add_attachment')) {
      context.handle(
          _autoAddAttachmentMeta,
          autoAddAttachment.isAcceptableOrUnknown(
              data['auto_add_attachment']!, _autoAddAttachmentMeta));
    }
    if (data.containsKey('keep_original')) {
      context.handle(
          _keepOriginalMeta,
          keepOriginal.isAcceptableOrUnknown(
              data['keep_original']!, _keepOriginalMeta));
    }
    if (data.containsKey('staged_media_path')) {
      context.handle(
          _stagedMediaPathMeta,
          stagedMediaPath.isAcceptableOrUnknown(
              data['staged_media_path']!, _stagedMediaPathMeta));
    }
    if (data.containsKey('recognition_media_path')) {
      context.handle(
          _recognitionMediaPathMeta,
          recognitionMediaPath.isAcceptableOrUnknown(
              data['recognition_media_path']!, _recognitionMediaPathMeta));
    }
    if (data.containsKey('raw_text')) {
      context.handle(_rawTextMeta,
          rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta));
    }
    if (data.containsKey('billing_types_json')) {
      context.handle(
          _billingTypesJsonMeta,
          billingTypesJson.isAcceptableOrUnknown(
              data['billing_types_json']!, _billingTypesJsonMeta));
    }
    if (data.containsKey('provider_label')) {
      context.handle(
          _providerLabelMeta,
          providerLabel.isAcceptableOrUnknown(
              data['provider_label']!, _providerLabelMeta));
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(_elapsedMsMeta,
          elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta));
    }
    if (data.containsKey('error_code')) {
      context.handle(_errorCodeMeta,
          errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta));
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiRecognitionTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiRecognitionTask(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sourceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_type'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      stage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stage']),
      landingMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}landing_mode'])!,
      targetLedgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_ledger_id'])!,
      targetLedgerName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}target_ledger_name'])!,
      autoAddAttachment: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}auto_add_attachment'])!,
      keepOriginal: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}keep_original'])!,
      stagedMediaPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}staged_media_path']),
      recognitionMediaPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recognition_media_path']),
      rawText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_text']),
      billingTypesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}billing_types_json'])!,
      providerLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}provider_label']),
      elapsedMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}elapsed_ms']),
      errorCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_code']),
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at']),
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}finished_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AiRecognitionTasksTable createAlias(String alias) {
    return $AiRecognitionTasksTable(attachedDatabase, alias);
  }
}

class AiRecognitionTask extends DataClass
    implements Insertable<AiRecognitionTask> {
  final String id;
  final String sourceType;
  final String status;
  final String? stage;
  final String landingMode;
  final int targetLedgerId;
  final String targetLedgerName;
  final bool autoAddAttachment;
  final bool keepOriginal;
  final String? stagedMediaPath;
  final String? recognitionMediaPath;
  final String? rawText;
  final String billingTypesJson;
  final String? providerLabel;
  final int? elapsedMs;
  final String? errorCode;
  final String? errorMessage;
  final int retryCount;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime updatedAt;
  const AiRecognitionTask(
      {required this.id,
      required this.sourceType,
      required this.status,
      this.stage,
      required this.landingMode,
      required this.targetLedgerId,
      required this.targetLedgerName,
      required this.autoAddAttachment,
      required this.keepOriginal,
      this.stagedMediaPath,
      this.recognitionMediaPath,
      this.rawText,
      required this.billingTypesJson,
      this.providerLabel,
      this.elapsedMs,
      this.errorCode,
      this.errorMessage,
      required this.retryCount,
      required this.createdAt,
      this.startedAt,
      this.finishedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || stage != null) {
      map['stage'] = Variable<String>(stage);
    }
    map['landing_mode'] = Variable<String>(landingMode);
    map['target_ledger_id'] = Variable<int>(targetLedgerId);
    map['target_ledger_name'] = Variable<String>(targetLedgerName);
    map['auto_add_attachment'] = Variable<bool>(autoAddAttachment);
    map['keep_original'] = Variable<bool>(keepOriginal);
    if (!nullToAbsent || stagedMediaPath != null) {
      map['staged_media_path'] = Variable<String>(stagedMediaPath);
    }
    if (!nullToAbsent || recognitionMediaPath != null) {
      map['recognition_media_path'] = Variable<String>(recognitionMediaPath);
    }
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    map['billing_types_json'] = Variable<String>(billingTypesJson);
    if (!nullToAbsent || providerLabel != null) {
      map['provider_label'] = Variable<String>(providerLabel);
    }
    if (!nullToAbsent || elapsedMs != null) {
      map['elapsed_ms'] = Variable<int>(elapsedMs);
    }
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AiRecognitionTasksCompanion toCompanion(bool nullToAbsent) {
    return AiRecognitionTasksCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      status: Value(status),
      stage:
          stage == null && nullToAbsent ? const Value.absent() : Value(stage),
      landingMode: Value(landingMode),
      targetLedgerId: Value(targetLedgerId),
      targetLedgerName: Value(targetLedgerName),
      autoAddAttachment: Value(autoAddAttachment),
      keepOriginal: Value(keepOriginal),
      stagedMediaPath: stagedMediaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(stagedMediaPath),
      recognitionMediaPath: recognitionMediaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(recognitionMediaPath),
      rawText: rawText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawText),
      billingTypesJson: Value(billingTypesJson),
      providerLabel: providerLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(providerLabel),
      elapsedMs: elapsedMs == null && nullToAbsent
          ? const Value.absent()
          : Value(elapsedMs),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AiRecognitionTask.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiRecognitionTask(
      id: serializer.fromJson<String>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      status: serializer.fromJson<String>(json['status']),
      stage: serializer.fromJson<String?>(json['stage']),
      landingMode: serializer.fromJson<String>(json['landingMode']),
      targetLedgerId: serializer.fromJson<int>(json['targetLedgerId']),
      targetLedgerName: serializer.fromJson<String>(json['targetLedgerName']),
      autoAddAttachment: serializer.fromJson<bool>(json['autoAddAttachment']),
      keepOriginal: serializer.fromJson<bool>(json['keepOriginal']),
      stagedMediaPath: serializer.fromJson<String?>(json['stagedMediaPath']),
      recognitionMediaPath:
          serializer.fromJson<String?>(json['recognitionMediaPath']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      billingTypesJson: serializer.fromJson<String>(json['billingTypesJson']),
      providerLabel: serializer.fromJson<String?>(json['providerLabel']),
      elapsedMs: serializer.fromJson<int?>(json['elapsedMs']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'status': serializer.toJson<String>(status),
      'stage': serializer.toJson<String?>(stage),
      'landingMode': serializer.toJson<String>(landingMode),
      'targetLedgerId': serializer.toJson<int>(targetLedgerId),
      'targetLedgerName': serializer.toJson<String>(targetLedgerName),
      'autoAddAttachment': serializer.toJson<bool>(autoAddAttachment),
      'keepOriginal': serializer.toJson<bool>(keepOriginal),
      'stagedMediaPath': serializer.toJson<String?>(stagedMediaPath),
      'recognitionMediaPath': serializer.toJson<String?>(recognitionMediaPath),
      'rawText': serializer.toJson<String?>(rawText),
      'billingTypesJson': serializer.toJson<String>(billingTypesJson),
      'providerLabel': serializer.toJson<String?>(providerLabel),
      'elapsedMs': serializer.toJson<int?>(elapsedMs),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AiRecognitionTask copyWith(
          {String? id,
          String? sourceType,
          String? status,
          Value<String?> stage = const Value.absent(),
          String? landingMode,
          int? targetLedgerId,
          String? targetLedgerName,
          bool? autoAddAttachment,
          bool? keepOriginal,
          Value<String?> stagedMediaPath = const Value.absent(),
          Value<String?> recognitionMediaPath = const Value.absent(),
          Value<String?> rawText = const Value.absent(),
          String? billingTypesJson,
          Value<String?> providerLabel = const Value.absent(),
          Value<int?> elapsedMs = const Value.absent(),
          Value<String?> errorCode = const Value.absent(),
          Value<String?> errorMessage = const Value.absent(),
          int? retryCount,
          DateTime? createdAt,
          Value<DateTime?> startedAt = const Value.absent(),
          Value<DateTime?> finishedAt = const Value.absent(),
          DateTime? updatedAt}) =>
      AiRecognitionTask(
        id: id ?? this.id,
        sourceType: sourceType ?? this.sourceType,
        status: status ?? this.status,
        stage: stage.present ? stage.value : this.stage,
        landingMode: landingMode ?? this.landingMode,
        targetLedgerId: targetLedgerId ?? this.targetLedgerId,
        targetLedgerName: targetLedgerName ?? this.targetLedgerName,
        autoAddAttachment: autoAddAttachment ?? this.autoAddAttachment,
        keepOriginal: keepOriginal ?? this.keepOriginal,
        stagedMediaPath: stagedMediaPath.present
            ? stagedMediaPath.value
            : this.stagedMediaPath,
        recognitionMediaPath: recognitionMediaPath.present
            ? recognitionMediaPath.value
            : this.recognitionMediaPath,
        rawText: rawText.present ? rawText.value : this.rawText,
        billingTypesJson: billingTypesJson ?? this.billingTypesJson,
        providerLabel:
            providerLabel.present ? providerLabel.value : this.providerLabel,
        elapsedMs: elapsedMs.present ? elapsedMs.value : this.elapsedMs,
        errorCode: errorCode.present ? errorCode.value : this.errorCode,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        retryCount: retryCount ?? this.retryCount,
        createdAt: createdAt ?? this.createdAt,
        startedAt: startedAt.present ? startedAt.value : this.startedAt,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AiRecognitionTask copyWithCompanion(AiRecognitionTasksCompanion data) {
    return AiRecognitionTask(
      id: data.id.present ? data.id.value : this.id,
      sourceType:
          data.sourceType.present ? data.sourceType.value : this.sourceType,
      status: data.status.present ? data.status.value : this.status,
      stage: data.stage.present ? data.stage.value : this.stage,
      landingMode:
          data.landingMode.present ? data.landingMode.value : this.landingMode,
      targetLedgerId: data.targetLedgerId.present
          ? data.targetLedgerId.value
          : this.targetLedgerId,
      targetLedgerName: data.targetLedgerName.present
          ? data.targetLedgerName.value
          : this.targetLedgerName,
      autoAddAttachment: data.autoAddAttachment.present
          ? data.autoAddAttachment.value
          : this.autoAddAttachment,
      keepOriginal: data.keepOriginal.present
          ? data.keepOriginal.value
          : this.keepOriginal,
      stagedMediaPath: data.stagedMediaPath.present
          ? data.stagedMediaPath.value
          : this.stagedMediaPath,
      recognitionMediaPath: data.recognitionMediaPath.present
          ? data.recognitionMediaPath.value
          : this.recognitionMediaPath,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      billingTypesJson: data.billingTypesJson.present
          ? data.billingTypesJson.value
          : this.billingTypesJson,
      providerLabel: data.providerLabel.present
          ? data.providerLabel.value
          : this.providerLabel,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiRecognitionTask(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('status: $status, ')
          ..write('stage: $stage, ')
          ..write('landingMode: $landingMode, ')
          ..write('targetLedgerId: $targetLedgerId, ')
          ..write('targetLedgerName: $targetLedgerName, ')
          ..write('autoAddAttachment: $autoAddAttachment, ')
          ..write('keepOriginal: $keepOriginal, ')
          ..write('stagedMediaPath: $stagedMediaPath, ')
          ..write('recognitionMediaPath: $recognitionMediaPath, ')
          ..write('rawText: $rawText, ')
          ..write('billingTypesJson: $billingTypesJson, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        sourceType,
        status,
        stage,
        landingMode,
        targetLedgerId,
        targetLedgerName,
        autoAddAttachment,
        keepOriginal,
        stagedMediaPath,
        recognitionMediaPath,
        rawText,
        billingTypesJson,
        providerLabel,
        elapsedMs,
        errorCode,
        errorMessage,
        retryCount,
        createdAt,
        startedAt,
        finishedAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiRecognitionTask &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.status == this.status &&
          other.stage == this.stage &&
          other.landingMode == this.landingMode &&
          other.targetLedgerId == this.targetLedgerId &&
          other.targetLedgerName == this.targetLedgerName &&
          other.autoAddAttachment == this.autoAddAttachment &&
          other.keepOriginal == this.keepOriginal &&
          other.stagedMediaPath == this.stagedMediaPath &&
          other.recognitionMediaPath == this.recognitionMediaPath &&
          other.rawText == this.rawText &&
          other.billingTypesJson == this.billingTypesJson &&
          other.providerLabel == this.providerLabel &&
          other.elapsedMs == this.elapsedMs &&
          other.errorCode == this.errorCode &&
          other.errorMessage == this.errorMessage &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.updatedAt == this.updatedAt);
}

class AiRecognitionTasksCompanion extends UpdateCompanion<AiRecognitionTask> {
  final Value<String> id;
  final Value<String> sourceType;
  final Value<String> status;
  final Value<String?> stage;
  final Value<String> landingMode;
  final Value<int> targetLedgerId;
  final Value<String> targetLedgerName;
  final Value<bool> autoAddAttachment;
  final Value<bool> keepOriginal;
  final Value<String?> stagedMediaPath;
  final Value<String?> recognitionMediaPath;
  final Value<String?> rawText;
  final Value<String> billingTypesJson;
  final Value<String?> providerLabel;
  final Value<int?> elapsedMs;
  final Value<String?> errorCode;
  final Value<String?> errorMessage;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AiRecognitionTasksCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.status = const Value.absent(),
    this.stage = const Value.absent(),
    this.landingMode = const Value.absent(),
    this.targetLedgerId = const Value.absent(),
    this.targetLedgerName = const Value.absent(),
    this.autoAddAttachment = const Value.absent(),
    this.keepOriginal = const Value.absent(),
    this.stagedMediaPath = const Value.absent(),
    this.recognitionMediaPath = const Value.absent(),
    this.rawText = const Value.absent(),
    this.billingTypesJson = const Value.absent(),
    this.providerLabel = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiRecognitionTasksCompanion.insert({
    required String id,
    required String sourceType,
    required String status,
    this.stage = const Value.absent(),
    required String landingMode,
    required int targetLedgerId,
    this.targetLedgerName = const Value.absent(),
    this.autoAddAttachment = const Value.absent(),
    this.keepOriginal = const Value.absent(),
    this.stagedMediaPath = const Value.absent(),
    this.recognitionMediaPath = const Value.absent(),
    this.rawText = const Value.absent(),
    this.billingTypesJson = const Value.absent(),
    this.providerLabel = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sourceType = Value(sourceType),
        status = Value(status),
        landingMode = Value(landingMode),
        targetLedgerId = Value(targetLedgerId);
  static Insertable<AiRecognitionTask> custom({
    Expression<String>? id,
    Expression<String>? sourceType,
    Expression<String>? status,
    Expression<String>? stage,
    Expression<String>? landingMode,
    Expression<int>? targetLedgerId,
    Expression<String>? targetLedgerName,
    Expression<bool>? autoAddAttachment,
    Expression<bool>? keepOriginal,
    Expression<String>? stagedMediaPath,
    Expression<String>? recognitionMediaPath,
    Expression<String>? rawText,
    Expression<String>? billingTypesJson,
    Expression<String>? providerLabel,
    Expression<int>? elapsedMs,
    Expression<String>? errorCode,
    Expression<String>? errorMessage,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (status != null) 'status': status,
      if (stage != null) 'stage': stage,
      if (landingMode != null) 'landing_mode': landingMode,
      if (targetLedgerId != null) 'target_ledger_id': targetLedgerId,
      if (targetLedgerName != null) 'target_ledger_name': targetLedgerName,
      if (autoAddAttachment != null) 'auto_add_attachment': autoAddAttachment,
      if (keepOriginal != null) 'keep_original': keepOriginal,
      if (stagedMediaPath != null) 'staged_media_path': stagedMediaPath,
      if (recognitionMediaPath != null)
        'recognition_media_path': recognitionMediaPath,
      if (rawText != null) 'raw_text': rawText,
      if (billingTypesJson != null) 'billing_types_json': billingTypesJson,
      if (providerLabel != null) 'provider_label': providerLabel,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (errorCode != null) 'error_code': errorCode,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiRecognitionTasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? sourceType,
      Value<String>? status,
      Value<String?>? stage,
      Value<String>? landingMode,
      Value<int>? targetLedgerId,
      Value<String>? targetLedgerName,
      Value<bool>? autoAddAttachment,
      Value<bool>? keepOriginal,
      Value<String?>? stagedMediaPath,
      Value<String?>? recognitionMediaPath,
      Value<String?>? rawText,
      Value<String>? billingTypesJson,
      Value<String?>? providerLabel,
      Value<int?>? elapsedMs,
      Value<String?>? errorCode,
      Value<String?>? errorMessage,
      Value<int>? retryCount,
      Value<DateTime>? createdAt,
      Value<DateTime?>? startedAt,
      Value<DateTime?>? finishedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return AiRecognitionTasksCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      status: status ?? this.status,
      stage: stage ?? this.stage,
      landingMode: landingMode ?? this.landingMode,
      targetLedgerId: targetLedgerId ?? this.targetLedgerId,
      targetLedgerName: targetLedgerName ?? this.targetLedgerName,
      autoAddAttachment: autoAddAttachment ?? this.autoAddAttachment,
      keepOriginal: keepOriginal ?? this.keepOriginal,
      stagedMediaPath: stagedMediaPath ?? this.stagedMediaPath,
      recognitionMediaPath: recognitionMediaPath ?? this.recognitionMediaPath,
      rawText: rawText ?? this.rawText,
      billingTypesJson: billingTypesJson ?? this.billingTypesJson,
      providerLabel: providerLabel ?? this.providerLabel,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (landingMode.present) {
      map['landing_mode'] = Variable<String>(landingMode.value);
    }
    if (targetLedgerId.present) {
      map['target_ledger_id'] = Variable<int>(targetLedgerId.value);
    }
    if (targetLedgerName.present) {
      map['target_ledger_name'] = Variable<String>(targetLedgerName.value);
    }
    if (autoAddAttachment.present) {
      map['auto_add_attachment'] = Variable<bool>(autoAddAttachment.value);
    }
    if (keepOriginal.present) {
      map['keep_original'] = Variable<bool>(keepOriginal.value);
    }
    if (stagedMediaPath.present) {
      map['staged_media_path'] = Variable<String>(stagedMediaPath.value);
    }
    if (recognitionMediaPath.present) {
      map['recognition_media_path'] =
          Variable<String>(recognitionMediaPath.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (billingTypesJson.present) {
      map['billing_types_json'] = Variable<String>(billingTypesJson.value);
    }
    if (providerLabel.present) {
      map['provider_label'] = Variable<String>(providerLabel.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiRecognitionTasksCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('status: $status, ')
          ..write('stage: $stage, ')
          ..write('landingMode: $landingMode, ')
          ..write('targetLedgerId: $targetLedgerId, ')
          ..write('targetLedgerName: $targetLedgerName, ')
          ..write('autoAddAttachment: $autoAddAttachment, ')
          ..write('keepOriginal: $keepOriginal, ')
          ..write('stagedMediaPath: $stagedMediaPath, ')
          ..write('recognitionMediaPath: $recognitionMediaPath, ')
          ..write('rawText: $rawText, ')
          ..write('billingTypesJson: $billingTypesJson, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiRecognitionDraftsTable extends AiRecognitionDrafts
    with TableInfo<$AiRecognitionDraftsTable, AiRecognitionDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiRecognitionDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
      'task_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortIndexMeta =
      const VerificationMeta('sortIndex');
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
      'sort_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _happenedAtMeta =
      const VerificationMeta('happenedAt');
  @override
  late final GeneratedColumn<DateTime> happenedAt = GeneratedColumn<DateTime>(
      'happened_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _categorySyncIdOverrideMeta =
      const VerificationMeta('categorySyncIdOverride');
  @override
  late final GeneratedColumn<String> categorySyncIdOverride =
      GeneratedColumn<String>('category_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryNameMeta =
      const VerificationMeta('categoryName');
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
      'category_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
      'account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _accountSyncIdOverrideMeta =
      const VerificationMeta('accountSyncIdOverride');
  @override
  late final GeneratedColumn<String> accountSyncIdOverride =
      GeneratedColumn<String>('account_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountNameMeta =
      const VerificationMeta('accountName');
  @override
  late final GeneratedColumn<String> accountName = GeneratedColumn<String>(
      'account_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
      'to_account_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _toAccountSyncIdOverrideMeta =
      const VerificationMeta('toAccountSyncIdOverride');
  @override
  late final GeneratedColumn<String> toAccountSyncIdOverride =
      GeneratedColumn<String>('to_account_sync_id_override', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toAccountNameMeta =
      const VerificationMeta('toAccountName');
  @override
  late final GeneratedColumn<String> toAccountName = GeneratedColumn<String>(
      'to_account_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _attachSourceImageMeta =
      const VerificationMeta('attachSourceImage');
  @override
  late final GeneratedColumn<bool> attachSourceImage = GeneratedColumn<bool>(
      'attach_source_image', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("attach_source_image" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _warningsJsonMeta =
      const VerificationMeta('warningsJson');
  @override
  late final GeneratedColumn<String> warningsJson = GeneratedColumn<String>(
      'warnings_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _confirmedTransactionIdMeta =
      const VerificationMeta('confirmedTransactionId');
  @override
  late final GeneratedColumn<int> confirmedTransactionId = GeneratedColumn<int>(
      'confirmed_transaction_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _rawBillJsonMeta =
      const VerificationMeta('rawBillJson');
  @override
  late final GeneratedColumn<String> rawBillJson = GeneratedColumn<String>(
      'raw_bill_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        taskId,
        sortIndex,
        status,
        type,
        amount,
        currencyCode,
        happenedAt,
        note,
        ledgerId,
        categoryId,
        categorySyncIdOverride,
        categoryName,
        accountId,
        accountSyncIdOverride,
        accountName,
        toAccountId,
        toAccountSyncIdOverride,
        toAccountName,
        attachSourceImage,
        warningsJson,
        confirmedTransactionId,
        rawBillJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_recognition_drafts';
  @override
  VerificationContext validateIntegrity(Insertable<AiRecognitionDraft> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta,
          taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('sort_index')) {
      context.handle(_sortIndexMeta,
          sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('happened_at')) {
      context.handle(
          _happenedAtMeta,
          happenedAt.isAcceptableOrUnknown(
              data['happened_at']!, _happenedAtMeta));
    } else if (isInserting) {
      context.missing(_happenedAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('category_sync_id_override')) {
      context.handle(
          _categorySyncIdOverrideMeta,
          categorySyncIdOverride.isAcceptableOrUnknown(
              data['category_sync_id_override']!, _categorySyncIdOverrideMeta));
    }
    if (data.containsKey('category_name')) {
      context.handle(
          _categoryNameMeta,
          categoryName.isAcceptableOrUnknown(
              data['category_name']!, _categoryNameMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('account_sync_id_override')) {
      context.handle(
          _accountSyncIdOverrideMeta,
          accountSyncIdOverride.isAcceptableOrUnknown(
              data['account_sync_id_override']!, _accountSyncIdOverrideMeta));
    }
    if (data.containsKey('account_name')) {
      context.handle(
          _accountNameMeta,
          accountName.isAcceptableOrUnknown(
              data['account_name']!, _accountNameMeta));
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('to_account_sync_id_override')) {
      context.handle(
          _toAccountSyncIdOverrideMeta,
          toAccountSyncIdOverride.isAcceptableOrUnknown(
              data['to_account_sync_id_override']!,
              _toAccountSyncIdOverrideMeta));
    }
    if (data.containsKey('to_account_name')) {
      context.handle(
          _toAccountNameMeta,
          toAccountName.isAcceptableOrUnknown(
              data['to_account_name']!, _toAccountNameMeta));
    }
    if (data.containsKey('attach_source_image')) {
      context.handle(
          _attachSourceImageMeta,
          attachSourceImage.isAcceptableOrUnknown(
              data['attach_source_image']!, _attachSourceImageMeta));
    }
    if (data.containsKey('warnings_json')) {
      context.handle(
          _warningsJsonMeta,
          warningsJson.isAcceptableOrUnknown(
              data['warnings_json']!, _warningsJsonMeta));
    }
    if (data.containsKey('confirmed_transaction_id')) {
      context.handle(
          _confirmedTransactionIdMeta,
          confirmedTransactionId.isAcceptableOrUnknown(
              data['confirmed_transaction_id']!, _confirmedTransactionIdMeta));
    }
    if (data.containsKey('raw_bill_json')) {
      context.handle(
          _rawBillJsonMeta,
          rawBillJson.isAcceptableOrUnknown(
              data['raw_bill_json']!, _rawBillJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiRecognitionDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiRecognitionDraft(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      taskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_id'])!,
      sortIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_index'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code']),
      happenedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}happened_at'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ledger_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id']),
      categorySyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category_sync_id_override']),
      categoryName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_name']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}account_id']),
      accountSyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}account_sync_id_override']),
      accountName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_name']),
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}to_account_id']),
      toAccountSyncIdOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to_account_sync_id_override']),
      toAccountName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_account_name']),
      attachSourceImage: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}attach_source_image'])!,
      warningsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}warnings_json'])!,
      confirmedTransactionId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}confirmed_transaction_id']),
      rawBillJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_bill_json'])!,
    );
  }

  @override
  $AiRecognitionDraftsTable createAlias(String alias) {
    return $AiRecognitionDraftsTable(attachedDatabase, alias);
  }
}

class AiRecognitionDraft extends DataClass
    implements Insertable<AiRecognitionDraft> {
  final String id;
  final String taskId;
  final int sortIndex;
  final String status;
  final String type;
  final double amount;
  final String? currencyCode;
  final DateTime happenedAt;
  final String? note;
  final int ledgerId;
  final int? categoryId;
  final String? categorySyncIdOverride;
  final String? categoryName;
  final int? accountId;
  final String? accountSyncIdOverride;
  final String? accountName;
  final int? toAccountId;
  final String? toAccountSyncIdOverride;
  final String? toAccountName;
  final bool attachSourceImage;
  final String warningsJson;
  final int? confirmedTransactionId;
  final String rawBillJson;
  const AiRecognitionDraft(
      {required this.id,
      required this.taskId,
      required this.sortIndex,
      required this.status,
      required this.type,
      required this.amount,
      this.currencyCode,
      required this.happenedAt,
      this.note,
      required this.ledgerId,
      this.categoryId,
      this.categorySyncIdOverride,
      this.categoryName,
      this.accountId,
      this.accountSyncIdOverride,
      this.accountName,
      this.toAccountId,
      this.toAccountSyncIdOverride,
      this.toAccountName,
      required this.attachSourceImage,
      required this.warningsJson,
      this.confirmedTransactionId,
      required this.rawBillJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['sort_index'] = Variable<int>(sortIndex);
    map['status'] = Variable<String>(status);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || currencyCode != null) {
      map['currency_code'] = Variable<String>(currencyCode);
    }
    map['happened_at'] = Variable<DateTime>(happenedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['ledger_id'] = Variable<int>(ledgerId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || categorySyncIdOverride != null) {
      map['category_sync_id_override'] =
          Variable<String>(categorySyncIdOverride);
    }
    if (!nullToAbsent || categoryName != null) {
      map['category_name'] = Variable<String>(categoryName);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || accountSyncIdOverride != null) {
      map['account_sync_id_override'] = Variable<String>(accountSyncIdOverride);
    }
    if (!nullToAbsent || accountName != null) {
      map['account_name'] = Variable<String>(accountName);
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<int>(toAccountId);
    }
    if (!nullToAbsent || toAccountSyncIdOverride != null) {
      map['to_account_sync_id_override'] =
          Variable<String>(toAccountSyncIdOverride);
    }
    if (!nullToAbsent || toAccountName != null) {
      map['to_account_name'] = Variable<String>(toAccountName);
    }
    map['attach_source_image'] = Variable<bool>(attachSourceImage);
    map['warnings_json'] = Variable<String>(warningsJson);
    if (!nullToAbsent || confirmedTransactionId != null) {
      map['confirmed_transaction_id'] = Variable<int>(confirmedTransactionId);
    }
    map['raw_bill_json'] = Variable<String>(rawBillJson);
    return map;
  }

  AiRecognitionDraftsCompanion toCompanion(bool nullToAbsent) {
    return AiRecognitionDraftsCompanion(
      id: Value(id),
      taskId: Value(taskId),
      sortIndex: Value(sortIndex),
      status: Value(status),
      type: Value(type),
      amount: Value(amount),
      currencyCode: currencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyCode),
      happenedAt: Value(happenedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      ledgerId: Value(ledgerId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categorySyncIdOverride: categorySyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySyncIdOverride),
      categoryName: categoryName == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryName),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      accountSyncIdOverride: accountSyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(accountSyncIdOverride),
      accountName: accountName == null && nullToAbsent
          ? const Value.absent()
          : Value(accountName),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      toAccountSyncIdOverride: toAccountSyncIdOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountSyncIdOverride),
      toAccountName: toAccountName == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountName),
      attachSourceImage: Value(attachSourceImage),
      warningsJson: Value(warningsJson),
      confirmedTransactionId: confirmedTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedTransactionId),
      rawBillJson: Value(rawBillJson),
    );
  }

  factory AiRecognitionDraft.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiRecognitionDraft(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      status: serializer.fromJson<String>(json['status']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      currencyCode: serializer.fromJson<String?>(json['currencyCode']),
      happenedAt: serializer.fromJson<DateTime>(json['happenedAt']),
      note: serializer.fromJson<String?>(json['note']),
      ledgerId: serializer.fromJson<int>(json['ledgerId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      categorySyncIdOverride:
          serializer.fromJson<String?>(json['categorySyncIdOverride']),
      categoryName: serializer.fromJson<String?>(json['categoryName']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      accountSyncIdOverride:
          serializer.fromJson<String?>(json['accountSyncIdOverride']),
      accountName: serializer.fromJson<String?>(json['accountName']),
      toAccountId: serializer.fromJson<int?>(json['toAccountId']),
      toAccountSyncIdOverride:
          serializer.fromJson<String?>(json['toAccountSyncIdOverride']),
      toAccountName: serializer.fromJson<String?>(json['toAccountName']),
      attachSourceImage: serializer.fromJson<bool>(json['attachSourceImage']),
      warningsJson: serializer.fromJson<String>(json['warningsJson']),
      confirmedTransactionId:
          serializer.fromJson<int?>(json['confirmedTransactionId']),
      rawBillJson: serializer.fromJson<String>(json['rawBillJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'status': serializer.toJson<String>(status),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'currencyCode': serializer.toJson<String?>(currencyCode),
      'happenedAt': serializer.toJson<DateTime>(happenedAt),
      'note': serializer.toJson<String?>(note),
      'ledgerId': serializer.toJson<int>(ledgerId),
      'categoryId': serializer.toJson<int?>(categoryId),
      'categorySyncIdOverride':
          serializer.toJson<String?>(categorySyncIdOverride),
      'categoryName': serializer.toJson<String?>(categoryName),
      'accountId': serializer.toJson<int?>(accountId),
      'accountSyncIdOverride':
          serializer.toJson<String?>(accountSyncIdOverride),
      'accountName': serializer.toJson<String?>(accountName),
      'toAccountId': serializer.toJson<int?>(toAccountId),
      'toAccountSyncIdOverride':
          serializer.toJson<String?>(toAccountSyncIdOverride),
      'toAccountName': serializer.toJson<String?>(toAccountName),
      'attachSourceImage': serializer.toJson<bool>(attachSourceImage),
      'warningsJson': serializer.toJson<String>(warningsJson),
      'confirmedTransactionId': serializer.toJson<int?>(confirmedTransactionId),
      'rawBillJson': serializer.toJson<String>(rawBillJson),
    };
  }

  AiRecognitionDraft copyWith(
          {String? id,
          String? taskId,
          int? sortIndex,
          String? status,
          String? type,
          double? amount,
          Value<String?> currencyCode = const Value.absent(),
          DateTime? happenedAt,
          Value<String?> note = const Value.absent(),
          int? ledgerId,
          Value<int?> categoryId = const Value.absent(),
          Value<String?> categorySyncIdOverride = const Value.absent(),
          Value<String?> categoryName = const Value.absent(),
          Value<int?> accountId = const Value.absent(),
          Value<String?> accountSyncIdOverride = const Value.absent(),
          Value<String?> accountName = const Value.absent(),
          Value<int?> toAccountId = const Value.absent(),
          Value<String?> toAccountSyncIdOverride = const Value.absent(),
          Value<String?> toAccountName = const Value.absent(),
          bool? attachSourceImage,
          String? warningsJson,
          Value<int?> confirmedTransactionId = const Value.absent(),
          String? rawBillJson}) =>
      AiRecognitionDraft(
        id: id ?? this.id,
        taskId: taskId ?? this.taskId,
        sortIndex: sortIndex ?? this.sortIndex,
        status: status ?? this.status,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        currencyCode:
            currencyCode.present ? currencyCode.value : this.currencyCode,
        happenedAt: happenedAt ?? this.happenedAt,
        note: note.present ? note.value : this.note,
        ledgerId: ledgerId ?? this.ledgerId,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        categorySyncIdOverride: categorySyncIdOverride.present
            ? categorySyncIdOverride.value
            : this.categorySyncIdOverride,
        categoryName:
            categoryName.present ? categoryName.value : this.categoryName,
        accountId: accountId.present ? accountId.value : this.accountId,
        accountSyncIdOverride: accountSyncIdOverride.present
            ? accountSyncIdOverride.value
            : this.accountSyncIdOverride,
        accountName: accountName.present ? accountName.value : this.accountName,
        toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
        toAccountSyncIdOverride: toAccountSyncIdOverride.present
            ? toAccountSyncIdOverride.value
            : this.toAccountSyncIdOverride,
        toAccountName:
            toAccountName.present ? toAccountName.value : this.toAccountName,
        attachSourceImage: attachSourceImage ?? this.attachSourceImage,
        warningsJson: warningsJson ?? this.warningsJson,
        confirmedTransactionId: confirmedTransactionId.present
            ? confirmedTransactionId.value
            : this.confirmedTransactionId,
        rawBillJson: rawBillJson ?? this.rawBillJson,
      );
  AiRecognitionDraft copyWithCompanion(AiRecognitionDraftsCompanion data) {
    return AiRecognitionDraft(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      status: data.status.present ? data.status.value : this.status,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      happenedAt:
          data.happenedAt.present ? data.happenedAt.value : this.happenedAt,
      note: data.note.present ? data.note.value : this.note,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      categorySyncIdOverride: data.categorySyncIdOverride.present
          ? data.categorySyncIdOverride.value
          : this.categorySyncIdOverride,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      accountSyncIdOverride: data.accountSyncIdOverride.present
          ? data.accountSyncIdOverride.value
          : this.accountSyncIdOverride,
      accountName:
          data.accountName.present ? data.accountName.value : this.accountName,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      toAccountSyncIdOverride: data.toAccountSyncIdOverride.present
          ? data.toAccountSyncIdOverride.value
          : this.toAccountSyncIdOverride,
      toAccountName: data.toAccountName.present
          ? data.toAccountName.value
          : this.toAccountName,
      attachSourceImage: data.attachSourceImage.present
          ? data.attachSourceImage.value
          : this.attachSourceImage,
      warningsJson: data.warningsJson.present
          ? data.warningsJson.value
          : this.warningsJson,
      confirmedTransactionId: data.confirmedTransactionId.present
          ? data.confirmedTransactionId.value
          : this.confirmedTransactionId,
      rawBillJson:
          data.rawBillJson.present ? data.rawBillJson.value : this.rawBillJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiRecognitionDraft(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('status: $status, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('note: $note, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categorySyncIdOverride: $categorySyncIdOverride, ')
          ..write('categoryName: $categoryName, ')
          ..write('accountId: $accountId, ')
          ..write('accountSyncIdOverride: $accountSyncIdOverride, ')
          ..write('accountName: $accountName, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAccountSyncIdOverride: $toAccountSyncIdOverride, ')
          ..write('toAccountName: $toAccountName, ')
          ..write('attachSourceImage: $attachSourceImage, ')
          ..write('warningsJson: $warningsJson, ')
          ..write('confirmedTransactionId: $confirmedTransactionId, ')
          ..write('rawBillJson: $rawBillJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        taskId,
        sortIndex,
        status,
        type,
        amount,
        currencyCode,
        happenedAt,
        note,
        ledgerId,
        categoryId,
        categorySyncIdOverride,
        categoryName,
        accountId,
        accountSyncIdOverride,
        accountName,
        toAccountId,
        toAccountSyncIdOverride,
        toAccountName,
        attachSourceImage,
        warningsJson,
        confirmedTransactionId,
        rawBillJson
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiRecognitionDraft &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.sortIndex == this.sortIndex &&
          other.status == this.status &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.currencyCode == this.currencyCode &&
          other.happenedAt == this.happenedAt &&
          other.note == this.note &&
          other.ledgerId == this.ledgerId &&
          other.categoryId == this.categoryId &&
          other.categorySyncIdOverride == this.categorySyncIdOverride &&
          other.categoryName == this.categoryName &&
          other.accountId == this.accountId &&
          other.accountSyncIdOverride == this.accountSyncIdOverride &&
          other.accountName == this.accountName &&
          other.toAccountId == this.toAccountId &&
          other.toAccountSyncIdOverride == this.toAccountSyncIdOverride &&
          other.toAccountName == this.toAccountName &&
          other.attachSourceImage == this.attachSourceImage &&
          other.warningsJson == this.warningsJson &&
          other.confirmedTransactionId == this.confirmedTransactionId &&
          other.rawBillJson == this.rawBillJson);
}

class AiRecognitionDraftsCompanion extends UpdateCompanion<AiRecognitionDraft> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<int> sortIndex;
  final Value<String> status;
  final Value<String> type;
  final Value<double> amount;
  final Value<String?> currencyCode;
  final Value<DateTime> happenedAt;
  final Value<String?> note;
  final Value<int> ledgerId;
  final Value<int?> categoryId;
  final Value<String?> categorySyncIdOverride;
  final Value<String?> categoryName;
  final Value<int?> accountId;
  final Value<String?> accountSyncIdOverride;
  final Value<String?> accountName;
  final Value<int?> toAccountId;
  final Value<String?> toAccountSyncIdOverride;
  final Value<String?> toAccountName;
  final Value<bool> attachSourceImage;
  final Value<String> warningsJson;
  final Value<int?> confirmedTransactionId;
  final Value<String> rawBillJson;
  final Value<int> rowid;
  const AiRecognitionDraftsCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.status = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categorySyncIdOverride = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.accountId = const Value.absent(),
    this.accountSyncIdOverride = const Value.absent(),
    this.accountName = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.toAccountSyncIdOverride = const Value.absent(),
    this.toAccountName = const Value.absent(),
    this.attachSourceImage = const Value.absent(),
    this.warningsJson = const Value.absent(),
    this.confirmedTransactionId = const Value.absent(),
    this.rawBillJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiRecognitionDraftsCompanion.insert({
    required String id,
    required String taskId,
    this.sortIndex = const Value.absent(),
    required String status,
    required String type,
    required double amount,
    this.currencyCode = const Value.absent(),
    required DateTime happenedAt,
    this.note = const Value.absent(),
    required int ledgerId,
    this.categoryId = const Value.absent(),
    this.categorySyncIdOverride = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.accountId = const Value.absent(),
    this.accountSyncIdOverride = const Value.absent(),
    this.accountName = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.toAccountSyncIdOverride = const Value.absent(),
    this.toAccountName = const Value.absent(),
    this.attachSourceImage = const Value.absent(),
    this.warningsJson = const Value.absent(),
    this.confirmedTransactionId = const Value.absent(),
    this.rawBillJson = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        taskId = Value(taskId),
        status = Value(status),
        type = Value(type),
        amount = Value(amount),
        happenedAt = Value(happenedAt),
        ledgerId = Value(ledgerId);
  static Insertable<AiRecognitionDraft> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<int>? sortIndex,
    Expression<String>? status,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? currencyCode,
    Expression<DateTime>? happenedAt,
    Expression<String>? note,
    Expression<int>? ledgerId,
    Expression<int>? categoryId,
    Expression<String>? categorySyncIdOverride,
    Expression<String>? categoryName,
    Expression<int>? accountId,
    Expression<String>? accountSyncIdOverride,
    Expression<String>? accountName,
    Expression<int>? toAccountId,
    Expression<String>? toAccountSyncIdOverride,
    Expression<String>? toAccountName,
    Expression<bool>? attachSourceImage,
    Expression<String>? warningsJson,
    Expression<int>? confirmedTransactionId,
    Expression<String>? rawBillJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (status != null) 'status': status,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (note != null) 'note': note,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (categoryId != null) 'category_id': categoryId,
      if (categorySyncIdOverride != null)
        'category_sync_id_override': categorySyncIdOverride,
      if (categoryName != null) 'category_name': categoryName,
      if (accountId != null) 'account_id': accountId,
      if (accountSyncIdOverride != null)
        'account_sync_id_override': accountSyncIdOverride,
      if (accountName != null) 'account_name': accountName,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (toAccountSyncIdOverride != null)
        'to_account_sync_id_override': toAccountSyncIdOverride,
      if (toAccountName != null) 'to_account_name': toAccountName,
      if (attachSourceImage != null) 'attach_source_image': attachSourceImage,
      if (warningsJson != null) 'warnings_json': warningsJson,
      if (confirmedTransactionId != null)
        'confirmed_transaction_id': confirmedTransactionId,
      if (rawBillJson != null) 'raw_bill_json': rawBillJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiRecognitionDraftsCompanion copyWith(
      {Value<String>? id,
      Value<String>? taskId,
      Value<int>? sortIndex,
      Value<String>? status,
      Value<String>? type,
      Value<double>? amount,
      Value<String?>? currencyCode,
      Value<DateTime>? happenedAt,
      Value<String?>? note,
      Value<int>? ledgerId,
      Value<int?>? categoryId,
      Value<String?>? categorySyncIdOverride,
      Value<String?>? categoryName,
      Value<int?>? accountId,
      Value<String?>? accountSyncIdOverride,
      Value<String?>? accountName,
      Value<int?>? toAccountId,
      Value<String?>? toAccountSyncIdOverride,
      Value<String?>? toAccountName,
      Value<bool>? attachSourceImage,
      Value<String>? warningsJson,
      Value<int?>? confirmedTransactionId,
      Value<String>? rawBillJson,
      Value<int>? rowid}) {
    return AiRecognitionDraftsCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      sortIndex: sortIndex ?? this.sortIndex,
      status: status ?? this.status,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      happenedAt: happenedAt ?? this.happenedAt,
      note: note ?? this.note,
      ledgerId: ledgerId ?? this.ledgerId,
      categoryId: categoryId ?? this.categoryId,
      categorySyncIdOverride:
          categorySyncIdOverride ?? this.categorySyncIdOverride,
      categoryName: categoryName ?? this.categoryName,
      accountId: accountId ?? this.accountId,
      accountSyncIdOverride:
          accountSyncIdOverride ?? this.accountSyncIdOverride,
      accountName: accountName ?? this.accountName,
      toAccountId: toAccountId ?? this.toAccountId,
      toAccountSyncIdOverride:
          toAccountSyncIdOverride ?? this.toAccountSyncIdOverride,
      toAccountName: toAccountName ?? this.toAccountName,
      attachSourceImage: attachSourceImage ?? this.attachSourceImage,
      warningsJson: warningsJson ?? this.warningsJson,
      confirmedTransactionId:
          confirmedTransactionId ?? this.confirmedTransactionId,
      rawBillJson: rawBillJson ?? this.rawBillJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<DateTime>(happenedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categorySyncIdOverride.present) {
      map['category_sync_id_override'] =
          Variable<String>(categorySyncIdOverride.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (accountSyncIdOverride.present) {
      map['account_sync_id_override'] =
          Variable<String>(accountSyncIdOverride.value);
    }
    if (accountName.present) {
      map['account_name'] = Variable<String>(accountName.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (toAccountSyncIdOverride.present) {
      map['to_account_sync_id_override'] =
          Variable<String>(toAccountSyncIdOverride.value);
    }
    if (toAccountName.present) {
      map['to_account_name'] = Variable<String>(toAccountName.value);
    }
    if (attachSourceImage.present) {
      map['attach_source_image'] = Variable<bool>(attachSourceImage.value);
    }
    if (warningsJson.present) {
      map['warnings_json'] = Variable<String>(warningsJson.value);
    }
    if (confirmedTransactionId.present) {
      map['confirmed_transaction_id'] =
          Variable<int>(confirmedTransactionId.value);
    }
    if (rawBillJson.present) {
      map['raw_bill_json'] = Variable<String>(rawBillJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiRecognitionDraftsCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('status: $status, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('note: $note, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categorySyncIdOverride: $categorySyncIdOverride, ')
          ..write('categoryName: $categoryName, ')
          ..write('accountId: $accountId, ')
          ..write('accountSyncIdOverride: $accountSyncIdOverride, ')
          ..write('accountName: $accountName, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAccountSyncIdOverride: $toAccountSyncIdOverride, ')
          ..write('toAccountName: $toAccountName, ')
          ..write('attachSourceImage: $attachSourceImage, ')
          ..write('warningsJson: $warningsJson, ')
          ..write('confirmedTransactionId: $confirmedTransactionId, ')
          ..write('rawBillJson: $rawBillJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LegacyValuationNoticesTable extends LegacyValuationNotices
    with TableInfo<$LegacyValuationNoticesTable, LegacyValuationNotice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegacyValuationNoticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
      'account_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _preUpgradeInitialBalanceMeta =
      const VerificationMeta('preUpgradeInitialBalance');
  @override
  late final GeneratedColumn<double> preUpgradeInitialBalance =
      GeneratedColumn<double>('pre_upgrade_initial_balance', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _legacyFlowDeltaMeta =
      const VerificationMeta('legacyFlowDelta');
  @override
  late final GeneratedColumn<double> legacyFlowDelta = GeneratedColumn<double>(
      'legacy_flow_delta', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _legacyTxCountMeta =
      const VerificationMeta('legacyTxCount');
  @override
  late final GeneratedColumn<int> legacyTxCount = GeneratedColumn<int>(
      'legacy_tx_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        accountId,
        preUpgradeInitialBalance,
        legacyFlowDelta,
        legacyTxCount,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'legacy_valuation_notices';
  @override
  VerificationContext validateIntegrity(
      Insertable<LegacyValuationNotice> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('pre_upgrade_initial_balance')) {
      context.handle(
          _preUpgradeInitialBalanceMeta,
          preUpgradeInitialBalance.isAcceptableOrUnknown(
              data['pre_upgrade_initial_balance']!,
              _preUpgradeInitialBalanceMeta));
    } else if (isInserting) {
      context.missing(_preUpgradeInitialBalanceMeta);
    }
    if (data.containsKey('legacy_flow_delta')) {
      context.handle(
          _legacyFlowDeltaMeta,
          legacyFlowDelta.isAcceptableOrUnknown(
              data['legacy_flow_delta']!, _legacyFlowDeltaMeta));
    } else if (isInserting) {
      context.missing(_legacyFlowDeltaMeta);
    }
    if (data.containsKey('legacy_tx_count')) {
      context.handle(
          _legacyTxCountMeta,
          legacyTxCount.isAcceptableOrUnknown(
              data['legacy_tx_count']!, _legacyTxCountMeta));
    } else if (isInserting) {
      context.missing(_legacyTxCountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId};
  @override
  LegacyValuationNotice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegacyValuationNotice(
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}account_id'])!,
      preUpgradeInitialBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}pre_upgrade_initial_balance'])!,
      legacyFlowDelta: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}legacy_flow_delta'])!,
      legacyTxCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}legacy_tx_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $LegacyValuationNoticesTable createAlias(String alias) {
    return $LegacyValuationNoticesTable(attachedDatabase, alias);
  }
}

class LegacyValuationNotice extends DataClass
    implements Insertable<LegacyValuationNotice> {
  final int accountId;
  final double preUpgradeInitialBalance;
  final double legacyFlowDelta;
  final int legacyTxCount;
  final DateTime createdAt;
  const LegacyValuationNotice(
      {required this.accountId,
      required this.preUpgradeInitialBalance,
      required this.legacyFlowDelta,
      required this.legacyTxCount,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<int>(accountId);
    map['pre_upgrade_initial_balance'] =
        Variable<double>(preUpgradeInitialBalance);
    map['legacy_flow_delta'] = Variable<double>(legacyFlowDelta);
    map['legacy_tx_count'] = Variable<int>(legacyTxCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LegacyValuationNoticesCompanion toCompanion(bool nullToAbsent) {
    return LegacyValuationNoticesCompanion(
      accountId: Value(accountId),
      preUpgradeInitialBalance: Value(preUpgradeInitialBalance),
      legacyFlowDelta: Value(legacyFlowDelta),
      legacyTxCount: Value(legacyTxCount),
      createdAt: Value(createdAt),
    );
  }

  factory LegacyValuationNotice.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegacyValuationNotice(
      accountId: serializer.fromJson<int>(json['accountId']),
      preUpgradeInitialBalance:
          serializer.fromJson<double>(json['preUpgradeInitialBalance']),
      legacyFlowDelta: serializer.fromJson<double>(json['legacyFlowDelta']),
      legacyTxCount: serializer.fromJson<int>(json['legacyTxCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<int>(accountId),
      'preUpgradeInitialBalance':
          serializer.toJson<double>(preUpgradeInitialBalance),
      'legacyFlowDelta': serializer.toJson<double>(legacyFlowDelta),
      'legacyTxCount': serializer.toJson<int>(legacyTxCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LegacyValuationNotice copyWith(
          {int? accountId,
          double? preUpgradeInitialBalance,
          double? legacyFlowDelta,
          int? legacyTxCount,
          DateTime? createdAt}) =>
      LegacyValuationNotice(
        accountId: accountId ?? this.accountId,
        preUpgradeInitialBalance:
            preUpgradeInitialBalance ?? this.preUpgradeInitialBalance,
        legacyFlowDelta: legacyFlowDelta ?? this.legacyFlowDelta,
        legacyTxCount: legacyTxCount ?? this.legacyTxCount,
        createdAt: createdAt ?? this.createdAt,
      );
  LegacyValuationNotice copyWithCompanion(
      LegacyValuationNoticesCompanion data) {
    return LegacyValuationNotice(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      preUpgradeInitialBalance: data.preUpgradeInitialBalance.present
          ? data.preUpgradeInitialBalance.value
          : this.preUpgradeInitialBalance,
      legacyFlowDelta: data.legacyFlowDelta.present
          ? data.legacyFlowDelta.value
          : this.legacyFlowDelta,
      legacyTxCount: data.legacyTxCount.present
          ? data.legacyTxCount.value
          : this.legacyTxCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegacyValuationNotice(')
          ..write('accountId: $accountId, ')
          ..write('preUpgradeInitialBalance: $preUpgradeInitialBalance, ')
          ..write('legacyFlowDelta: $legacyFlowDelta, ')
          ..write('legacyTxCount: $legacyTxCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, preUpgradeInitialBalance,
      legacyFlowDelta, legacyTxCount, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LegacyValuationNotice &&
          other.accountId == this.accountId &&
          other.preUpgradeInitialBalance == this.preUpgradeInitialBalance &&
          other.legacyFlowDelta == this.legacyFlowDelta &&
          other.legacyTxCount == this.legacyTxCount &&
          other.createdAt == this.createdAt);
}

class LegacyValuationNoticesCompanion
    extends UpdateCompanion<LegacyValuationNotice> {
  final Value<int> accountId;
  final Value<double> preUpgradeInitialBalance;
  final Value<double> legacyFlowDelta;
  final Value<int> legacyTxCount;
  final Value<DateTime> createdAt;
  const LegacyValuationNoticesCompanion({
    this.accountId = const Value.absent(),
    this.preUpgradeInitialBalance = const Value.absent(),
    this.legacyFlowDelta = const Value.absent(),
    this.legacyTxCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LegacyValuationNoticesCompanion.insert({
    this.accountId = const Value.absent(),
    required double preUpgradeInitialBalance,
    required double legacyFlowDelta,
    required int legacyTxCount,
    this.createdAt = const Value.absent(),
  })  : preUpgradeInitialBalance = Value(preUpgradeInitialBalance),
        legacyFlowDelta = Value(legacyFlowDelta),
        legacyTxCount = Value(legacyTxCount);
  static Insertable<LegacyValuationNotice> custom({
    Expression<int>? accountId,
    Expression<double>? preUpgradeInitialBalance,
    Expression<double>? legacyFlowDelta,
    Expression<int>? legacyTxCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (preUpgradeInitialBalance != null)
        'pre_upgrade_initial_balance': preUpgradeInitialBalance,
      if (legacyFlowDelta != null) 'legacy_flow_delta': legacyFlowDelta,
      if (legacyTxCount != null) 'legacy_tx_count': legacyTxCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LegacyValuationNoticesCompanion copyWith(
      {Value<int>? accountId,
      Value<double>? preUpgradeInitialBalance,
      Value<double>? legacyFlowDelta,
      Value<int>? legacyTxCount,
      Value<DateTime>? createdAt}) {
    return LegacyValuationNoticesCompanion(
      accountId: accountId ?? this.accountId,
      preUpgradeInitialBalance:
          preUpgradeInitialBalance ?? this.preUpgradeInitialBalance,
      legacyFlowDelta: legacyFlowDelta ?? this.legacyFlowDelta,
      legacyTxCount: legacyTxCount ?? this.legacyTxCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (preUpgradeInitialBalance.present) {
      map['pre_upgrade_initial_balance'] =
          Variable<double>(preUpgradeInitialBalance.value);
    }
    if (legacyFlowDelta.present) {
      map['legacy_flow_delta'] = Variable<double>(legacyFlowDelta.value);
    }
    if (legacyTxCount.present) {
      map['legacy_tx_count'] = Variable<int>(legacyTxCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegacyValuationNoticesCompanion(')
          ..write('accountId: $accountId, ')
          ..write('preUpgradeInitialBalance: $preUpgradeInitialBalance, ')
          ..write('legacyFlowDelta: $legacyFlowDelta, ')
          ..write('legacyTxCount: $legacyTxCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$BeeDatabase extends GeneratedDatabase {
  _$BeeDatabase(QueryExecutor e) : super(e);
  $BeeDatabaseManager get managers => $BeeDatabaseManager(this);
  late final $LedgersTable ledgers = $LedgersTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $RecurringTransactionsTable recurringTransactions =
      $RecurringTransactionsTable(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $AgentMemoriesTable agentMemories = $AgentMemoriesTable(this);
  late final $AgentConversationSummariesTable agentConversationSummaries =
      $AgentConversationSummariesTable(this);
  late final $AgentRunsTable agentRuns = $AgentRunsTable(this);
  late final $AgentToolCallsTable agentToolCalls = $AgentToolCallsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $TransactionTagsTable transactionTags =
      $TransactionTagsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $TransactionAttachmentsTable transactionAttachments =
      $TransactionAttachmentsTable(this);
  late final $LocalChangesTable localChanges = $LocalChangesTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $LedgerMembersTable ledgerMembers = $LedgerMembersTable(this);
  late final $SharedLedgerCategoriesTable sharedLedgerCategories =
      $SharedLedgerCategoriesTable(this);
  late final $SharedLedgerAccountsTable sharedLedgerAccounts =
      $SharedLedgerAccountsTable(this);
  late final $SharedLedgerTagsTable sharedLedgerTags =
      $SharedLedgerTagsTable(this);
  late final $TransactionTagOverridesTable transactionTagOverrides =
      $TransactionTagOverridesTable(this);
  late final $SyncPullErrorsTable syncPullErrors = $SyncPullErrorsTable(this);
  late final $PendingTransactionMovesTable pendingTransactionMoves =
      $PendingTransactionMovesTable(this);
  late final $ExchangeRatesTable exchangeRates = $ExchangeRatesTable(this);
  late final $ExchangeRateOverridesTable exchangeRateOverrides =
      $ExchangeRateOverridesTable(this);
  late final $AiRecognitionTasksTable aiRecognitionTasks =
      $AiRecognitionTasksTable(this);
  late final $AiRecognitionDraftsTable aiRecognitionDrafts =
      $AiRecognitionDraftsTable(this);
  late final $LegacyValuationNoticesTable legacyValuationNotices =
      $LegacyValuationNoticesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        ledgers,
        accounts,
        categories,
        transactions,
        recurringTransactions,
        conversations,
        messages,
        agentMemories,
        agentConversationSummaries,
        agentRuns,
        agentToolCalls,
        tags,
        transactionTags,
        budgets,
        transactionAttachments,
        localChanges,
        syncState,
        ledgerMembers,
        sharedLedgerCategories,
        sharedLedgerAccounts,
        sharedLedgerTags,
        transactionTagOverrides,
        syncPullErrors,
        pendingTransactionMoves,
        exchangeRates,
        exchangeRateOverrides,
        aiRecognitionTasks,
        aiRecognitionDrafts,
        legacyValuationNotices
      ];
}

typedef $$LedgersTableCreateCompanionBuilder = LedgersCompanion Function({
  Value<int> id,
  required String name,
  Value<String> currency,
  Value<String> type,
  Value<DateTime> createdAt,
  Value<String?> syncId,
  Value<String> myRole,
  Value<int> memberCount,
  Value<bool> isShared,
  Value<String?> ownerUserId,
  Value<int> monthStartDay,
});
typedef $$LedgersTableUpdateCompanionBuilder = LedgersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> currency,
  Value<String> type,
  Value<DateTime> createdAt,
  Value<String?> syncId,
  Value<String> myRole,
  Value<int> memberCount,
  Value<bool> isShared,
  Value<String?> ownerUserId,
  Value<int> monthStartDay,
});

class $$LedgersTableFilterComposer
    extends Composer<_$BeeDatabase, $LedgersTable> {
  $$LedgersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get myRole => $composableBuilder(
      column: $table.myRole, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isShared => $composableBuilder(
      column: $table.isShared, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthStartDay => $composableBuilder(
      column: $table.monthStartDay, builder: (column) => ColumnFilters(column));
}

class $$LedgersTableOrderingComposer
    extends Composer<_$BeeDatabase, $LedgersTable> {
  $$LedgersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get myRole => $composableBuilder(
      column: $table.myRole, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isShared => $composableBuilder(
      column: $table.isShared, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthStartDay => $composableBuilder(
      column: $table.monthStartDay,
      builder: (column) => ColumnOrderings(column));
}

class $$LedgersTableAnnotationComposer
    extends Composer<_$BeeDatabase, $LedgersTable> {
  $$LedgersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get myRole =>
      $composableBuilder(column: $table.myRole, builder: (column) => column);

  GeneratedColumn<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => column);

  GeneratedColumn<bool> get isShared =>
      $composableBuilder(column: $table.isShared, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => column);

  GeneratedColumn<int> get monthStartDay => $composableBuilder(
      column: $table.monthStartDay, builder: (column) => column);
}

class $$LedgersTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $LedgersTable,
    Ledger,
    $$LedgersTableFilterComposer,
    $$LedgersTableOrderingComposer,
    $$LedgersTableAnnotationComposer,
    $$LedgersTableCreateCompanionBuilder,
    $$LedgersTableUpdateCompanionBuilder,
    (Ledger, BaseReferences<_$BeeDatabase, $LedgersTable, Ledger>),
    Ledger,
    PrefetchHooks Function()> {
  $$LedgersTableTableManager(_$BeeDatabase db, $LedgersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String> myRole = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<bool> isShared = const Value.absent(),
            Value<String?> ownerUserId = const Value.absent(),
            Value<int> monthStartDay = const Value.absent(),
          }) =>
              LedgersCompanion(
            id: id,
            name: name,
            currency: currency,
            type: type,
            createdAt: createdAt,
            syncId: syncId,
            myRole: myRole,
            memberCount: memberCount,
            isShared: isShared,
            ownerUserId: ownerUserId,
            monthStartDay: monthStartDay,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> currency = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String> myRole = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<bool> isShared = const Value.absent(),
            Value<String?> ownerUserId = const Value.absent(),
            Value<int> monthStartDay = const Value.absent(),
          }) =>
              LedgersCompanion.insert(
            id: id,
            name: name,
            currency: currency,
            type: type,
            createdAt: createdAt,
            syncId: syncId,
            myRole: myRole,
            memberCount: memberCount,
            isShared: isShared,
            ownerUserId: ownerUserId,
            monthStartDay: monthStartDay,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LedgersTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $LedgersTable,
    Ledger,
    $$LedgersTableFilterComposer,
    $$LedgersTableOrderingComposer,
    $$LedgersTableAnnotationComposer,
    $$LedgersTableCreateCompanionBuilder,
    $$LedgersTableUpdateCompanionBuilder,
    (Ledger, BaseReferences<_$BeeDatabase, $LedgersTable, Ledger>),
    Ledger,
    PrefetchHooks Function()>;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required int ledgerId,
  required String name,
  Value<String> type,
  Value<String> currency,
  Value<double> initialBalance,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<int> sortOrder,
  Value<double?> creditLimit,
  Value<int?> billingDay,
  Value<int?> paymentDueDay,
  Value<String?> bankName,
  Value<String?> cardLastFour,
  Value<String?> note,
  Value<String?> syncId,
  Value<bool> hidden,
  Value<bool> excludeFromTotal,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<int> ledgerId,
  Value<String> name,
  Value<String> type,
  Value<String> currency,
  Value<double> initialBalance,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<int> sortOrder,
  Value<double?> creditLimit,
  Value<int?> billingDay,
  Value<int?> paymentDueDay,
  Value<String?> bankName,
  Value<String?> cardLastFour,
  Value<String?> note,
  Value<String?> syncId,
  Value<bool> hidden,
  Value<bool> excludeFromTotal,
});

class $$AccountsTableFilterComposer
    extends Composer<_$BeeDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnFilters(column));
}

class $$AccountsTableOrderingComposer
    extends Composer<_$BeeDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnOrderings(column));
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => column);

  GeneratedColumn<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal, builder: (column) => column);
}

class $$AccountsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AccountsTable,
    Account,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (Account, BaseReferences<_$BeeDatabase, $AccountsTable, Account>),
    Account,
    PrefetchHooks Function()> {
  $$AccountsTableTableManager(_$BeeDatabase db, $AccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> initialBalance = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<int?> billingDay = const Value.absent(),
            Value<int?> paymentDueDay = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> cardLastFour = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> excludeFromTotal = const Value.absent(),
          }) =>
              AccountsCompanion(
            id: id,
            ledgerId: ledgerId,
            name: name,
            type: type,
            currency: currency,
            initialBalance: initialBalance,
            createdAt: createdAt,
            updatedAt: updatedAt,
            sortOrder: sortOrder,
            creditLimit: creditLimit,
            billingDay: billingDay,
            paymentDueDay: paymentDueDay,
            bankName: bankName,
            cardLastFour: cardLastFour,
            note: note,
            syncId: syncId,
            hidden: hidden,
            excludeFromTotal: excludeFromTotal,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int ledgerId,
            required String name,
            Value<String> type = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> initialBalance = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<int?> billingDay = const Value.absent(),
            Value<int?> paymentDueDay = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> cardLastFour = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> excludeFromTotal = const Value.absent(),
          }) =>
              AccountsCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            name: name,
            type: type,
            currency: currency,
            initialBalance: initialBalance,
            createdAt: createdAt,
            updatedAt: updatedAt,
            sortOrder: sortOrder,
            creditLimit: creditLimit,
            billingDay: billingDay,
            paymentDueDay: paymentDueDay,
            bankName: bankName,
            cardLastFour: cardLastFour,
            note: note,
            syncId: syncId,
            hidden: hidden,
            excludeFromTotal: excludeFromTotal,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AccountsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AccountsTable,
    Account,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (Account, BaseReferences<_$BeeDatabase, $AccountsTable, Account>),
    Account,
    PrefetchHooks Function()>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  required String kind,
  Value<String?> icon,
  Value<int> sortOrder,
  Value<int?> parentId,
  Value<int> level,
  Value<String> iconType,
  Value<String?> customIconPath,
  Value<String?> communityIconId,
  Value<String?> syncId,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> kind,
  Value<String?> icon,
  Value<int> sortOrder,
  Value<int?> parentId,
  Value<int> level,
  Value<String> iconType,
  Value<String?> customIconPath,
  Value<String?> communityIconId,
  Value<String?> syncId,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$BeeDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconType => $composableBuilder(
      column: $table.iconType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customIconPath => $composableBuilder(
      column: $table.customIconPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get communityIconId => $composableBuilder(
      column: $table.communityIconId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$BeeDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconType => $composableBuilder(
      column: $table.iconType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customIconPath => $composableBuilder(
      column: $table.customIconPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get communityIconId => $composableBuilder(
      column: $table.communityIconId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get iconType =>
      $composableBuilder(column: $table.iconType, builder: (column) => column);

  GeneratedColumn<String> get customIconPath => $composableBuilder(
      column: $table.customIconPath, builder: (column) => column);

  GeneratedColumn<String> get communityIconId => $composableBuilder(
      column: $table.communityIconId, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category, BaseReferences<_$BeeDatabase, $CategoriesTable, Category>),
    Category,
    PrefetchHooks Function()> {
  $$CategoriesTableTableManager(_$BeeDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> icon = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int?> parentId = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String> iconType = const Value.absent(),
            Value<String?> customIconPath = const Value.absent(),
            Value<String?> communityIconId = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            name: name,
            kind: kind,
            icon: icon,
            sortOrder: sortOrder,
            parentId: parentId,
            level: level,
            iconType: iconType,
            customIconPath: customIconPath,
            communityIconId: communityIconId,
            syncId: syncId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String kind,
            Value<String?> icon = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int?> parentId = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String> iconType = const Value.absent(),
            Value<String?> customIconPath = const Value.absent(),
            Value<String?> communityIconId = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            name: name,
            kind: kind,
            icon: icon,
            sortOrder: sortOrder,
            parentId: parentId,
            level: level,
            iconType: iconType,
            customIconPath: customIconPath,
            communityIconId: communityIconId,
            syncId: syncId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category, BaseReferences<_$BeeDatabase, $CategoriesTable, Category>),
    Category,
    PrefetchHooks Function()>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  required int ledgerId,
  required String type,
  required double amount,
  Value<int?> categoryId,
  Value<int?> accountId,
  Value<int?> toAccountId,
  Value<DateTime> happenedAt,
  Value<String?> note,
  Value<int?> recurringId,
  Value<String?> syncId,
  Value<String?> createdByUserId,
  Value<String?> lastEditedByUserId,
  Value<String?> categorySyncIdOverride,
  Value<String?> accountSyncIdOverride,
  Value<String?> toAccountSyncIdOverride,
  Value<String?> tagSyncIdsOverride,
  Value<bool> excludeFromStats,
  Value<bool> excludeFromBudget,
  Value<String?> currencyCode,
  Value<double?> nativeAmount,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  Value<int> ledgerId,
  Value<String> type,
  Value<double> amount,
  Value<int?> categoryId,
  Value<int?> accountId,
  Value<int?> toAccountId,
  Value<DateTime> happenedAt,
  Value<String?> note,
  Value<int?> recurringId,
  Value<String?> syncId,
  Value<String?> createdByUserId,
  Value<String?> lastEditedByUserId,
  Value<String?> categorySyncIdOverride,
  Value<String?> accountSyncIdOverride,
  Value<String?> toAccountSyncIdOverride,
  Value<String?> tagSyncIdsOverride,
  Value<bool> excludeFromStats,
  Value<bool> excludeFromBudget,
  Value<String?> currencyCode,
  Value<double?> nativeAmount,
});

class $$TransactionsTableFilterComposer
    extends Composer<_$BeeDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdByUserId => $composableBuilder(
      column: $table.createdByUserId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastEditedByUserId => $composableBuilder(
      column: $table.lastEditedByUserId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagSyncIdsOverride => $composableBuilder(
      column: $table.tagSyncIdsOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get excludeFromStats => $composableBuilder(
      column: $table.excludeFromStats,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get excludeFromBudget => $composableBuilder(
      column: $table.excludeFromBudget,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get nativeAmount => $composableBuilder(
      column: $table.nativeAmount, builder: (column) => ColumnFilters(column));
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$BeeDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdByUserId => $composableBuilder(
      column: $table.createdByUserId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastEditedByUserId => $composableBuilder(
      column: $table.lastEditedByUserId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagSyncIdsOverride => $composableBuilder(
      column: $table.tagSyncIdsOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get excludeFromStats => $composableBuilder(
      column: $table.excludeFromStats,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get excludeFromBudget => $composableBuilder(
      column: $table.excludeFromBudget,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get nativeAmount => $composableBuilder(
      column: $table.nativeAmount,
      builder: (column) => ColumnOrderings(column));
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get createdByUserId => $composableBuilder(
      column: $table.createdByUserId, builder: (column) => column);

  GeneratedColumn<String> get lastEditedByUserId => $composableBuilder(
      column: $table.lastEditedByUserId, builder: (column) => column);

  GeneratedColumn<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get tagSyncIdsOverride => $composableBuilder(
      column: $table.tagSyncIdsOverride, builder: (column) => column);

  GeneratedColumn<bool> get excludeFromStats => $composableBuilder(
      column: $table.excludeFromStats, builder: (column) => column);

  GeneratedColumn<bool> get excludeFromBudget => $composableBuilder(
      column: $table.excludeFromBudget, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<double> get nativeAmount => $composableBuilder(
      column: $table.nativeAmount, builder: (column) => column);
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      Transaction,
      BaseReferences<_$BeeDatabase, $TransactionsTable, Transaction>
    ),
    Transaction,
    PrefetchHooks Function()> {
  $$TransactionsTableTableManager(_$BeeDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<DateTime> happenedAt = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int?> recurringId = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String?> createdByUserId = const Value.absent(),
            Value<String?> lastEditedByUserId = const Value.absent(),
            Value<String?> categorySyncIdOverride = const Value.absent(),
            Value<String?> accountSyncIdOverride = const Value.absent(),
            Value<String?> toAccountSyncIdOverride = const Value.absent(),
            Value<String?> tagSyncIdsOverride = const Value.absent(),
            Value<bool> excludeFromStats = const Value.absent(),
            Value<bool> excludeFromBudget = const Value.absent(),
            Value<String?> currencyCode = const Value.absent(),
            Value<double?> nativeAmount = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            ledgerId: ledgerId,
            type: type,
            amount: amount,
            categoryId: categoryId,
            accountId: accountId,
            toAccountId: toAccountId,
            happenedAt: happenedAt,
            note: note,
            recurringId: recurringId,
            syncId: syncId,
            createdByUserId: createdByUserId,
            lastEditedByUserId: lastEditedByUserId,
            categorySyncIdOverride: categorySyncIdOverride,
            accountSyncIdOverride: accountSyncIdOverride,
            toAccountSyncIdOverride: toAccountSyncIdOverride,
            tagSyncIdsOverride: tagSyncIdsOverride,
            excludeFromStats: excludeFromStats,
            excludeFromBudget: excludeFromBudget,
            currencyCode: currencyCode,
            nativeAmount: nativeAmount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int ledgerId,
            required String type,
            required double amount,
            Value<int?> categoryId = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<DateTime> happenedAt = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int?> recurringId = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String?> createdByUserId = const Value.absent(),
            Value<String?> lastEditedByUserId = const Value.absent(),
            Value<String?> categorySyncIdOverride = const Value.absent(),
            Value<String?> accountSyncIdOverride = const Value.absent(),
            Value<String?> toAccountSyncIdOverride = const Value.absent(),
            Value<String?> tagSyncIdsOverride = const Value.absent(),
            Value<bool> excludeFromStats = const Value.absent(),
            Value<bool> excludeFromBudget = const Value.absent(),
            Value<String?> currencyCode = const Value.absent(),
            Value<double?> nativeAmount = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            type: type,
            amount: amount,
            categoryId: categoryId,
            accountId: accountId,
            toAccountId: toAccountId,
            happenedAt: happenedAt,
            note: note,
            recurringId: recurringId,
            syncId: syncId,
            createdByUserId: createdByUserId,
            lastEditedByUserId: lastEditedByUserId,
            categorySyncIdOverride: categorySyncIdOverride,
            accountSyncIdOverride: accountSyncIdOverride,
            toAccountSyncIdOverride: toAccountSyncIdOverride,
            tagSyncIdsOverride: tagSyncIdsOverride,
            excludeFromStats: excludeFromStats,
            excludeFromBudget: excludeFromBudget,
            currencyCode: currencyCode,
            nativeAmount: nativeAmount,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      Transaction,
      BaseReferences<_$BeeDatabase, $TransactionsTable, Transaction>
    ),
    Transaction,
    PrefetchHooks Function()>;
typedef $$RecurringTransactionsTableCreateCompanionBuilder
    = RecurringTransactionsCompanion Function({
  Value<String?> cloudHandoffKey,
  Value<String?> cloudHandoffScope,
  Value<String?> cloudHandoffIssue,
  Value<String?> cloudRuleId,
  Value<int> id,
  required int ledgerId,
  required String type,
  required double amount,
  Value<int?> categoryId,
  Value<int?> accountId,
  Value<int?> toAccountId,
  Value<String?> note,
  Value<String?> tagSyncIdsJson,
  Value<String?> currencyCode,
  required String frequency,
  Value<int> interval,
  Value<int?> dayOfMonth,
  Value<int?> dayOfWeek,
  Value<int?> monthOfYear,
  required DateTime startDate,
  Value<DateTime?> endDate,
  Value<DateTime?> lastGeneratedDate,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$RecurringTransactionsTableUpdateCompanionBuilder
    = RecurringTransactionsCompanion Function({
  Value<String?> cloudHandoffKey,
  Value<String?> cloudHandoffScope,
  Value<String?> cloudHandoffIssue,
  Value<String?> cloudRuleId,
  Value<int> id,
  Value<int> ledgerId,
  Value<String> type,
  Value<double> amount,
  Value<int?> categoryId,
  Value<int?> accountId,
  Value<int?> toAccountId,
  Value<String?> note,
  Value<String?> tagSyncIdsJson,
  Value<String?> currencyCode,
  Value<String> frequency,
  Value<int> interval,
  Value<int?> dayOfMonth,
  Value<int?> dayOfWeek,
  Value<int?> monthOfYear,
  Value<DateTime> startDate,
  Value<DateTime?> endDate,
  Value<DateTime?> lastGeneratedDate,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$RecurringTransactionsTableFilterComposer
    extends Composer<_$BeeDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cloudHandoffKey => $composableBuilder(
      column: $table.cloudHandoffKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudHandoffScope => $composableBuilder(
      column: $table.cloudHandoffScope,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudHandoffIssue => $composableBuilder(
      column: $table.cloudHandoffIssue,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudRuleId => $composableBuilder(
      column: $table.cloudRuleId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagSyncIdsJson => $composableBuilder(
      column: $table.tagSyncIdsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get interval => $composableBuilder(
      column: $table.interval, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthOfYear => $composableBuilder(
      column: $table.monthOfYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastGeneratedDate => $composableBuilder(
      column: $table.lastGeneratedDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RecurringTransactionsTableOrderingComposer
    extends Composer<_$BeeDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cloudHandoffKey => $composableBuilder(
      column: $table.cloudHandoffKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudHandoffScope => $composableBuilder(
      column: $table.cloudHandoffScope,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudHandoffIssue => $composableBuilder(
      column: $table.cloudHandoffIssue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudRuleId => $composableBuilder(
      column: $table.cloudRuleId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagSyncIdsJson => $composableBuilder(
      column: $table.tagSyncIdsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get interval => $composableBuilder(
      column: $table.interval, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthOfYear => $composableBuilder(
      column: $table.monthOfYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastGeneratedDate => $composableBuilder(
      column: $table.lastGeneratedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RecurringTransactionsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cloudHandoffKey => $composableBuilder(
      column: $table.cloudHandoffKey, builder: (column) => column);

  GeneratedColumn<String> get cloudHandoffScope => $composableBuilder(
      column: $table.cloudHandoffScope, builder: (column) => column);

  GeneratedColumn<String> get cloudHandoffIssue => $composableBuilder(
      column: $table.cloudHandoffIssue, builder: (column) => column);

  GeneratedColumn<String> get cloudRuleId => $composableBuilder(
      column: $table.cloudRuleId, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get tagSyncIdsJson => $composableBuilder(
      column: $table.tagSyncIdsJson, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<int> get interval =>
      $composableBuilder(column: $table.interval, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => column);

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<int> get monthOfYear => $composableBuilder(
      column: $table.monthOfYear, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastGeneratedDate => $composableBuilder(
      column: $table.lastGeneratedDate, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RecurringTransactionsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $RecurringTransactionsTable,
    RecurringTransaction,
    $$RecurringTransactionsTableFilterComposer,
    $$RecurringTransactionsTableOrderingComposer,
    $$RecurringTransactionsTableAnnotationComposer,
    $$RecurringTransactionsTableCreateCompanionBuilder,
    $$RecurringTransactionsTableUpdateCompanionBuilder,
    (
      RecurringTransaction,
      BaseReferences<_$BeeDatabase, $RecurringTransactionsTable,
          RecurringTransaction>
    ),
    RecurringTransaction,
    PrefetchHooks Function()> {
  $$RecurringTransactionsTableTableManager(
      _$BeeDatabase db, $RecurringTransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTransactionsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringTransactionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringTransactionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String?> cloudHandoffKey = const Value.absent(),
            Value<String?> cloudHandoffScope = const Value.absent(),
            Value<String?> cloudHandoffIssue = const Value.absent(),
            Value<String?> cloudRuleId = const Value.absent(),
            Value<int> id = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> tagSyncIdsJson = const Value.absent(),
            Value<String?> currencyCode = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int?> dayOfMonth = const Value.absent(),
            Value<int?> dayOfWeek = const Value.absent(),
            Value<int?> monthOfYear = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<DateTime?> lastGeneratedDate = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              RecurringTransactionsCompanion(
            cloudHandoffKey: cloudHandoffKey,
            cloudHandoffScope: cloudHandoffScope,
            cloudHandoffIssue: cloudHandoffIssue,
            cloudRuleId: cloudRuleId,
            id: id,
            ledgerId: ledgerId,
            type: type,
            amount: amount,
            categoryId: categoryId,
            accountId: accountId,
            toAccountId: toAccountId,
            note: note,
            tagSyncIdsJson: tagSyncIdsJson,
            currencyCode: currencyCode,
            frequency: frequency,
            interval: interval,
            dayOfMonth: dayOfMonth,
            dayOfWeek: dayOfWeek,
            monthOfYear: monthOfYear,
            startDate: startDate,
            endDate: endDate,
            lastGeneratedDate: lastGeneratedDate,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<String?> cloudHandoffKey = const Value.absent(),
            Value<String?> cloudHandoffScope = const Value.absent(),
            Value<String?> cloudHandoffIssue = const Value.absent(),
            Value<String?> cloudRuleId = const Value.absent(),
            Value<int> id = const Value.absent(),
            required int ledgerId,
            required String type,
            required double amount,
            Value<int?> categoryId = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> tagSyncIdsJson = const Value.absent(),
            Value<String?> currencyCode = const Value.absent(),
            required String frequency,
            Value<int> interval = const Value.absent(),
            Value<int?> dayOfMonth = const Value.absent(),
            Value<int?> dayOfWeek = const Value.absent(),
            Value<int?> monthOfYear = const Value.absent(),
            required DateTime startDate,
            Value<DateTime?> endDate = const Value.absent(),
            Value<DateTime?> lastGeneratedDate = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              RecurringTransactionsCompanion.insert(
            cloudHandoffKey: cloudHandoffKey,
            cloudHandoffScope: cloudHandoffScope,
            cloudHandoffIssue: cloudHandoffIssue,
            cloudRuleId: cloudRuleId,
            id: id,
            ledgerId: ledgerId,
            type: type,
            amount: amount,
            categoryId: categoryId,
            accountId: accountId,
            toAccountId: toAccountId,
            note: note,
            tagSyncIdsJson: tagSyncIdsJson,
            currencyCode: currencyCode,
            frequency: frequency,
            interval: interval,
            dayOfMonth: dayOfMonth,
            dayOfWeek: dayOfWeek,
            monthOfYear: monthOfYear,
            startDate: startDate,
            endDate: endDate,
            lastGeneratedDate: lastGeneratedDate,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RecurringTransactionsTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $RecurringTransactionsTable,
        RecurringTransaction,
        $$RecurringTransactionsTableFilterComposer,
        $$RecurringTransactionsTableOrderingComposer,
        $$RecurringTransactionsTableAnnotationComposer,
        $$RecurringTransactionsTableCreateCompanionBuilder,
        $$RecurringTransactionsTableUpdateCompanionBuilder,
        (
          RecurringTransaction,
          BaseReferences<_$BeeDatabase, $RecurringTransactionsTable,
              RecurringTransaction>
        ),
        RecurringTransaction,
        PrefetchHooks Function()>;
typedef $$ConversationsTableCreateCompanionBuilder = ConversationsCompanion
    Function({
  Value<int> id,
  Value<int?> ledgerId,
  Value<String> title,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ConversationsTableUpdateCompanionBuilder = ConversationsCompanion
    Function({
  Value<int> id,
  Value<int?> ledgerId,
  Value<String> title,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$ConversationsTableFilterComposer
    extends Composer<_$BeeDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$BeeDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConversationsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $ConversationsTable,
    Conversation,
    $$ConversationsTableFilterComposer,
    $$ConversationsTableOrderingComposer,
    $$ConversationsTableAnnotationComposer,
    $$ConversationsTableCreateCompanionBuilder,
    $$ConversationsTableUpdateCompanionBuilder,
    (
      Conversation,
      BaseReferences<_$BeeDatabase, $ConversationsTable, Conversation>
    ),
    Conversation,
    PrefetchHooks Function()> {
  $$ConversationsTableTableManager(_$BeeDatabase db, $ConversationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ConversationsCompanion(
            id: id,
            ledgerId: ledgerId,
            title: title,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ConversationsCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            title: title,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ConversationsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $ConversationsTable,
    Conversation,
    $$ConversationsTableFilterComposer,
    $$ConversationsTableOrderingComposer,
    $$ConversationsTableAnnotationComposer,
    $$ConversationsTableCreateCompanionBuilder,
    $$ConversationsTableUpdateCompanionBuilder,
    (
      Conversation,
      BaseReferences<_$BeeDatabase, $ConversationsTable, Conversation>
    ),
    Conversation,
    PrefetchHooks Function()>;
typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  required int conversationId,
  required String role,
  required String content,
  required String messageType,
  Value<String?> metadata,
  Value<int?> transactionId,
  Value<DateTime> createdAt,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  Value<int> conversationId,
  Value<String> role,
  Value<String> content,
  Value<String> messageType,
  Value<String?> metadata,
  Value<int?> transactionId,
  Value<DateTime> createdAt,
});

class $$MessagesTableFilterComposer
    extends Composer<_$BeeDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get conversationId => $composableBuilder(
      column: $table.conversationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadata => $composableBuilder(
      column: $table.metadata, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$MessagesTableOrderingComposer
    extends Composer<_$BeeDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get conversationId => $composableBuilder(
      column: $table.conversationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadata => $composableBuilder(
      column: $table.metadata, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get conversationId => $composableBuilder(
      column: $table.conversationId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => column);

  GeneratedColumn<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MessagesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $MessagesTable,
    Message,
    $$MessagesTableFilterComposer,
    $$MessagesTableOrderingComposer,
    $$MessagesTableAnnotationComposer,
    $$MessagesTableCreateCompanionBuilder,
    $$MessagesTableUpdateCompanionBuilder,
    (Message, BaseReferences<_$BeeDatabase, $MessagesTable, Message>),
    Message,
    PrefetchHooks Function()> {
  $$MessagesTableTableManager(_$BeeDatabase db, $MessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> conversationId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> messageType = const Value.absent(),
            Value<String?> metadata = const Value.absent(),
            Value<int?> transactionId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              MessagesCompanion(
            id: id,
            conversationId: conversationId,
            role: role,
            content: content,
            messageType: messageType,
            metadata: metadata,
            transactionId: transactionId,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int conversationId,
            required String role,
            required String content,
            required String messageType,
            Value<String?> metadata = const Value.absent(),
            Value<int?> transactionId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              MessagesCompanion.insert(
            id: id,
            conversationId: conversationId,
            role: role,
            content: content,
            messageType: messageType,
            metadata: metadata,
            transactionId: transactionId,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MessagesTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $MessagesTable,
    Message,
    $$MessagesTableFilterComposer,
    $$MessagesTableOrderingComposer,
    $$MessagesTableAnnotationComposer,
    $$MessagesTableCreateCompanionBuilder,
    $$MessagesTableUpdateCompanionBuilder,
    (Message, BaseReferences<_$BeeDatabase, $MessagesTable, Message>),
    Message,
    PrefetchHooks Function()>;
typedef $$AgentMemoriesTableCreateCompanionBuilder = AgentMemoriesCompanion
    Function({
  Value<int> id,
  Value<int?> ledgerId,
  required String kind,
  required String content,
  Value<String?> keywords,
  Value<int?> sourceMessageId,
  Value<String> status,
  Value<DateTime?> expiresAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$AgentMemoriesTableUpdateCompanionBuilder = AgentMemoriesCompanion
    Function({
  Value<int> id,
  Value<int?> ledgerId,
  Value<String> kind,
  Value<String> content,
  Value<String?> keywords,
  Value<int?> sourceMessageId,
  Value<String> status,
  Value<DateTime?> expiresAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$AgentMemoriesTableFilterComposer
    extends Composer<_$BeeDatabase, $AgentMemoriesTable> {
  $$AgentMemoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keywords => $composableBuilder(
      column: $table.keywords, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sourceMessageId => $composableBuilder(
      column: $table.sourceMessageId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AgentMemoriesTableOrderingComposer
    extends Composer<_$BeeDatabase, $AgentMemoriesTable> {
  $$AgentMemoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keywords => $composableBuilder(
      column: $table.keywords, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sourceMessageId => $composableBuilder(
      column: $table.sourceMessageId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AgentMemoriesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AgentMemoriesTable> {
  $$AgentMemoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get keywords =>
      $composableBuilder(column: $table.keywords, builder: (column) => column);

  GeneratedColumn<int> get sourceMessageId => $composableBuilder(
      column: $table.sourceMessageId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AgentMemoriesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AgentMemoriesTable,
    AgentMemory,
    $$AgentMemoriesTableFilterComposer,
    $$AgentMemoriesTableOrderingComposer,
    $$AgentMemoriesTableAnnotationComposer,
    $$AgentMemoriesTableCreateCompanionBuilder,
    $$AgentMemoriesTableUpdateCompanionBuilder,
    (
      AgentMemory,
      BaseReferences<_$BeeDatabase, $AgentMemoriesTable, AgentMemory>
    ),
    AgentMemory,
    PrefetchHooks Function()> {
  $$AgentMemoriesTableTableManager(_$BeeDatabase db, $AgentMemoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentMemoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentMemoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentMemoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> keywords = const Value.absent(),
            Value<int?> sourceMessageId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentMemoriesCompanion(
            id: id,
            ledgerId: ledgerId,
            kind: kind,
            content: content,
            keywords: keywords,
            sourceMessageId: sourceMessageId,
            status: status,
            expiresAt: expiresAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            required String kind,
            required String content,
            Value<String?> keywords = const Value.absent(),
            Value<int?> sourceMessageId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentMemoriesCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            kind: kind,
            content: content,
            keywords: keywords,
            sourceMessageId: sourceMessageId,
            status: status,
            expiresAt: expiresAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AgentMemoriesTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AgentMemoriesTable,
    AgentMemory,
    $$AgentMemoriesTableFilterComposer,
    $$AgentMemoriesTableOrderingComposer,
    $$AgentMemoriesTableAnnotationComposer,
    $$AgentMemoriesTableCreateCompanionBuilder,
    $$AgentMemoriesTableUpdateCompanionBuilder,
    (
      AgentMemory,
      BaseReferences<_$BeeDatabase, $AgentMemoriesTable, AgentMemory>
    ),
    AgentMemory,
    PrefetchHooks Function()>;
typedef $$AgentConversationSummariesTableCreateCompanionBuilder
    = AgentConversationSummariesCompanion Function({
  Value<int> id,
  Value<int?> ledgerId,
  Value<int?> conversationId,
  required String content,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$AgentConversationSummariesTableUpdateCompanionBuilder
    = AgentConversationSummariesCompanion Function({
  Value<int> id,
  Value<int?> ledgerId,
  Value<int?> conversationId,
  Value<String> content,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$AgentConversationSummariesTableFilterComposer
    extends Composer<_$BeeDatabase, $AgentConversationSummariesTable> {
  $$AgentConversationSummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get conversationId => $composableBuilder(
      column: $table.conversationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AgentConversationSummariesTableOrderingComposer
    extends Composer<_$BeeDatabase, $AgentConversationSummariesTable> {
  $$AgentConversationSummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get conversationId => $composableBuilder(
      column: $table.conversationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AgentConversationSummariesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AgentConversationSummariesTable> {
  $$AgentConversationSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<int> get conversationId => $composableBuilder(
      column: $table.conversationId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AgentConversationSummariesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AgentConversationSummariesTable,
    AgentConversationSummary,
    $$AgentConversationSummariesTableFilterComposer,
    $$AgentConversationSummariesTableOrderingComposer,
    $$AgentConversationSummariesTableAnnotationComposer,
    $$AgentConversationSummariesTableCreateCompanionBuilder,
    $$AgentConversationSummariesTableUpdateCompanionBuilder,
    (
      AgentConversationSummary,
      BaseReferences<_$BeeDatabase, $AgentConversationSummariesTable,
          AgentConversationSummary>
    ),
    AgentConversationSummary,
    PrefetchHooks Function()> {
  $$AgentConversationSummariesTableTableManager(
      _$BeeDatabase db, $AgentConversationSummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentConversationSummariesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentConversationSummariesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentConversationSummariesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<int?> conversationId = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentConversationSummariesCompanion(
            id: id,
            ledgerId: ledgerId,
            conversationId: conversationId,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<int?> conversationId = const Value.absent(),
            required String content,
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentConversationSummariesCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            conversationId: conversationId,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AgentConversationSummariesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $AgentConversationSummariesTable,
        AgentConversationSummary,
        $$AgentConversationSummariesTableFilterComposer,
        $$AgentConversationSummariesTableOrderingComposer,
        $$AgentConversationSummariesTableAnnotationComposer,
        $$AgentConversationSummariesTableCreateCompanionBuilder,
        $$AgentConversationSummariesTableUpdateCompanionBuilder,
        (
          AgentConversationSummary,
          BaseReferences<_$BeeDatabase, $AgentConversationSummariesTable,
              AgentConversationSummary>
        ),
        AgentConversationSummary,
        PrefetchHooks Function()>;
typedef $$AgentRunsTableCreateCompanionBuilder = AgentRunsCompanion Function({
  required String runId,
  Value<int?> ledgerId,
  required String status,
  Value<String?> userMessage,
  Value<String?> errorMessage,
  Value<DateTime> startedAt,
  Value<DateTime?> finishedAt,
  Value<int> rowid,
});
typedef $$AgentRunsTableUpdateCompanionBuilder = AgentRunsCompanion Function({
  Value<String> runId,
  Value<int?> ledgerId,
  Value<String> status,
  Value<String?> userMessage,
  Value<String?> errorMessage,
  Value<DateTime> startedAt,
  Value<DateTime?> finishedAt,
  Value<int> rowid,
});

class $$AgentRunsTableFilterComposer
    extends Composer<_$BeeDatabase, $AgentRunsTable> {
  $$AgentRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userMessage => $composableBuilder(
      column: $table.userMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));
}

class $$AgentRunsTableOrderingComposer
    extends Composer<_$BeeDatabase, $AgentRunsTable> {
  $$AgentRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userMessage => $composableBuilder(
      column: $table.userMessage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));
}

class $$AgentRunsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AgentRunsTable> {
  $$AgentRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get userMessage => $composableBuilder(
      column: $table.userMessage, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);
}

class $$AgentRunsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AgentRunsTable,
    AgentRun,
    $$AgentRunsTableFilterComposer,
    $$AgentRunsTableOrderingComposer,
    $$AgentRunsTableAnnotationComposer,
    $$AgentRunsTableCreateCompanionBuilder,
    $$AgentRunsTableUpdateCompanionBuilder,
    (AgentRun, BaseReferences<_$BeeDatabase, $AgentRunsTable, AgentRun>),
    AgentRun,
    PrefetchHooks Function()> {
  $$AgentRunsTableTableManager(_$BeeDatabase db, $AgentRunsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> runId = const Value.absent(),
            Value<int?> ledgerId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> userMessage = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AgentRunsCompanion(
            runId: runId,
            ledgerId: ledgerId,
            status: status,
            userMessage: userMessage,
            errorMessage: errorMessage,
            startedAt: startedAt,
            finishedAt: finishedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String runId,
            Value<int?> ledgerId = const Value.absent(),
            required String status,
            Value<String?> userMessage = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AgentRunsCompanion.insert(
            runId: runId,
            ledgerId: ledgerId,
            status: status,
            userMessage: userMessage,
            errorMessage: errorMessage,
            startedAt: startedAt,
            finishedAt: finishedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AgentRunsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AgentRunsTable,
    AgentRun,
    $$AgentRunsTableFilterComposer,
    $$AgentRunsTableOrderingComposer,
    $$AgentRunsTableAnnotationComposer,
    $$AgentRunsTableCreateCompanionBuilder,
    $$AgentRunsTableUpdateCompanionBuilder,
    (AgentRun, BaseReferences<_$BeeDatabase, $AgentRunsTable, AgentRun>),
    AgentRun,
    PrefetchHooks Function()>;
typedef $$AgentToolCallsTableCreateCompanionBuilder = AgentToolCallsCompanion
    Function({
  Value<int> id,
  required String runId,
  required String callId,
  required String toolName,
  required String status,
  Value<String?> detail,
  Value<DateTime> createdAt,
});
typedef $$AgentToolCallsTableUpdateCompanionBuilder = AgentToolCallsCompanion
    Function({
  Value<int> id,
  Value<String> runId,
  Value<String> callId,
  Value<String> toolName,
  Value<String> status,
  Value<String?> detail,
  Value<DateTime> createdAt,
});

class $$AgentToolCallsTableFilterComposer
    extends Composer<_$BeeDatabase, $AgentToolCallsTable> {
  $$AgentToolCallsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get callId => $composableBuilder(
      column: $table.callId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toolName => $composableBuilder(
      column: $table.toolName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AgentToolCallsTableOrderingComposer
    extends Composer<_$BeeDatabase, $AgentToolCallsTable> {
  $$AgentToolCallsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get callId => $composableBuilder(
      column: $table.callId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toolName => $composableBuilder(
      column: $table.toolName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AgentToolCallsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AgentToolCallsTable> {
  $$AgentToolCallsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<String> get callId =>
      $composableBuilder(column: $table.callId, builder: (column) => column);

  GeneratedColumn<String> get toolName =>
      $composableBuilder(column: $table.toolName, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AgentToolCallsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AgentToolCallsTable,
    AgentToolCall,
    $$AgentToolCallsTableFilterComposer,
    $$AgentToolCallsTableOrderingComposer,
    $$AgentToolCallsTableAnnotationComposer,
    $$AgentToolCallsTableCreateCompanionBuilder,
    $$AgentToolCallsTableUpdateCompanionBuilder,
    (
      AgentToolCall,
      BaseReferences<_$BeeDatabase, $AgentToolCallsTable, AgentToolCall>
    ),
    AgentToolCall,
    PrefetchHooks Function()> {
  $$AgentToolCallsTableTableManager(
      _$BeeDatabase db, $AgentToolCallsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentToolCallsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentToolCallsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentToolCallsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> runId = const Value.absent(),
            Value<String> callId = const Value.absent(),
            Value<String> toolName = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> detail = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              AgentToolCallsCompanion(
            id: id,
            runId: runId,
            callId: callId,
            toolName: toolName,
            status: status,
            detail: detail,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String runId,
            required String callId,
            required String toolName,
            required String status,
            Value<String?> detail = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              AgentToolCallsCompanion.insert(
            id: id,
            runId: runId,
            callId: callId,
            toolName: toolName,
            status: status,
            detail: detail,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AgentToolCallsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AgentToolCallsTable,
    AgentToolCall,
    $$AgentToolCallsTableFilterComposer,
    $$AgentToolCallsTableOrderingComposer,
    $$AgentToolCallsTableAnnotationComposer,
    $$AgentToolCallsTableCreateCompanionBuilder,
    $$AgentToolCallsTableUpdateCompanionBuilder,
    (
      AgentToolCall,
      BaseReferences<_$BeeDatabase, $AgentToolCallsTable, AgentToolCall>
    ),
    AgentToolCall,
    PrefetchHooks Function()>;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> color,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<String?> syncId,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> color,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<String?> syncId,
});

class $$TagsTableFilterComposer extends Composer<_$BeeDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));
}

class $$TagsTableOrderingComposer extends Composer<_$BeeDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));
}

class $$TagsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);
}

class $$TagsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, BaseReferences<_$BeeDatabase, $TagsTable, Tag>),
    Tag,
    PrefetchHooks Function()> {
  $$TagsTableTableManager(_$BeeDatabase db, $TagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
          }) =>
              TagsCompanion(
            id: id,
            name: name,
            color: color,
            sortOrder: sortOrder,
            createdAt: createdAt,
            syncId: syncId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> color = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
          }) =>
              TagsCompanion.insert(
            id: id,
            name: name,
            color: color,
            sortOrder: sortOrder,
            createdAt: createdAt,
            syncId: syncId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TagsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, BaseReferences<_$BeeDatabase, $TagsTable, Tag>),
    Tag,
    PrefetchHooks Function()>;
typedef $$TransactionTagsTableCreateCompanionBuilder = TransactionTagsCompanion
    Function({
  Value<int> id,
  required int transactionId,
  required int tagId,
});
typedef $$TransactionTagsTableUpdateCompanionBuilder = TransactionTagsCompanion
    Function({
  Value<int> id,
  Value<int> transactionId,
  Value<int> tagId,
});

class $$TransactionTagsTableFilterComposer
    extends Composer<_$BeeDatabase, $TransactionTagsTable> {
  $$TransactionTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tagId => $composableBuilder(
      column: $table.tagId, builder: (column) => ColumnFilters(column));
}

class $$TransactionTagsTableOrderingComposer
    extends Composer<_$BeeDatabase, $TransactionTagsTable> {
  $$TransactionTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tagId => $composableBuilder(
      column: $table.tagId, builder: (column) => ColumnOrderings(column));
}

class $$TransactionTagsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $TransactionTagsTable> {
  $$TransactionTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<int> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);
}

class $$TransactionTagsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $TransactionTagsTable,
    TransactionTag,
    $$TransactionTagsTableFilterComposer,
    $$TransactionTagsTableOrderingComposer,
    $$TransactionTagsTableAnnotationComposer,
    $$TransactionTagsTableCreateCompanionBuilder,
    $$TransactionTagsTableUpdateCompanionBuilder,
    (
      TransactionTag,
      BaseReferences<_$BeeDatabase, $TransactionTagsTable, TransactionTag>
    ),
    TransactionTag,
    PrefetchHooks Function()> {
  $$TransactionTagsTableTableManager(
      _$BeeDatabase db, $TransactionTagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> transactionId = const Value.absent(),
            Value<int> tagId = const Value.absent(),
          }) =>
              TransactionTagsCompanion(
            id: id,
            transactionId: transactionId,
            tagId: tagId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int transactionId,
            required int tagId,
          }) =>
              TransactionTagsCompanion.insert(
            id: id,
            transactionId: transactionId,
            tagId: tagId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionTagsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $TransactionTagsTable,
    TransactionTag,
    $$TransactionTagsTableFilterComposer,
    $$TransactionTagsTableOrderingComposer,
    $$TransactionTagsTableAnnotationComposer,
    $$TransactionTagsTableCreateCompanionBuilder,
    $$TransactionTagsTableUpdateCompanionBuilder,
    (
      TransactionTag,
      BaseReferences<_$BeeDatabase, $TransactionTagsTable, TransactionTag>
    ),
    TransactionTag,
    PrefetchHooks Function()>;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  required int ledgerId,
  Value<String> type,
  Value<int?> categoryId,
  required double amount,
  Value<String> period,
  Value<int> startDay,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  Value<int> ledgerId,
  Value<String> type,
  Value<int?> categoryId,
  Value<double> amount,
  Value<String> period,
  Value<int> startDay,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$BudgetsTableFilterComposer
    extends Composer<_$BeeDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get period => $composableBuilder(
      column: $table.period, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startDay => $composableBuilder(
      column: $table.startDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$BeeDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get period => $composableBuilder(
      column: $table.period, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startDay => $composableBuilder(
      column: $table.startDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BudgetsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $BudgetsTable,
    Budget,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (Budget, BaseReferences<_$BeeDatabase, $BudgetsTable, Budget>),
    Budget,
    PrefetchHooks Function()> {
  $$BudgetsTableTableManager(_$BeeDatabase db, $BudgetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> period = const Value.absent(),
            Value<int> startDay = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              BudgetsCompanion(
            id: id,
            syncId: syncId,
            ledgerId: ledgerId,
            type: type,
            categoryId: categoryId,
            amount: amount,
            period: period,
            startDay: startDay,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            required int ledgerId,
            Value<String> type = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            required double amount,
            Value<String> period = const Value.absent(),
            Value<int> startDay = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              BudgetsCompanion.insert(
            id: id,
            syncId: syncId,
            ledgerId: ledgerId,
            type: type,
            categoryId: categoryId,
            amount: amount,
            period: period,
            startDay: startDay,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BudgetsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $BudgetsTable,
    Budget,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (Budget, BaseReferences<_$BeeDatabase, $BudgetsTable, Budget>),
    Budget,
    PrefetchHooks Function()>;
typedef $$TransactionAttachmentsTableCreateCompanionBuilder
    = TransactionAttachmentsCompanion Function({
  Value<int> id,
  required int transactionId,
  required String fileName,
  Value<String?> originalName,
  Value<int?> fileSize,
  Value<int?> width,
  Value<int?> height,
  Value<int> sortOrder,
  Value<String?> cloudFileId,
  Value<String?> cloudSha256,
  Value<DateTime> createdAt,
});
typedef $$TransactionAttachmentsTableUpdateCompanionBuilder
    = TransactionAttachmentsCompanion Function({
  Value<int> id,
  Value<int> transactionId,
  Value<String> fileName,
  Value<String?> originalName,
  Value<int?> fileSize,
  Value<int?> width,
  Value<int?> height,
  Value<int> sortOrder,
  Value<String?> cloudFileId,
  Value<String?> cloudSha256,
  Value<DateTime> createdAt,
});

class $$TransactionAttachmentsTableFilterComposer
    extends Composer<_$BeeDatabase, $TransactionAttachmentsTable> {
  $$TransactionAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalName => $composableBuilder(
      column: $table.originalName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudFileId => $composableBuilder(
      column: $table.cloudFileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudSha256 => $composableBuilder(
      column: $table.cloudSha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$TransactionAttachmentsTableOrderingComposer
    extends Composer<_$BeeDatabase, $TransactionAttachmentsTable> {
  $$TransactionAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalName => $composableBuilder(
      column: $table.originalName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudFileId => $composableBuilder(
      column: $table.cloudFileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudSha256 => $composableBuilder(
      column: $table.cloudSha256, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$TransactionAttachmentsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $TransactionAttachmentsTable> {
  $$TransactionAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
      column: $table.originalName, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get cloudFileId => $composableBuilder(
      column: $table.cloudFileId, builder: (column) => column);

  GeneratedColumn<String> get cloudSha256 => $composableBuilder(
      column: $table.cloudSha256, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TransactionAttachmentsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $TransactionAttachmentsTable,
    TransactionAttachment,
    $$TransactionAttachmentsTableFilterComposer,
    $$TransactionAttachmentsTableOrderingComposer,
    $$TransactionAttachmentsTableAnnotationComposer,
    $$TransactionAttachmentsTableCreateCompanionBuilder,
    $$TransactionAttachmentsTableUpdateCompanionBuilder,
    (
      TransactionAttachment,
      BaseReferences<_$BeeDatabase, $TransactionAttachmentsTable,
          TransactionAttachment>
    ),
    TransactionAttachment,
    PrefetchHooks Function()> {
  $$TransactionAttachmentsTableTableManager(
      _$BeeDatabase db, $TransactionAttachmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionAttachmentsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionAttachmentsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionAttachmentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> transactionId = const Value.absent(),
            Value<String> fileName = const Value.absent(),
            Value<String?> originalName = const Value.absent(),
            Value<int?> fileSize = const Value.absent(),
            Value<int?> width = const Value.absent(),
            Value<int?> height = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String?> cloudFileId = const Value.absent(),
            Value<String?> cloudSha256 = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              TransactionAttachmentsCompanion(
            id: id,
            transactionId: transactionId,
            fileName: fileName,
            originalName: originalName,
            fileSize: fileSize,
            width: width,
            height: height,
            sortOrder: sortOrder,
            cloudFileId: cloudFileId,
            cloudSha256: cloudSha256,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int transactionId,
            required String fileName,
            Value<String?> originalName = const Value.absent(),
            Value<int?> fileSize = const Value.absent(),
            Value<int?> width = const Value.absent(),
            Value<int?> height = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String?> cloudFileId = const Value.absent(),
            Value<String?> cloudSha256 = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              TransactionAttachmentsCompanion.insert(
            id: id,
            transactionId: transactionId,
            fileName: fileName,
            originalName: originalName,
            fileSize: fileSize,
            width: width,
            height: height,
            sortOrder: sortOrder,
            cloudFileId: cloudFileId,
            cloudSha256: cloudSha256,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionAttachmentsTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $TransactionAttachmentsTable,
        TransactionAttachment,
        $$TransactionAttachmentsTableFilterComposer,
        $$TransactionAttachmentsTableOrderingComposer,
        $$TransactionAttachmentsTableAnnotationComposer,
        $$TransactionAttachmentsTableCreateCompanionBuilder,
        $$TransactionAttachmentsTableUpdateCompanionBuilder,
        (
          TransactionAttachment,
          BaseReferences<_$BeeDatabase, $TransactionAttachmentsTable,
              TransactionAttachment>
        ),
        TransactionAttachment,
        PrefetchHooks Function()>;
typedef $$LocalChangesTableCreateCompanionBuilder = LocalChangesCompanion
    Function({
  Value<int> id,
  required String entityType,
  required int entityId,
  required String entitySyncId,
  required int ledgerId,
  required String action,
  Value<String?> payloadJson,
  Value<String?> operationId,
  Value<int?> writeMicros,
  Value<String?> wireJson,
  Value<String?> deferredJson,
  Value<int?> confirmedChangeId,
  Value<String?> receiptScope,
  Value<DateTime> createdAt,
  Value<DateTime?> pushedAt,
});
typedef $$LocalChangesTableUpdateCompanionBuilder = LocalChangesCompanion
    Function({
  Value<int> id,
  Value<String> entityType,
  Value<int> entityId,
  Value<String> entitySyncId,
  Value<int> ledgerId,
  Value<String> action,
  Value<String?> payloadJson,
  Value<String?> operationId,
  Value<int?> writeMicros,
  Value<String?> wireJson,
  Value<String?> deferredJson,
  Value<int?> confirmedChangeId,
  Value<String?> receiptScope,
  Value<DateTime> createdAt,
  Value<DateTime?> pushedAt,
});

class $$LocalChangesTableFilterComposer
    extends Composer<_$BeeDatabase, $LocalChangesTable> {
  $$LocalChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get writeMicros => $composableBuilder(
      column: $table.writeMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wireJson => $composableBuilder(
      column: $table.wireJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deferredJson => $composableBuilder(
      column: $table.deferredJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get confirmedChangeId => $composableBuilder(
      column: $table.confirmedChangeId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receiptScope => $composableBuilder(
      column: $table.receiptScope, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pushedAt => $composableBuilder(
      column: $table.pushedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalChangesTableOrderingComposer
    extends Composer<_$BeeDatabase, $LocalChangesTable> {
  $$LocalChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get writeMicros => $composableBuilder(
      column: $table.writeMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wireJson => $composableBuilder(
      column: $table.wireJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deferredJson => $composableBuilder(
      column: $table.deferredJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get confirmedChangeId => $composableBuilder(
      column: $table.confirmedChangeId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receiptScope => $composableBuilder(
      column: $table.receiptScope,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pushedAt => $composableBuilder(
      column: $table.pushedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalChangesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $LocalChangesTable> {
  $$LocalChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<int> get writeMicros => $composableBuilder(
      column: $table.writeMicros, builder: (column) => column);

  GeneratedColumn<String> get wireJson =>
      $composableBuilder(column: $table.wireJson, builder: (column) => column);

  GeneratedColumn<String> get deferredJson => $composableBuilder(
      column: $table.deferredJson, builder: (column) => column);

  GeneratedColumn<int> get confirmedChangeId => $composableBuilder(
      column: $table.confirmedChangeId, builder: (column) => column);

  GeneratedColumn<String> get receiptScope => $composableBuilder(
      column: $table.receiptScope, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pushedAt =>
      $composableBuilder(column: $table.pushedAt, builder: (column) => column);
}

class $$LocalChangesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $LocalChangesTable,
    LocalChange,
    $$LocalChangesTableFilterComposer,
    $$LocalChangesTableOrderingComposer,
    $$LocalChangesTableAnnotationComposer,
    $$LocalChangesTableCreateCompanionBuilder,
    $$LocalChangesTableUpdateCompanionBuilder,
    (
      LocalChange,
      BaseReferences<_$BeeDatabase, $LocalChangesTable, LocalChange>
    ),
    LocalChange,
    PrefetchHooks Function()> {
  $$LocalChangesTableTableManager(_$BeeDatabase db, $LocalChangesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<int> entityId = const Value.absent(),
            Value<String> entitySyncId = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String?> payloadJson = const Value.absent(),
            Value<String?> operationId = const Value.absent(),
            Value<int?> writeMicros = const Value.absent(),
            Value<String?> wireJson = const Value.absent(),
            Value<String?> deferredJson = const Value.absent(),
            Value<int?> confirmedChangeId = const Value.absent(),
            Value<String?> receiptScope = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> pushedAt = const Value.absent(),
          }) =>
              LocalChangesCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            entitySyncId: entitySyncId,
            ledgerId: ledgerId,
            action: action,
            payloadJson: payloadJson,
            operationId: operationId,
            writeMicros: writeMicros,
            wireJson: wireJson,
            deferredJson: deferredJson,
            confirmedChangeId: confirmedChangeId,
            receiptScope: receiptScope,
            createdAt: createdAt,
            pushedAt: pushedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entityType,
            required int entityId,
            required String entitySyncId,
            required int ledgerId,
            required String action,
            Value<String?> payloadJson = const Value.absent(),
            Value<String?> operationId = const Value.absent(),
            Value<int?> writeMicros = const Value.absent(),
            Value<String?> wireJson = const Value.absent(),
            Value<String?> deferredJson = const Value.absent(),
            Value<int?> confirmedChangeId = const Value.absent(),
            Value<String?> receiptScope = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> pushedAt = const Value.absent(),
          }) =>
              LocalChangesCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            entitySyncId: entitySyncId,
            ledgerId: ledgerId,
            action: action,
            payloadJson: payloadJson,
            operationId: operationId,
            writeMicros: writeMicros,
            wireJson: wireJson,
            deferredJson: deferredJson,
            confirmedChangeId: confirmedChangeId,
            receiptScope: receiptScope,
            createdAt: createdAt,
            pushedAt: pushedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalChangesTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $LocalChangesTable,
    LocalChange,
    $$LocalChangesTableFilterComposer,
    $$LocalChangesTableOrderingComposer,
    $$LocalChangesTableAnnotationComposer,
    $$LocalChangesTableCreateCompanionBuilder,
    $$LocalChangesTableUpdateCompanionBuilder,
    (
      LocalChange,
      BaseReferences<_$BeeDatabase, $LocalChangesTable, LocalChange>
    ),
    LocalChange,
    PrefetchHooks Function()>;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  required String deviceId,
  Value<String> providerType,
  Value<int> serverCursor,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullAt,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  Value<String> deviceId,
  Value<String> providerType,
  Value<int> serverCursor,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullAt,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$BeeDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get providerType => $composableBuilder(
      column: $table.providerType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get serverCursor => $composableBuilder(
      column: $table.serverCursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$BeeDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get providerType => $composableBuilder(
      column: $table.providerType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get serverCursor => $composableBuilder(
      column: $table.serverCursor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$BeeDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get providerType => $composableBuilder(
      column: $table.providerType, builder: (column) => column);

  GeneratedColumn<int> get serverCursor => $composableBuilder(
      column: $table.serverCursor, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => column);
}

class $$SyncStateTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $SyncStateTable,
    SyncStateData,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateData,
      BaseReferences<_$BeeDatabase, $SyncStateTable, SyncStateData>
    ),
    SyncStateData,
    PrefetchHooks Function()> {
  $$SyncStateTableTableManager(_$BeeDatabase db, $SyncStateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> providerType = const Value.absent(),
            Value<int> serverCursor = const Value.absent(),
            Value<DateTime?> lastPushAt = const Value.absent(),
            Value<DateTime?> lastPullAt = const Value.absent(),
          }) =>
              SyncStateCompanion(
            id: id,
            deviceId: deviceId,
            providerType: providerType,
            serverCursor: serverCursor,
            lastPushAt: lastPushAt,
            lastPullAt: lastPullAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String deviceId,
            Value<String> providerType = const Value.absent(),
            Value<int> serverCursor = const Value.absent(),
            Value<DateTime?> lastPushAt = const Value.absent(),
            Value<DateTime?> lastPullAt = const Value.absent(),
          }) =>
              SyncStateCompanion.insert(
            id: id,
            deviceId: deviceId,
            providerType: providerType,
            serverCursor: serverCursor,
            lastPushAt: lastPushAt,
            lastPullAt: lastPullAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncStateTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $SyncStateTable,
    SyncStateData,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateData,
      BaseReferences<_$BeeDatabase, $SyncStateTable, SyncStateData>
    ),
    SyncStateData,
    PrefetchHooks Function()>;
typedef $$LedgerMembersTableCreateCompanionBuilder = LedgerMembersCompanion
    Function({
  required String ledgerSyncId,
  required String userId,
  Value<String?> email,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  required String role,
  required DateTime joinedAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LedgerMembersTableUpdateCompanionBuilder = LedgerMembersCompanion
    Function({
  Value<String> ledgerSyncId,
  Value<String> userId,
  Value<String?> email,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  Value<String> role,
  Value<DateTime> joinedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LedgerMembersTableFilterComposer
    extends Composer<_$BeeDatabase, $LedgerMembersTable> {
  $$LedgerMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LedgerMembersTableOrderingComposer
    extends Composer<_$BeeDatabase, $LedgerMembersTable> {
  $$LedgerMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LedgerMembersTableAnnotationComposer
    extends Composer<_$BeeDatabase, $LedgerMembersTable> {
  $$LedgerMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LedgerMembersTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $LedgerMembersTable,
    LedgerMember,
    $$LedgerMembersTableFilterComposer,
    $$LedgerMembersTableOrderingComposer,
    $$LedgerMembersTableAnnotationComposer,
    $$LedgerMembersTableCreateCompanionBuilder,
    $$LedgerMembersTableUpdateCompanionBuilder,
    (
      LedgerMember,
      BaseReferences<_$BeeDatabase, $LedgerMembersTable, LedgerMember>
    ),
    LedgerMember,
    PrefetchHooks Function()> {
  $$LedgerMembersTableTableManager(_$BeeDatabase db, $LedgerMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ledgerSyncId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<DateTime> joinedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerMembersCompanion(
            ledgerSyncId: ledgerSyncId,
            userId: userId,
            email: email,
            displayName: displayName,
            avatarUrl: avatarUrl,
            role: role,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ledgerSyncId,
            required String userId,
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            required String role,
            required DateTime joinedAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerMembersCompanion.insert(
            ledgerSyncId: ledgerSyncId,
            userId: userId,
            email: email,
            displayName: displayName,
            avatarUrl: avatarUrl,
            role: role,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LedgerMembersTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $LedgerMembersTable,
    LedgerMember,
    $$LedgerMembersTableFilterComposer,
    $$LedgerMembersTableOrderingComposer,
    $$LedgerMembersTableAnnotationComposer,
    $$LedgerMembersTableCreateCompanionBuilder,
    $$LedgerMembersTableUpdateCompanionBuilder,
    (
      LedgerMember,
      BaseReferences<_$BeeDatabase, $LedgerMembersTable, LedgerMember>
    ),
    LedgerMember,
    PrefetchHooks Function()>;
typedef $$SharedLedgerCategoriesTableCreateCompanionBuilder
    = SharedLedgerCategoriesCompanion Function({
  required String ledgerSyncId,
  required String syncId,
  required String name,
  required String kind,
  Value<String?> icon,
  Value<String> iconType,
  Value<String?> iconCloudFileId,
  Value<String?> iconCloudSha256,
  Value<String?> color,
  Value<int> sortOrder,
  Value<int> level,
  Value<String?> parentName,
  Value<String?> parentSyncId,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SharedLedgerCategoriesTableUpdateCompanionBuilder
    = SharedLedgerCategoriesCompanion Function({
  Value<String> ledgerSyncId,
  Value<String> syncId,
  Value<String> name,
  Value<String> kind,
  Value<String?> icon,
  Value<String> iconType,
  Value<String?> iconCloudFileId,
  Value<String?> iconCloudSha256,
  Value<String?> color,
  Value<int> sortOrder,
  Value<int> level,
  Value<String?> parentName,
  Value<String?> parentSyncId,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SharedLedgerCategoriesTableFilterComposer
    extends Composer<_$BeeDatabase, $SharedLedgerCategoriesTable> {
  $$SharedLedgerCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconType => $composableBuilder(
      column: $table.iconType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconCloudFileId => $composableBuilder(
      column: $table.iconCloudFileId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconCloudSha256 => $composableBuilder(
      column: $table.iconCloudSha256,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentName => $composableBuilder(
      column: $table.parentName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentSyncId => $composableBuilder(
      column: $table.parentSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SharedLedgerCategoriesTableOrderingComposer
    extends Composer<_$BeeDatabase, $SharedLedgerCategoriesTable> {
  $$SharedLedgerCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconType => $composableBuilder(
      column: $table.iconType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconCloudFileId => $composableBuilder(
      column: $table.iconCloudFileId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconCloudSha256 => $composableBuilder(
      column: $table.iconCloudSha256,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentName => $composableBuilder(
      column: $table.parentName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentSyncId => $composableBuilder(
      column: $table.parentSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SharedLedgerCategoriesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $SharedLedgerCategoriesTable> {
  $$SharedLedgerCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get iconType =>
      $composableBuilder(column: $table.iconType, builder: (column) => column);

  GeneratedColumn<String> get iconCloudFileId => $composableBuilder(
      column: $table.iconCloudFileId, builder: (column) => column);

  GeneratedColumn<String> get iconCloudSha256 => $composableBuilder(
      column: $table.iconCloudSha256, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get parentName => $composableBuilder(
      column: $table.parentName, builder: (column) => column);

  GeneratedColumn<String> get parentSyncId => $composableBuilder(
      column: $table.parentSyncId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SharedLedgerCategoriesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $SharedLedgerCategoriesTable,
    SharedLedgerCategory,
    $$SharedLedgerCategoriesTableFilterComposer,
    $$SharedLedgerCategoriesTableOrderingComposer,
    $$SharedLedgerCategoriesTableAnnotationComposer,
    $$SharedLedgerCategoriesTableCreateCompanionBuilder,
    $$SharedLedgerCategoriesTableUpdateCompanionBuilder,
    (
      SharedLedgerCategory,
      BaseReferences<_$BeeDatabase, $SharedLedgerCategoriesTable,
          SharedLedgerCategory>
    ),
    SharedLedgerCategory,
    PrefetchHooks Function()> {
  $$SharedLedgerCategoriesTableTableManager(
      _$BeeDatabase db, $SharedLedgerCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedLedgerCategoriesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedLedgerCategoriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedLedgerCategoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ledgerSyncId = const Value.absent(),
            Value<String> syncId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> icon = const Value.absent(),
            Value<String> iconType = const Value.absent(),
            Value<String?> iconCloudFileId = const Value.absent(),
            Value<String?> iconCloudSha256 = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String?> parentName = const Value.absent(),
            Value<String?> parentSyncId = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerCategoriesCompanion(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            kind: kind,
            icon: icon,
            iconType: iconType,
            iconCloudFileId: iconCloudFileId,
            iconCloudSha256: iconCloudSha256,
            color: color,
            sortOrder: sortOrder,
            level: level,
            parentName: parentName,
            parentSyncId: parentSyncId,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ledgerSyncId,
            required String syncId,
            required String name,
            required String kind,
            Value<String?> icon = const Value.absent(),
            Value<String> iconType = const Value.absent(),
            Value<String?> iconCloudFileId = const Value.absent(),
            Value<String?> iconCloudSha256 = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String?> parentName = const Value.absent(),
            Value<String?> parentSyncId = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerCategoriesCompanion.insert(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            kind: kind,
            icon: icon,
            iconType: iconType,
            iconCloudFileId: iconCloudFileId,
            iconCloudSha256: iconCloudSha256,
            color: color,
            sortOrder: sortOrder,
            level: level,
            parentName: parentName,
            parentSyncId: parentSyncId,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SharedLedgerCategoriesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $SharedLedgerCategoriesTable,
        SharedLedgerCategory,
        $$SharedLedgerCategoriesTableFilterComposer,
        $$SharedLedgerCategoriesTableOrderingComposer,
        $$SharedLedgerCategoriesTableAnnotationComposer,
        $$SharedLedgerCategoriesTableCreateCompanionBuilder,
        $$SharedLedgerCategoriesTableUpdateCompanionBuilder,
        (
          SharedLedgerCategory,
          BaseReferences<_$BeeDatabase, $SharedLedgerCategoriesTable,
              SharedLedgerCategory>
        ),
        SharedLedgerCategory,
        PrefetchHooks Function()>;
typedef $$SharedLedgerAccountsTableCreateCompanionBuilder
    = SharedLedgerAccountsCompanion Function({
  required String ledgerSyncId,
  required String syncId,
  required String name,
  Value<String> accountType,
  Value<String> currency,
  Value<String?> note,
  Value<double?> initialBalance,
  Value<double?> creditLimit,
  Value<int?> billingDay,
  Value<int?> paymentDueDay,
  Value<String?> bankName,
  Value<String?> cardLastFour,
  Value<bool> hidden,
  Value<bool> excludeFromTotal,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SharedLedgerAccountsTableUpdateCompanionBuilder
    = SharedLedgerAccountsCompanion Function({
  Value<String> ledgerSyncId,
  Value<String> syncId,
  Value<String> name,
  Value<String> accountType,
  Value<String> currency,
  Value<String?> note,
  Value<double?> initialBalance,
  Value<double?> creditLimit,
  Value<int?> billingDay,
  Value<int?> paymentDueDay,
  Value<String?> bankName,
  Value<String?> cardLastFour,
  Value<bool> hidden,
  Value<bool> excludeFromTotal,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SharedLedgerAccountsTableFilterComposer
    extends Composer<_$BeeDatabase, $SharedLedgerAccountsTable> {
  $$SharedLedgerAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SharedLedgerAccountsTableOrderingComposer
    extends Composer<_$BeeDatabase, $SharedLedgerAccountsTable> {
  $$SharedLedgerAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SharedLedgerAccountsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $SharedLedgerAccountsTable> {
  $$SharedLedgerAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get initialBalance => $composableBuilder(
      column: $table.initialBalance, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<int> get billingDay => $composableBuilder(
      column: $table.billingDay, builder: (column) => column);

  GeneratedColumn<int> get paymentDueDay => $composableBuilder(
      column: $table.paymentDueDay, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get cardLastFour => $composableBuilder(
      column: $table.cardLastFour, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SharedLedgerAccountsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $SharedLedgerAccountsTable,
    SharedLedgerAccount,
    $$SharedLedgerAccountsTableFilterComposer,
    $$SharedLedgerAccountsTableOrderingComposer,
    $$SharedLedgerAccountsTableAnnotationComposer,
    $$SharedLedgerAccountsTableCreateCompanionBuilder,
    $$SharedLedgerAccountsTableUpdateCompanionBuilder,
    (
      SharedLedgerAccount,
      BaseReferences<_$BeeDatabase, $SharedLedgerAccountsTable,
          SharedLedgerAccount>
    ),
    SharedLedgerAccount,
    PrefetchHooks Function()> {
  $$SharedLedgerAccountsTableTableManager(
      _$BeeDatabase db, $SharedLedgerAccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedLedgerAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedLedgerAccountsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedLedgerAccountsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ledgerSyncId = const Value.absent(),
            Value<String> syncId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> accountType = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<double?> initialBalance = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<int?> billingDay = const Value.absent(),
            Value<int?> paymentDueDay = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> cardLastFour = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> excludeFromTotal = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerAccountsCompanion(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            accountType: accountType,
            currency: currency,
            note: note,
            initialBalance: initialBalance,
            creditLimit: creditLimit,
            billingDay: billingDay,
            paymentDueDay: paymentDueDay,
            bankName: bankName,
            cardLastFour: cardLastFour,
            hidden: hidden,
            excludeFromTotal: excludeFromTotal,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ledgerSyncId,
            required String syncId,
            required String name,
            Value<String> accountType = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<double?> initialBalance = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<int?> billingDay = const Value.absent(),
            Value<int?> paymentDueDay = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> cardLastFour = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<bool> excludeFromTotal = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerAccountsCompanion.insert(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            accountType: accountType,
            currency: currency,
            note: note,
            initialBalance: initialBalance,
            creditLimit: creditLimit,
            billingDay: billingDay,
            paymentDueDay: paymentDueDay,
            bankName: bankName,
            cardLastFour: cardLastFour,
            hidden: hidden,
            excludeFromTotal: excludeFromTotal,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SharedLedgerAccountsTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $SharedLedgerAccountsTable,
        SharedLedgerAccount,
        $$SharedLedgerAccountsTableFilterComposer,
        $$SharedLedgerAccountsTableOrderingComposer,
        $$SharedLedgerAccountsTableAnnotationComposer,
        $$SharedLedgerAccountsTableCreateCompanionBuilder,
        $$SharedLedgerAccountsTableUpdateCompanionBuilder,
        (
          SharedLedgerAccount,
          BaseReferences<_$BeeDatabase, $SharedLedgerAccountsTable,
              SharedLedgerAccount>
        ),
        SharedLedgerAccount,
        PrefetchHooks Function()>;
typedef $$SharedLedgerTagsTableCreateCompanionBuilder
    = SharedLedgerTagsCompanion Function({
  required String ledgerSyncId,
  required String syncId,
  required String name,
  Value<String?> color,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SharedLedgerTagsTableUpdateCompanionBuilder
    = SharedLedgerTagsCompanion Function({
  Value<String> ledgerSyncId,
  Value<String> syncId,
  Value<String> name,
  Value<String?> color,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SharedLedgerTagsTableFilterComposer
    extends Composer<_$BeeDatabase, $SharedLedgerTagsTable> {
  $$SharedLedgerTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SharedLedgerTagsTableOrderingComposer
    extends Composer<_$BeeDatabase, $SharedLedgerTagsTable> {
  $$SharedLedgerTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SharedLedgerTagsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $SharedLedgerTagsTable> {
  $$SharedLedgerTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ledgerSyncId => $composableBuilder(
      column: $table.ledgerSyncId, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SharedLedgerTagsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $SharedLedgerTagsTable,
    SharedLedgerTag,
    $$SharedLedgerTagsTableFilterComposer,
    $$SharedLedgerTagsTableOrderingComposer,
    $$SharedLedgerTagsTableAnnotationComposer,
    $$SharedLedgerTagsTableCreateCompanionBuilder,
    $$SharedLedgerTagsTableUpdateCompanionBuilder,
    (
      SharedLedgerTag,
      BaseReferences<_$BeeDatabase, $SharedLedgerTagsTable, SharedLedgerTag>
    ),
    SharedLedgerTag,
    PrefetchHooks Function()> {
  $$SharedLedgerTagsTableTableManager(
      _$BeeDatabase db, $SharedLedgerTagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedLedgerTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedLedgerTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedLedgerTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ledgerSyncId = const Value.absent(),
            Value<String> syncId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerTagsCompanion(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            color: color,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ledgerSyncId,
            required String syncId,
            required String name,
            Value<String?> color = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerTagsCompanion.insert(
            ledgerSyncId: ledgerSyncId,
            syncId: syncId,
            name: name,
            color: color,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SharedLedgerTagsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $SharedLedgerTagsTable,
    SharedLedgerTag,
    $$SharedLedgerTagsTableFilterComposer,
    $$SharedLedgerTagsTableOrderingComposer,
    $$SharedLedgerTagsTableAnnotationComposer,
    $$SharedLedgerTagsTableCreateCompanionBuilder,
    $$SharedLedgerTagsTableUpdateCompanionBuilder,
    (
      SharedLedgerTag,
      BaseReferences<_$BeeDatabase, $SharedLedgerTagsTable, SharedLedgerTag>
    ),
    SharedLedgerTag,
    PrefetchHooks Function()>;
typedef $$TransactionTagOverridesTableCreateCompanionBuilder
    = TransactionTagOverridesCompanion Function({
  required String transactionSyncId,
  required String tagSyncId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$TransactionTagOverridesTableUpdateCompanionBuilder
    = TransactionTagOverridesCompanion Function({
  Value<String> transactionSyncId,
  Value<String> tagSyncId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$TransactionTagOverridesTableFilterComposer
    extends Composer<_$BeeDatabase, $TransactionTagOverridesTable> {
  $$TransactionTagOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionSyncId => $composableBuilder(
      column: $table.transactionSyncId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagSyncId => $composableBuilder(
      column: $table.tagSyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$TransactionTagOverridesTableOrderingComposer
    extends Composer<_$BeeDatabase, $TransactionTagOverridesTable> {
  $$TransactionTagOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionSyncId => $composableBuilder(
      column: $table.transactionSyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagSyncId => $composableBuilder(
      column: $table.tagSyncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$TransactionTagOverridesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $TransactionTagOverridesTable> {
  $$TransactionTagOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionSyncId => $composableBuilder(
      column: $table.transactionSyncId, builder: (column) => column);

  GeneratedColumn<String> get tagSyncId =>
      $composableBuilder(column: $table.tagSyncId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TransactionTagOverridesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $TransactionTagOverridesTable,
    TransactionTagOverride,
    $$TransactionTagOverridesTableFilterComposer,
    $$TransactionTagOverridesTableOrderingComposer,
    $$TransactionTagOverridesTableAnnotationComposer,
    $$TransactionTagOverridesTableCreateCompanionBuilder,
    $$TransactionTagOverridesTableUpdateCompanionBuilder,
    (
      TransactionTagOverride,
      BaseReferences<_$BeeDatabase, $TransactionTagOverridesTable,
          TransactionTagOverride>
    ),
    TransactionTagOverride,
    PrefetchHooks Function()> {
  $$TransactionTagOverridesTableTableManager(
      _$BeeDatabase db, $TransactionTagOverridesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionTagOverridesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionTagOverridesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionTagOverridesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> transactionSyncId = const Value.absent(),
            Value<String> tagSyncId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionTagOverridesCompanion(
            transactionSyncId: transactionSyncId,
            tagSyncId: tagSyncId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String transactionSyncId,
            required String tagSyncId,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionTagOverridesCompanion.insert(
            transactionSyncId: transactionSyncId,
            tagSyncId: tagSyncId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionTagOverridesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $TransactionTagOverridesTable,
        TransactionTagOverride,
        $$TransactionTagOverridesTableFilterComposer,
        $$TransactionTagOverridesTableOrderingComposer,
        $$TransactionTagOverridesTableAnnotationComposer,
        $$TransactionTagOverridesTableCreateCompanionBuilder,
        $$TransactionTagOverridesTableUpdateCompanionBuilder,
        (
          TransactionTagOverride,
          BaseReferences<_$BeeDatabase, $TransactionTagOverridesTable,
              TransactionTagOverride>
        ),
        TransactionTagOverride,
        PrefetchHooks Function()>;
typedef $$SyncPullErrorsTableCreateCompanionBuilder = SyncPullErrorsCompanion
    Function({
  Value<int> id,
  required int changeId,
  Value<String?> ledgerExternalId,
  required String entityType,
  required String entitySyncId,
  required String action,
  required String rawChangeJson,
  Value<String?> errorClass,
  Value<String?> errorMessage,
  Value<String?> stackTrace,
  required DateTime firstSeenAt,
  required DateTime lastAttemptAt,
  Value<int> attemptCount,
  Value<String?> userAction,
  Value<DateTime?> resolvedAt,
});
typedef $$SyncPullErrorsTableUpdateCompanionBuilder = SyncPullErrorsCompanion
    Function({
  Value<int> id,
  Value<int> changeId,
  Value<String?> ledgerExternalId,
  Value<String> entityType,
  Value<String> entitySyncId,
  Value<String> action,
  Value<String> rawChangeJson,
  Value<String?> errorClass,
  Value<String?> errorMessage,
  Value<String?> stackTrace,
  Value<DateTime> firstSeenAt,
  Value<DateTime> lastAttemptAt,
  Value<int> attemptCount,
  Value<String?> userAction,
  Value<DateTime?> resolvedAt,
});

class $$SyncPullErrorsTableFilterComposer
    extends Composer<_$BeeDatabase, $SyncPullErrorsTable> {
  $$SyncPullErrorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get changeId => $composableBuilder(
      column: $table.changeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ledgerExternalId => $composableBuilder(
      column: $table.ledgerExternalId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawChangeJson => $composableBuilder(
      column: $table.rawChangeJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorClass => $composableBuilder(
      column: $table.errorClass, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stackTrace => $composableBuilder(
      column: $table.stackTrace, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get firstSeenAt => $composableBuilder(
      column: $table.firstSeenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userAction => $composableBuilder(
      column: $table.userAction, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncPullErrorsTableOrderingComposer
    extends Composer<_$BeeDatabase, $SyncPullErrorsTable> {
  $$SyncPullErrorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get changeId => $composableBuilder(
      column: $table.changeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ledgerExternalId => $composableBuilder(
      column: $table.ledgerExternalId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawChangeJson => $composableBuilder(
      column: $table.rawChangeJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorClass => $composableBuilder(
      column: $table.errorClass, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stackTrace => $composableBuilder(
      column: $table.stackTrace, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get firstSeenAt => $composableBuilder(
      column: $table.firstSeenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userAction => $composableBuilder(
      column: $table.userAction, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncPullErrorsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $SyncPullErrorsTable> {
  $$SyncPullErrorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get ledgerExternalId => $composableBuilder(
      column: $table.ledgerExternalId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entitySyncId => $composableBuilder(
      column: $table.entitySyncId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get rawChangeJson => $composableBuilder(
      column: $table.rawChangeJson, builder: (column) => column);

  GeneratedColumn<String> get errorClass => $composableBuilder(
      column: $table.errorClass, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<String> get stackTrace => $composableBuilder(
      column: $table.stackTrace, builder: (column) => column);

  GeneratedColumn<DateTime> get firstSeenAt => $composableBuilder(
      column: $table.firstSeenAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => column);

  GeneratedColumn<String> get userAction => $composableBuilder(
      column: $table.userAction, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => column);
}

class $$SyncPullErrorsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $SyncPullErrorsTable,
    SyncPullError,
    $$SyncPullErrorsTableFilterComposer,
    $$SyncPullErrorsTableOrderingComposer,
    $$SyncPullErrorsTableAnnotationComposer,
    $$SyncPullErrorsTableCreateCompanionBuilder,
    $$SyncPullErrorsTableUpdateCompanionBuilder,
    (
      SyncPullError,
      BaseReferences<_$BeeDatabase, $SyncPullErrorsTable, SyncPullError>
    ),
    SyncPullError,
    PrefetchHooks Function()> {
  $$SyncPullErrorsTableTableManager(
      _$BeeDatabase db, $SyncPullErrorsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncPullErrorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncPullErrorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncPullErrorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> changeId = const Value.absent(),
            Value<String?> ledgerExternalId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entitySyncId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> rawChangeJson = const Value.absent(),
            Value<String?> errorClass = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<String?> stackTrace = const Value.absent(),
            Value<DateTime> firstSeenAt = const Value.absent(),
            Value<DateTime> lastAttemptAt = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<String?> userAction = const Value.absent(),
            Value<DateTime?> resolvedAt = const Value.absent(),
          }) =>
              SyncPullErrorsCompanion(
            id: id,
            changeId: changeId,
            ledgerExternalId: ledgerExternalId,
            entityType: entityType,
            entitySyncId: entitySyncId,
            action: action,
            rawChangeJson: rawChangeJson,
            errorClass: errorClass,
            errorMessage: errorMessage,
            stackTrace: stackTrace,
            firstSeenAt: firstSeenAt,
            lastAttemptAt: lastAttemptAt,
            attemptCount: attemptCount,
            userAction: userAction,
            resolvedAt: resolvedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int changeId,
            Value<String?> ledgerExternalId = const Value.absent(),
            required String entityType,
            required String entitySyncId,
            required String action,
            required String rawChangeJson,
            Value<String?> errorClass = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<String?> stackTrace = const Value.absent(),
            required DateTime firstSeenAt,
            required DateTime lastAttemptAt,
            Value<int> attemptCount = const Value.absent(),
            Value<String?> userAction = const Value.absent(),
            Value<DateTime?> resolvedAt = const Value.absent(),
          }) =>
              SyncPullErrorsCompanion.insert(
            id: id,
            changeId: changeId,
            ledgerExternalId: ledgerExternalId,
            entityType: entityType,
            entitySyncId: entitySyncId,
            action: action,
            rawChangeJson: rawChangeJson,
            errorClass: errorClass,
            errorMessage: errorMessage,
            stackTrace: stackTrace,
            firstSeenAt: firstSeenAt,
            lastAttemptAt: lastAttemptAt,
            attemptCount: attemptCount,
            userAction: userAction,
            resolvedAt: resolvedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncPullErrorsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $SyncPullErrorsTable,
    SyncPullError,
    $$SyncPullErrorsTableFilterComposer,
    $$SyncPullErrorsTableOrderingComposer,
    $$SyncPullErrorsTableAnnotationComposer,
    $$SyncPullErrorsTableCreateCompanionBuilder,
    $$SyncPullErrorsTableUpdateCompanionBuilder,
    (
      SyncPullError,
      BaseReferences<_$BeeDatabase, $SyncPullErrorsTable, SyncPullError>
    ),
    SyncPullError,
    PrefetchHooks Function()>;
typedef $$PendingTransactionMovesTableCreateCompanionBuilder
    = PendingTransactionMovesCompanion Function({
  required String operationId,
  required String scope,
  required String payload,
  Value<int> rowid,
});
typedef $$PendingTransactionMovesTableUpdateCompanionBuilder
    = PendingTransactionMovesCompanion Function({
  Value<String> operationId,
  Value<String> scope,
  Value<String> payload,
  Value<int> rowid,
});

class $$PendingTransactionMovesTableFilterComposer
    extends Composer<_$BeeDatabase, $PendingTransactionMovesTable> {
  $$PendingTransactionMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scope => $composableBuilder(
      column: $table.scope, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));
}

class $$PendingTransactionMovesTableOrderingComposer
    extends Composer<_$BeeDatabase, $PendingTransactionMovesTable> {
  $$PendingTransactionMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scope => $composableBuilder(
      column: $table.scope, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));
}

class $$PendingTransactionMovesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $PendingTransactionMovesTable> {
  $$PendingTransactionMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$PendingTransactionMovesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $PendingTransactionMovesTable,
    PendingTransactionMove,
    $$PendingTransactionMovesTableFilterComposer,
    $$PendingTransactionMovesTableOrderingComposer,
    $$PendingTransactionMovesTableAnnotationComposer,
    $$PendingTransactionMovesTableCreateCompanionBuilder,
    $$PendingTransactionMovesTableUpdateCompanionBuilder,
    (
      PendingTransactionMove,
      BaseReferences<_$BeeDatabase, $PendingTransactionMovesTable,
          PendingTransactionMove>
    ),
    PendingTransactionMove,
    PrefetchHooks Function()> {
  $$PendingTransactionMovesTableTableManager(
      _$BeeDatabase db, $PendingTransactionMovesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingTransactionMovesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingTransactionMovesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingTransactionMovesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> operationId = const Value.absent(),
            Value<String> scope = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingTransactionMovesCompanion(
            operationId: operationId,
            scope: scope,
            payload: payload,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String operationId,
            required String scope,
            required String payload,
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingTransactionMovesCompanion.insert(
            operationId: operationId,
            scope: scope,
            payload: payload,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PendingTransactionMovesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $PendingTransactionMovesTable,
        PendingTransactionMove,
        $$PendingTransactionMovesTableFilterComposer,
        $$PendingTransactionMovesTableOrderingComposer,
        $$PendingTransactionMovesTableAnnotationComposer,
        $$PendingTransactionMovesTableCreateCompanionBuilder,
        $$PendingTransactionMovesTableUpdateCompanionBuilder,
        (
          PendingTransactionMove,
          BaseReferences<_$BeeDatabase, $PendingTransactionMovesTable,
              PendingTransactionMove>
        ),
        PendingTransactionMove,
        PrefetchHooks Function()>;
typedef $$ExchangeRatesTableCreateCompanionBuilder = ExchangeRatesCompanion
    Function({
  required String baseCurrency,
  required String quoteCurrency,
  required String rateDate,
  required String rate,
  required String source,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$ExchangeRatesTableUpdateCompanionBuilder = ExchangeRatesCompanion
    Function({
  Value<String> baseCurrency,
  Value<String> quoteCurrency,
  Value<String> rateDate,
  Value<String> rate,
  Value<String> source,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$ExchangeRatesTableFilterComposer
    extends Composer<_$BeeDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rateDate => $composableBuilder(
      column: $table.rateDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$ExchangeRatesTableOrderingComposer
    extends Composer<_$BeeDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rateDate => $composableBuilder(
      column: $table.rateDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$ExchangeRatesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => column);

  GeneratedColumn<String> get rateDate =>
      $composableBuilder(column: $table.rateDate, builder: (column) => column);

  GeneratedColumn<String> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ExchangeRatesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $ExchangeRatesTable,
    ExchangeRate,
    $$ExchangeRatesTableFilterComposer,
    $$ExchangeRatesTableOrderingComposer,
    $$ExchangeRatesTableAnnotationComposer,
    $$ExchangeRatesTableCreateCompanionBuilder,
    $$ExchangeRatesTableUpdateCompanionBuilder,
    (
      ExchangeRate,
      BaseReferences<_$BeeDatabase, $ExchangeRatesTable, ExchangeRate>
    ),
    ExchangeRate,
    PrefetchHooks Function()> {
  $$ExchangeRatesTableTableManager(_$BeeDatabase db, $ExchangeRatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExchangeRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExchangeRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExchangeRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> baseCurrency = const Value.absent(),
            Value<String> quoteCurrency = const Value.absent(),
            Value<String> rateDate = const Value.absent(),
            Value<String> rate = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExchangeRatesCompanion(
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rateDate: rateDate,
            rate: rate,
            source: source,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String baseCurrency,
            required String quoteCurrency,
            required String rateDate,
            required String rate,
            required String source,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ExchangeRatesCompanion.insert(
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rateDate: rateDate,
            rate: rate,
            source: source,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExchangeRatesTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $ExchangeRatesTable,
    ExchangeRate,
    $$ExchangeRatesTableFilterComposer,
    $$ExchangeRatesTableOrderingComposer,
    $$ExchangeRatesTableAnnotationComposer,
    $$ExchangeRatesTableCreateCompanionBuilder,
    $$ExchangeRatesTableUpdateCompanionBuilder,
    (
      ExchangeRate,
      BaseReferences<_$BeeDatabase, $ExchangeRatesTable, ExchangeRate>
    ),
    ExchangeRate,
    PrefetchHooks Function()>;
typedef $$ExchangeRateOverridesTableCreateCompanionBuilder
    = ExchangeRateOverridesCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  required String baseCurrency,
  required String quoteCurrency,
  required String rate,
  Value<DateTime?> updatedAt,
});
typedef $$ExchangeRateOverridesTableUpdateCompanionBuilder
    = ExchangeRateOverridesCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  Value<String> baseCurrency,
  Value<String> quoteCurrency,
  Value<String> rate,
  Value<DateTime?> updatedAt,
});

class $$ExchangeRateOverridesTableFilterComposer
    extends Composer<_$BeeDatabase, $ExchangeRateOverridesTable> {
  $$ExchangeRateOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ExchangeRateOverridesTableOrderingComposer
    extends Composer<_$BeeDatabase, $ExchangeRateOverridesTable> {
  $$ExchangeRateOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ExchangeRateOverridesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $ExchangeRateOverridesTable> {
  $$ExchangeRateOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => column);

  GeneratedColumn<String> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExchangeRateOverridesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $ExchangeRateOverridesTable,
    ExchangeRateOverride,
    $$ExchangeRateOverridesTableFilterComposer,
    $$ExchangeRateOverridesTableOrderingComposer,
    $$ExchangeRateOverridesTableAnnotationComposer,
    $$ExchangeRateOverridesTableCreateCompanionBuilder,
    $$ExchangeRateOverridesTableUpdateCompanionBuilder,
    (
      ExchangeRateOverride,
      BaseReferences<_$BeeDatabase, $ExchangeRateOverridesTable,
          ExchangeRateOverride>
    ),
    ExchangeRateOverride,
    PrefetchHooks Function()> {
  $$ExchangeRateOverridesTableTableManager(
      _$BeeDatabase db, $ExchangeRateOverridesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExchangeRateOverridesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ExchangeRateOverridesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExchangeRateOverridesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<String> quoteCurrency = const Value.absent(),
            Value<String> rate = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ExchangeRateOverridesCompanion(
            id: id,
            syncId: syncId,
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rate: rate,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            required String baseCurrency,
            required String quoteCurrency,
            required String rate,
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ExchangeRateOverridesCompanion.insert(
            id: id,
            syncId: syncId,
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rate: rate,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExchangeRateOverridesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $ExchangeRateOverridesTable,
        ExchangeRateOverride,
        $$ExchangeRateOverridesTableFilterComposer,
        $$ExchangeRateOverridesTableOrderingComposer,
        $$ExchangeRateOverridesTableAnnotationComposer,
        $$ExchangeRateOverridesTableCreateCompanionBuilder,
        $$ExchangeRateOverridesTableUpdateCompanionBuilder,
        (
          ExchangeRateOverride,
          BaseReferences<_$BeeDatabase, $ExchangeRateOverridesTable,
              ExchangeRateOverride>
        ),
        ExchangeRateOverride,
        PrefetchHooks Function()>;
typedef $$AiRecognitionTasksTableCreateCompanionBuilder
    = AiRecognitionTasksCompanion Function({
  required String id,
  required String sourceType,
  required String status,
  Value<String?> stage,
  required String landingMode,
  required int targetLedgerId,
  Value<String> targetLedgerName,
  Value<bool> autoAddAttachment,
  Value<bool> keepOriginal,
  Value<String?> stagedMediaPath,
  Value<String?> recognitionMediaPath,
  Value<String?> rawText,
  Value<String> billingTypesJson,
  Value<String?> providerLabel,
  Value<int?> elapsedMs,
  Value<String?> errorCode,
  Value<String?> errorMessage,
  Value<int> retryCount,
  Value<DateTime> createdAt,
  Value<DateTime?> startedAt,
  Value<DateTime?> finishedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$AiRecognitionTasksTableUpdateCompanionBuilder
    = AiRecognitionTasksCompanion Function({
  Value<String> id,
  Value<String> sourceType,
  Value<String> status,
  Value<String?> stage,
  Value<String> landingMode,
  Value<int> targetLedgerId,
  Value<String> targetLedgerName,
  Value<bool> autoAddAttachment,
  Value<bool> keepOriginal,
  Value<String?> stagedMediaPath,
  Value<String?> recognitionMediaPath,
  Value<String?> rawText,
  Value<String> billingTypesJson,
  Value<String?> providerLabel,
  Value<int?> elapsedMs,
  Value<String?> errorCode,
  Value<String?> errorMessage,
  Value<int> retryCount,
  Value<DateTime> createdAt,
  Value<DateTime?> startedAt,
  Value<DateTime?> finishedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$AiRecognitionTasksTableFilterComposer
    extends Composer<_$BeeDatabase, $AiRecognitionTasksTable> {
  $$AiRecognitionTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stage => $composableBuilder(
      column: $table.stage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get landingMode => $composableBuilder(
      column: $table.landingMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetLedgerId => $composableBuilder(
      column: $table.targetLedgerId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetLedgerName => $composableBuilder(
      column: $table.targetLedgerName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get autoAddAttachment => $composableBuilder(
      column: $table.autoAddAttachment,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get keepOriginal => $composableBuilder(
      column: $table.keepOriginal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stagedMediaPath => $composableBuilder(
      column: $table.stagedMediaPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recognitionMediaPath => $composableBuilder(
      column: $table.recognitionMediaPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billingTypesJson => $composableBuilder(
      column: $table.billingTypesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get providerLabel => $composableBuilder(
      column: $table.providerLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get elapsedMs => $composableBuilder(
      column: $table.elapsedMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorCode => $composableBuilder(
      column: $table.errorCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AiRecognitionTasksTableOrderingComposer
    extends Composer<_$BeeDatabase, $AiRecognitionTasksTable> {
  $$AiRecognitionTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stage => $composableBuilder(
      column: $table.stage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get landingMode => $composableBuilder(
      column: $table.landingMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetLedgerId => $composableBuilder(
      column: $table.targetLedgerId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetLedgerName => $composableBuilder(
      column: $table.targetLedgerName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get autoAddAttachment => $composableBuilder(
      column: $table.autoAddAttachment,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get keepOriginal => $composableBuilder(
      column: $table.keepOriginal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stagedMediaPath => $composableBuilder(
      column: $table.stagedMediaPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recognitionMediaPath => $composableBuilder(
      column: $table.recognitionMediaPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingTypesJson => $composableBuilder(
      column: $table.billingTypesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get providerLabel => $composableBuilder(
      column: $table.providerLabel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
      column: $table.elapsedMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorCode => $composableBuilder(
      column: $table.errorCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AiRecognitionTasksTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AiRecognitionTasksTable> {
  $$AiRecognitionTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<String> get landingMode => $composableBuilder(
      column: $table.landingMode, builder: (column) => column);

  GeneratedColumn<int> get targetLedgerId => $composableBuilder(
      column: $table.targetLedgerId, builder: (column) => column);

  GeneratedColumn<String> get targetLedgerName => $composableBuilder(
      column: $table.targetLedgerName, builder: (column) => column);

  GeneratedColumn<bool> get autoAddAttachment => $composableBuilder(
      column: $table.autoAddAttachment, builder: (column) => column);

  GeneratedColumn<bool> get keepOriginal => $composableBuilder(
      column: $table.keepOriginal, builder: (column) => column);

  GeneratedColumn<String> get stagedMediaPath => $composableBuilder(
      column: $table.stagedMediaPath, builder: (column) => column);

  GeneratedColumn<String> get recognitionMediaPath => $composableBuilder(
      column: $table.recognitionMediaPath, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get billingTypesJson => $composableBuilder(
      column: $table.billingTypesJson, builder: (column) => column);

  GeneratedColumn<String> get providerLabel => $composableBuilder(
      column: $table.providerLabel, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AiRecognitionTasksTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AiRecognitionTasksTable,
    AiRecognitionTask,
    $$AiRecognitionTasksTableFilterComposer,
    $$AiRecognitionTasksTableOrderingComposer,
    $$AiRecognitionTasksTableAnnotationComposer,
    $$AiRecognitionTasksTableCreateCompanionBuilder,
    $$AiRecognitionTasksTableUpdateCompanionBuilder,
    (
      AiRecognitionTask,
      BaseReferences<_$BeeDatabase, $AiRecognitionTasksTable, AiRecognitionTask>
    ),
    AiRecognitionTask,
    PrefetchHooks Function()> {
  $$AiRecognitionTasksTableTableManager(
      _$BeeDatabase db, $AiRecognitionTasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiRecognitionTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiRecognitionTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiRecognitionTasksTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sourceType = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> stage = const Value.absent(),
            Value<String> landingMode = const Value.absent(),
            Value<int> targetLedgerId = const Value.absent(),
            Value<String> targetLedgerName = const Value.absent(),
            Value<bool> autoAddAttachment = const Value.absent(),
            Value<bool> keepOriginal = const Value.absent(),
            Value<String?> stagedMediaPath = const Value.absent(),
            Value<String?> recognitionMediaPath = const Value.absent(),
            Value<String?> rawText = const Value.absent(),
            Value<String> billingTypesJson = const Value.absent(),
            Value<String?> providerLabel = const Value.absent(),
            Value<int?> elapsedMs = const Value.absent(),
            Value<String?> errorCode = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiRecognitionTasksCompanion(
            id: id,
            sourceType: sourceType,
            status: status,
            stage: stage,
            landingMode: landingMode,
            targetLedgerId: targetLedgerId,
            targetLedgerName: targetLedgerName,
            autoAddAttachment: autoAddAttachment,
            keepOriginal: keepOriginal,
            stagedMediaPath: stagedMediaPath,
            recognitionMediaPath: recognitionMediaPath,
            rawText: rawText,
            billingTypesJson: billingTypesJson,
            providerLabel: providerLabel,
            elapsedMs: elapsedMs,
            errorCode: errorCode,
            errorMessage: errorMessage,
            retryCount: retryCount,
            createdAt: createdAt,
            startedAt: startedAt,
            finishedAt: finishedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sourceType,
            required String status,
            Value<String?> stage = const Value.absent(),
            required String landingMode,
            required int targetLedgerId,
            Value<String> targetLedgerName = const Value.absent(),
            Value<bool> autoAddAttachment = const Value.absent(),
            Value<bool> keepOriginal = const Value.absent(),
            Value<String?> stagedMediaPath = const Value.absent(),
            Value<String?> recognitionMediaPath = const Value.absent(),
            Value<String?> rawText = const Value.absent(),
            Value<String> billingTypesJson = const Value.absent(),
            Value<String?> providerLabel = const Value.absent(),
            Value<int?> elapsedMs = const Value.absent(),
            Value<String?> errorCode = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiRecognitionTasksCompanion.insert(
            id: id,
            sourceType: sourceType,
            status: status,
            stage: stage,
            landingMode: landingMode,
            targetLedgerId: targetLedgerId,
            targetLedgerName: targetLedgerName,
            autoAddAttachment: autoAddAttachment,
            keepOriginal: keepOriginal,
            stagedMediaPath: stagedMediaPath,
            recognitionMediaPath: recognitionMediaPath,
            rawText: rawText,
            billingTypesJson: billingTypesJson,
            providerLabel: providerLabel,
            elapsedMs: elapsedMs,
            errorCode: errorCode,
            errorMessage: errorMessage,
            retryCount: retryCount,
            createdAt: createdAt,
            startedAt: startedAt,
            finishedAt: finishedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AiRecognitionTasksTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AiRecognitionTasksTable,
    AiRecognitionTask,
    $$AiRecognitionTasksTableFilterComposer,
    $$AiRecognitionTasksTableOrderingComposer,
    $$AiRecognitionTasksTableAnnotationComposer,
    $$AiRecognitionTasksTableCreateCompanionBuilder,
    $$AiRecognitionTasksTableUpdateCompanionBuilder,
    (
      AiRecognitionTask,
      BaseReferences<_$BeeDatabase, $AiRecognitionTasksTable, AiRecognitionTask>
    ),
    AiRecognitionTask,
    PrefetchHooks Function()>;
typedef $$AiRecognitionDraftsTableCreateCompanionBuilder
    = AiRecognitionDraftsCompanion Function({
  required String id,
  required String taskId,
  Value<int> sortIndex,
  required String status,
  required String type,
  required double amount,
  Value<String?> currencyCode,
  required DateTime happenedAt,
  Value<String?> note,
  required int ledgerId,
  Value<int?> categoryId,
  Value<String?> categorySyncIdOverride,
  Value<String?> categoryName,
  Value<int?> accountId,
  Value<String?> accountSyncIdOverride,
  Value<String?> accountName,
  Value<int?> toAccountId,
  Value<String?> toAccountSyncIdOverride,
  Value<String?> toAccountName,
  Value<bool> attachSourceImage,
  Value<String> warningsJson,
  Value<int?> confirmedTransactionId,
  Value<String> rawBillJson,
  Value<int> rowid,
});
typedef $$AiRecognitionDraftsTableUpdateCompanionBuilder
    = AiRecognitionDraftsCompanion Function({
  Value<String> id,
  Value<String> taskId,
  Value<int> sortIndex,
  Value<String> status,
  Value<String> type,
  Value<double> amount,
  Value<String?> currencyCode,
  Value<DateTime> happenedAt,
  Value<String?> note,
  Value<int> ledgerId,
  Value<int?> categoryId,
  Value<String?> categorySyncIdOverride,
  Value<String?> categoryName,
  Value<int?> accountId,
  Value<String?> accountSyncIdOverride,
  Value<String?> accountName,
  Value<int?> toAccountId,
  Value<String?> toAccountSyncIdOverride,
  Value<String?> toAccountName,
  Value<bool> attachSourceImage,
  Value<String> warningsJson,
  Value<int?> confirmedTransactionId,
  Value<String> rawBillJson,
  Value<int> rowid,
});

class $$AiRecognitionDraftsTableFilterComposer
    extends Composer<_$BeeDatabase, $AiRecognitionDraftsTable> {
  $$AiRecognitionDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortIndex => $composableBuilder(
      column: $table.sortIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryName => $composableBuilder(
      column: $table.categoryName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountName => $composableBuilder(
      column: $table.accountName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountName => $composableBuilder(
      column: $table.toAccountName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get attachSourceImage => $composableBuilder(
      column: $table.attachSourceImage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get warningsJson => $composableBuilder(
      column: $table.warningsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get confirmedTransactionId => $composableBuilder(
      column: $table.confirmedTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawBillJson => $composableBuilder(
      column: $table.rawBillJson, builder: (column) => ColumnFilters(column));
}

class $$AiRecognitionDraftsTableOrderingComposer
    extends Composer<_$BeeDatabase, $AiRecognitionDraftsTable> {
  $$AiRecognitionDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortIndex => $composableBuilder(
      column: $table.sortIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryName => $composableBuilder(
      column: $table.categoryName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountName => $composableBuilder(
      column: $table.accountName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountName => $composableBuilder(
      column: $table.toAccountName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get attachSourceImage => $composableBuilder(
      column: $table.attachSourceImage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get warningsJson => $composableBuilder(
      column: $table.warningsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get confirmedTransactionId => $composableBuilder(
      column: $table.confirmedTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawBillJson => $composableBuilder(
      column: $table.rawBillJson, builder: (column) => ColumnOrderings(column));
}

class $$AiRecognitionDraftsTableAnnotationComposer
    extends Composer<_$BeeDatabase, $AiRecognitionDraftsTable> {
  $$AiRecognitionDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<DateTime> get happenedAt => $composableBuilder(
      column: $table.happenedAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get categorySyncIdOverride => $composableBuilder(
      column: $table.categorySyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get categoryName => $composableBuilder(
      column: $table.categoryName, builder: (column) => column);

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get accountSyncIdOverride => $composableBuilder(
      column: $table.accountSyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get accountName => $composableBuilder(
      column: $table.accountName, builder: (column) => column);

  GeneratedColumn<int> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<String> get toAccountSyncIdOverride => $composableBuilder(
      column: $table.toAccountSyncIdOverride, builder: (column) => column);

  GeneratedColumn<String> get toAccountName => $composableBuilder(
      column: $table.toAccountName, builder: (column) => column);

  GeneratedColumn<bool> get attachSourceImage => $composableBuilder(
      column: $table.attachSourceImage, builder: (column) => column);

  GeneratedColumn<String> get warningsJson => $composableBuilder(
      column: $table.warningsJson, builder: (column) => column);

  GeneratedColumn<int> get confirmedTransactionId => $composableBuilder(
      column: $table.confirmedTransactionId, builder: (column) => column);

  GeneratedColumn<String> get rawBillJson => $composableBuilder(
      column: $table.rawBillJson, builder: (column) => column);
}

class $$AiRecognitionDraftsTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $AiRecognitionDraftsTable,
    AiRecognitionDraft,
    $$AiRecognitionDraftsTableFilterComposer,
    $$AiRecognitionDraftsTableOrderingComposer,
    $$AiRecognitionDraftsTableAnnotationComposer,
    $$AiRecognitionDraftsTableCreateCompanionBuilder,
    $$AiRecognitionDraftsTableUpdateCompanionBuilder,
    (
      AiRecognitionDraft,
      BaseReferences<_$BeeDatabase, $AiRecognitionDraftsTable,
          AiRecognitionDraft>
    ),
    AiRecognitionDraft,
    PrefetchHooks Function()> {
  $$AiRecognitionDraftsTableTableManager(
      _$BeeDatabase db, $AiRecognitionDraftsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiRecognitionDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiRecognitionDraftsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiRecognitionDraftsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> taskId = const Value.absent(),
            Value<int> sortIndex = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> currencyCode = const Value.absent(),
            Value<DateTime> happenedAt = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> ledgerId = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<String?> categorySyncIdOverride = const Value.absent(),
            Value<String?> categoryName = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<String?> accountSyncIdOverride = const Value.absent(),
            Value<String?> accountName = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<String?> toAccountSyncIdOverride = const Value.absent(),
            Value<String?> toAccountName = const Value.absent(),
            Value<bool> attachSourceImage = const Value.absent(),
            Value<String> warningsJson = const Value.absent(),
            Value<int?> confirmedTransactionId = const Value.absent(),
            Value<String> rawBillJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiRecognitionDraftsCompanion(
            id: id,
            taskId: taskId,
            sortIndex: sortIndex,
            status: status,
            type: type,
            amount: amount,
            currencyCode: currencyCode,
            happenedAt: happenedAt,
            note: note,
            ledgerId: ledgerId,
            categoryId: categoryId,
            categorySyncIdOverride: categorySyncIdOverride,
            categoryName: categoryName,
            accountId: accountId,
            accountSyncIdOverride: accountSyncIdOverride,
            accountName: accountName,
            toAccountId: toAccountId,
            toAccountSyncIdOverride: toAccountSyncIdOverride,
            toAccountName: toAccountName,
            attachSourceImage: attachSourceImage,
            warningsJson: warningsJson,
            confirmedTransactionId: confirmedTransactionId,
            rawBillJson: rawBillJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String taskId,
            Value<int> sortIndex = const Value.absent(),
            required String status,
            required String type,
            required double amount,
            Value<String?> currencyCode = const Value.absent(),
            required DateTime happenedAt,
            Value<String?> note = const Value.absent(),
            required int ledgerId,
            Value<int?> categoryId = const Value.absent(),
            Value<String?> categorySyncIdOverride = const Value.absent(),
            Value<String?> categoryName = const Value.absent(),
            Value<int?> accountId = const Value.absent(),
            Value<String?> accountSyncIdOverride = const Value.absent(),
            Value<String?> accountName = const Value.absent(),
            Value<int?> toAccountId = const Value.absent(),
            Value<String?> toAccountSyncIdOverride = const Value.absent(),
            Value<String?> toAccountName = const Value.absent(),
            Value<bool> attachSourceImage = const Value.absent(),
            Value<String> warningsJson = const Value.absent(),
            Value<int?> confirmedTransactionId = const Value.absent(),
            Value<String> rawBillJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiRecognitionDraftsCompanion.insert(
            id: id,
            taskId: taskId,
            sortIndex: sortIndex,
            status: status,
            type: type,
            amount: amount,
            currencyCode: currencyCode,
            happenedAt: happenedAt,
            note: note,
            ledgerId: ledgerId,
            categoryId: categoryId,
            categorySyncIdOverride: categorySyncIdOverride,
            categoryName: categoryName,
            accountId: accountId,
            accountSyncIdOverride: accountSyncIdOverride,
            accountName: accountName,
            toAccountId: toAccountId,
            toAccountSyncIdOverride: toAccountSyncIdOverride,
            toAccountName: toAccountName,
            attachSourceImage: attachSourceImage,
            warningsJson: warningsJson,
            confirmedTransactionId: confirmedTransactionId,
            rawBillJson: rawBillJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AiRecognitionDraftsTableProcessedTableManager = ProcessedTableManager<
    _$BeeDatabase,
    $AiRecognitionDraftsTable,
    AiRecognitionDraft,
    $$AiRecognitionDraftsTableFilterComposer,
    $$AiRecognitionDraftsTableOrderingComposer,
    $$AiRecognitionDraftsTableAnnotationComposer,
    $$AiRecognitionDraftsTableCreateCompanionBuilder,
    $$AiRecognitionDraftsTableUpdateCompanionBuilder,
    (
      AiRecognitionDraft,
      BaseReferences<_$BeeDatabase, $AiRecognitionDraftsTable,
          AiRecognitionDraft>
    ),
    AiRecognitionDraft,
    PrefetchHooks Function()>;
typedef $$LegacyValuationNoticesTableCreateCompanionBuilder
    = LegacyValuationNoticesCompanion Function({
  Value<int> accountId,
  required double preUpgradeInitialBalance,
  required double legacyFlowDelta,
  required int legacyTxCount,
  Value<DateTime> createdAt,
});
typedef $$LegacyValuationNoticesTableUpdateCompanionBuilder
    = LegacyValuationNoticesCompanion Function({
  Value<int> accountId,
  Value<double> preUpgradeInitialBalance,
  Value<double> legacyFlowDelta,
  Value<int> legacyTxCount,
  Value<DateTime> createdAt,
});

class $$LegacyValuationNoticesTableFilterComposer
    extends Composer<_$BeeDatabase, $LegacyValuationNoticesTable> {
  $$LegacyValuationNoticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get preUpgradeInitialBalance => $composableBuilder(
      column: $table.preUpgradeInitialBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get legacyFlowDelta => $composableBuilder(
      column: $table.legacyFlowDelta,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get legacyTxCount => $composableBuilder(
      column: $table.legacyTxCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$LegacyValuationNoticesTableOrderingComposer
    extends Composer<_$BeeDatabase, $LegacyValuationNoticesTable> {
  $$LegacyValuationNoticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get preUpgradeInitialBalance => $composableBuilder(
      column: $table.preUpgradeInitialBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get legacyFlowDelta => $composableBuilder(
      column: $table.legacyFlowDelta,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get legacyTxCount => $composableBuilder(
      column: $table.legacyTxCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$LegacyValuationNoticesTableAnnotationComposer
    extends Composer<_$BeeDatabase, $LegacyValuationNoticesTable> {
  $$LegacyValuationNoticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<double> get preUpgradeInitialBalance => $composableBuilder(
      column: $table.preUpgradeInitialBalance, builder: (column) => column);

  GeneratedColumn<double> get legacyFlowDelta => $composableBuilder(
      column: $table.legacyFlowDelta, builder: (column) => column);

  GeneratedColumn<int> get legacyTxCount => $composableBuilder(
      column: $table.legacyTxCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LegacyValuationNoticesTableTableManager extends RootTableManager<
    _$BeeDatabase,
    $LegacyValuationNoticesTable,
    LegacyValuationNotice,
    $$LegacyValuationNoticesTableFilterComposer,
    $$LegacyValuationNoticesTableOrderingComposer,
    $$LegacyValuationNoticesTableAnnotationComposer,
    $$LegacyValuationNoticesTableCreateCompanionBuilder,
    $$LegacyValuationNoticesTableUpdateCompanionBuilder,
    (
      LegacyValuationNotice,
      BaseReferences<_$BeeDatabase, $LegacyValuationNoticesTable,
          LegacyValuationNotice>
    ),
    LegacyValuationNotice,
    PrefetchHooks Function()> {
  $$LegacyValuationNoticesTableTableManager(
      _$BeeDatabase db, $LegacyValuationNoticesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegacyValuationNoticesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LegacyValuationNoticesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LegacyValuationNoticesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> accountId = const Value.absent(),
            Value<double> preUpgradeInitialBalance = const Value.absent(),
            Value<double> legacyFlowDelta = const Value.absent(),
            Value<int> legacyTxCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              LegacyValuationNoticesCompanion(
            accountId: accountId,
            preUpgradeInitialBalance: preUpgradeInitialBalance,
            legacyFlowDelta: legacyFlowDelta,
            legacyTxCount: legacyTxCount,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> accountId = const Value.absent(),
            required double preUpgradeInitialBalance,
            required double legacyFlowDelta,
            required int legacyTxCount,
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              LegacyValuationNoticesCompanion.insert(
            accountId: accountId,
            preUpgradeInitialBalance: preUpgradeInitialBalance,
            legacyFlowDelta: legacyFlowDelta,
            legacyTxCount: legacyTxCount,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LegacyValuationNoticesTableProcessedTableManager
    = ProcessedTableManager<
        _$BeeDatabase,
        $LegacyValuationNoticesTable,
        LegacyValuationNotice,
        $$LegacyValuationNoticesTableFilterComposer,
        $$LegacyValuationNoticesTableOrderingComposer,
        $$LegacyValuationNoticesTableAnnotationComposer,
        $$LegacyValuationNoticesTableCreateCompanionBuilder,
        $$LegacyValuationNoticesTableUpdateCompanionBuilder,
        (
          LegacyValuationNotice,
          BaseReferences<_$BeeDatabase, $LegacyValuationNoticesTable,
              LegacyValuationNotice>
        ),
        LegacyValuationNotice,
        PrefetchHooks Function()>;

class $BeeDatabaseManager {
  final _$BeeDatabase _db;
  $BeeDatabaseManager(this._db);
  $$LedgersTableTableManager get ledgers =>
      $$LedgersTableTableManager(_db, _db.ledgers);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$RecurringTransactionsTableTableManager get recurringTransactions =>
      $$RecurringTransactionsTableTableManager(_db, _db.recurringTransactions);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$AgentMemoriesTableTableManager get agentMemories =>
      $$AgentMemoriesTableTableManager(_db, _db.agentMemories);
  $$AgentConversationSummariesTableTableManager
      get agentConversationSummaries =>
          $$AgentConversationSummariesTableTableManager(
              _db, _db.agentConversationSummaries);
  $$AgentRunsTableTableManager get agentRuns =>
      $$AgentRunsTableTableManager(_db, _db.agentRuns);
  $$AgentToolCallsTableTableManager get agentToolCalls =>
      $$AgentToolCallsTableTableManager(_db, _db.agentToolCalls);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$TransactionTagsTableTableManager get transactionTags =>
      $$TransactionTagsTableTableManager(_db, _db.transactionTags);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$TransactionAttachmentsTableTableManager get transactionAttachments =>
      $$TransactionAttachmentsTableTableManager(
          _db, _db.transactionAttachments);
  $$LocalChangesTableTableManager get localChanges =>
      $$LocalChangesTableTableManager(_db, _db.localChanges);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$LedgerMembersTableTableManager get ledgerMembers =>
      $$LedgerMembersTableTableManager(_db, _db.ledgerMembers);
  $$SharedLedgerCategoriesTableTableManager get sharedLedgerCategories =>
      $$SharedLedgerCategoriesTableTableManager(
          _db, _db.sharedLedgerCategories);
  $$SharedLedgerAccountsTableTableManager get sharedLedgerAccounts =>
      $$SharedLedgerAccountsTableTableManager(_db, _db.sharedLedgerAccounts);
  $$SharedLedgerTagsTableTableManager get sharedLedgerTags =>
      $$SharedLedgerTagsTableTableManager(_db, _db.sharedLedgerTags);
  $$TransactionTagOverridesTableTableManager get transactionTagOverrides =>
      $$TransactionTagOverridesTableTableManager(
          _db, _db.transactionTagOverrides);
  $$SyncPullErrorsTableTableManager get syncPullErrors =>
      $$SyncPullErrorsTableTableManager(_db, _db.syncPullErrors);
  $$PendingTransactionMovesTableTableManager get pendingTransactionMoves =>
      $$PendingTransactionMovesTableTableManager(
          _db, _db.pendingTransactionMoves);
  $$ExchangeRatesTableTableManager get exchangeRates =>
      $$ExchangeRatesTableTableManager(_db, _db.exchangeRates);
  $$ExchangeRateOverridesTableTableManager get exchangeRateOverrides =>
      $$ExchangeRateOverridesTableTableManager(_db, _db.exchangeRateOverrides);
  $$AiRecognitionTasksTableTableManager get aiRecognitionTasks =>
      $$AiRecognitionTasksTableTableManager(_db, _db.aiRecognitionTasks);
  $$AiRecognitionDraftsTableTableManager get aiRecognitionDrafts =>
      $$AiRecognitionDraftsTableTableManager(_db, _db.aiRecognitionDrafts);
  $$LegacyValuationNoticesTableTableManager get legacyValuationNotices =>
      $$LegacyValuationNoticesTableTableManager(
          _db, _db.legacyValuationNotices);
}
