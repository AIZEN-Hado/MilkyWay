import 'dart:math';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
part 'store.g.dart';

String token() => List.generate(
  16,
  (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();
String decimal(int n, [int places = 2]) {
  final s = n.abs().toString().padLeft(places + 1, '0');
  final fraction = s
      .substring(s.length - places)
      .replaceFirst(RegExp(r'0+$'), '');
  return '${n < 0 ? "-" : ""}${s.substring(0, s.length - places)}${fraction.isEmpty ? "" : ".$fraction"}';
}

/// Quantities are stored in millilitres or grams, by the product's unit.
String amount(int n, [String unit = 'L']) => n != 0 && n.abs() < 1000
    ? '$n ${unit == 'kg' ? 'g' : 'ml'}'
    : '${decimal(n, 3)} $unit';
int parse(String raw, [int digits = 2]) {
  final parts = raw.trim().split('.');
  if (parts.length > 2 ||
      parts.first.isEmpty ||
      parts.first.length > 7 ||
      !RegExp(r'^\d+(\.\d+)?$').hasMatch(raw.trim()) ||
      (parts.length == 2 && parts.last.length > digits)) {
    throw FormatException('Use up to $digits decimal places');
  }
  return int.parse(
    parts.first + (parts.length == 1 ? '' : parts.last).padRight(digits, '0'),
  );
}

int proportional(int rate, int ml, [int divisor = 1000]) =>
    ((BigInt.from(rate) * BigInt.from(ml) + BigInt.from(divisor ~/ 2)) ~/
            BigInt.from(divisor))
        .toInt();
String dateKey(DateTime d) => d.toIso8601String().split('T').first;
typedef RowData = Map<String, dynamic>;
typedef Item = ({int milk, int ml, int units, int price});

abstract interface class Ledger {
  Future<int> post(
    String key,
    String kind,
    List<Item> items, {
    int? party,
    int paid,
    String method,
    String note,
    int opening,
    String? from,
    String? until,
  });
  Future<void> undo(int id);
}

@DriftDatabase(include: {'schema.drift'})
class Store extends _$Store implements Ledger {
  Store(super.executor);
  static Future<Store> open(bool demo) async {
    final dir = await getApplicationDocumentsDirectory();
    return Store(
      NativeDatabase.createInBackground(
        File('${dir.path}/${demo ? 'training' : 'business'}.sqlite'),
      ),
    );
  }

  @override
  int get schemaVersion => 3;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      for (final (i, name) in [
        'Cow milk',
        'Buffalo milk',
        'Mixed milk',
      ].indexed) {
        await addMilk(name, [6000, 8000, 6600][i], i);
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 1 || from > to) {
        throw UnsupportedError('Unsupported version $from');
      }
      if (from < 2) await m.createIndex(invoiceAllocations);
      if (from < 3) await m.addColumn(milks, milks.unit);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys=ON');
      await customStatement('PRAGMA synchronous=FULL');
    },
  );
  Future<List<RowData>> rows(
    String sql, [
    List<Object> params = const [],
  ]) async => (await customSelect(
    sql,
    variables: [
      for (final p in params)
        if (p is int)
          Variable.withInt(p)
        else
          Variable.withString(p.toString()),
    ],
  ).get()).map((r) => r.data).toList();
  Future<int> number(String sql, [List<Object> params = const []]) async =>
      (await rows(sql, params)).first.values.first as int? ?? 0;
  Future<void> pref(String key, String value) => customStatement(
    'INSERT OR REPLACE INTO preferences VALUES (?,?)',
    [key, value],
  );
  Future<Map<String, String>> prefs() async => {
    for (final p in await select(preferences).get()) p.key: p.value,
  };
  Future<int> addMilk(
    String name,
    int rate,
    int position, [
    String unit = 'L',
  ]) => into(milks).insert(
    MilksCompanion.insert(
      name: name,
      position: position,
      rate: rate,
      valuation: const Value(0),
      unit: Value(unit),
    ),
  );
  Future<Dbmilks> milk(int id) =>
      (select(milks)..where((m) => m.id.equals(id))).getSingle();
  static const query = '''SELECT b.*,coalesce(p.amount,0) paid,p.method,
 coalesce((SELECT sum(a.amount) FROM allocations a WHERE a.invoice=b.id AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=a.payment)),0) settled,
 (SELECT group_concat(m.label||' '||printf('%.10g',abs(m.delta)/1000.0)||' '||k.unit,', ') FROM movements m JOIN milks k ON k.id=m.milk WHERE m.bill=b.id) lines,
 (SELECT group_concat(label) FROM movements WHERE bill=b.id) labels,
 (SELECT id FROM bills WHERE original=b.id) reversed FROM bills b LEFT JOIN payments p ON p.bill=b.id''';
  Future<List<RowData>> history({
    String? from,
    String? until,
    int? party,
    int? id,
    String? kind,
    String search = '',
    int? limit,
  }) async {
    final filters = <String, Object>{
      'b.day>=': ?from,
      'b.day<=': ?until,
      'b.party=': ?party,
      'b.id=': ?id,
      'b.kind=': ?kind,
    };
    final where = filters.keys.map((k) => '$k ?').join(' AND ');
    return rows(
      """SELECT * FROM ($query ${where.isEmpty ? '' : 'WHERE $where'}) WHERE instr(lower('MW-'||id||' '||person||' '||coalesce(labels,'')),lower(?))>0 ORDER BY id DESC ${limit == null ? '' : 'LIMIT $limit'}""",
      [...filters.values, search],
    );
  }

  static int due(RowData b) =>
      b['reversed'] != null || ['Settlement', 'Reversal'].contains(b['kind'])
      ? 0
      : (b['total'] - b['paid'] - b['settled']) as int;
  @override
  Future<int> post(
    String key,
    String kind,
    List<Item> items, {
    int? party,
    int paid = 0,
    String method = 'Unspecified',
    String note = '',
    int opening = 0,
    String? from,
    String? until,
  }) => transaction(() async {
    final prior = await number('SELECT max(id) FROM bills WHERE token=?', [
      key,
    ]);
    if (prior != 0) return prior;
    final s = await prefs();
    final now = DateTime.now(),
        day = dateKey(
          DateTime.now().subtract(Duration(hours: int.parse(s['hour'] ?? '0'))),
        );
    final buy = kind == 'Purchase',
        sale = kind == 'Sale',
        settle = kind == 'Settlement';
    final who = party == null
        ? null
        : await (select(parties)..where((p) => p.id.equals(party))).getSingle();
    if (buy && who?.supplier != true ||
        kind == 'Opening due' && who == null ||
        sale && who?.supplier == true ||
        settle && who == null ||
        kind == 'Reversal') {
      throw StateError('Check account');
    }
    if ((settle || kind == 'Opening due') != items.isEmpty) {
      throw StateError('Check quantities');
    }
    int total = opening;
    if (opening < 0 || kind != 'Opening due' && opening != 0) {
      throw StateError('Invalid opening balance');
    }
    for (final i in items) {
      if (i.units <= 0 ||
          i.ml <= 0 ||
          i.units > 100000 ||
          i.ml > 9999999999 ||
          i.price < 0 ||
          ((sale || buy) && i.price == 0)) {
        throw StateError('Check quantity and price');
      }
      if (sale || buy) total += i.price * i.units;
    }
    if (total > 9999999999999 ||
        paid < 0 ||
        (!settle && paid > total) ||
        settle && paid == 0) {
      throw StateError('Check payment');
    }
    final id = await into(bills).insert(
      BillsCompanion.insert(
        token: key,
        stamp: now.millisecondsSinceEpoch,
        day: day,
        kind: kind,
        party: Value(party),
        person: who?.name ?? '',
        header: [
          s['shop'],
          s['phone'],
          s['address'],
          s['currency'] ?? 'INR',
        ].whereType<String>().where((e) => e.isNotEmpty).join('\n'),
        note: note,
        total: total,
      ),
    );
    int? cost = 0;
    for (final i in items) {
      final m = await milk(i.milk);
      if ((sale || buy) && !m.enabled) throw StateError('${m.name} is hidden');
      final q = i.ml * i.units;
      final delta = switch (kind) {
        'Sale' || 'Wastage' || 'Supplier return' => -q,
        'Adjustment' => note.startsWith('-') ? -q : q,
        _ => q,
      };
      final after = m.stock + delta;
      // A sale is never refused because a delivery was not entered yet.
      final worth = i.price * i.units;
      int? value = m.valuation;
      if (delta < 0) {
        final used = value == null || after < 0
            ? null
            : proportional(value, q, m.stock);
        cost = used == null || cost == null ? null : cost + used;
        value = used == null ? null : value! - used;
      } else if (value != null && m.stock >= 0 && (buy || i.price > 0)) {
        value += worth;
      } else {
        value = null;
      }
      if (after == 0) value = 0;
      await customStatement(
        'INSERT INTO movements VALUES(?,?,?,?,?,?,?,?,?,?,?)',
        [
          id,
          m.id,
          m.name,
          i.ml,
          i.units,
          delta,
          i.price,
          worth,
          m.stock,
          m.valuation,
          value,
        ],
      );
      await customStatement('UPDATE milks SET stock=?,valuation=? WHERE id=?', [
        after,
        value,
        m.id,
      ]);
    }
    await customStatement('UPDATE bills SET cost=? WHERE id=?', [cost, id]);
    if (paid > 0) {
      await customStatement('INSERT INTO payments VALUES(?,?,?)', [
        id,
        paid,
        method,
      ]);
    }
    if (settle) {
      var left = paid;
      for (final b in (await history(
        party: party,
        from: from,
        until: until,
      )).reversed) {
        final part = min(left, due(b));
        if (part <= 0) continue;
        await customStatement('INSERT INTO allocations VALUES(?,?,?)', [
          id,
          b['id'],
          part,
        ]);
        left -= part;
        if (left == 0) break;
      }
      if (left != 0) throw StateError('Payment exceeds outstanding balance');
    }
    return id;
  });
  @override
  Future<void> undo(int id) => transaction(() async {
    final b = (await history(id: id)).single;
    if (b['reversed'] != null) return;
    if (!['Sale', 'Purchase', 'Settlement'].contains(b['kind']) ||
        b['settled'] != 0) {
      throw StateError('Undo the payment for this bill first');
    }
    final rid = await into(bills).insert(
      BillsCompanion.insert(
        token: 'undo$id',
        stamp: DateTime.now().millisecondsSinceEpoch,
        day: b['day'],
        kind: 'Reversal',
        party: Value(b['party']),
        person: b['person'],
        header: b['header'],
        note: 'MW-$id',
        total: -b['total'],
        original: Value(id),
      ),
    );
    for (final r in await rows(
      'SELECT * FROM movements WHERE bill=? ORDER BY rowid DESC',
      [id],
    )) {
      final m = await milk(r['milk']);
      // Cost is known again only if nothing moved since.
      final value =
          await number(
                'SELECT count(*) FROM movements WHERE bill>? AND bill<>? AND milk=?',
                [id, rid, m.id],
              ) ==
              0
          ? r['before_value']
          : null;
      await customStatement(
        'INSERT INTO movements VALUES(?,?,?,?,?,?,?,?,?,?,?)',
        [
          rid,
          m.id,
          r['label'],
          r['ml'],
          r['units'],
          -r['delta'],
          r['price'],
          -r['amount'],
          m.stock,
          m.valuation,
          value,
        ],
      );
      await customStatement('UPDATE milks SET stock=?,valuation=? WHERE id=?', [
        m.stock - r['delta'],
        value,
        m.id,
      ]);
    }
    if (b['paid'] > 0) {
      await customStatement('INSERT INTO payments VALUES(?,?,?)', [
        rid,
        -b['paid'],
        b['method'],
      ]);
    }
  });
}
