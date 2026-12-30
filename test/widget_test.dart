import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milky_way/main.dart' as app;
import 'package:milky_way/ledger/store.dart';

void main() {
  test(
    'invalid restore rolls back, valid restore preserves payments',
    () async {
      final db = app.db = Store(NativeDatabase.memory());
      addTearDown(db.close);
      await db.pref('ready', 'yes');
      await db.pref('shop', 'Orchard Dairy');
      await db.customStatement("INSERT INTO parties VALUES(1,1,'Farm','')");
      await db.post(
        'one',
        'Purchase',
        [(milk: 2, ml: 42500, units: 1, price: 212500)],
        party: 1,
        paid: 100000,
      );
      await db.post('two', 'Settlement', [], party: 1, paid: 10000);
      final copy = <String, dynamic>{
        for (final name in app.tables)
          name: await db.rows('SELECT * FROM $name ORDER BY rowid'),
      };
      await db.pref('shop', 'New name');
      await expectLater(
        app.replaceData({...copy, 'movements': []}),
        throwsStateError,
      );
      expect((await db.prefs())['shop'], 'New name');
      await app.replaceData(copy);
      expect((await db.prefs())['shop'], 'Orchard Dairy');
      expect((await db.milk(2)).stock, 42500);
      final summary = await app.totals(app.today, app.today);
      expect(summary['payable'], 102500);
      expect(summary['bought'], 42500);
      expect(summary['sales'], 0);
    },
  );
  test('backup opens only with its password and rejects other files', () async {
    final db = app.db = Store(NativeDatabase.memory());
    addTearDown(db.close);
    await db.pref('ready', 'yes');
    await db.pref('shop', 'श्री कृष्ण डेयरी');
    final bytes = await app.encodeBackup('correct horse');
    await db.pref('shop', 'Changed');
    await expectLater(app.decodeBackup(bytes, 'wrong horse'), throwsStateError);
    await expectLater(app.decodeBackup(Uint8List(0), 'x'), throwsStateError);
    await app.replaceData(await app.decodeBackup(bytes, 'correct horse'));
    expect((await db.prefs())['shop'], 'श्री कृष्ण डेयरी');
  });
  testWidgets('older debts show in accounts and a bill can be undone later', (
    t,
  ) async {
    t.view.physicalSize = const Size(400, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = app.db = Store(NativeDatabase.memory());
    late int id;
    await t.runAsync(() async {
      await db.pref('shop', 'Meadow Dairy');
      await db.pref('ready', 'yes');
      await db.customStatement("INSERT INTO parties VALUES(1,0,'Anita','')");
      await db.post(token(), 'Opening stock', [
        (milk: 1, ml: 5000, units: 1, price: 20000),
      ]);
      id = await db.post(token(), 'Sale', [
        (milk: 1, ml: 1000, units: 2, price: 6000),
      ], party: 1);
      await db.customStatement("UPDATE bills SET day='2020-01-01'");
      app.settings = await db.prefs();
    });
    await t.pumpWidget(const ProviderScope(child: app.App()));
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pumpAndSettle();
      }
    }

    Future<void> tap(String text) async {
      await t.tap(find.text(text).last);
      await settle();
    }

    await settle();
    expect(find.text('3 L'), findsOneWidget);
    await tap('Records');
    await tap('Accounts');
    expect(find.text('₹120'), findsOneWidget);
    await tap('Anita');
    await t.tap(find.textContaining('MW-$id'));
    await settle();
    await tap('Undo');
    await tap('Confirm');
    expect(find.text('₹120'), findsNothing);
    await tap('Sell');
    expect(find.text('5 L'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  });
  testWidgets('typing a supplier opens a counter and one tap saves it', (
    t,
  ) async {
    t.view.physicalSize = const Size(400, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = app.db = Store(NativeDatabase.memory());
    await t.runAsync(() async {
      await db.pref('shop', 'Meadow Dairy');
      await db.pref('ready', 'yes');
      app.settings = await db.prefs();
    });
    await t.pumpWidget(const ProviderScope(child: app.App()));
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pumpAndSettle();
      }
    }

    await settle();
    await t.tap(find.text('Purchase'));
    await settle();
    for (final name in ['Ramesh', 'Suresh']) {
      await t.enterText(find.byType(TextField).first, name);
      await settle();
      await t.tap(find.text('Add $name'));
      await settle();
      await t.tap(find.text('+10 L'));
      await settle();
      // The rate is asked on the first tap only.
      await t.tap(find.byIcon(Icons.add).last);
      await settle();
      await t.enterText(find.byType(TextField).last, '50');
      await t.tap(find.text('Continue'));
      await settle();
      await t.tap(find.byIcon(Icons.add).last);
      await settle();
      expect(find.text('20 L'), findsOneWidget);
      expect(find.text('₹1000'), findsOneWidget);
      await t.tap(find.text(name == 'Ramesh' ? 'Pay later' : 'Paid').last);
      await settle();
    }
    // Both suppliers now have their own card and yesterday's order in one tap.
    expect(find.text('Ramesh'), findsOneWidget);
    expect(find.text('Suresh'), findsOneWidget);
    await t.tap(find.textContaining('Same as last time').first);
    await settle();
    await t.tap(find.text('Pay later'));
    await settle();
    await t.runAsync(() async {
      final bills = await db.history(kind: 'Purchase');
      expect(bills.map((b) => b['total']), [100000, 100000, 100000]);
      expect(bills.map((b) => b['paid']), [0, 100000, 0]);
      expect(bills.first['person'], 'Suresh');
      expect((await db.milk(3)).stock, 60000);
    });
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  });
  testWidgets('Hindi receipt lines are drawn as shaped pictures', (t) async {
    await t.runAsync(() async {
      final image = await app.shapedLine('श्री कृष्ण डेयरी');
      expect(image.width, greaterThan(1000));
      expect(image.height, greaterThan(20));
    });
  });
  testWidgets('small Android counter keeps every rapid tap across categories', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final db = app.db = Store(NativeDatabase.memory());
    await t.runAsync(() async {
      await db.pref('shop', 'Meadow Dairy');
      await db.pref('ready', 'yes');
      await db.post(token(), 'Opening stock', [
        (milk: 1, ml: 15000, units: 1, price: 0),
        (milk: 2, ml: 3000, units: 1, price: 0),
      ]);
      app.settings = await db.prefs();
    });
    await t.pumpWidget(const ProviderScope(child: app.App()));
    Future<void> settle() async {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pumpAndSettle();
    }

    await settle();
    expect(find.text('Cow milk'), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      await t.tap(find.byIcon(Icons.add).at(1));
      await t.pump(const Duration(milliseconds: 15));
    }
    await t.tap(find.text('Buffalo milk'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.add).at(2));
    await t.pumpAndSettle();
    expect(find.text('₹680'), findsOneWidget);
    await t.tap(find.text('Paid'));
    await t.tap(find.text('Paid'));
    await settle();
    await t.runAsync(() async {
      expect((await db.milk(1)).stock, 5000);
      expect((await db.milk(2)).stock, 2000);
      expect((await db.history(kind: 'Sale')).length, 1);
    });
    await t.tap(find.text('Purchase'));
    await settle();
    expect(find.text('+50 L'), findsOneWidget);
    await t.tap(find.text('Records'));
    await settle();
    expect(find.text('Est. gross profit'), findsOneWidget);
    await t.tap(find.text('Sell'));
    await settle();
    await t.tap(find.byTooltip('Settings'));
    await settle();
    expect(find.text('Milk & opening stock'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  });
}
