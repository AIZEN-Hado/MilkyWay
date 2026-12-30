import 'dart:async';
import 'dart:convert';
import 'dart:math' show max, min;
import 'dart:ui' show ImageByteFormat, PictureRecorder;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'ledger/store.dart';
import 'security/device_gate.dart';
part 'counter/counter.dart';
part 'settings/settings.dart';
part 'records/records.dart';
part 'records/export.dart';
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
String money(int value) =>
    '${const {'INR': '₹', 'USD': '\$', 'EUR': '€', 'GBP': '£'}[currency] ?? '$currency '}${decimal(value)}';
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
      theme: theme(false),
      darkTheme: theme(true),
      themeMode: ThemeMode.values.byName(settings['theme'] ?? 'system'),
      locale: Locale(settings['language'] ?? 'en'),
      supportedLocales: const [Locale('en'), Locale('hi'), Locale('mr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              settings['reduce'] == 'yes' ||
              MediaQuery.disableAnimationsOf(context),
        ),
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
        await db.transaction(() async {
          await db.pref('shop', 'Meadow Dairy');
          await db.pref('ready', 'yes');
          for (final (i, name) in [
            'Ravi Farms',
            'Sonal Patil',
            'Green Valley',
          ].indexed) {
            await db.customStatement("INSERT INTO parties VALUES(?,1,?,'')", [
              i + 1,
              name,
            ]);
            for (int j = 1; j <= 3; j++) {
              await db.customStatement('INSERT INTO rates VALUES(?,?,?)', [
                i + 1,
                j,
                4000 + 400 * i + 500 * j,
              ]);
            }
          }
          await db.customStatement(
            "INSERT INTO parties VALUES(4,0,'Anita Rao','')",
          );
          await db.post(token(), 'Purchase', [
            (milk: 1, ml: 55000, units: 1, price: 247500),
            (milk: 2, ml: 32000, units: 1, price: 160000),
            (milk: 3, ml: 20000, units: 1, price: 110000),
          ], party: 1);
          await db.post(token(), 'Sale', [
            (milk: 1, ml: 1000, units: 12, price: 6000),
            (milk: 2, ml: 500, units: 9, price: 4000),
          ], paid: 108000);
          await db.post(token(), 'Sale', [
            (milk: 3, ml: 1000, units: 2, price: 6600),
          ], party: 4);
        });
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
                  color: mint,
                  padding: const EdgeInsets.all(6),
                  child: const Text(
                    'DEMO    •    Fictional data     /     Exit demo  ↗',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: pine, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: max(0, page - 1),
                children: [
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
        height: 64,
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
            label: tr('Purchase', 'खरीदें', 'खरेदी'),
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
