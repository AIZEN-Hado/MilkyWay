import 'dart:async';
import 'dart:convert';
import 'dart:io' show File;
import 'dart:isolate';
import 'dart:math' show Random, max, min;
import 'dart:ui' show ImageByteFormat, PictureRecorder;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'ledger/store.dart';
import 'security/device_gate.dart';
part 'counter/counter.dart';
part 'settings/settings.dart';
part 'records/records.dart';
part 'records/export.dart';
part 'license/license.dart';
part 'design.dart';

final config = NotifierProvider<Config, Map<String, String>>(Config.new);

class Config extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => {};
  void replace(Map<String, String> values) => state = values;
}

final root = GlobalKey<NavigatorState>();
final messenger = GlobalKey<ScaffoldMessengerState>();
late Store db;
Map<String, String> settings = {};
bool demo = false;
String get currency => settings['currency'] ?? 'INR';
String money(int value) {
  final sign = const {
    'INR': '₹',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
  }[currency];
  final whole = NumberFormat.decimalPattern(currency == 'INR' ? 'en_IN' : 'en')
      .format(value.abs() ~/ 100);
  final paise = value.abs() % 100;
  return '${value < 0 ? '-' : ''}${sign ?? '$currency '}$whole${paise == 0 ? '' : '.${'$paise'.padLeft(2, '0')}'}';
}

DateTime get businessDate => DateTime.now().subtract(
  Duration(hours: int.parse(settings['hour'] ?? '0')),
);
String get today => dateKey(businessDate);
String tr(String en, String hi, String mr) => switch (settings['language']) {
  'hi' => hi,
  'mr' => mr,
  _ => en,
};
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const DeviceGate(
      initialize: openShop,
      child: ProviderScope(child: App()),
    ),
  );
}

Future<void> openShop() async {
  await loadLicense();
  final store = await Store.open(false);
  try {
    final prefs = await store.prefs();
    if (prefs.remove('lock') != null) {
      await store.customStatement("DELETE FROM preferences WHERE key='lock'");
    }
    db = store;
    settings = prefs;
  } catch (_) {
    await store.close();
    rethrow;
  }
  // Retire the old optional app PIN after successful system authentication.
  // A stale keystore entry must never block device authentication.
  try {
    await const FlutterSecureStorage().delete(key: 'pin');
  } catch (_) {
    // Retry cleanup on the next cold start.
  }
}

void notice(String message) {
  messenger.currentState
    ?..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

String problem(Object e) => e is FormatException
    ? e.message
    : e is StateError
    ? e.message
    : 'Could not save. Check storage, values and duplicate names.';
Future<void> attempt(Future<void> Function() fn) async {
  try {
    await fn();
  } catch (e) {
    notice(problem(e));
  }
}

class App extends ConsumerWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(config);
    return MaterialApp(
      navigatorKey: root,
      scaffoldMessengerKey: messenger,
      debugShowCheckedModeBanner: false,
      title: 'Milky Way',
      theme: theme(),
      locale: Locale(settings['language'] ?? 'en'),
      supportedLocales: const [Locale('en'), Locale('hi'), Locale('mr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: MediaQuery.disableAnimationsOf(context)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: child,
          ),
        ),
      ),
      home: const Home(),
    );
  }
}

/// Fills an empty shop with a fictional week of trade.
Future<void> demoShop(Store db) => db.transaction(() async {
  await db.pref('shop', 'Meadow Dairy');
  await db.pref('ready', 'yes');
  final curd = await db.addMilk('Curd', 9000, 3, 'kg');
  final paneer = await db.addMilk('Paneer', 42000, 4, 'kg');
  for (final (i, name, rates) in [
    (1, 'Ravi Farms', {1: 4500, 2: 5500}),
    (2, 'Sonal Patil', {2: 5400, curd: 6500, paneer: 32000}),
  ]) {
    await db.customStatement("INSERT INTO parties VALUES(?,1,?,'')", [i, name]);
    for (final e in rates.entries) {
      await db.customStatement('INSERT INTO rates VALUES(?,?,?)', [
        i,
        e.key,
        e.value,
      ]);
    }
  }
  // A week of trade, so the charts have something to show.
  for (var ago = 6; ago >= 0; ago--) {
    final litres = 14 + (ago * 5) % 9;
    Item line(int id, int rate, int q) =>
        (milk: id, ml: q, units: 1, price: proportional(rate, q));
    final ids = [
      await db.post(token(), 'Purchase', [
        line(1, 4500, 24000),
        line(2, 5500, 12000),
      ], party: 1),
      await db.post(token(), 'Purchase', [
        line(curd, 6500, 5000),
        line(paneer, 32000, 2000),
      ], party: 2),
      for (final (method, items) in [
        ('Cash', [line(1, 6000, litres * 1000)]),
        ('Online', [line(2, 8000, litres * 500), line(paneer, 42000, 750)]),
        ('Cash', [line(curd, 9000, litres * 125)]),
      ])
        await db.post(
          token(),
          'Sale',
          items,
          paid: items.fold(0, (a, i) => a + i.price),
          method: method,
        ),
    ];
    final d = DateTime.now().subtract(Duration(days: ago));
    await db.customStatement('UPDATE bills SET day=?,stamp=? WHERE id>=?', [
      dateKey(d),
      d.millisecondsSinceEpoch,
      ids.first,
    ]);
  }
});

class Home extends ConsumerStatefulWidget {
  const Home({super.key});
  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  int page = 0, version = 0;
  Future<void> refresh() async {
    settings = await db.prefs();
    if (!mounted) return;
    ref.read(config.notifier).replace(settings);
    setState(() => version++);
  }

  bool switching = false;
  Future<void> switchMode() async {
    if (switching) return;
    setState(() => switching = true);
    final old = db;
    Store? next;
    try {
      messenger.currentState?.clearSnackBars();
      next = await Store.open(!demo);
      final db = next;
      if (!demo && (await db.prefs())['shop'] == null) {
        await demoShop(db);
      }
      await db.prefs();
    } catch (_) {
      await next?.close();
      if (mounted) setState(() => switching = false);
      rethrow;
    }
    demo = !demo;
    db = next;
    page = 0;
    await refresh();
    if (mounted) setState(() => switching = false);
    await old.close();
  }

  @override
  Widget build(BuildContext context) {
    if (switching) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!licensed) return Scaffold(body: LicensePage(refresh));
    if (settings['ready'] != 'yes') return Setup(refresh, switchMode);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (demo)
              InkWell(
                onTap: () => attempt(switchMode),
                child: Container(
                  width: double.infinity,
                  color: accent,
                  padding: const EdgeInsets.all(6),
                  child: const Text(
                    'Demo shop  ·  tap to exit',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (daysLeft case final n? when n >= 0 && n <= 15)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  n == 0
                      ? tr(
                          'Licence ends today',
                          'लाइसेंस आज समाप्त होगा',
                          'परवाना आज संपेल',
                        )
                      : '${tr('Licence days left', 'लाइसेंस के दिन बाकी', 'परवान्याचे दिवस बाकी')}: $n',
                  style: style(13, 700, accent),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: max(0, page - 1),
                children: [
                  if (expired)
                    LicensePage(refresh)
                  else
                    Counter(
                      active: page < 2,
                      buy: page == 1,
                      openSettings: () => setState(() => page = 3),
                      version: version,
                      refresh: refresh,
                      key: ValueKey(demo),
                    ),
                  if (page == 2)
                    Records(key: ValueKey(version))
                  else
                    const SizedBox.shrink(),
                  if (page == 3)
                    Settings(refresh, switchMode, key: ValueKey(version))
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 58,
        // Settings opens from the gear and belongs to no destination.
        selectedIndex: min(page, 2),
        indicatorColor: page == 3 ? Colors.transparent : null,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_rounded),
            label: tr('Sell', 'बेचें', 'विक्री'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            label: local('Supplier'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            label: tr('Records', 'रिकॉर्ड', 'नोंदी'),
          ),
        ],
      ),
    );
  }
}
