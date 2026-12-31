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
  /// Taps on a litre and a kilo product, in millilitres and grams.
  static const litreTaps = [250, 500, 750, 1000],
      kiloTaps = [50, 100, 125, 250];
  List<Dbmilks> products = [];
  List<Dbrates> rates = [];
  List<RowData> suppliers = [];

  /// Quantity of each product on the current bill.
  Map<int, int> cart = {};

  /// Unsaved quantities, one counter for each supplier and product.
  Map<(int, int), int> delivery = {};
  Map<int, String> purchaseKeys = {};
  bool busy = false;
  bool get buy => widget.buy;

  /// The bill just made, shown until the next one starts.
  (int, String)? lastSale;
  String key = token(), day = today;
  Timer? clock;
  RowData summary = {};
  int generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reload();
    clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (day != today) reload();
    });
  }

  @override
  void didUpdateWidget(Counter old) {
    super.didUpdateWidget(old);
    if (old.version != widget.version || !old.active && widget.active) reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    clock?.cancel();
    super.dispose();
  }

  Future<void> reload() async {
    final seq = ++generation;
    final store = db;
    final ps = await (store.select(
      store.milks,
    )..where((m) => m.enabled.equals(true))).get();
    ps.sort((a, b) => a.position.compareTo(b.position));
    final rs = await store.select(store.rates).get();
    final people = await store.rows(
      'SELECT * FROM parties p WHERE supplier=1 AND EXISTS(SELECT 1 FROM rates r JOIN milks m ON m.id=r.milk WHERE r.party=p.id AND m.enabled=1) ORDER BY id',
    );
    final metrics = await totals(today, today);
    if (!mounted || generation != seq) return;
    setState(() {
      day = today;
      summary = metrics;
      products = ps;
      rates = rs;
      suppliers = people;
      final before = cart.length + delivery.length;
      cart.removeWhere((k, _) => !ps.any((m) => m.id == k));
      delivery.removeWhere(
        (k, _) => rate(k.$1, k.$2) == 0 || !ps.any((m) => m.id == k.$2),
      );
      if (cart.length + delivery.length < before) {
        notice('Removed a product that is no longer sold');
      }
    });
  }

  int rate(int party, int product) =>
      rates
          .where((r) => r.milk == product && r.party == party)
          .firstOrNull
          ?.rate ??
      0;

  void sell(int product, int quantity) {
    if (busy) return;
    setState(() {
      if (quantity <= 0) {
        cart.remove(product);
      } else {
        cart[product] = quantity;
      }
      lastSale = null;
      key = token();
    });
    HapticFeedback.selectionClick();
  }

  void deliver(int party, int product, int quantity) {
    if (busy) return;
    setState(() {
      purchaseKeys.remove(party);
      if (quantity <= 0) {
        delivery.remove((party, product));
      } else {
        delivery[(party, product)] = quantity;
      }
    });
    HapticFeedback.selectionClick();
  }

  Future<void> exact(Dbmilks m, ValueChanged<int> set) => attempt(() async {
    final s = await ask('${m.name} · ${m.unit}');
    if (s != null && mounted) set(parse(s, 3));
  });

  /// Posts once, however fast the button is tapped.
  Future<void> save(
    Future<int> Function() post,
    VoidCallback clear, [
    String settled = '',
  ]) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final id = await post();
      if (!mounted) return;
      setState(() {
        clear();
        lastSale = buy ? null : (id, settled);
      });
      if (buy) saved(id);
      await widget.refresh();
    } catch (e) {
      notice(problem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  List<Item> get bill => [
    for (final m in products)
      if (cart[m.id] case final q?)
        (milk: m.id, ml: q, units: 1, price: proportional(m.rate, q)),
  ];
  Future<void> checkout(String method) async {
    final lines = bill;
    if (lines.isEmpty) return;
    await save(
      () => db.post(
        key,
        'Sale',
        lines,
        paid: lines.fold(0, (a, i) => a + i.price),
        method: method,
      ),
      () {
        cart.clear();
        key = token();
      },
      '${money(lines.fold(0, (a, i) => a + i.price))} · ${local(method)}',
    );
  }

  Future<void> receive(int party) => save(
    () => db.post(purchaseKeys.putIfAbsent(party, token), 'Purchase', [
      for (final e in delivery.entries)
        if (e.key.$1 == party)
          (
            milk: e.key.$2,
            ml: e.value,
            units: 1,
            price: proportional(rate(party, e.key.$2), e.value),
          ),
    ], party: party),
    () {
      delivery.removeWhere((k, _) => k.$1 == party);
      purchaseKeys.remove(party);
    },
  );

  Future<void> undo(int id) => attempt(() async {
    await db.undo(id);
    if (mounted) setState(() => lastSale = null);
    await widget.refresh();
    notice('MW-$id undone');
  });
  Future<void> openReceipt(int id) => attempt(() async {
    if (!await receipt(id)) return;
    if (mounted) setState(() => lastSale = null);
    await widget.refresh();
  });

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
                child: const Icon(Icons.check_circle, color: Colors.white),
              ),
              space,
              Expanded(child: Text('MW-$id saved')),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () {
                  messenger.currentState?.hideCurrentSnackBar();
                  openReceipt(id);
                },
                child: Text(local('Receipt')),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () {
                  messenger.currentState?.hideCurrentSnackBar();
                  undo(id);
                },
                child: Text(local('Undo')),
              ),
            ],
          ),
        ),
      );
  }

  /// What the shop made today.
  Widget todayBar() {
    Widget figure(String label, int value, double size) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: style(12, 600, Colors.white70)),
        fit(money(value), style(size, 800, Colors.white)),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: figure(
              tr('Sales today', 'आज की बिक्री', 'आजची विक्री'),
              summary['sales'] ?? 0,
              22,
            ),
          ),
          Expanded(
            flex: 2,
            child: figure(local('Cash'), summary['cash'] ?? 0, 15),
          ),
          Expanded(
            flex: 2,
            child: figure(local('Online'), summary['online'] ?? 0, 15),
          ),
        ],
      ),
    );
  }

  Widget sellPanel() => Column(
    children: [
      todayBar(),
      for (final m in products) ...[
        SizedBox(
          height: 42,
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: m.name,
                    style: style(15, 800),
                    children: [
                      TextSpan(
                        text: '  ${money(m.rate)}/${m.unit}',
                        style: style(12, 600, palette.onSurfaceVariant),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (cart.containsKey(m.id))
                IconButton(
                  tooltip: 'Clear ${m.name}',
                  onPressed: () => sell(m.id, 0),
                  icon: const Icon(Icons.close, size: 20),
                ),
              quantity(m, cart[m.id] ?? 0, (q) => sell(m.id, q)),
            ],
          ),
        ),
        Row(
          spacing: 6,
          children: [
            for (final q in m.unit == 'kg' ? kiloTaps : litreTaps)
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    side: BorderSide(color: palette.outlineVariant),
                  ),
                  onPressed: () => sell(m.id, (cart[m.id] ?? 0) + q),
                  child: FittedBox(child: Text(amount(q, m.unit))),
                ),
              ),
          ],
        ),
      ],
      gap,
    ],
  );

  /// The running quantity. Tap it to type an exact one.
  Widget quantity(Dbmilks m, int q, ValueChanged<int> set) => Semantics(
    button: true,
    label: 'Type ${m.name}',
    child: InkWell(
      onTap: () => exact(m, set),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 78,
        height: 42,
        alignment: Alignment.center,
        child: FittedBox(
          child: Text(
            amount(q, m.unit),
            style: style(17, 800, q == 0 ? palette.onSurfaceVariant : accent),
          ),
        ),
      ),
    ),
  );

  Widget supplierCard(RowData p) {
    final id = p['id'] as int;
    final own = products.where((m) => rate(id, m.id) > 0);
    final total = own.fold(
      0,
      (a, m) => a + proportional(rate(id, m.id), delivery[(id, m.id)] ?? 0),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 4, 8, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: total > 0 ? accent : palette.outlineVariant),
      ),
      child: Column(
        children: [
          // Same height with or without Save, so counters never move.
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    p['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style(17, 800),
                  ),
                ),
                if (total > 0) ...[
                  Text(money(total), style: style(16, 800)),
                  space,
                  FilledButton(
                    onPressed: () => receive(id),
                    child: Text(local('Save')),
                  ),
                ],
              ],
            ),
          ),
          for (final m in own)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: fit(m.name, style(15, 700))),
                  RepeatButton(
                    false,
                    m.name,
                    () => deliver(id, m.id, (delivery[(id, m.id)] ?? 0) - 1000),
                  ),
                  quantity(
                    m,
                    delivery[(id, m.id)] ?? 0,
                    (q) => deliver(id, m.id, q),
                  ),
                  RepeatButton(
                    true,
                    m.name,
                    () => deliver(id, m.id, (delivery[(id, m.id)] ?? 0) + 1000),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget supplierPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final p in suppliers)
        KeyedSubtree(key: ValueKey(p['id']), child: supplierCard(p)),
      TextButton.icon(
        onPressed: () async {
          await editSupplier();
          await widget.refresh();
        },
        icon: const Icon(Icons.add),
        label: Text(local('Add supplier')),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final total = bill.fold(0, (a, i) => a + i.price);
    return AbsorbPointer(
      absorbing: busy,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: settings['shop'] ?? 'Milky Way',
                      style: style(17, 800),
                      children: [
                        TextSpan(
                          text:
                              '   ${DateFormat('EEE, d MMM').format(businessDate)}',
                          style: style(12, 600, palette.onSurfaceVariant),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: local('Settings'),
                  onPressed: widget.openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: PageStorageKey(buy),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [buy ? supplierPanel() : sellPanel()],
            ),
          ),
          if (!buy)
            Container(
              height: 64,
              padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.outlineVariant)),
              ),
              child: Row(
                children: [
                  if (lastSale case (final id, final text)) ...[
                    const Icon(Icons.check_circle, color: accent, size: 20),
                    const SizedBox(width: 6),
                    Expanded(child: fit(text, style(15, 800))),
                    TextButton(
                      onPressed: () => openReceipt(id),
                      child: Text(local('Receipt')),
                    ),
                    TextButton(
                      onPressed: () => undo(id),
                      child: Text(local('Undo')),
                    ),
                  ] else ...[
                    Expanded(child: fit(money(total), style(24, 800))),
                    for (final method in ['Cash', 'Online']) ...[
                      const SizedBox(width: 8),
                      FilledButton(
                        style: method == 'Online'
                            ? FilledButton.styleFrom(backgroundColor: accent)
                            : null,
                        onPressed: total == 0 ? null : () => checkout(method),
                        child: Text(local(method)),
                      ),
                    ],
                  ],
                ],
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
          width: 46,
          height: 42,
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border.all(color: palette.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            widget.plus ? Icons.add : Icons.remove,
            color: ink,
            size: 22,
          ),
        ),
      ),
    ),
  );
}
