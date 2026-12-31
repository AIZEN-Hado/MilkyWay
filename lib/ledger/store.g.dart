// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store.dart';

// ignore_for_file: type=lint
class Preferences extends Table with TableInfo<Preferences, Dbpreferences> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Preferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbpreferences> instance, {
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
  Dbpreferences map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbpreferences(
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
  Preferences createAlias(String alias) {
    return Preferences(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Dbpreferences extends DataClass implements Insertable<Dbpreferences> {
  final String key;
  final String value;
  const Dbpreferences({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory Dbpreferences.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbpreferences(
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

  Dbpreferences copyWith({String? key, String? value}) =>
      Dbpreferences(key: key ?? this.key, value: value ?? this.value);
  Dbpreferences copyWithCompanion(PreferencesCompanion data) {
    return Dbpreferences(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbpreferences(')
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
      (other is Dbpreferences &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Dbpreferences> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Dbpreferences> custom({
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

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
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
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Milks extends Table with TableInfo<Milks, Dbmilks> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Milks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT TRUE',
    defaultValue: const CustomExpression('TRUE'),
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  late final GeneratedColumn<int> rate = GeneratedColumn<int>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (rate > 0)',
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
    'stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _valuationMeta = const VerificationMeta(
    'valuation',
  );
  late final GeneratedColumn<int> valuation = GeneratedColumn<int>(
    'valuation',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (valuation >= 0)',
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'L\'',
    defaultValue: const CustomExpression('\'L\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    position,
    enabled,
    rate,
    stock,
    valuation,
    unit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbmilks> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    }
    if (data.containsKey('valuation')) {
      context.handle(
        _valuationMeta,
        valuation.isAcceptableOrUnknown(data['valuation']!, _valuationMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dbmilks map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbmilks(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate'],
      )!,
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock'],
      )!,
      valuation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valuation'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
    );
  }

  @override
  Milks createAlias(String alias) {
    return Milks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Dbmilks extends DataClass implements Insertable<Dbmilks> {
  final int id;
  final String name;
  final int position;
  final bool enabled;
  final int rate;
  final int stock;
  final int? valuation;
  final String unit;
  const Dbmilks({
    required this.id,
    required this.name,
    required this.position,
    required this.enabled,
    required this.rate,
    required this.stock,
    this.valuation,
    required this.unit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['enabled'] = Variable<bool>(enabled);
    map['rate'] = Variable<int>(rate);
    map['stock'] = Variable<int>(stock);
    if (!nullToAbsent || valuation != null) {
      map['valuation'] = Variable<int>(valuation);
    }
    map['unit'] = Variable<String>(unit);
    return map;
  }

  MilksCompanion toCompanion(bool nullToAbsent) {
    return MilksCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      enabled: Value(enabled),
      rate: Value(rate),
      stock: Value(stock),
      valuation: valuation == null && nullToAbsent
          ? const Value.absent()
          : Value(valuation),
      unit: Value(unit),
    );
  }

  factory Dbmilks.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbmilks(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      rate: serializer.fromJson<int>(json['rate']),
      stock: serializer.fromJson<int>(json['stock']),
      valuation: serializer.fromJson<int?>(json['valuation']),
      unit: serializer.fromJson<String>(json['unit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'enabled': serializer.toJson<bool>(enabled),
      'rate': serializer.toJson<int>(rate),
      'stock': serializer.toJson<int>(stock),
      'valuation': serializer.toJson<int?>(valuation),
      'unit': serializer.toJson<String>(unit),
    };
  }

  Dbmilks copyWith({
    int? id,
    String? name,
    int? position,
    bool? enabled,
    int? rate,
    int? stock,
    Value<int?> valuation = const Value.absent(),
    String? unit,
  }) => Dbmilks(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    enabled: enabled ?? this.enabled,
    rate: rate ?? this.rate,
    stock: stock ?? this.stock,
    valuation: valuation.present ? valuation.value : this.valuation,
    unit: unit ?? this.unit,
  );
  Dbmilks copyWithCompanion(MilksCompanion data) {
    return Dbmilks(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      rate: data.rate.present ? data.rate.value : this.rate,
      stock: data.stock.present ? data.stock.value : this.stock,
      valuation: data.valuation.present ? data.valuation.value : this.valuation,
      unit: data.unit.present ? data.unit.value : this.unit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbmilks(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('enabled: $enabled, ')
          ..write('rate: $rate, ')
          ..write('stock: $stock, ')
          ..write('valuation: $valuation, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, position, enabled, rate, stock, valuation, unit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbmilks &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.enabled == this.enabled &&
          other.rate == this.rate &&
          other.stock == this.stock &&
          other.valuation == this.valuation &&
          other.unit == this.unit);
}

class MilksCompanion extends UpdateCompanion<Dbmilks> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  final Value<bool> enabled;
  final Value<int> rate;
  final Value<int> stock;
  final Value<int?> valuation;
  final Value<String> unit;
  const MilksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rate = const Value.absent(),
    this.stock = const Value.absent(),
    this.valuation = const Value.absent(),
    this.unit = const Value.absent(),
  });
  MilksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int position,
    this.enabled = const Value.absent(),
    required int rate,
    this.stock = const Value.absent(),
    this.valuation = const Value.absent(),
    this.unit = const Value.absent(),
  }) : name = Value(name),
       position = Value(position),
       rate = Value(rate);
  static Insertable<Dbmilks> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<bool>? enabled,
    Expression<int>? rate,
    Expression<int>? stock,
    Expression<int>? valuation,
    Expression<String>? unit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (enabled != null) 'enabled': enabled,
      if (rate != null) 'rate': rate,
      if (stock != null) 'stock': stock,
      if (valuation != null) 'valuation': valuation,
      if (unit != null) 'unit': unit,
    });
  }

  MilksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
    Value<bool>? enabled,
    Value<int>? rate,
    Value<int>? stock,
    Value<int?>? valuation,
    Value<String>? unit,
  }) {
    return MilksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      enabled: enabled ?? this.enabled,
      rate: rate ?? this.rate,
      stock: stock ?? this.stock,
      valuation: valuation ?? this.valuation,
      unit: unit ?? this.unit,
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
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rate.present) {
      map['rate'] = Variable<int>(rate.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (valuation.present) {
      map['valuation'] = Variable<int>(valuation.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('enabled: $enabled, ')
          ..write('rate: $rate, ')
          ..write('stock: $stock, ')
          ..write('valuation: $valuation, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }
}

class Packs extends Table with TableInfo<Packs, Dbpacks> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Packs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _milkMeta = const VerificationMeta('milk');
  late final GeneratedColumn<int> milk = GeneratedColumn<int>(
    'milk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES milks(id)',
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  late final GeneratedColumn<int> ml = GeneratedColumn<int>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (ml > 0)',
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (price > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [milk, ml, price];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbpacks> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('milk')) {
      context.handle(
        _milkMeta,
        milk.isAcceptableOrUnknown(data['milk']!, _milkMeta),
      );
    } else if (isInserting) {
      context.missing(_milkMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {milk, ml};
  @override
  Dbpacks map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbpacks(
      milk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}milk'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ml'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      ),
    );
  }

  @override
  Packs createAlias(String alias) {
    return Packs(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (milk, ml)'];
  @override
  bool get dontWriteConstraints => true;
}

class Dbpacks extends DataClass implements Insertable<Dbpacks> {
  final int milk;
  final int ml;
  final int? price;
  const Dbpacks({required this.milk, required this.ml, this.price});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['milk'] = Variable<int>(milk);
    map['ml'] = Variable<int>(ml);
    if (!nullToAbsent || price != null) {
      map['price'] = Variable<int>(price);
    }
    return map;
  }

  PacksCompanion toCompanion(bool nullToAbsent) {
    return PacksCompanion(
      milk: Value(milk),
      ml: Value(ml),
      price: price == null && nullToAbsent
          ? const Value.absent()
          : Value(price),
    );
  }

  factory Dbpacks.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbpacks(
      milk: serializer.fromJson<int>(json['milk']),
      ml: serializer.fromJson<int>(json['ml']),
      price: serializer.fromJson<int?>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'milk': serializer.toJson<int>(milk),
      'ml': serializer.toJson<int>(ml),
      'price': serializer.toJson<int?>(price),
    };
  }

  Dbpacks copyWith({
    int? milk,
    int? ml,
    Value<int?> price = const Value.absent(),
  }) => Dbpacks(
    milk: milk ?? this.milk,
    ml: ml ?? this.ml,
    price: price.present ? price.value : this.price,
  );
  Dbpacks copyWithCompanion(PacksCompanion data) {
    return Dbpacks(
      milk: data.milk.present ? data.milk.value : this.milk,
      ml: data.ml.present ? data.ml.value : this.ml,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbpacks(')
          ..write('milk: $milk, ')
          ..write('ml: $ml, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(milk, ml, price);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbpacks &&
          other.milk == this.milk &&
          other.ml == this.ml &&
          other.price == this.price);
}

class PacksCompanion extends UpdateCompanion<Dbpacks> {
  final Value<int> milk;
  final Value<int> ml;
  final Value<int?> price;
  final Value<int> rowid;
  const PacksCompanion({
    this.milk = const Value.absent(),
    this.ml = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PacksCompanion.insert({
    required int milk,
    required int ml,
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : milk = Value(milk),
       ml = Value(ml);
  static Insertable<Dbpacks> custom({
    Expression<int>? milk,
    Expression<int>? ml,
    Expression<int>? price,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (milk != null) 'milk': milk,
      if (ml != null) 'ml': ml,
      if (price != null) 'price': price,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PacksCompanion copyWith({
    Value<int>? milk,
    Value<int>? ml,
    Value<int?>? price,
    Value<int>? rowid,
  }) {
    return PacksCompanion(
      milk: milk ?? this.milk,
      ml: ml ?? this.ml,
      price: price ?? this.price,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (milk.present) {
      map['milk'] = Variable<int>(milk.value);
    }
    if (ml.present) {
      map['ml'] = Variable<int>(ml.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PacksCompanion(')
          ..write('milk: $milk, ')
          ..write('ml: $ml, ')
          ..write('price: $price, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Parties extends Table with TableInfo<Parties, Dbparties> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Parties(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  late final GeneratedColumn<bool> supplier = GeneratedColumn<bool>(
    'supplier',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, supplier, name, phone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parties';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbparties> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {supplier, name, phone},
  ];
  @override
  Dbparties map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbparties(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supplier'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
    );
  }

  @override
  Parties createAlias(String alias) {
    return Parties(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE (supplier, name, phone)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Dbparties extends DataClass implements Insertable<Dbparties> {
  final int id;
  final bool supplier;
  final String name;
  final String phone;
  const Dbparties({
    required this.id,
    required this.supplier,
    required this.name,
    required this.phone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['supplier'] = Variable<bool>(supplier);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    return map;
  }

  PartiesCompanion toCompanion(bool nullToAbsent) {
    return PartiesCompanion(
      id: Value(id),
      supplier: Value(supplier),
      name: Value(name),
      phone: Value(phone),
    );
  }

  factory Dbparties.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbparties(
      id: serializer.fromJson<int>(json['id']),
      supplier: serializer.fromJson<bool>(json['supplier']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'supplier': serializer.toJson<bool>(supplier),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
    };
  }

  Dbparties copyWith({int? id, bool? supplier, String? name, String? phone}) =>
      Dbparties(
        id: id ?? this.id,
        supplier: supplier ?? this.supplier,
        name: name ?? this.name,
        phone: phone ?? this.phone,
      );
  Dbparties copyWithCompanion(PartiesCompanion data) {
    return Dbparties(
      id: data.id.present ? data.id.value : this.id,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbparties(')
          ..write('id: $id, ')
          ..write('supplier: $supplier, ')
          ..write('name: $name, ')
          ..write('phone: $phone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, supplier, name, phone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbparties &&
          other.id == this.id &&
          other.supplier == this.supplier &&
          other.name == this.name &&
          other.phone == this.phone);
}

class PartiesCompanion extends UpdateCompanion<Dbparties> {
  final Value<int> id;
  final Value<bool> supplier;
  final Value<String> name;
  final Value<String> phone;
  const PartiesCompanion({
    this.id = const Value.absent(),
    this.supplier = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
  });
  PartiesCompanion.insert({
    this.id = const Value.absent(),
    required bool supplier,
    required String name,
    required String phone,
  }) : supplier = Value(supplier),
       name = Value(name),
       phone = Value(phone);
  static Insertable<Dbparties> custom({
    Expression<int>? id,
    Expression<bool>? supplier,
    Expression<String>? name,
    Expression<String>? phone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supplier != null) 'supplier': supplier,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
    });
  }

  PartiesCompanion copyWith({
    Value<int>? id,
    Value<bool>? supplier,
    Value<String>? name,
    Value<String>? phone,
  }) {
    return PartiesCompanion(
      id: id ?? this.id,
      supplier: supplier ?? this.supplier,
      name: name ?? this.name,
      phone: phone ?? this.phone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<bool>(supplier.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartiesCompanion(')
          ..write('id: $id, ')
          ..write('supplier: $supplier, ')
          ..write('name: $name, ')
          ..write('phone: $phone')
          ..write(')'))
        .toString();
  }
}

class Rates extends Table with TableInfo<Rates, Dbrates> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Rates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _partyMeta = const VerificationMeta('party');
  late final GeneratedColumn<int> party = GeneratedColumn<int>(
    'party',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES parties(id)',
  );
  static const VerificationMeta _milkMeta = const VerificationMeta('milk');
  late final GeneratedColumn<int> milk = GeneratedColumn<int>(
    'milk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES milks(id)',
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  late final GeneratedColumn<int> rate = GeneratedColumn<int>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (rate > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [party, milk, rate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbrates> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('party')) {
      context.handle(
        _partyMeta,
        party.isAcceptableOrUnknown(data['party']!, _partyMeta),
      );
    } else if (isInserting) {
      context.missing(_partyMeta);
    }
    if (data.containsKey('milk')) {
      context.handle(
        _milkMeta,
        milk.isAcceptableOrUnknown(data['milk']!, _milkMeta),
      );
    } else if (isInserting) {
      context.missing(_milkMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {party, milk};
  @override
  Dbrates map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbrates(
      party: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}party'],
      )!,
      milk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}milk'],
      )!,
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate'],
      )!,
    );
  }

  @override
  Rates createAlias(String alias) {
    return Rates(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (party, milk)'];
  @override
  bool get dontWriteConstraints => true;
}

class Dbrates extends DataClass implements Insertable<Dbrates> {
  final int party;
  final int milk;
  final int rate;
  const Dbrates({required this.party, required this.milk, required this.rate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['party'] = Variable<int>(party);
    map['milk'] = Variable<int>(milk);
    map['rate'] = Variable<int>(rate);
    return map;
  }

  RatesCompanion toCompanion(bool nullToAbsent) {
    return RatesCompanion(
      party: Value(party),
      milk: Value(milk),
      rate: Value(rate),
    );
  }

  factory Dbrates.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbrates(
      party: serializer.fromJson<int>(json['party']),
      milk: serializer.fromJson<int>(json['milk']),
      rate: serializer.fromJson<int>(json['rate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'party': serializer.toJson<int>(party),
      'milk': serializer.toJson<int>(milk),
      'rate': serializer.toJson<int>(rate),
    };
  }

  Dbrates copyWith({int? party, int? milk, int? rate}) => Dbrates(
    party: party ?? this.party,
    milk: milk ?? this.milk,
    rate: rate ?? this.rate,
  );
  Dbrates copyWithCompanion(RatesCompanion data) {
    return Dbrates(
      party: data.party.present ? data.party.value : this.party,
      milk: data.milk.present ? data.milk.value : this.milk,
      rate: data.rate.present ? data.rate.value : this.rate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbrates(')
          ..write('party: $party, ')
          ..write('milk: $milk, ')
          ..write('rate: $rate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(party, milk, rate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbrates &&
          other.party == this.party &&
          other.milk == this.milk &&
          other.rate == this.rate);
}

class RatesCompanion extends UpdateCompanion<Dbrates> {
  final Value<int> party;
  final Value<int> milk;
  final Value<int> rate;
  final Value<int> rowid;
  const RatesCompanion({
    this.party = const Value.absent(),
    this.milk = const Value.absent(),
    this.rate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RatesCompanion.insert({
    required int party,
    required int milk,
    required int rate,
    this.rowid = const Value.absent(),
  }) : party = Value(party),
       milk = Value(milk),
       rate = Value(rate);
  static Insertable<Dbrates> custom({
    Expression<int>? party,
    Expression<int>? milk,
    Expression<int>? rate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (party != null) 'party': party,
      if (milk != null) 'milk': milk,
      if (rate != null) 'rate': rate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RatesCompanion copyWith({
    Value<int>? party,
    Value<int>? milk,
    Value<int>? rate,
    Value<int>? rowid,
  }) {
    return RatesCompanion(
      party: party ?? this.party,
      milk: milk ?? this.milk,
      rate: rate ?? this.rate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (party.present) {
      map['party'] = Variable<int>(party.value);
    }
    if (milk.present) {
      map['milk'] = Variable<int>(milk.value);
    }
    if (rate.present) {
      map['rate'] = Variable<int>(rate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RatesCompanion(')
          ..write('party: $party, ')
          ..write('milk: $milk, ')
          ..write('rate: $rate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Bills extends Table with TableInfo<Bills, Dbbills> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Bills(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  static const VerificationMeta _stampMeta = const VerificationMeta('stamp');
  late final GeneratedColumn<int> stamp = GeneratedColumn<int>(
    'stamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'Sale\', \'Purchase\', \'Opening due\', \'Settlement\', \'Reversal\', \'Opening stock\', \'Wastage\', \'Customer return\', \'Supplier return\', \'Adjustment\', \'Reconcile\'))',
  );
  static const VerificationMeta _partyMeta = const VerificationMeta('party');
  late final GeneratedColumn<int> party = GeneratedColumn<int>(
    'party',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES parties(id)',
  );
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _headerMeta = const VerificationMeta('header');
  late final GeneratedColumn<String> header = GeneratedColumn<String>(
    'header',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _originalMeta = const VerificationMeta(
    'original',
  );
  late final GeneratedColumn<int> original = GeneratedColumn<int>(
    'original',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE REFERENCES bills(id)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    token,
    stamp,
    day,
    kind,
    party,
    person,
    header,
    note,
    total,
    cost,
    original,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbbills> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('stamp')) {
      context.handle(
        _stampMeta,
        stamp.isAcceptableOrUnknown(data['stamp']!, _stampMeta),
      );
    } else if (isInserting) {
      context.missing(_stampMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('party')) {
      context.handle(
        _partyMeta,
        party.isAcceptableOrUnknown(data['party']!, _partyMeta),
      );
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    } else if (isInserting) {
      context.missing(_headerMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('original')) {
      context.handle(
        _originalMeta,
        original.isAcceptableOrUnknown(data['original']!, _originalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dbbills map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbbills(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      stamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stamp'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      party: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}party'],
      ),
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      original: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original'],
      ),
    );
  }

  @override
  Bills createAlias(String alias) {
    return Bills(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Dbbills extends DataClass implements Insertable<Dbbills> {
  final int id;
  final String token;
  final int stamp;
  final String day;
  final String kind;
  final int? party;
  final String person;
  final String header;
  final String note;
  final int total;
  final int? cost;
  final int? original;
  const Dbbills({
    required this.id,
    required this.token,
    required this.stamp,
    required this.day,
    required this.kind,
    this.party,
    required this.person,
    required this.header,
    required this.note,
    required this.total,
    this.cost,
    this.original,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['token'] = Variable<String>(token);
    map['stamp'] = Variable<int>(stamp);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || party != null) {
      map['party'] = Variable<int>(party);
    }
    map['person'] = Variable<String>(person);
    map['header'] = Variable<String>(header);
    map['note'] = Variable<String>(note);
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || original != null) {
      map['original'] = Variable<int>(original);
    }
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      token: Value(token),
      stamp: Value(stamp),
      day: Value(day),
      kind: Value(kind),
      party: party == null && nullToAbsent
          ? const Value.absent()
          : Value(party),
      person: Value(person),
      header: Value(header),
      note: Value(note),
      total: Value(total),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      original: original == null && nullToAbsent
          ? const Value.absent()
          : Value(original),
    );
  }

  factory Dbbills.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbbills(
      id: serializer.fromJson<int>(json['id']),
      token: serializer.fromJson<String>(json['token']),
      stamp: serializer.fromJson<int>(json['stamp']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      party: serializer.fromJson<int?>(json['party']),
      person: serializer.fromJson<String>(json['person']),
      header: serializer.fromJson<String>(json['header']),
      note: serializer.fromJson<String>(json['note']),
      total: serializer.fromJson<int>(json['total']),
      cost: serializer.fromJson<int?>(json['cost']),
      original: serializer.fromJson<int?>(json['original']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'token': serializer.toJson<String>(token),
      'stamp': serializer.toJson<int>(stamp),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'party': serializer.toJson<int?>(party),
      'person': serializer.toJson<String>(person),
      'header': serializer.toJson<String>(header),
      'note': serializer.toJson<String>(note),
      'total': serializer.toJson<int>(total),
      'cost': serializer.toJson<int?>(cost),
      'original': serializer.toJson<int?>(original),
    };
  }

  Dbbills copyWith({
    int? id,
    String? token,
    int? stamp,
    String? day,
    String? kind,
    Value<int?> party = const Value.absent(),
    String? person,
    String? header,
    String? note,
    int? total,
    Value<int?> cost = const Value.absent(),
    Value<int?> original = const Value.absent(),
  }) => Dbbills(
    id: id ?? this.id,
    token: token ?? this.token,
    stamp: stamp ?? this.stamp,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    party: party.present ? party.value : this.party,
    person: person ?? this.person,
    header: header ?? this.header,
    note: note ?? this.note,
    total: total ?? this.total,
    cost: cost.present ? cost.value : this.cost,
    original: original.present ? original.value : this.original,
  );
  Dbbills copyWithCompanion(BillsCompanion data) {
    return Dbbills(
      id: data.id.present ? data.id.value : this.id,
      token: data.token.present ? data.token.value : this.token,
      stamp: data.stamp.present ? data.stamp.value : this.stamp,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      party: data.party.present ? data.party.value : this.party,
      person: data.person.present ? data.person.value : this.person,
      header: data.header.present ? data.header.value : this.header,
      note: data.note.present ? data.note.value : this.note,
      total: data.total.present ? data.total.value : this.total,
      cost: data.cost.present ? data.cost.value : this.cost,
      original: data.original.present ? data.original.value : this.original,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbbills(')
          ..write('id: $id, ')
          ..write('token: $token, ')
          ..write('stamp: $stamp, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('party: $party, ')
          ..write('person: $person, ')
          ..write('header: $header, ')
          ..write('note: $note, ')
          ..write('total: $total, ')
          ..write('cost: $cost, ')
          ..write('original: $original')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    token,
    stamp,
    day,
    kind,
    party,
    person,
    header,
    note,
    total,
    cost,
    original,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbbills &&
          other.id == this.id &&
          other.token == this.token &&
          other.stamp == this.stamp &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.party == this.party &&
          other.person == this.person &&
          other.header == this.header &&
          other.note == this.note &&
          other.total == this.total &&
          other.cost == this.cost &&
          other.original == this.original);
}

class BillsCompanion extends UpdateCompanion<Dbbills> {
  final Value<int> id;
  final Value<String> token;
  final Value<int> stamp;
  final Value<String> day;
  final Value<String> kind;
  final Value<int?> party;
  final Value<String> person;
  final Value<String> header;
  final Value<String> note;
  final Value<int> total;
  final Value<int?> cost;
  final Value<int?> original;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.token = const Value.absent(),
    this.stamp = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.party = const Value.absent(),
    this.person = const Value.absent(),
    this.header = const Value.absent(),
    this.note = const Value.absent(),
    this.total = const Value.absent(),
    this.cost = const Value.absent(),
    this.original = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    required String token,
    required int stamp,
    required String day,
    required String kind,
    this.party = const Value.absent(),
    required String person,
    required String header,
    required String note,
    required int total,
    this.cost = const Value.absent(),
    this.original = const Value.absent(),
  }) : token = Value(token),
       stamp = Value(stamp),
       day = Value(day),
       kind = Value(kind),
       person = Value(person),
       header = Value(header),
       note = Value(note),
       total = Value(total);
  static Insertable<Dbbills> custom({
    Expression<int>? id,
    Expression<String>? token,
    Expression<int>? stamp,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<int>? party,
    Expression<String>? person,
    Expression<String>? header,
    Expression<String>? note,
    Expression<int>? total,
    Expression<int>? cost,
    Expression<int>? original,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (token != null) 'token': token,
      if (stamp != null) 'stamp': stamp,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (party != null) 'party': party,
      if (person != null) 'person': person,
      if (header != null) 'header': header,
      if (note != null) 'note': note,
      if (total != null) 'total': total,
      if (cost != null) 'cost': cost,
      if (original != null) 'original': original,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<String>? token,
    Value<int>? stamp,
    Value<String>? day,
    Value<String>? kind,
    Value<int?>? party,
    Value<String>? person,
    Value<String>? header,
    Value<String>? note,
    Value<int>? total,
    Value<int?>? cost,
    Value<int?>? original,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      token: token ?? this.token,
      stamp: stamp ?? this.stamp,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      party: party ?? this.party,
      person: person ?? this.person,
      header: header ?? this.header,
      note: note ?? this.note,
      total: total ?? this.total,
      cost: cost ?? this.cost,
      original: original ?? this.original,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (stamp.present) {
      map['stamp'] = Variable<int>(stamp.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (party.present) {
      map['party'] = Variable<int>(party.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (original.present) {
      map['original'] = Variable<int>(original.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('token: $token, ')
          ..write('stamp: $stamp, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('party: $party, ')
          ..write('person: $person, ')
          ..write('header: $header, ')
          ..write('note: $note, ')
          ..write('total: $total, ')
          ..write('cost: $cost, ')
          ..write('original: $original')
          ..write(')'))
        .toString();
  }
}

class Movements extends Table with TableInfo<Movements, Dbmovements> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Movements(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _billMeta = const VerificationMeta('bill');
  late final GeneratedColumn<int> bill = GeneratedColumn<int>(
    'bill',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES bills(id)',
  );
  static const VerificationMeta _milkMeta = const VerificationMeta('milk');
  late final GeneratedColumn<int> milk = GeneratedColumn<int>(
    'milk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES milks(id)',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  late final GeneratedColumn<int> ml = GeneratedColumn<int>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (ml > 0)',
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (units > 0)',
  );
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _beforeStockMeta = const VerificationMeta(
    'beforeStock',
  );
  late final GeneratedColumn<int> beforeStock = GeneratedColumn<int>(
    'before_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _beforeValueMeta = const VerificationMeta(
    'beforeValue',
  );
  late final GeneratedColumn<int> beforeValue = GeneratedColumn<int>(
    'before_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _afterValueMeta = const VerificationMeta(
    'afterValue',
  );
  late final GeneratedColumn<int> afterValue = GeneratedColumn<int>(
    'after_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bill,
    milk,
    label,
    ml,
    units,
    delta,
    price,
    amount,
    beforeStock,
    beforeValue,
    afterValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbmovements> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bill')) {
      context.handle(
        _billMeta,
        bill.isAcceptableOrUnknown(data['bill']!, _billMeta),
      );
    } else if (isInserting) {
      context.missing(_billMeta);
    }
    if (data.containsKey('milk')) {
      context.handle(
        _milkMeta,
        milk.isAcceptableOrUnknown(data['milk']!, _milkMeta),
      );
    } else if (isInserting) {
      context.missing(_milkMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('before_stock')) {
      context.handle(
        _beforeStockMeta,
        beforeStock.isAcceptableOrUnknown(
          data['before_stock']!,
          _beforeStockMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_beforeStockMeta);
    }
    if (data.containsKey('before_value')) {
      context.handle(
        _beforeValueMeta,
        beforeValue.isAcceptableOrUnknown(
          data['before_value']!,
          _beforeValueMeta,
        ),
      );
    }
    if (data.containsKey('after_value')) {
      context.handle(
        _afterValueMeta,
        afterValue.isAcceptableOrUnknown(data['after_value']!, _afterValueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bill, milk, ml};
  @override
  Dbmovements map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbmovements(
      bill: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill'],
      )!,
      milk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}milk'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ml'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      beforeStock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}before_stock'],
      )!,
      beforeValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}before_value'],
      ),
      afterValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}after_value'],
      ),
    );
  }

  @override
  Movements createAlias(String alias) {
    return Movements(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (bill, milk, ml)'];
  @override
  bool get dontWriteConstraints => true;
}

class Dbmovements extends DataClass implements Insertable<Dbmovements> {
  final int bill;
  final int milk;
  final String label;
  final int ml;
  final int units;
  final int delta;
  final int price;
  final int amount;
  final int beforeStock;
  final int? beforeValue;
  final int? afterValue;
  const Dbmovements({
    required this.bill,
    required this.milk,
    required this.label,
    required this.ml,
    required this.units,
    required this.delta,
    required this.price,
    required this.amount,
    required this.beforeStock,
    this.beforeValue,
    this.afterValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bill'] = Variable<int>(bill);
    map['milk'] = Variable<int>(milk);
    map['label'] = Variable<String>(label);
    map['ml'] = Variable<int>(ml);
    map['units'] = Variable<int>(units);
    map['delta'] = Variable<int>(delta);
    map['price'] = Variable<int>(price);
    map['amount'] = Variable<int>(amount);
    map['before_stock'] = Variable<int>(beforeStock);
    if (!nullToAbsent || beforeValue != null) {
      map['before_value'] = Variable<int>(beforeValue);
    }
    if (!nullToAbsent || afterValue != null) {
      map['after_value'] = Variable<int>(afterValue);
    }
    return map;
  }

  MovementsCompanion toCompanion(bool nullToAbsent) {
    return MovementsCompanion(
      bill: Value(bill),
      milk: Value(milk),
      label: Value(label),
      ml: Value(ml),
      units: Value(units),
      delta: Value(delta),
      price: Value(price),
      amount: Value(amount),
      beforeStock: Value(beforeStock),
      beforeValue: beforeValue == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeValue),
      afterValue: afterValue == null && nullToAbsent
          ? const Value.absent()
          : Value(afterValue),
    );
  }

  factory Dbmovements.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbmovements(
      bill: serializer.fromJson<int>(json['bill']),
      milk: serializer.fromJson<int>(json['milk']),
      label: serializer.fromJson<String>(json['label']),
      ml: serializer.fromJson<int>(json['ml']),
      units: serializer.fromJson<int>(json['units']),
      delta: serializer.fromJson<int>(json['delta']),
      price: serializer.fromJson<int>(json['price']),
      amount: serializer.fromJson<int>(json['amount']),
      beforeStock: serializer.fromJson<int>(json['before_stock']),
      beforeValue: serializer.fromJson<int?>(json['before_value']),
      afterValue: serializer.fromJson<int?>(json['after_value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bill': serializer.toJson<int>(bill),
      'milk': serializer.toJson<int>(milk),
      'label': serializer.toJson<String>(label),
      'ml': serializer.toJson<int>(ml),
      'units': serializer.toJson<int>(units),
      'delta': serializer.toJson<int>(delta),
      'price': serializer.toJson<int>(price),
      'amount': serializer.toJson<int>(amount),
      'before_stock': serializer.toJson<int>(beforeStock),
      'before_value': serializer.toJson<int?>(beforeValue),
      'after_value': serializer.toJson<int?>(afterValue),
    };
  }

  Dbmovements copyWith({
    int? bill,
    int? milk,
    String? label,
    int? ml,
    int? units,
    int? delta,
    int? price,
    int? amount,
    int? beforeStock,
    Value<int?> beforeValue = const Value.absent(),
    Value<int?> afterValue = const Value.absent(),
  }) => Dbmovements(
    bill: bill ?? this.bill,
    milk: milk ?? this.milk,
    label: label ?? this.label,
    ml: ml ?? this.ml,
    units: units ?? this.units,
    delta: delta ?? this.delta,
    price: price ?? this.price,
    amount: amount ?? this.amount,
    beforeStock: beforeStock ?? this.beforeStock,
    beforeValue: beforeValue.present ? beforeValue.value : this.beforeValue,
    afterValue: afterValue.present ? afterValue.value : this.afterValue,
  );
  Dbmovements copyWithCompanion(MovementsCompanion data) {
    return Dbmovements(
      bill: data.bill.present ? data.bill.value : this.bill,
      milk: data.milk.present ? data.milk.value : this.milk,
      label: data.label.present ? data.label.value : this.label,
      ml: data.ml.present ? data.ml.value : this.ml,
      units: data.units.present ? data.units.value : this.units,
      delta: data.delta.present ? data.delta.value : this.delta,
      price: data.price.present ? data.price.value : this.price,
      amount: data.amount.present ? data.amount.value : this.amount,
      beforeStock: data.beforeStock.present
          ? data.beforeStock.value
          : this.beforeStock,
      beforeValue: data.beforeValue.present
          ? data.beforeValue.value
          : this.beforeValue,
      afterValue: data.afterValue.present
          ? data.afterValue.value
          : this.afterValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbmovements(')
          ..write('bill: $bill, ')
          ..write('milk: $milk, ')
          ..write('label: $label, ')
          ..write('ml: $ml, ')
          ..write('units: $units, ')
          ..write('delta: $delta, ')
          ..write('price: $price, ')
          ..write('amount: $amount, ')
          ..write('beforeStock: $beforeStock, ')
          ..write('beforeValue: $beforeValue, ')
          ..write('afterValue: $afterValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bill,
    milk,
    label,
    ml,
    units,
    delta,
    price,
    amount,
    beforeStock,
    beforeValue,
    afterValue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbmovements &&
          other.bill == this.bill &&
          other.milk == this.milk &&
          other.label == this.label &&
          other.ml == this.ml &&
          other.units == this.units &&
          other.delta == this.delta &&
          other.price == this.price &&
          other.amount == this.amount &&
          other.beforeStock == this.beforeStock &&
          other.beforeValue == this.beforeValue &&
          other.afterValue == this.afterValue);
}

class MovementsCompanion extends UpdateCompanion<Dbmovements> {
  final Value<int> bill;
  final Value<int> milk;
  final Value<String> label;
  final Value<int> ml;
  final Value<int> units;
  final Value<int> delta;
  final Value<int> price;
  final Value<int> amount;
  final Value<int> beforeStock;
  final Value<int?> beforeValue;
  final Value<int?> afterValue;
  final Value<int> rowid;
  const MovementsCompanion({
    this.bill = const Value.absent(),
    this.milk = const Value.absent(),
    this.label = const Value.absent(),
    this.ml = const Value.absent(),
    this.units = const Value.absent(),
    this.delta = const Value.absent(),
    this.price = const Value.absent(),
    this.amount = const Value.absent(),
    this.beforeStock = const Value.absent(),
    this.beforeValue = const Value.absent(),
    this.afterValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovementsCompanion.insert({
    required int bill,
    required int milk,
    required String label,
    required int ml,
    required int units,
    required int delta,
    required int price,
    required int amount,
    required int beforeStock,
    this.beforeValue = const Value.absent(),
    this.afterValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bill = Value(bill),
       milk = Value(milk),
       label = Value(label),
       ml = Value(ml),
       units = Value(units),
       delta = Value(delta),
       price = Value(price),
       amount = Value(amount),
       beforeStock = Value(beforeStock);
  static Insertable<Dbmovements> custom({
    Expression<int>? bill,
    Expression<int>? milk,
    Expression<String>? label,
    Expression<int>? ml,
    Expression<int>? units,
    Expression<int>? delta,
    Expression<int>? price,
    Expression<int>? amount,
    Expression<int>? beforeStock,
    Expression<int>? beforeValue,
    Expression<int>? afterValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bill != null) 'bill': bill,
      if (milk != null) 'milk': milk,
      if (label != null) 'label': label,
      if (ml != null) 'ml': ml,
      if (units != null) 'units': units,
      if (delta != null) 'delta': delta,
      if (price != null) 'price': price,
      if (amount != null) 'amount': amount,
      if (beforeStock != null) 'before_stock': beforeStock,
      if (beforeValue != null) 'before_value': beforeValue,
      if (afterValue != null) 'after_value': afterValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovementsCompanion copyWith({
    Value<int>? bill,
    Value<int>? milk,
    Value<String>? label,
    Value<int>? ml,
    Value<int>? units,
    Value<int>? delta,
    Value<int>? price,
    Value<int>? amount,
    Value<int>? beforeStock,
    Value<int?>? beforeValue,
    Value<int?>? afterValue,
    Value<int>? rowid,
  }) {
    return MovementsCompanion(
      bill: bill ?? this.bill,
      milk: milk ?? this.milk,
      label: label ?? this.label,
      ml: ml ?? this.ml,
      units: units ?? this.units,
      delta: delta ?? this.delta,
      price: price ?? this.price,
      amount: amount ?? this.amount,
      beforeStock: beforeStock ?? this.beforeStock,
      beforeValue: beforeValue ?? this.beforeValue,
      afterValue: afterValue ?? this.afterValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bill.present) {
      map['bill'] = Variable<int>(bill.value);
    }
    if (milk.present) {
      map['milk'] = Variable<int>(milk.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (ml.present) {
      map['ml'] = Variable<int>(ml.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (beforeStock.present) {
      map['before_stock'] = Variable<int>(beforeStock.value);
    }
    if (beforeValue.present) {
      map['before_value'] = Variable<int>(beforeValue.value);
    }
    if (afterValue.present) {
      map['after_value'] = Variable<int>(afterValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovementsCompanion(')
          ..write('bill: $bill, ')
          ..write('milk: $milk, ')
          ..write('label: $label, ')
          ..write('ml: $ml, ')
          ..write('units: $units, ')
          ..write('delta: $delta, ')
          ..write('price: $price, ')
          ..write('amount: $amount, ')
          ..write('beforeStock: $beforeStock, ')
          ..write('beforeValue: $beforeValue, ')
          ..write('afterValue: $afterValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Payments extends Table with TableInfo<Payments, Dbpayments> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Payments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _billMeta = const VerificationMeta('bill');
  late final GeneratedColumn<int> bill = GeneratedColumn<int>(
    'bill',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY REFERENCES bills(id)',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [bill, amount, method];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dbpayments> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bill')) {
      context.handle(
        _billMeta,
        bill.isAcceptableOrUnknown(data['bill']!, _billMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bill};
  @override
  Dbpayments map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dbpayments(
      bill: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
    );
  }

  @override
  Payments createAlias(String alias) {
    return Payments(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Dbpayments extends DataClass implements Insertable<Dbpayments> {
  final int bill;
  final int amount;
  final String method;
  const Dbpayments({
    required this.bill,
    required this.amount,
    required this.method,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bill'] = Variable<int>(bill);
    map['amount'] = Variable<int>(amount);
    map['method'] = Variable<String>(method);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      bill: Value(bill),
      amount: Value(amount),
      method: Value(method),
    );
  }

  factory Dbpayments.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dbpayments(
      bill: serializer.fromJson<int>(json['bill']),
      amount: serializer.fromJson<int>(json['amount']),
      method: serializer.fromJson<String>(json['method']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bill': serializer.toJson<int>(bill),
      'amount': serializer.toJson<int>(amount),
      'method': serializer.toJson<String>(method),
    };
  }

  Dbpayments copyWith({int? bill, int? amount, String? method}) => Dbpayments(
    bill: bill ?? this.bill,
    amount: amount ?? this.amount,
    method: method ?? this.method,
  );
  Dbpayments copyWithCompanion(PaymentsCompanion data) {
    return Dbpayments(
      bill: data.bill.present ? data.bill.value : this.bill,
      amount: data.amount.present ? data.amount.value : this.amount,
      method: data.method.present ? data.method.value : this.method,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dbpayments(')
          ..write('bill: $bill, ')
          ..write('amount: $amount, ')
          ..write('method: $method')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bill, amount, method);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dbpayments &&
          other.bill == this.bill &&
          other.amount == this.amount &&
          other.method == this.method);
}

class PaymentsCompanion extends UpdateCompanion<Dbpayments> {
  final Value<int> bill;
  final Value<int> amount;
  final Value<String> method;
  const PaymentsCompanion({
    this.bill = const Value.absent(),
    this.amount = const Value.absent(),
    this.method = const Value.absent(),
  });
  PaymentsCompanion.insert({
    this.bill = const Value.absent(),
    required int amount,
    required String method,
  }) : amount = Value(amount),
       method = Value(method);
  static Insertable<Dbpayments> custom({
    Expression<int>? bill,
    Expression<int>? amount,
    Expression<String>? method,
  }) {
    return RawValuesInsertable({
      if (bill != null) 'bill': bill,
      if (amount != null) 'amount': amount,
      if (method != null) 'method': method,
    });
  }

  PaymentsCompanion copyWith({
    Value<int>? bill,
    Value<int>? amount,
    Value<String>? method,
  }) {
    return PaymentsCompanion(
      bill: bill ?? this.bill,
      amount: amount ?? this.amount,
      method: method ?? this.method,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bill.present) {
      map['bill'] = Variable<int>(bill.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('bill: $bill, ')
          ..write('amount: $amount, ')
          ..write('method: $method')
          ..write(')'))
        .toString();
  }
}

class Allocations extends Table with TableInfo<Allocations, Dballocations> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Allocations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _paymentMeta = const VerificationMeta(
    'payment',
  );
  late final GeneratedColumn<int> payment = GeneratedColumn<int>(
    'payment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES payments(bill)',
  );
  static const VerificationMeta _invoiceMeta = const VerificationMeta(
    'invoice',
  );
  late final GeneratedColumn<int> invoice = GeneratedColumn<int>(
    'invoice',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES bills(id)',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [payment, invoice, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dballocations> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('payment')) {
      context.handle(
        _paymentMeta,
        payment.isAcceptableOrUnknown(data['payment']!, _paymentMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentMeta);
    }
    if (data.containsKey('invoice')) {
      context.handle(
        _invoiceMeta,
        invoice.isAcceptableOrUnknown(data['invoice']!, _invoiceMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {payment, invoice};
  @override
  Dballocations map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dballocations(
      payment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment'],
      )!,
      invoice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}invoice'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  Allocations createAlias(String alias) {
    return Allocations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (payment, invoice)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Dballocations extends DataClass implements Insertable<Dballocations> {
  final int payment;
  final int invoice;
  final int amount;
  const Dballocations({
    required this.payment,
    required this.invoice,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['payment'] = Variable<int>(payment);
    map['invoice'] = Variable<int>(invoice);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  AllocationsCompanion toCompanion(bool nullToAbsent) {
    return AllocationsCompanion(
      payment: Value(payment),
      invoice: Value(invoice),
      amount: Value(amount),
    );
  }

  factory Dballocations.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dballocations(
      payment: serializer.fromJson<int>(json['payment']),
      invoice: serializer.fromJson<int>(json['invoice']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'payment': serializer.toJson<int>(payment),
      'invoice': serializer.toJson<int>(invoice),
      'amount': serializer.toJson<int>(amount),
    };
  }

  Dballocations copyWith({int? payment, int? invoice, int? amount}) =>
      Dballocations(
        payment: payment ?? this.payment,
        invoice: invoice ?? this.invoice,
        amount: amount ?? this.amount,
      );
  Dballocations copyWithCompanion(AllocationsCompanion data) {
    return Dballocations(
      payment: data.payment.present ? data.payment.value : this.payment,
      invoice: data.invoice.present ? data.invoice.value : this.invoice,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dballocations(')
          ..write('payment: $payment, ')
          ..write('invoice: $invoice, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(payment, invoice, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dballocations &&
          other.payment == this.payment &&
          other.invoice == this.invoice &&
          other.amount == this.amount);
}

class AllocationsCompanion extends UpdateCompanion<Dballocations> {
  final Value<int> payment;
  final Value<int> invoice;
  final Value<int> amount;
  final Value<int> rowid;
  const AllocationsCompanion({
    this.payment = const Value.absent(),
    this.invoice = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationsCompanion.insert({
    required int payment,
    required int invoice,
    required int amount,
    this.rowid = const Value.absent(),
  }) : payment = Value(payment),
       invoice = Value(invoice),
       amount = Value(amount);
  static Insertable<Dballocations> custom({
    Expression<int>? payment,
    Expression<int>? invoice,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (payment != null) 'payment': payment,
      if (invoice != null) 'invoice': invoice,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationsCompanion copyWith({
    Value<int>? payment,
    Value<int>? invoice,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return AllocationsCompanion(
      payment: payment ?? this.payment,
      invoice: invoice ?? this.invoice,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (payment.present) {
      map['payment'] = Variable<int>(payment.value);
    }
    if (invoice.present) {
      map['invoice'] = Variable<int>(invoice.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationsCompanion(')
          ..write('payment: $payment, ')
          ..write('invoice: $invoice, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Store extends GeneratedDatabase {
  _$Store(QueryExecutor e) : super(e);
  $StoreManager get managers => $StoreManager(this);
  late final Preferences preferences = Preferences(this);
  late final Milks milks = Milks(this);
  late final Packs packs = Packs(this);
  late final Parties parties = Parties(this);
  late final Rates rates = Rates(this);
  late final Bills bills = Bills(this);
  late final Index chronology = Index(
    'chronology',
    'CREATE INDEX chronology ON bills (day, kind)',
  );
  late final Index account = Index(
    'account',
    'CREATE INDEX account ON bills (party, id)',
  );
  late final Movements movements = Movements(this);
  late final Index movementHistory = Index(
    'movement_history',
    'CREATE INDEX movement_history ON movements (milk, bill)',
  );
  late final Payments payments = Payments(this);
  late final Allocations allocations = Allocations(this);
  late final Index invoiceAllocations = Index(
    'invoice_allocations',
    'CREATE INDEX invoice_allocations ON allocations (invoice)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    preferences,
    milks,
    packs,
    parties,
    rates,
    bills,
    chronology,
    account,
    movements,
    movementHistory,
    payments,
    allocations,
    invoiceAllocations,
  ];
}

typedef $PreferencesCreateCompanionBuilder = PreferencesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $PreferencesUpdateCompanionBuilder = PreferencesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $PreferencesFilterComposer extends Composer<_$Store, Preferences> {
  $PreferencesFilterComposer({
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

class $PreferencesOrderingComposer extends Composer<_$Store, Preferences> {
  $PreferencesOrderingComposer({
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

class $PreferencesAnnotationComposer extends Composer<_$Store, Preferences> {
  $PreferencesAnnotationComposer({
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

class $PreferencesTableManager
    extends
        RootTableManager<
          _$Store,
          Preferences,
          Dbpreferences,
          $PreferencesFilterComposer,
          $PreferencesOrderingComposer,
          $PreferencesAnnotationComposer,
          $PreferencesCreateCompanionBuilder,
          $PreferencesUpdateCompanionBuilder,
          (Dbpreferences, BaseReferences<_$Store, Preferences, Dbpreferences>),
          Dbpreferences,
          PrefetchHooks Function()
        > {
  $PreferencesTableManager(_$Store db, Preferences table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PreferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PreferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PreferencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Preferences, Dbpreferences>(table),
                  BaseReferences<_$Store, Preferences, Dbpreferences>(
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

typedef $PreferencesProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Preferences,
      Dbpreferences,
      $PreferencesFilterComposer,
      $PreferencesOrderingComposer,
      $PreferencesAnnotationComposer,
      $PreferencesCreateCompanionBuilder,
      $PreferencesUpdateCompanionBuilder,
      (Dbpreferences, BaseReferences<_$Store, Preferences, Dbpreferences>),
      Dbpreferences,
      PrefetchHooks Function()
    >;
typedef $MilksCreateCompanionBuilder = MilksCompanion Function({
  Value<int> id,
  required String name,
  required int position,
  Value<bool> enabled,
  required int rate,
  Value<int> stock,
  Value<int?> valuation,
  Value<String> unit,
});
typedef $MilksUpdateCompanionBuilder = MilksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
  Value<bool> enabled,
  Value<int> rate,
  Value<int> stock,
  Value<int?> valuation,
  Value<String> unit,
});

final class $MilksReferences extends BaseReferences<_$Store, Milks, Dbmilks> {
  $MilksReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Packs, List<Dbpacks>> _packsRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.packs,
    aliasName: 'milks__id__packs__milk',
  );

  $PacksProcessedTableManager get packsRefs {
    final manager = $PacksTableManager(
      $_db,
      $_db.packs,
    ).filter((f) => f.milk.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_packsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Rates, List<Dbrates>> _ratesRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.rates,
    aliasName: 'milks__id__rates__milk',
  );

  $RatesProcessedTableManager get ratesRefs {
    final manager = $RatesTableManager(
      $_db,
      $_db.rates,
    ).filter((f) => f.milk.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ratesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Movements, List<Dbmovements>> _movementsRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'milks__id__movements__milk',
  );

  $MovementsProcessedTableManager get movementsRefs {
    final manager = $MovementsTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.milk.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $MilksFilterComposer extends Composer<_$Store, Milks> {
  $MilksFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valuation => $composableBuilder(
    column: $table.valuation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> packsRefs(
    Expression<bool> Function($PacksFilterComposer f) f,
  ) {
    final $PacksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PacksFilterComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ratesRefs(
    Expression<bool> Function($RatesFilterComposer f) f,
  ) {
    final $RatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RatesFilterComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($MovementsFilterComposer f) f,
  ) {
    final $MovementsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovementsFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MilksOrderingComposer extends Composer<_$Store, Milks> {
  $MilksOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valuation => $composableBuilder(
    column: $table.valuation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MilksAnnotationComposer extends Composer<_$Store, Milks> {
  $MilksAnnotationComposer({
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

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<int> get valuation =>
      $composableBuilder(column: $table.valuation, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  Expression<T> packsRefs<T extends Object>(
    Expression<T> Function($PacksAnnotationComposer a) f,
  ) {
    final $PacksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PacksAnnotationComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ratesRefs<T extends Object>(
    Expression<T> Function($RatesAnnotationComposer a) f,
  ) {
    final $RatesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RatesAnnotationComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($MovementsAnnotationComposer a) f,
  ) {
    final $MovementsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.milk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovementsAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MilksTableManager
    extends
        RootTableManager<
          _$Store,
          Milks,
          Dbmilks,
          $MilksFilterComposer,
          $MilksOrderingComposer,
          $MilksAnnotationComposer,
          $MilksCreateCompanionBuilder,
          $MilksUpdateCompanionBuilder,
          (Dbmilks, $MilksReferences),
          Dbmilks,
          PrefetchHooks Function({
            bool packsRefs,
            bool ratesRefs,
            bool movementsRefs,
          })
        > {
  $MilksTableManager(_$Store db, Milks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MilksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MilksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MilksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rate = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<int?> valuation = const Value.absent(),
                Value<String> unit = const Value.absent(),
              }) => MilksCompanion(
                id: id,
                name: name,
                position: position,
                enabled: enabled,
                rate: rate,
                stock: stock,
                valuation: valuation,
                unit: unit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int position,
                Value<bool> enabled = const Value.absent(),
                required int rate,
                Value<int> stock = const Value.absent(),
                Value<int?> valuation = const Value.absent(),
                Value<String> unit = const Value.absent(),
              }) => MilksCompanion.insert(
                id: id,
                name: name,
                position: position,
                enabled: enabled,
                rate: rate,
                stock: stock,
                valuation: valuation,
                unit: unit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Milks, Dbmilks>(table),
                  $MilksReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({packsRefs = false, ratesRefs = false, movementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (packsRefs) db.packs,
                    if (ratesRefs) db.rates,
                    if (movementsRefs) db.movements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (packsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbmilks,
                          Milks,
                          Dbpacks,
                          Packs
                        >(
                          currentTable: table,
                          referencedTable: $MilksReferences._packsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $MilksReferences(db, table, p0).packsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milk',
                          typedResults: items,
                        ),
                      if (ratesRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbmilks,
                          Milks,
                          Dbrates,
                          Rates
                        >(
                          currentTable: table,
                          referencedTable: $MilksReferences._ratesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $MilksReferences(db, table, p0).ratesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milk',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbmilks,
                          Milks,
                          Dbmovements,
                          Movements
                        >(
                          currentTable: table,
                          referencedTable: $MilksReferences._movementsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $MilksReferences(db, table, p0).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milk',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $MilksProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Milks,
      Dbmilks,
      $MilksFilterComposer,
      $MilksOrderingComposer,
      $MilksAnnotationComposer,
      $MilksCreateCompanionBuilder,
      $MilksUpdateCompanionBuilder,
      (Dbmilks, $MilksReferences),
      Dbmilks,
      PrefetchHooks Function({
        bool packsRefs,
        bool ratesRefs,
        bool movementsRefs,
      })
    >;
typedef $PacksCreateCompanionBuilder = PacksCompanion Function({
  required int milk,
  required int ml,
  Value<int?> price,
  Value<int> rowid,
});
typedef $PacksUpdateCompanionBuilder = PacksCompanion Function({
  Value<int> milk,
  Value<int> ml,
  Value<int?> price,
  Value<int> rowid,
});

final class $PacksReferences extends BaseReferences<_$Store, Packs, Dbpacks> {
  $PacksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Milks _milkTable(_$Store db) =>
      db.milks.createAlias('packs__milk__milks__id');

  $MilksProcessedTableManager get milk {
    final $_column = $_itemColumn<int>('milk')!;

    final manager = $MilksTableManager(
      $_db,
      $_db.milks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PacksFilterComposer extends Composer<_$Store, Packs> {
  $PacksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  $MilksFilterComposer get milk {
    final $MilksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksFilterComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PacksOrderingComposer extends Composer<_$Store, Packs> {
  $PacksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  $MilksOrderingComposer get milk {
    final $MilksOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksOrderingComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PacksAnnotationComposer extends Composer<_$Store, Packs> {
  $PacksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ml =>
      $composableBuilder(column: $table.ml, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  $MilksAnnotationComposer get milk {
    final $MilksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksAnnotationComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PacksTableManager
    extends
        RootTableManager<
          _$Store,
          Packs,
          Dbpacks,
          $PacksFilterComposer,
          $PacksOrderingComposer,
          $PacksAnnotationComposer,
          $PacksCreateCompanionBuilder,
          $PacksUpdateCompanionBuilder,
          (Dbpacks, $PacksReferences),
          Dbpacks,
          PrefetchHooks Function({bool milk})
        > {
  $PacksTableManager(_$Store db, Packs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PacksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PacksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PacksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> milk = const Value.absent(),
            Value<int> ml = const Value.absent(),
            Value<int?> price = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PacksCompanion(milk: milk, ml: ml, price: price, rowid: rowid),
          createCompanionCallback:
              ({
                required int milk,
                required int ml,
                Value<int?> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PacksCompanion.insert(
                milk: milk,
                ml: ml,
                price: price,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Packs, Dbpacks>(table),
                  $PacksReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({milk = false}) {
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
                    if (milk) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.milk,
                        referencedTable: $PacksReferences._milkTable(db),
                        referencedColumn: $PacksReferences._milkTable(db).id,
                      ) as T;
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

typedef $PacksProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Packs,
      Dbpacks,
      $PacksFilterComposer,
      $PacksOrderingComposer,
      $PacksAnnotationComposer,
      $PacksCreateCompanionBuilder,
      $PacksUpdateCompanionBuilder,
      (Dbpacks, $PacksReferences),
      Dbpacks,
      PrefetchHooks Function({bool milk})
    >;
typedef $PartiesCreateCompanionBuilder = PartiesCompanion Function({
  Value<int> id,
  required bool supplier,
  required String name,
  required String phone,
});
typedef $PartiesUpdateCompanionBuilder = PartiesCompanion Function({
  Value<int> id,
  Value<bool> supplier,
  Value<String> name,
  Value<String> phone,
});

final class $PartiesReferences
    extends BaseReferences<_$Store, Parties, Dbparties> {
  $PartiesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Rates, List<Dbrates>> _ratesRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.rates,
    aliasName: 'parties__id__rates__party',
  );

  $RatesProcessedTableManager get ratesRefs {
    final manager = $RatesTableManager(
      $_db,
      $_db.rates,
    ).filter((f) => f.party.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ratesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Bills, List<Dbbills>> _billsRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'parties__id__bills__party',
  );

  $BillsProcessedTableManager get billsRefs {
    final manager = $BillsTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.party.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PartiesFilterComposer extends Composer<_$Store, Parties> {
  $PartiesFilterComposer({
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

  ColumnFilters<bool> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ratesRefs(
    Expression<bool> Function($RatesFilterComposer f) f,
  ) {
    final $RatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.party,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RatesFilterComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($BillsFilterComposer f) f,
  ) {
    final $BillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.party,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PartiesOrderingComposer extends Composer<_$Store, Parties> {
  $PartiesOrderingComposer({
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

  ColumnOrderings<bool> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PartiesAnnotationComposer extends Composer<_$Store, Parties> {
  $PartiesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  Expression<T> ratesRefs<T extends Object>(
    Expression<T> Function($RatesAnnotationComposer a) f,
  ) {
    final $RatesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rates,
      getReferencedColumn: (t) => t.party,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RatesAnnotationComposer(
            $db: $db,
            $table: $db.rates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($BillsAnnotationComposer a) f,
  ) {
    final $BillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.party,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PartiesTableManager
    extends
        RootTableManager<
          _$Store,
          Parties,
          Dbparties,
          $PartiesFilterComposer,
          $PartiesOrderingComposer,
          $PartiesAnnotationComposer,
          $PartiesCreateCompanionBuilder,
          $PartiesUpdateCompanionBuilder,
          (Dbparties, $PartiesReferences),
          Dbparties,
          PrefetchHooks Function({bool ratesRefs, bool billsRefs})
        > {
  $PartiesTableManager(_$Store db, Parties table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PartiesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PartiesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PartiesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> supplier = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
              }) => PartiesCompanion(
                id: id,
                supplier: supplier,
                name: name,
                phone: phone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool supplier,
                required String name,
                required String phone,
              }) => PartiesCompanion.insert(
                id: id,
                supplier: supplier,
                name: name,
                phone: phone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Parties, Dbparties>(table),
                  $PartiesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ratesRefs = false, billsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ratesRefs) db.rates,
                if (billsRefs) db.bills,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ratesRefs)
                    await $_getPrefetchedDataByColumns<
                      Dbparties,
                      Parties,
                      Dbrates,
                      Rates
                    >(
                      currentTable: table,
                      referencedTable: $PartiesReferences._ratesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $PartiesReferences(db, table, p0).ratesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'party',
                      typedResults: items,
                    ),
                  if (billsRefs)
                    await $_getPrefetchedDataByColumns<
                      Dbparties,
                      Parties,
                      Dbbills,
                      Bills
                    >(
                      currentTable: table,
                      referencedTable: $PartiesReferences._billsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $PartiesReferences(db, table, p0).billsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'party',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $PartiesProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Parties,
      Dbparties,
      $PartiesFilterComposer,
      $PartiesOrderingComposer,
      $PartiesAnnotationComposer,
      $PartiesCreateCompanionBuilder,
      $PartiesUpdateCompanionBuilder,
      (Dbparties, $PartiesReferences),
      Dbparties,
      PrefetchHooks Function({bool ratesRefs, bool billsRefs})
    >;
typedef $RatesCreateCompanionBuilder = RatesCompanion Function({
  required int party,
  required int milk,
  required int rate,
  Value<int> rowid,
});
typedef $RatesUpdateCompanionBuilder = RatesCompanion Function({
  Value<int> party,
  Value<int> milk,
  Value<int> rate,
  Value<int> rowid,
});

final class $RatesReferences extends BaseReferences<_$Store, Rates, Dbrates> {
  $RatesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Parties _partyTable(_$Store db) =>
      db.parties.createAlias('rates__party__parties__id');

  $PartiesProcessedTableManager get party {
    final $_column = $_itemColumn<int>('party')!;

    final manager = $PartiesTableManager(
      $_db,
      $_db.parties,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Milks _milkTable(_$Store db) =>
      db.milks.createAlias('rates__milk__milks__id');

  $MilksProcessedTableManager get milk {
    final $_column = $_itemColumn<int>('milk')!;

    final manager = $MilksTableManager(
      $_db,
      $_db.milks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RatesFilterComposer extends Composer<_$Store, Rates> {
  $RatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );

  $PartiesFilterComposer get party {
    final $PartiesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesFilterComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksFilterComposer get milk {
    final $MilksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksFilterComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RatesOrderingComposer extends Composer<_$Store, Rates> {
  $RatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  $PartiesOrderingComposer get party {
    final $PartiesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesOrderingComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksOrderingComposer get milk {
    final $MilksOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksOrderingComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RatesAnnotationComposer extends Composer<_$Store, Rates> {
  $RatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  $PartiesAnnotationComposer get party {
    final $PartiesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesAnnotationComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksAnnotationComposer get milk {
    final $MilksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksAnnotationComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RatesTableManager
    extends
        RootTableManager<
          _$Store,
          Rates,
          Dbrates,
          $RatesFilterComposer,
          $RatesOrderingComposer,
          $RatesAnnotationComposer,
          $RatesCreateCompanionBuilder,
          $RatesUpdateCompanionBuilder,
          (Dbrates, $RatesReferences),
          Dbrates,
          PrefetchHooks Function({bool party, bool milk})
        > {
  $RatesTableManager(_$Store db, Rates table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> party = const Value.absent(),
                Value<int> milk = const Value.absent(),
                Value<int> rate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RatesCompanion(
                party: party,
                milk: milk,
                rate: rate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int party,
                required int milk,
                required int rate,
                Value<int> rowid = const Value.absent(),
              }) => RatesCompanion.insert(
                party: party,
                milk: milk,
                rate: rate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Rates, Dbrates>(table),
                  $RatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({party = false, milk = false}) {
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
                    if (party) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.party,
                        referencedTable: $RatesReferences._partyTable(db),
                        referencedColumn: $RatesReferences._partyTable(db).id,
                      ) as T;
                    }
                    if (milk) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.milk,
                        referencedTable: $RatesReferences._milkTable(db),
                        referencedColumn: $RatesReferences._milkTable(db).id,
                      ) as T;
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

typedef $RatesProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Rates,
      Dbrates,
      $RatesFilterComposer,
      $RatesOrderingComposer,
      $RatesAnnotationComposer,
      $RatesCreateCompanionBuilder,
      $RatesUpdateCompanionBuilder,
      (Dbrates, $RatesReferences),
      Dbrates,
      PrefetchHooks Function({bool party, bool milk})
    >;
typedef $BillsCreateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  required String token,
  required int stamp,
  required String day,
  required String kind,
  Value<int?> party,
  required String person,
  required String header,
  required String note,
  required int total,
  Value<int?> cost,
  Value<int?> original,
});
typedef $BillsUpdateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  Value<String> token,
  Value<int> stamp,
  Value<String> day,
  Value<String> kind,
  Value<int?> party,
  Value<String> person,
  Value<String> header,
  Value<String> note,
  Value<int> total,
  Value<int?> cost,
  Value<int?> original,
});

final class $BillsReferences extends BaseReferences<_$Store, Bills, Dbbills> {
  $BillsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Parties _partyTable(_$Store db) =>
      db.parties.createAlias('bills__party__parties__id');

  $PartiesProcessedTableManager? get party {
    final $_column = $_itemColumn<int>('party');
    if ($_column == null) return null;
    final manager = $PartiesTableManager(
      $_db,
      $_db.parties,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Bills _originalTable(_$Store db) =>
      db.bills.createAlias('bills__original__bills__id');

  $BillsProcessedTableManager? get original {
    final $_column = $_itemColumn<int>('original');
    if ($_column == null) return null;
    final manager = $BillsTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_originalTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Movements, List<Dbmovements>> _movementsRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'bills__id__movements__bill',
  );

  $MovementsProcessedTableManager get movementsRefs {
    final manager = $MovementsTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.bill.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Payments, List<Dbpayments>> _paymentsRefsTable(
    _$Store db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'bills__id__payments__bill',
  );

  $PaymentsProcessedTableManager get paymentsRefs {
    final manager = $PaymentsTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.bill.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Allocations, List<Dballocations>>
  _allocationsRefsTable(_$Store db) => MultiTypedResultKey.fromTable(
    db.allocations,
    aliasName: 'bills__id__allocations__invoice',
  );

  $AllocationsProcessedTableManager get allocationsRefs {
    final manager = $AllocationsTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.invoice.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $BillsFilterComposer extends Composer<_$Store, Bills> {
  $BillsFilterComposer({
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

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  $PartiesFilterComposer get party {
    final $PartiesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesFilterComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $BillsFilterComposer get original {
    final $BillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.original,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($MovementsFilterComposer f) f,
  ) {
    final $MovementsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.bill,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovementsFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($PaymentsFilterComposer f) f,
  ) {
    final $PaymentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.bill,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PaymentsFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> allocationsRefs(
    Expression<bool> Function($AllocationsFilterComposer f) f,
  ) {
    final $AllocationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.invoice,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AllocationsFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $BillsOrderingComposer extends Composer<_$Store, Bills> {
  $BillsOrderingComposer({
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

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  $PartiesOrderingComposer get party {
    final $PartiesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesOrderingComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $BillsOrderingComposer get original {
    final $BillsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.original,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BillsAnnotationComposer extends Composer<_$Store, Bills> {
  $BillsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<int> get stamp =>
      $composableBuilder(column: $table.stamp, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  $PartiesAnnotationComposer get party {
    final $PartiesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.party,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartiesAnnotationComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $BillsAnnotationComposer get original {
    final $BillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.original,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($MovementsAnnotationComposer a) f,
  ) {
    final $MovementsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.bill,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovementsAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($PaymentsAnnotationComposer a) f,
  ) {
    final $PaymentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.bill,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PaymentsAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> allocationsRefs<T extends Object>(
    Expression<T> Function($AllocationsAnnotationComposer a) f,
  ) {
    final $AllocationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.invoice,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AllocationsAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $BillsTableManager
    extends
        RootTableManager<
          _$Store,
          Bills,
          Dbbills,
          $BillsFilterComposer,
          $BillsOrderingComposer,
          $BillsAnnotationComposer,
          $BillsCreateCompanionBuilder,
          $BillsUpdateCompanionBuilder,
          (Dbbills, $BillsReferences),
          Dbbills,
          PrefetchHooks Function({
            bool party,
            bool original,
            bool movementsRefs,
            bool paymentsRefs,
            bool allocationsRefs,
          })
        > {
  $BillsTableManager(_$Store db, Bills table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BillsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BillsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BillsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<int> stamp = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> party = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<String> header = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> original = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                token: token,
                stamp: stamp,
                day: day,
                kind: kind,
                party: party,
                person: person,
                header: header,
                note: note,
                total: total,
                cost: cost,
                original: original,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String token,
                required int stamp,
                required String day,
                required String kind,
                Value<int?> party = const Value.absent(),
                required String person,
                required String header,
                required String note,
                required int total,
                Value<int?> cost = const Value.absent(),
                Value<int?> original = const Value.absent(),
              }) => BillsCompanion.insert(
                id: id,
                token: token,
                stamp: stamp,
                day: day,
                kind: kind,
                party: party,
                person: person,
                header: header,
                note: note,
                total: total,
                cost: cost,
                original: original,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Bills, Dbbills>(table),
                  $BillsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                party = false,
                original = false,
                movementsRefs = false,
                paymentsRefs = false,
                allocationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movementsRefs) db.movements,
                    if (paymentsRefs) db.payments,
                    if (allocationsRefs) db.allocations,
                  ],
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
                        if (party) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.party,
                            referencedTable: $BillsReferences._partyTable(db),
                            referencedColumn: $BillsReferences
                                ._partyTable(db)
                                .id,
                          ) as T;
                        }
                        if (original) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.original,
                            referencedTable: $BillsReferences._originalTable(
                              db,
                            ),
                            referencedColumn: $BillsReferences
                                ._originalTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbbills,
                          Bills,
                          Dbmovements,
                          Movements
                        >(
                          currentTable: table,
                          referencedTable: $BillsReferences._movementsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $BillsReferences(db, table, p0).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill',
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbbills,
                          Bills,
                          Dbpayments,
                          Payments
                        >(
                          currentTable: table,
                          referencedTable: $BillsReferences._paymentsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $BillsReferences(db, table, p0).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill',
                          typedResults: items,
                        ),
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dbbills,
                          Bills,
                          Dballocations,
                          Allocations
                        >(
                          currentTable: table,
                          referencedTable: $BillsReferences
                              ._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $BillsReferences(db, table, p0).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'invoice',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $BillsProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Bills,
      Dbbills,
      $BillsFilterComposer,
      $BillsOrderingComposer,
      $BillsAnnotationComposer,
      $BillsCreateCompanionBuilder,
      $BillsUpdateCompanionBuilder,
      (Dbbills, $BillsReferences),
      Dbbills,
      PrefetchHooks Function({
        bool party,
        bool original,
        bool movementsRefs,
        bool paymentsRefs,
        bool allocationsRefs,
      })
    >;
typedef $MovementsCreateCompanionBuilder = MovementsCompanion Function({
  required int bill,
  required int milk,
  required String label,
  required int ml,
  required int units,
  required int delta,
  required int price,
  required int amount,
  required int beforeStock,
  Value<int?> beforeValue,
  Value<int?> afterValue,
  Value<int> rowid,
});
typedef $MovementsUpdateCompanionBuilder = MovementsCompanion Function({
  Value<int> bill,
  Value<int> milk,
  Value<String> label,
  Value<int> ml,
  Value<int> units,
  Value<int> delta,
  Value<int> price,
  Value<int> amount,
  Value<int> beforeStock,
  Value<int?> beforeValue,
  Value<int?> afterValue,
  Value<int> rowid,
});

final class $MovementsReferences
    extends BaseReferences<_$Store, Movements, Dbmovements> {
  $MovementsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Bills _billTable(_$Store db) =>
      db.bills.createAlias('movements__bill__bills__id');

  $BillsProcessedTableManager get bill {
    final $_column = $_itemColumn<int>('bill')!;

    final manager = $BillsTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Milks _milkTable(_$Store db) =>
      db.milks.createAlias('movements__milk__milks__id');

  $MilksProcessedTableManager get milk {
    final $_column = $_itemColumn<int>('milk')!;

    final manager = $MilksTableManager(
      $_db,
      $_db.milks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MovementsFilterComposer extends Composer<_$Store, Movements> {
  $MovementsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beforeStock => $composableBuilder(
    column: $table.beforeStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beforeValue => $composableBuilder(
    column: $table.beforeValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get afterValue => $composableBuilder(
    column: $table.afterValue,
    builder: (column) => ColumnFilters(column),
  );

  $BillsFilterComposer get bill {
    final $BillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksFilterComposer get milk {
    final $MilksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksFilterComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MovementsOrderingComposer extends Composer<_$Store, Movements> {
  $MovementsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ml => $composableBuilder(
    column: $table.ml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beforeStock => $composableBuilder(
    column: $table.beforeStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beforeValue => $composableBuilder(
    column: $table.beforeValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get afterValue => $composableBuilder(
    column: $table.afterValue,
    builder: (column) => ColumnOrderings(column),
  );

  $BillsOrderingComposer get bill {
    final $BillsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksOrderingComposer get milk {
    final $MilksOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksOrderingComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MovementsAnnotationComposer extends Composer<_$Store, Movements> {
  $MovementsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get ml =>
      $composableBuilder(column: $table.ml, builder: (column) => column);

  GeneratedColumn<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get beforeStock => $composableBuilder(
    column: $table.beforeStock,
    builder: (column) => column,
  );

  GeneratedColumn<int> get beforeValue => $composableBuilder(
    column: $table.beforeValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get afterValue => $composableBuilder(
    column: $table.afterValue,
    builder: (column) => column,
  );

  $BillsAnnotationComposer get bill {
    final $BillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MilksAnnotationComposer get milk {
    final $MilksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milk,
      referencedTable: $db.milks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MilksAnnotationComposer(
            $db: $db,
            $table: $db.milks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MovementsTableManager
    extends
        RootTableManager<
          _$Store,
          Movements,
          Dbmovements,
          $MovementsFilterComposer,
          $MovementsOrderingComposer,
          $MovementsAnnotationComposer,
          $MovementsCreateCompanionBuilder,
          $MovementsUpdateCompanionBuilder,
          (Dbmovements, $MovementsReferences),
          Dbmovements,
          PrefetchHooks Function({bool bill, bool milk})
        > {
  $MovementsTableManager(_$Store db, Movements table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MovementsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MovementsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MovementsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bill = const Value.absent(),
                Value<int> milk = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> ml = const Value.absent(),
                Value<int> units = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> beforeStock = const Value.absent(),
                Value<int?> beforeValue = const Value.absent(),
                Value<int?> afterValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovementsCompanion(
                bill: bill,
                milk: milk,
                label: label,
                ml: ml,
                units: units,
                delta: delta,
                price: price,
                amount: amount,
                beforeStock: beforeStock,
                beforeValue: beforeValue,
                afterValue: afterValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bill,
                required int milk,
                required String label,
                required int ml,
                required int units,
                required int delta,
                required int price,
                required int amount,
                required int beforeStock,
                Value<int?> beforeValue = const Value.absent(),
                Value<int?> afterValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovementsCompanion.insert(
                bill: bill,
                milk: milk,
                label: label,
                ml: ml,
                units: units,
                delta: delta,
                price: price,
                amount: amount,
                beforeStock: beforeStock,
                beforeValue: beforeValue,
                afterValue: afterValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Movements, Dbmovements>(table),
                  $MovementsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bill = false, milk = false}) {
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
                    if (bill) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bill,
                        referencedTable: $MovementsReferences._billTable(db),
                        referencedColumn: $MovementsReferences
                            ._billTable(db)
                            .id,
                      ) as T;
                    }
                    if (milk) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.milk,
                        referencedTable: $MovementsReferences._milkTable(db),
                        referencedColumn: $MovementsReferences
                            ._milkTable(db)
                            .id,
                      ) as T;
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

typedef $MovementsProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Movements,
      Dbmovements,
      $MovementsFilterComposer,
      $MovementsOrderingComposer,
      $MovementsAnnotationComposer,
      $MovementsCreateCompanionBuilder,
      $MovementsUpdateCompanionBuilder,
      (Dbmovements, $MovementsReferences),
      Dbmovements,
      PrefetchHooks Function({bool bill, bool milk})
    >;
typedef $PaymentsCreateCompanionBuilder = PaymentsCompanion Function({
  Value<int> bill,
  required int amount,
  required String method,
});
typedef $PaymentsUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<int> bill,
  Value<int> amount,
  Value<String> method,
});

final class $PaymentsReferences
    extends BaseReferences<_$Store, Payments, Dbpayments> {
  $PaymentsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Bills _billTable(_$Store db) =>
      db.bills.createAlias('payments__bill__bills__id');

  $BillsProcessedTableManager get bill {
    final $_column = $_itemColumn<int>('bill')!;

    final manager = $BillsTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PaymentsFilterComposer extends Composer<_$Store, Payments> {
  $PaymentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  $BillsFilterComposer get bill {
    final $BillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PaymentsOrderingComposer extends Composer<_$Store, Payments> {
  $PaymentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  $BillsOrderingComposer get bill {
    final $BillsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PaymentsAnnotationComposer extends Composer<_$Store, Payments> {
  $PaymentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  $BillsAnnotationComposer get bill {
    final $BillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bill,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PaymentsTableManager
    extends
        RootTableManager<
          _$Store,
          Payments,
          Dbpayments,
          $PaymentsFilterComposer,
          $PaymentsOrderingComposer,
          $PaymentsAnnotationComposer,
          $PaymentsCreateCompanionBuilder,
          $PaymentsUpdateCompanionBuilder,
          (Dbpayments, $PaymentsReferences),
          Dbpayments,
          PrefetchHooks Function({bool bill})
        > {
  $PaymentsTableManager(_$Store db, Payments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PaymentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PaymentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PaymentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bill = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> method = const Value.absent(),
          }) => PaymentsCompanion(bill: bill, amount: amount, method: method),
          createCompanionCallback:
              ({
                Value<int> bill = const Value.absent(),
                required int amount,
                required String method,
              }) => PaymentsCompanion.insert(
                bill: bill,
                amount: amount,
                method: method,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Payments, Dbpayments>(table),
                  $PaymentsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bill = false}) {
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
                    if (bill) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bill,
                        referencedTable: $PaymentsReferences._billTable(db),
                        referencedColumn: $PaymentsReferences._billTable(db).id,
                      ) as T;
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

typedef $PaymentsProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Payments,
      Dbpayments,
      $PaymentsFilterComposer,
      $PaymentsOrderingComposer,
      $PaymentsAnnotationComposer,
      $PaymentsCreateCompanionBuilder,
      $PaymentsUpdateCompanionBuilder,
      (Dbpayments, $PaymentsReferences),
      Dbpayments,
      PrefetchHooks Function({bool bill})
    >;
typedef $AllocationsCreateCompanionBuilder = AllocationsCompanion Function({
  required int payment,
  required int invoice,
  required int amount,
  Value<int> rowid,
});
typedef $AllocationsUpdateCompanionBuilder = AllocationsCompanion Function({
  Value<int> payment,
  Value<int> invoice,
  Value<int> amount,
  Value<int> rowid,
});

final class $AllocationsReferences
    extends BaseReferences<_$Store, Allocations, Dballocations> {
  $AllocationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Bills _invoiceTable(_$Store db) =>
      db.bills.createAlias('allocations__invoice__bills__id');

  $BillsProcessedTableManager get invoice {
    final $_column = $_itemColumn<int>('invoice')!;

    final manager = $BillsTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_invoiceTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AllocationsFilterComposer extends Composer<_$Store, Allocations> {
  $AllocationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $BillsFilterComposer get invoice {
    final $BillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoice,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationsOrderingComposer extends Composer<_$Store, Allocations> {
  $AllocationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $BillsOrderingComposer get invoice {
    final $BillsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoice,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationsAnnotationComposer extends Composer<_$Store, Allocations> {
  $AllocationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $BillsAnnotationComposer get invoice {
    final $BillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoice,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BillsAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationsTableManager
    extends
        RootTableManager<
          _$Store,
          Allocations,
          Dballocations,
          $AllocationsFilterComposer,
          $AllocationsOrderingComposer,
          $AllocationsAnnotationComposer,
          $AllocationsCreateCompanionBuilder,
          $AllocationsUpdateCompanionBuilder,
          (Dballocations, $AllocationsReferences),
          Dballocations,
          PrefetchHooks Function({bool invoice})
        > {
  $AllocationsTableManager(_$Store db, Allocations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AllocationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AllocationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AllocationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> payment = const Value.absent(),
                Value<int> invoice = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationsCompanion(
                payment: payment,
                invoice: invoice,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int payment,
                required int invoice,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => AllocationsCompanion.insert(
                payment: payment,
                invoice: invoice,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Allocations, Dballocations>(table),
                  $AllocationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({invoice = false}) {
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
                    if (invoice) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.invoice,
                        referencedTable: $AllocationsReferences._invoiceTable(
                          db,
                        ),
                        referencedColumn: $AllocationsReferences
                            ._invoiceTable(db)
                            .id,
                      ) as T;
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

typedef $AllocationsProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      Allocations,
      Dballocations,
      $AllocationsFilterComposer,
      $AllocationsOrderingComposer,
      $AllocationsAnnotationComposer,
      $AllocationsCreateCompanionBuilder,
      $AllocationsUpdateCompanionBuilder,
      (Dballocations, $AllocationsReferences),
      Dballocations,
      PrefetchHooks Function({bool invoice})
    >;

class $StoreManager {
  final _$Store _db;
  $StoreManager(this._db);
  $PreferencesTableManager get preferences =>
      $PreferencesTableManager(_db, _db.preferences);
  $MilksTableManager get milks => $MilksTableManager(_db, _db.milks);
  $PacksTableManager get packs => $PacksTableManager(_db, _db.packs);
  $PartiesTableManager get parties => $PartiesTableManager(_db, _db.parties);
  $RatesTableManager get rates => $RatesTableManager(_db, _db.rates);
  $BillsTableManager get bills => $BillsTableManager(_db, _db.bills);
  $MovementsTableManager get movements =>
      $MovementsTableManager(_db, _db.movements);
  $PaymentsTableManager get payments =>
      $PaymentsTableManager(_db, _db.payments);
  $AllocationsTableManager get allocations =>
      $AllocationsTableManager(_db, _db.allocations);
}
