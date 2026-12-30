import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'ledger/store.dart';
part 'counter/counter.dart';
part 'settings/settings.dart';
part 'records/records.dart';
part 'records/export.dart';
part 'design.dart';

const secure = FlutterSecureStorage();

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
  db = await Store.open(false);
  settings = await db.prefs();
  final locked = await secure.containsKey(key: 'pin');
  runApp(ProviderScope(child: App(locked)));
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

class App extends ConsumerStatefulWidget {
  const App(this.locked, {super.key});
  final bool locked;
  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> with WidgetsBindingObserver {
  late bool locked = widget.locked;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        settings['lock'] == 'yes' &&
        !demo) {
      root.currentState?.popUntil((r) => r.isFirst);
      setState(() => locked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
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
      home: locked
          ? Scaffold(
              body: Center(
                child: FilledButton.icon(
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Unlock Milky Way'),
                  onPressed: () async {
                    if (await verifyPin() && mounted)
                      setState(() => locked = false);
                  },
                ),
              ),
            )
          : const Home(),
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
    if (demo && await secure.containsKey(key: 'pin') && !await verifyPin())
      return;
    if (!mounted || switching) return;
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
    if (switching)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
                index: page,
                children: [
                  Counter(
                    active: page == 0,
                    version: version,
                    refresh: refresh,
                    key: ValueKey(demo),
                  ),
                  if (page == 1)
                    Records(key: ValueKey(version))
                  else
                    const SizedBox.shrink(),
                  if (page == 2)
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
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_rounded),
            label: tr('Counter', 'काउंटर', 'काउंटर'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            label: tr('Records', 'रिकॉर्ड', 'नोंदी'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_rounded),
            label: tr('Settings', 'सेटिंग्स', 'सेटिंग्ज'),
          ),
        ],
      ),
    );
  }
}
