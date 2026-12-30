import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milky_way/main.dart' as app;
import 'package:milky_way/ledger/store.dart';

void main() {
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
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  });
}
