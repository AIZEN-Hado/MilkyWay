part of '../main.dart';

class Counter extends StatefulWidget {
  const Counter({
    super.key,
    required this.active,
    required this.version,
    required this.refresh,
  });
  final bool active;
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
  Map<int, int> delivery = {}, overrides = {};
  int selected = 1, step = 1, remaining = 0;
  int? supplier;
  bool buy = false, busy = false, expanded = false;
  String method = 'Unspecified', key = token(), day = today;
  late String status = settings['payment'] ?? 'Unpaid';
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
    if (!widget.active) cancel();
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
    final metrics = await totals(today, today);
    if (!mounted || generation != seq) return;
    setState(() {
      day = today;
      summary = metrics;
      milks = ms;
      packs = ps;
      rates = rs;
      suppliers = people;
      if (!people.any((p) => p['id'] == supplier)) supplier = null;
      if (!ms.any((m) => m.id == selected) && ms.isNotEmpty) {
        selected = ms.first.id;
      }
      if (cart.keys.any((k) => !ms.any((m) => m.id == k.$1)) ||
          delivery.keys.any((k) => !ms.any((m) => m.id == k))) {
        cart.clear();
        delivery.clear();
        notice('Order cleared after product changes');
      }
      if (delivery.isEmpty) status = settings['payment'] ?? 'Unpaid';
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

  int rate(int id) =>
      overrides[id] ??
      rates
          .where((r) => r.milk == id && r.party == supplier)
          .firstOrNull
          ?.rate ??
      0;
  int price(int id, int ml) =>
      packs.where((p) => p.milk == id && p.ml == ml).firstOrNull?.price ??
      proportional(milks.firstWhere((m) => m.id == id).rate, ml);
  List<Item> get items => buy
      ? [
          for (final e in delivery.entries)
            if (e.value > 0)
              (
                milk: e.key,
                ml: e.value,
                units: 1,
                price: proportional(rate(e.key), e.value),
              ),
        ]
      : [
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
  void volume(int id, int ml) => edit(() {
    if (ml <= 0) {
      delivery.remove(id);
    } else {
      delivery[id] = ml;
    }
  });
  Future<void> checkout(bool credit) async {
    if (busy || items.isEmpty) return;
    cancel();
    setState(() => busy = true);
    try {
      final lines = items, isBuy = buy;
      final total = lines.fold(0, (a, i) => a + i.units * i.price);
      int? party = isBuy ? supplier : null;
      int paid = total;
      if (isBuy) {
        if (party == null || lines.any((i) => i.price == 0)) {
          throw StateError('Select supplier and check rates');
        }
        if (status == 'Unpaid') paid = 0;
        if (status == 'Partial') {
          final a = await ask('Amount paid · ${money(total)} total');
          if (a == null) return;
          paid = parse(a);
        }
      } else if (credit) {
        final choice = await customer(total);
        if (choice == null) return;
        party = choice.$1;
        paid = choice.$2;
      }
      if (!mounted) return;
      final id = await db.post(
        key,
        isBuy ? 'Purchase' : 'Sale',
        lines,
        paid: paid,
        party: party,
        method: method,
      );
      if (!mounted) return;
      setState(() {
        if (isBuy) {
          delivery.clear();
          supplier = null;
          overrides.clear();
          status = settings['payment'] ?? 'Unpaid';
        } else {
          cart.clear();
        }
        key = token();
        method = 'Unspecified';
      });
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
      await widget.refresh();
    } catch (e) {
      notice(problem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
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
  void choose(int id) => setState(() {
    supplier = id;
    overrides.clear();
  });
  Widget purchasePanel() {
    final steps = (settings['steps'] ?? '1,5,10,20,50')
        .split(',')
        .map(int.parse)
        .toList();
    if (!steps.contains(step)) step = steps.first;
    return Column(
      children: [
        strip([
          for (final n in steps)
            chip('+$n L', step == n, () => setState(() => step = n)),
        ]),
        for (final m in milks)
          counterRow(
            m.name,
            supplier == null
                ? 'Tap litres for exact'
                : rate(m.id) == 0
                ? 'Set rate ✎'
                : '${money(rate(m.id))}/L · ${money(proportional(rate(m.id), delivery[m.id] ?? 0))} ✎',
            liters(delivery[m.id] ?? 0),
            () => volume(m.id, (delivery[m.id] ?? 0) - step * 1000),
            () => volume(m.id, (delivery[m.id] ?? 0) + step * 1000),
            exact: () => attempt(() async {
              final s = await ask('${m.name} · litres');
              if (s != null) volume(m.id, parse(s, 3));
            }),
            changeRate: supplier == null
                ? null
                : () => attempt(() async {
                    final s = await ask(
                      'Rate per L · this delivery only',
                      initial: decimal(rate(m.id)),
                    );
                    if (s != null) setState(() => overrides[m.id] = parse(s));
                  }),
          ),
        Row(
          children: [
            Expanded(
              child: strip([
                for (final p
                    in suppliers
                        .where((p) => p['id'] == supplier)
                        .followedBy(suppliers.where((p) => p['id'] != supplier))
                        .take(4))
                  chip(p['name'], supplier == p['id'], () => choose(p['id'])),
                TextButton(
                  onPressed: () async {
                    await editParty(true);
                    await widget.refresh();
                  },
                  child: const Text('+ Supplier'),
                ),
              ]),
            ),
            IconButton(
              tooltip: 'Find supplier',
              onPressed: () async {
                final id = await findParty(suppliers);
                if (id != null) choose(id);
              },
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        segments(
          ['Unpaid', 'Partial', 'Paid'],
          ['Unpaid', 'Partial', 'Paid'].indexOf(status),
          (i) => setState(() => status = ['Unpaid', 'Partial', 'Paid'][i]),
        ),
        gap,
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
                  ],
                ),
                const SizedBox(height: 9),
                summaryBar(),
                gap,
                segments(
                  [
                    tr('Sell', 'बेचें', 'विक्री'),
                    tr('Purchase', 'खरीदें', 'खरेदी'),
                  ],
                  buy ? 1 : 0,
                  (i) {
                    cancel();
                    setState(() {
                      buy = i == 1;
                      key = token();
                      method = 'Unspecified';
                    });
                  },
                ),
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
                            method == 'Unspecified' ? 'Method ⌄' : '$method ⌄',
                            style: style(13),
                          ),
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          child: valueText(
                            buy &&
                                    (supplier == null ||
                                        lines.any((i) => i.price == 0))
                                ? '—'
                                : money(total),
                            style(26, 800),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (!buy) ...[
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: ml == 0 ? null : () => checkout(true),
                            child: Text(tr('Unpaid', 'उधार', 'उधार')),
                          ),
                        ),
                        space,
                      ],
                      Expanded(
                        flex: 3,
                        child: FilledButton.icon(
                          onPressed: () => checkout(false),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            buy
                                ? tr('Purchased', 'खरीदा', 'खरेदी केली')
                                : tr('Paid', 'भुगतान', 'पैसे मिळाले'),
                          ),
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
