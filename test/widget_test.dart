import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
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
      // A backup made before products had units still opens.
      await app.replaceData({
        ...copy,
        'milks': [
          for (final m in copy['milks'] as List) {...m as Map}..remove('unit'),
        ],
      });
      expect((await db.milk(2)).unit, 'L');
      final summary = await app.totals(app.today, app.today);
      expect(summary['purchases'], 212500);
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
  Future<Store> open(WidgetTester t, Future<void> Function(Store) seed) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = app.db = Store(NativeDatabase.memory());
    await t.runAsync(() async {
      await db.pref('shop', 'Meadow Dairy');
      await db.pref('ready', 'yes');
      await seed(db);
      app.settings = await db.prefs();
    });
    await t.pumpWidget(const ProviderScope(child: app.App()));
    return db;
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await settle(t);
  }

  Future<void> close(WidgetTester t, Store db) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => db.close());
  }

  testWidgets('a supplier is set up once, then only counted', (t) async {
    final db = await open(t, (_) async {});
    await settle(t);
    await tap(t, find.text('Supplier'));
    await tap(t, find.text('Add supplier'));
    Finder box(String label) => find.widgetWithText(TextFormField, label);
    await t.enterText(box('Supplier name'), 'Ramesh');
    await tap(t, find.text('+ Cow milk'));
    await t.enterText(box('Buying rate'), '45');
    await tap(t, find.text('+ Add product'));
    await t.enterText(box('Product name').last, 'Paneer');
    await tap(t, find.text('Kg').last);
    await t.enterText(box('Buying rate').last, '300');
    await t.enterText(box('Selling price').last, '400');
    await tap(t, find.text('Save'));
    expect(find.text('Ramesh'), findsOneWidget);
    expect(find.text('Buffalo milk'), findsNothing);

    await tap(t, find.text('0 L'));
    await t.enterText(find.byType(TextField).last, '40');
    await tap(t, find.text('Continue'));
    await tap(t, find.byIcon(Icons.add).at(1));
    await tap(t, find.byIcon(Icons.add).at(1));
    expect(find.text('2 kg'), findsOneWidget);
    expect(find.text('₹2,400'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.text('0 kg'), findsOneWidget);
    await t.runAsync(() async {
      final bills = await db.history(kind: 'Purchase');
      expect(bills.map((b) => b['total']), [240000]);
      expect(bills.single['lines'], 'Cow milk 40 L, Paneer 2 kg');
      expect(Store.due(bills.single), 240000);
    });

    // The new product is on sale by the gram.
    await tap(t, find.text('Sell'));
    await tap(t, find.text('125 g'));
    expect(find.text('₹50'), findsOneWidget);
    await close(t, db);
  });

  test('money reads the Indian way', () {
    app.settings = {};
    expect(app.money(12750), '₹127.50');
    expect(app.money(12345600), '₹1,23,456');
    expect(app.money(-500), '-₹5');
  });
  testWidgets('taps add up to one bill paid by cash or online', (t) async {
    final db = await open(t, (_) async {});
    await settle(t);
    await t.tap(find.text('1 L').first);
    await t.tap(find.text('250 ml').first);
    await t.pumpAndSettle();
    expect(find.text('1.25 L'), findsOneWidget);
    expect(find.text('₹75'), findsOneWidget);
    await t.tap(find.text('Cash').last);
    await t.tap(find.text('Cash').last);
    await settle(t);
    for (var i = 0; i < 20; i++) {
      await t.tap(find.widgetWithText(OutlinedButton, '500 ml').at(1));
      await t.pump(const Duration(milliseconds: 15));
    }
    await t.tap(find.text('Online').last);
    await settle(t);
    await t.runAsync(() async {
      final bills = await db.history(kind: 'Sale');
      expect(bills.map((b) => b['method']), ['Online', 'Cash']);
      expect(bills.map((b) => b['total']), [80000, 7500]);
      expect(bills.map((b) => b['paid']), [80000, 7500]);
    });
    await tap(t, find.text('Records'));
    expect(find.text('₹875'), findsWidgets);
    expect(find.text('91.4%'), findsOneWidget);
    expect(find.text('8.6%'), findsOneWidget);
    await tap(t, find.text('Cow milk 1.25 L'));
    await tap(t, find.text('Undo').last);
    await tap(t, find.text('Confirm'));
    expect(find.text('100%'), findsOneWidget);
    await close(t, db);
  });

  testWidgets('records show each day and what is owed', (t) async {
    final yesterday = app.shift(app.today, -1);
    final db = await open(t, (db) async {
      await db.customStatement(
        "INSERT INTO parties VALUES(1,1,'Ramesh',''),(2,0,'Anita','')",
      );
      final old = await db.post(token(), 'Sale', [
        (milk: 1, ml: 2000, units: 1, price: 12000),
      ], party: 2);
      await db.post(token(), 'Purchase', [
        (milk: 1, ml: 40000, units: 1, price: 180000),
      ], party: 1);
      await db.customStatement('UPDATE bills SET day=? WHERE id=?', [
        yesterday,
        old,
      ]);
      await db.post(
        token(),
        'Sale',
        [(milk: 1, ml: 1000, units: 1, price: 6000)],
        paid: 6000,
        method: 'Cash',
      );
    });
    await settle(t);
    await tap(t, find.text('Records'));
    expect(find.text('₹60'), findsWidgets);
    await tap(t, find.byTooltip('Dates'));
    await tap(t, find.text('All time'));
    expect(find.text('Daily sales'), findsOneWidget);
    expect(find.text('₹180'), findsWidgets);
    final label = app.dayOf(yesterday);
    await tap(t, find.text(DateFormat('EEE, d MMM').format(label)));
    expect(find.text('Cow milk 2 L'), findsOneWidget);
    await tap(t, find.text('Suppliers'));
    expect(find.text('Anita'), findsOneWidget);
    await tap(t, find.text('Ramesh'));
    await tap(t, find.text('Pay supplier'));
    await t.enterText(find.byType(TextField).last, '800');
    await tap(t, find.text('Continue'));
    expect(find.text('₹1,000'), findsWidgets);
    await close(t, db);
  });

  group('licence', () {
    const sentence = 'my very own milky way test sentence';
    late Directory dir;
    late List<int> secret;
    setUpAll(() async {
      // Same derivation as scripts/license_key.py.
      app.licensePublicKey =
          '52c37dc43a722f8a9c7daf5b75c8b8e5d572af61d161703a8c221912ab7367a4';
      secret = (await app.ownerSecret(' $sentence\n'))!;
      expect(await app.ownerSecret('someone else entirely, guessing'), null);
    });
    tearDownAll(() => app.licensePublicKey = '');
    setUp(() {
      dir = Directory.systemTemp.createTempSync('licence');
      app.licenseFile = () async => File('${dir.path}/license.json');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'a key opens one phone, survives restart and cannot be edited',
      () async {
        await app.loadLicense();
        expect(app.licensed, false);
        final code = app.phoneCode;
        final key = await app.makeKey(secret, code, null);
        await expectLater(
          app.activate(await app.makeKey(secret, '0000-0000', null)),
          throwsStateError,
        );
        final forged = key.replaceRange(8, 9, key[8] == 'A' ? 'B' : 'A');
        await expectLater(app.activate(forged), throwsStateError);
        await expectLater(app.activate(key.substring(9)), throwsStateError);
        await expectLater(
          app.activate(
            await app.makeKey(secret, code, app.shift(app.today, -1)),
          ),
          throwsStateError,
        );
        expect(app.licensed, false);
        await app.activate(' ${key.toLowerCase()}\n');
        await app.loadLicense();
        expect((app.phoneCode, app.licensed, app.expired), (code, true, false));
        expect(app.grant!.until, null);
        await app.activate(await app.makeKey(secret, code, app.today));
        expect((app.daysLeft, app.expired), (0, false));
        app.grant = (until: app.shift(app.today, -1));
        expect((app.licensed, app.expired), (true, true));
      },
    );

    test('keys match the build script', () async {
      app.phoneCode = 'ABCD1234';
      expect(
        (await app.makeKey(secret, 'ABCD-1234', null)).replaceAll('-', ''),
        '059DHM48CG000ZRY1NVECPNGD8MCGBVTZCB2M3A230S3D66NSEDP90BTYRFNHPJMJAMC3175RMEBBFWEXAVNQ7DFFFWE2HA0QY1G74448HNETTAX3070',
      );
    });

    testWidgets('the owner makes a yearly key and the client enters it', (
      t,
    ) async {
      await t.runAsync(app.loadLicense);
      final db = await open(t, (_) async {});
      await settle(t);
      expect(find.text('Sell'), findsNothing);
      await tap(t, find.text('Admin'));
      await t.enterText(find.byType(TextField).last, sentence);
      await t.tap(find.text('Continue'));
      for (
        var i = 0;
        i < 40 && find.text('Create key').evaluate().isEmpty;
        i++
      ) {
        await settle(t);
      }
      await t.enterText(find.byType(TextField).first, 'Meadow');
      await t.enterText(find.byType(TextField).last, app.phoneCode);
      await tap(t, find.text('Create key'));
      final key = app.issued.single['key'] as String;
      final until = app.dayOf(app.issued.single['until']);
      expect(until.year, app.dayOf(app.today).year + 1);
      await t.tapAt(const Offset(10, 10));
      await settle(t);
      expect(find.text('Meadow'), findsOneWidget);
      await tap(t, find.byType(BackButton));
      await t.enterText(find.byType(TextField).first, key);
      await tap(t, find.text('Activate'));
      expect(find.text('Sell'), findsOneWidget);

      // When it ends, selling stops but the shop keeps its records.
      app.grant = (until: app.shift(app.today, -1));
      await tap(t, find.text('Records'));
      expect(find.text('₹0'), findsWidgets);
      await tap(t, find.text('Sell'));
      expect(find.text('Cash'), findsNothing);
      expect(find.text('Save backup'), findsOneWidget);
      await close(t, db);
    });
  });

  testWidgets('Hindi receipt lines are drawn as shaped pictures', (t) async {
    await t.runAsync(() async {
      final image = await app.shapedLine('श्री कृष्ण डेयरी');
      expect(image.width, greaterThan(1000));
      expect(image.height, greaterThan(20));
    });
  });
}
