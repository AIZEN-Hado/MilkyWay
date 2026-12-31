import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:milky_way/ledger/store.dart';

void main() {
  late Store db;
  setUp(() async {
    db = Store(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO parties VALUES (1,1,'Farmer',''),(2,0,'Customer','')",
    );
  });
  tearDown(() async => db.close());
  const a = (milk: 1, ml: 500, units: 2, price: 3000);
  const b = (milk: 2, ml: 1000, units: 3, price: 8000);
  Future<int> loadMilk() => db.post('load', 'Purchase', [
    (milk: 1, ml: 2000, units: 1, price: 8000),
  ], party: 1);
  test(
    'reopen after commit retains receipt snapshot and idempotency',
    () async {
      await db.close();
      final dir = await Directory.systemTemp.createTemp('milky-test');
      final file = File('${dir.path}/shop.sqlite');
      db = Store(NativeDatabase(file));
      await db.pref('shop', 'Original shop');
      await db.post('stock', 'Opening stock', [
        (milk: 1, ml: 2000, units: 1, price: 9000),
      ]);
      final id = await db.post('cash', 'Sale', [a], paid: 6000);
      await db.close();
      db = Store(NativeDatabase(file));
      await db.pref('shop', 'New name');
      await db.customStatement(
        "UPDATE milks SET name='Updated',rate=10000 WHERE id=1",
      );
      expect(await db.post('cash', 'Sale', [a], paid: 6000), id);
      expect((await db.milk(1)).stock, 1000);
      final bill = (await db.history(id: id)).single;
      expect(bill['header'], contains('Original shop'));
      expect(bill['labels'], 'Cow milk');
      expect(bill['total'], 6000);
      await db.close();
      await dir.delete(recursive: true);
      db = Store(NativeDatabase.memory());
    },
  );
  test('version 1 shop upgrades with its records intact', () async {
    final dir = await Directory.systemTemp.createTemp('milky-test');
    final file = File('${dir.path}/shop.sqlite');
    final old = Store(NativeDatabase(file));
    await old.post('stock', 'Opening stock', [
      (milk: 1, ml: 2000, units: 1, price: 9000),
    ]);
    await old.customStatement('DROP INDEX invoice_allocations');
    await old.customStatement('ALTER TABLE milks DROP COLUMN unit');
    await old.customStatement('PRAGMA user_version=1');
    await old.close();
    final upgraded = Store(NativeDatabase(file));
    expect((await upgraded.milk(1)).stock, 2000);
    expect((await upgraded.milk(1)).unit, 'L');
    expect(
      await upgraded.number(
        "SELECT count(*) FROM sqlite_master WHERE name='invoice_allocations'",
      ),
      1,
    );
    expect(await upgraded.number('PRAGMA user_version'), 3);
    await upgraded.close();
    await dir.delete(recursive: true);
  });
  test('exact parsing and half-up paise', () {
    expect(parse('125.75', 3), 125750);
    expect(proportional(6001, 500), 3001);
    expect(() => parse('2.005'), throwsFormatException);
  });
  test('rollback even after first movement', () async {
    await loadMilk();
    await db.customStatement('UPDATE milks SET enabled=0 WHERE id=2');
    await expectLater(db.post('a', 'Sale', [a, b]), throwsStateError);
    expect((await db.milk(1)).stock, 2000);
    expect((await db.history()).length, 1);
  });
  test(
    'duplicate concurrent purchase, partial settlement and reversal',
    () async {
      expect((await Future.wait([loadMilk(), loadMilk()])).toSet().length, 1);
      final id = await db.post('a', 'Sale', [a], party: 2, paid: 1000);
      await db.post('s', 'Settlement', [], party: 2, paid: 2500);
      expect(Store.due((await db.history(id: id)).single), 2500);
      await expectLater(
        db.post('err', 'Settlement', [], party: 2, paid: 2501),
        throwsStateError,
      );
      expect((await db.milk(1)).stock, 1000);
      await expectLater(db.undo(id), throwsStateError);
      final last = await db.post('last', 'Sale', [a], paid: 6000);
      await db.undo(last);
      await db.undo(last);
      expect((await db.milk(1)).stock, 1000);
      expect((await db.milk(1)).valuation, 4000);
    },
  );
  test('customer old balance and a wrong payment can be corrected', () async {
    final old = await db.post(
      'old',
      'Opening due',
      [],
      party: 2,
      opening: 5000,
    );
    final pay = await db.post('pay', 'Settlement', [], party: 2, paid: 5000);
    expect(Store.due((await db.history(id: old)).single), 0);
    await db.undo(pay);
    await db.undo(pay);
    expect(Store.due((await db.history(id: old)).single), 5000);
    await db.post('right', 'Settlement', [], party: 2, paid: 2000);
    expect(Store.due((await db.history(id: old)).single), 3000);
    expect(await db.number('SELECT sum(amount) FROM payments'), 2000);
  });
  test('a sale before its delivery and a late undo keep stock exact', () async {
    final first = await db.post('one', 'Sale', [a], paid: 6000);
    final second = await db.post('two', 'Sale', [a], paid: 6000);
    expect((await db.milk(1)).stock, -2000);
    await loadMilk();
    await db.undo(first);
    expect((await db.milk(1)).stock, 1000);
    await db.undo(second);
    expect((await db.milk(1)).stock, 2000);
    expect(await db.number('SELECT sum(delta) FROM movements'), 2000);
  });
  test('litres and kilos read naturally', () {
    expect(amount(250), '250 ml');
    expect(amount(1250), '1.25 L');
    expect(amount(125, 'kg'), '125 g');
    expect(amount(0, 'kg'), '0 kg');
  });
  test('moving average and mixed order reversal', () async {
    await loadMilk();
    await db.post('more', 'Purchase', [
      (milk: 1, ml: 2000, units: 1, price: 12000),
      b,
    ], party: 1);
    final id = await db.post('sale', 'Sale', [a, b], paid: 30000);
    expect((await db.history(id: id)).single['cost'], 29000);
    await db.undo(id);
    expect((await db.milk(2)).stock, 3000);
    expect((await db.milk(1)).valuation, 20000);
  });
  test('thousands of exact stock changes', () async {
    await db.post('opening', 'Opening stock', [
      (milk: 1, ml: 2000000, units: 1, price: 0),
    ]);
    for (int i = 0; i < 2000; i++) {
      await db.post('s$i', 'Sale', [a], paid: 6000);
    }
    expect((await db.milk(1)).stock, 0);
    expect(await db.number("SELECT sum(total) FROM bills"), 12000000);
    expect(
      await db.number('SELECT count(*) FROM bills WHERE cost IS NULL'),
      2000,
    );
  });
}
