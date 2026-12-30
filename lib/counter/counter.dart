part of '../main.dart';

class Counter extends StatefulWidget {
  const Counter({
    super.key,
    required this.active,
    required this.buy,
    required this.openSettings,
    required this.version,
    required this.refresh,
  });
  final bool active, buy;
  final VoidCallback openSettings;
  final int version;
  final Future<void> Function() refresh;
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> with WidgetsBindingObserver {
  List<Dbmilks> milks = [];
  List<Dbpacks> packs = [];
  List<Dbrates> rates = [];
  List<RowData> suppliers = [];
  Map<(int, int), int> cart = {};

  /// Unsaved litres, one counter for each supplier and milk.
  Map<(int, int), int> delivery = {}, last = {}, received = {};
  Map<int, String> purchaseKeys = {};
  Set<int> allMilks = {};
  final supplierName = TextEditingController();
  int selected = 1, step = 1, remaining = 0;
  bool busy = false, asking = false, expanded = false;
  bool get buy => widget.buy;
  String method = 'Unspecified', key = token(), day = today;
  Timer? timer, clock;
  RowData summary = {};
  int generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reload();
    clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (day != today) {
        cancel();
        reload();
      }
    });
  }

  @override
  void didUpdateWidget(Counter old) {
    super.didUpdateWidget(old);
    if (!widget.active || old.buy != widget.buy) cancel();
    if (old.version != widget.version || !old.active && widget.active) reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      cancel();
    } else {
      reload();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    clock?.cancel();
    supplierName.dispose();
    super.dispose();
  }

  Future<void> reload() async {
    final seq = ++generation;
    final store = db;
    final ms = await (store.select(
      store.milks,
    )..where((m) => m.enabled.equals(true))).get();
    ms.sort((a, b) => a.position.compareTo(b.position));
    final ps = await store.select(store.packs).get();
    ps.sort((a, b) => a.ml.compareTo(b.ml));
    final rs = await store.select(store.rates).get();
    final people = await store.rows(
      "SELECT p.*,max(b.id) recent,count(b.id) uses FROM parties p LEFT JOIN bills b ON b.party=p.id AND b.kind='Purchase' WHERE p.supplier=1 GROUP BY p.id ORDER BY recent DESC,uses DESC",
    );
    Map<(int, int), int> litres(List<RowData> rows) => {
      for (final r in rows) (r['party'], r['milk']): r['q'],
    };
    const live =
        "kind='Purchase' AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=b.id)";
    final previous = litres(
      await store.rows(
        'SELECT b.party,m.milk,sum(m.delta) q FROM movements m JOIN bills b ON b.id=m.bill WHERE b.id IN (SELECT max(id) FROM bills b WHERE $live GROUP BY party) GROUP BY b.party,m.milk',
      ),
    );
    final now = litres(
      await store.rows(
        'SELECT b.party,m.milk,sum(m.delta) q FROM movements m JOIN bills b ON b.id=m.bill WHERE b.day=? AND $live GROUP BY b.party,m.milk',
        [today],
      ),
    );
    final metrics = await totals(today, today);
    if (!mounted || generation != seq) return;
    setState(() {
      day = today;
      summary = metrics;
      milks = ms;
      packs = ps;
      rates = rs;
      suppliers = people;
      last = previous;
      received = now;
      if (!ms.any((m) => m.id == selected) && ms.isNotEmpty) {
        selected = ms.first.id;
      }
      if (cart.keys.any((k) => !ms.any((m) => m.id == k.$1)) ||
          delivery.keys.any(
            (k) =>
                !people.any((p) => p['id'] == k.$1) ||
                !ms.any((m) => m.id == k.$2),
          )) {
        cart.clear();
        delivery.clear();
        notice('Order cleared after product changes');
      }
    });
  }

  void cancel() {
    timer?.cancel();
    if (remaining > 0 && mounted) setState(() => remaining = 0);
  }

  void edit(VoidCallback fn) {
    if (busy) return;
    cancel();
    setState(() {
      fn();
      key = token();
    });
    if (settings['haptics'] != 'no') HapticFeedback.selectionClick();
    if (settings['auto'] == 'yes' && !buy && cart.isNotEmpty && widget.active) {
      setState(() => remaining = int.parse(settings['delay'] ?? '8'));
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted ||
            !widget.active ||
            ModalRoute.of(context)?.isCurrent != true ||
            day != today) {
          cancel();
          return;
        }
        setState(() => remaining--);
        if (remaining <= 0) {
          cancel();
          checkout(false);
        }
      });
    }
  }

  int rate(int party, int milk) =>
      rates
          .where((r) => r.milk == milk && r.party == party)
          .firstOrNull
          ?.rate ??
      0;
  int price(int id, int ml) =>
      packs.where((p) => p.milk == id && p.ml == ml).firstOrNull?.price ??
      proportional(milks.firstWhere((m) => m.id == id).rate, ml);
  List<Item> get items => [
    for (final e in cart.entries)
      (
        milk: e.key.$1,
        ml: e.key.$2,
        units: e.value,
        price: price(e.key.$1, e.key.$2),
      ),
  ];
  void count(int ml, int n) => edit(() {
    final k = (selected, ml);
    final v = (cart[k] ?? 0) + n;
    if (v <= 0) {
      cart.remove(k);
    } else {
      cart[k] = v;
    }
  });

  /// Sets a supplier's litres. The first time, asks for the rate and keeps it.
  Future<void> volume(int party, int milk, int ml) async {
    if (busy || asking) return;
    if (ml > 0 && rate(party, milk) == 0 && !await setRate(party, milk)) return;
    if (!mounted) return;
    setState(() {
      purchaseKeys.remove(party);
      if (ml <= 0) {
        delivery.remove((party, milk));
      } else {
        delivery[(party, milk)] = ml;
      }
    });
    if (settings['haptics'] != 'no') unawaited(HapticFeedback.selectionClick());
  }

  Future<bool> setRate(int party, int milk) async {
    if (asking) return false;
    asking = true;
    try {
      final old = rate(party, milk);
      final s = await ask(
        '${milks.firstWhere((m) => m.id == milk).name} · ${tr('rate per L', 'दर प्रति L', 'दर प्रति L')}',
        initial: old == 0 ? '' : decimal(old),
      );
      if (s == null) return false;
      final value = parse(s);
      if (value == 0) throw StateError('Enter a rate');
      await db.customStatement('INSERT OR REPLACE INTO rates VALUES(?,?,?)', [
        party,
        milk,
        value,
      ]);
      await reload();
      return true;
    } catch (e) {
      notice(problem(e));
      return false;
    } finally {
      asking = false;
    }
  }

  Future<void> addSupplier() async {
    final name = supplierName.text.trim();
    if (name.isEmpty || busy) return;
    if (suppliers.any(
      (p) => '${p['name']}'.toLowerCase() == name.toLowerCase(),
    )) {
      return;
    }
    await attempt(() async {
      await db.customStatement(
        "INSERT INTO parties(supplier,name,phone) VALUES(1,?,'')",
        [name],
      );
      await reload();
    });
  }

  Future<void> receive(int party, {required bool paid}) async {
    if (busy || asking) return;
    final lines = <Item>[
      for (final e in delivery.entries)
        if (e.key.$1 == party)
          (
            milk: e.key.$2,
            ml: e.value,
            units: 1,
            price: proportional(rate(party, e.key.$2), e.value),
          ),
    ];
    if (lines.isEmpty) return;
    setState(() => busy = true);
    try {
      final id = await db.post(
        purchaseKeys.putIfAbsent(party, token),
        'Purchase',
        lines,
        party: party,
        paid: paid ? lines.fold(0, (a, i) => a + i.price) : 0,
      );
      if (!mounted) return;
      setState(() {
        delivery.removeWhere((k, _) => k.$1 == party);
        purchaseKeys.remove(party);
        supplierName.clear();
      });
      saved(id);
      await widget.refresh();
    } catch (e) {
      notice(problem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> checkout(bool credit) async {
    if (busy || items.isEmpty) return;
    cancel();
    setState(() => busy = true);
    try {
      final lines = items;
      final total = lines.fold(0, (a, i) => a + i.units * i.price);
      int? party;
      int paid = total;
      if (credit) {
        final choice = await customer(total);
        if (choice == null) return;
        party = choice.$1;
        paid = choice.$2;
      }
      if (!mounted) return;
      final id = await db.post(
        key,
        'Sale',
        lines,
        paid: paid,
        party: party,
        method: method,
      );
      if (!mounted) return;
      setState(() {
        cart.clear();
        key = token();
        method = 'Unspecified';
      });
      saved(id);
      await widget.refresh();
    } catch (e) {
      notice(problem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void saved(int id) {
    messenger.currentState
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 180),
                tween: Tween(begin: 0, end: 1),
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: const Icon(Icons.check_circle, color: mint),
              ),
              space,
              Expanded(child: Text('MW-$id saved')),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: mint),
                onPressed: () {
                  cancel();
                  messenger.currentState?.hideCurrentSnackBar();
                  attempt(() async {
                    if (await receipt(id)) await widget.refresh();
                  });
                },
                child: Text(local('Receipt')),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: mint),
                onPressed: () {
                  cancel();
                  messenger.currentState?.hideCurrentSnackBar();
                  attempt(() async {
                    await db.undo(id);
                    await widget.refresh();
                    notice('MW-$id reversed');
                  });
                },
                child: Text(local('Undo')),
              ),
            ],
          ),
        ),
      );
  }

  Widget summaryBar() {
    final stock = milks.fold(0, (a, m) => a + m.stock);
    return InkWell(
      onTap: () {
        cancel();
        setState(() => expanded = !expanded);
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: pine,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CustomPaint(size: Size(174, 86), painter: Pasture()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            tr('Available stock', 'उपलब्ध दूध', 'उपलब्ध दूध'),
                            style: style(13, 600, mint),
                          ),
                          Icon(
                            expanded ? Icons.expand_less : Icons.expand_more,
                            color: mint,
                            size: 18,
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 165,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: valueText(
                            liters(stock),
                            style(31, 800, Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Container(
              color: const Color(0xff214e40),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  for (final (label, value) in [
                    (
                      tr('Purchased', 'खरीद', 'खरेदी'),
                      liters(summary['bought'] ?? 0),
                    ),
                    (
                      tr('Sold', 'बिक्री', 'विक्री'),
                      liters(summary['sold'] ?? 0),
                    ),
                    (
                      tr('Sales', 'आय', 'उत्पन्न'),
                      money(summary['sales'] ?? 0),
                    ),
                  ])
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: style(12, 600, mint)),
                          fit(value, style(17, 800, Colors.white)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (expanded)
              for (final m in milks)
                ListTile(
                  dense: true,
                  textColor: Colors.white,
                  title: Text(m.name),
                  trailing: Text(liters(m.stock)),
                ),
          ],
        ),
      ),
    );
  }

  Widget sellPanel() => Column(
    children: [
      strip([
        for (final m in milks)
          chip(
            m.name + (cart.keys.any((k) => k.$1 == m.id) ? ' •' : ''),
            selected == m.id,
            () {
              cancel();
              setState(() => selected = m.id);
            },
          ),
      ]),
      for (final ml in ({
        for (final p in packs)
          if (p.milk == selected) p.ml,
        for (final k in cart.keys)
          if (k.$1 == selected) k.$2,
      }.toList()..sort()))
        counterRow(
          pack(ml),
          money(price(selected, ml)),
          '${cart[(selected, ml)] ?? 0}',
          () => count(ml, -1),
          () => count(ml, 1),
        ),
      TextButton.icon(
        onPressed: () {
          cancel();
          attempt(() async {
            final s = await ask('Custom litres · e.g. 0.75');
            if (s != null && mounted) {
              final q = parse(s, 3);
              if (q > 0) count(q, 1);
            }
          });
        },
        icon: const Icon(Icons.add_circle_outline),
        label: Text(tr('Custom quantity', 'अन्य मात्रा', 'इतर प्रमाण')),
      ),
    ],
  );
  Widget counterRow(
    String label,
    String sub,
    String amount,
    VoidCallback minus,
    VoidCallback plus, {
    VoidCallback? exact,
    VoidCallback? changeRate,
  }) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: changeRate,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fit(label, style(18, 800)),
                    fit(sub, style(14, 600, palette.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            RepeatButton(false, label, minus),
            SizedBox(
              width: buy ? 76 : 58,
              child: InkWell(
                onTap: exact,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  child: FittedBox(child: valueText(amount, style(20, 800))),
                ),
              ),
            ),
            RepeatButton(true, label, plus),
          ],
        ),
      ),
      const Divider(),
    ],
  );
  Widget supplierCard(RowData p) {
    final id = p['id'] as int;
    bool known(Dbmilks m) =>
        rate(id, m.id) > 0 || delivery.containsKey((id, m.id));
    final some = milks.any(known);
    final shown = some && !allMilks.contains(id)
        ? milks.where(known).toList()
        : milks;
    final total = milks.fold(
      0,
      (a, m) => a + proportional(rate(id, m.id), delivery[(id, m.id)] ?? 0),
    );
    final pending = delivery.keys.any((k) => k.$1 == id);
    final today = received.entries
        .where((e) => e.key.$1 == id)
        .fold(0, (a, e) => a + e.value);
    final usual = {
      for (final e in last.entries)
        if (e.key.$1 == id &&
            rate(id, e.key.$2) > 0 &&
            shown.any((m) => m.id == e.key.$2))
          e.key: e.value,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pending ? palette.primary : palette.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(p['name'], style: style(19, 800))),
              if (today > 0)
                Text(
                  '✓ ${tr('Today', 'आज', 'आज')} ${liters(today)}',
                  style: style(14, 700, palette.primary),
                ),
            ],
          ),
          for (final m in shown)
            counterRow(
              m.name,
              rate(id, m.id) == 0
                  ? tr(
                      'Rate asked once',
                      'दर एक बार पूछेंगे',
                      'दर एकदाच विचारू',
                    )
                  : '${money(rate(id, m.id))}/L ✎',
              liters(delivery[(id, m.id)] ?? 0),
              () => volume(id, m.id, (delivery[(id, m.id)] ?? 0) - step * 1000),
              () => volume(id, m.id, (delivery[(id, m.id)] ?? 0) + step * 1000),
              exact: () => attempt(() async {
                final s = await ask('${m.name} · litres');
                if (s != null) await volume(id, m.id, parse(s, 3));
              }),
              changeRate: () => setRate(id, m.id),
            ),
          if (pending)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(child: fit(money(total), style(22, 800))),
                  OutlinedButton(
                    onPressed: () => receive(id, paid: false),
                    child: Text(tr('Pay later', 'बाद में', 'नंतर देऊ')),
                  ),
                  space,
                  FilledButton(
                    onPressed: () => receive(id, paid: true),
                    child: Text(tr('Paid', 'भुगतान', 'पैसे दिले')),
                  ),
                ],
              ),
            )
          else
            Wrap(
              children: [
                if (usual.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      purchaseKeys.remove(id);
                      delivery.addAll(usual);
                    }),
                    icon: const Icon(Icons.replay),
                    label: Text(
                      '${tr('Same as last time', 'पिछली बार जैसा', 'मागच्यासारखे')} · ${liters(usual.values.fold(0, (a, b) => a + b))}',
                    ),
                  ),
                if (shown.length < milks.length)
                  TextButton(
                    onPressed: () => setState(() => allMilks.add(id)),
                    child: Text(tr('+ Other milk', '+ अन्य दूध', '+ इतर दूध')),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget purchasePanel() {
    final steps = (settings['steps'] ?? '1,5,10,20,50')
        .split(',')
        .map(int.parse)
        .toList();
    if (!steps.contains(step)) step = steps.first;
    final typed = supplierName.text.trim(), search = typed.toLowerCase();
    bool matches(RowData p) =>
        '${p['name']} ${p['phone']}'.toLowerCase().contains(search);
    final exact = suppliers.any((p) => '${p['name']}'.toLowerCase() == search);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: supplierName,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => addSupplier(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_search_outlined),
            hintText: tr(
              'Type supplier name',
              'आपूर्तिकर्ता का नाम लिखें',
              'पुरवठादाराचे नाव लिहा',
            ),
            suffixIcon: typed.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    onPressed: () => setState(supplierName.clear),
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        if (typed.isNotEmpty && !exact)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: FilledButton.icon(
              onPressed: addSupplier,
              icon: const Icon(Icons.add),
              label: Text('${tr('Add', 'जोड़ें', 'जोडा')} $typed'),
            ),
          ),
        const SizedBox(height: 8),
        strip([
          for (final n in steps)
            chip('+$n L', step == n, () => setState(() => step = n)),
        ]),
        const SizedBox(height: 8),
        // Unsaved counters stay in view below the name being typed.
        for (final p
            in suppliers
                .where(matches)
                .followedBy(
                  suppliers.where(
                    (p) =>
                        !matches(p) &&
                        delivery.keys.any((k) => k.$1 == p['id']),
                  ),
                ))
          KeyedSubtree(key: ValueKey(p['id']), child: supplierCard(p)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lines = items;
    final ml = lines.fold(0, (a, i) => a + i.ml * i.units),
        total = lines.fold(0, (a, i) => a + i.price * i.units);
    return AbsorbPointer(
      absorbing: busy,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Row(
                  children: [
                    logo(36),
                    space,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          fit(settings['shop'] ?? 'Milky Way', style(20, 800)),
                          Text(
                            DateFormat('EEE, d MMM yyyy').format(businessDate),
                            style: style(13, 600, palette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Manage stock',
                      onPressed: () {
                        cancel();
                        attempt(() async {
                          await inventory();
                          await widget.refresh();
                        });
                      },
                      icon: const Icon(Icons.inventory_2_outlined),
                    ),
                    IconButton(
                      tooltip: local('Settings'),
                      onPressed: widget.openSettings,
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                if (!buy) ...[summaryBar(), gap],
                if (milks.isNotEmpty)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: KeyedSubtree(
                      key: ValueKey(buy),
                      child: buy ? purchasePanel() : sellPanel(),
                    ),
                  )
                else
                  const Text('Enable milk in Settings'),
              ],
            ),
          ),
          if (!buy)
            Material(
              color: palette.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  children: [
                    if (remaining > 0)
                      TextButton(
                        onPressed: cancel,
                        child: Text('Paid in $remaining s   •   Cancel'),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: fit(
                            '${tr("Total", "कुल", "एकूण")}  ·  ${liters(ml)}',
                            style(16, 700),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Payment method',
                          onOpened: cancel,
                          onSelected: (s) => setState(() => method = s),
                          itemBuilder: (_) => [
                            for (final m in [
                              'Unspecified',
                              'Cash',
                              'UPI',
                              'Other',
                            ])
                              PopupMenuItem(value: m, child: Text(m)),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              method == 'Unspecified'
                                  ? 'Method ⌄'
                                  : '$method ⌄',
                              style: style(13),
                            ),
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            child: valueText(money(total), style(26, 800)),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: ml == 0 ? null : () => checkout(true),
                            child: Text(tr('Unpaid', 'उधार', 'उधार')),
                          ),
                        ),
                        space,
                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            onPressed: () => checkout(false),
                            icon: const Icon(Icons.check_rounded),
                            label: Text(tr('Paid', 'भुगतान', 'पैसे मिळाले')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class RepeatButton extends StatefulWidget {
  const RepeatButton(this.plus, this.label, this.tap, {super.key});
  final bool plus;
  final String label;
  final VoidCallback tap;
  @override
  State<RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<RepeatButton> {
  Timer? timer;
  bool down = false;
  void stop() {
    timer?.cancel();
    if (mounted) setState(() => down = false);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${widget.plus ? 'Increase' : 'Decrease'} ${widget.label}',
    child: GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapCancel: stop,
      onTapUp: (_) => stop(),
      onTap: widget.tap,
      onLongPressStart: (_) {
        widget.tap();
        timer = Timer.periodic(
          const Duration(milliseconds: 110),
          (_) => widget.tap(),
        );
      },
      onLongPressEnd: (_) => stop(),
      onLongPressCancel: stop,
      child: AnimatedScale(
        scale: down ? 0.93 : 1,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 50,
          height: 48,
          decoration: BoxDecoration(
            color: widget.plus ? mint : palette.surface,
            border: Border.all(
              color: widget.plus ? mint : palette.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            widget.plus ? Icons.add : Icons.remove,
            color: widget.plus ? pine : palette.primary,
            size: 26,
          ),
        ),
      ),
    ),
  );
}
