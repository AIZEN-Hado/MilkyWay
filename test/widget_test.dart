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
    await t.pumpWidget(const ProviderScope(child: app.App(false)));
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
    await t.tap(find.text('Settings'));
    await settle();
    expect(find.text('Milk & opening stock'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  });
}
