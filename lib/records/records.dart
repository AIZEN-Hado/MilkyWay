part of '../main.dart';

/// Bills that count: no reversing entries and nothing that was undone.
const live =
    'b.original IS NULL AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=b.id)';

/// What was paid later towards bill b, leaving out undone payments.
const settled =
    'coalesce((SELECT sum(a.amount) FROM allocations a WHERE a.invoice=b.id AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=a.payment)),0)';
Future<RowData> totals(String from, String until) async => (await db.rows(
  """SELECT count(*) FILTER(WHERE kind='Sale') orders,
 coalesce(sum(total) FILTER(WHERE kind='Sale'),0) sales,
 coalesce(sum(p.amount) FILTER(WHERE kind='Sale' AND method='Cash'),0) cash,
 coalesce(sum(p.amount) FILTER(WHERE kind='Sale' AND method='Online'),0) online,
 coalesce(sum(total) FILTER(WHERE kind='Purchase'),0) purchases
 FROM bills b LEFT JOIN payments p ON p.bill=b.id WHERE day BETWEEN ? AND ? AND $live""",
  [from, until],
)).single;

/// How much of each product was sold, best seller first.
Future<List<RowData>> soldProducts(String from, String until) => db.rows(
  "SELECT k.name,k.unit,-sum(m.delta) q,sum(m.amount) total FROM movements m JOIN bills b ON b.id=m.bill JOIN milks k ON k.id=m.milk WHERE b.kind='Sale' AND b.day BETWEEN ? AND ? AND $live GROUP BY k.id ORDER BY total DESC",
  [from, until],
);

/// Sales by day, or by month when [width] is 7 characters of the date.
Future<List<RowData>> salesBy(int width, String from, String until) => db.rows(
  "SELECT substr(day,1,$width) day,sum(total) total,count(*) orders FROM bills b WHERE kind='Sale' AND day BETWEEN ? AND ? AND $live GROUP BY substr(day,1,$width) ORDER BY 1 DESC",
  [from, until],
);

typedef Bar = ({String label, String from, String until, int total});
typedef Report = ({
  RowData stats,
  List<RowData> products,
  List<Bar> chart,
  List<RowData> rows,
});

DateTime dayOf(String key) => DateTime.parse(key);
String shift(String key, int days) {
  final d = dayOf(key);
  return dateKey(DateTime(d.year, d.month, d.day + days));
}

class Records extends StatefulWidget {
  const Records({super.key});
  @override
  State<Records> createState() => _RecordsState();
}

class _RecordsState extends State<Records> {
  static const ranges = [
    'Today',
    'Yesterday',
    'This week',
    'This month',
    'Custom',
    'All time',
  ];
  int tab = 0, range = 0;
  String from = today, until = today;
  late Future<Report> data = report();
  late Future<List<RowData>> parties = accounts();
  bool get oneDay => from == until;

  Future<Report> report() async => (
    stats: await totals(from, until),
    products: await soldProducts(from, until),
    chart: await chart(),
    rows: oneDay
        ? await db.history(from: from, until: until, kind: 'Sale')
        : await salesBy(10, from, until),
  );

  /// A week of days around a short range, every day of a month, else months.
  Future<List<Bar>> chart() async {
    final days = dayOf(until).difference(dayOf(from)).inDays + 1;
    if (days <= 31) {
      var end = until, count = days;
      if (days <= 7) {
        count = 7;
        if (from.compareTo(shift(today, -6)) >= 0) end = today;
      }
      final first = shift(end, 1 - count);
      final sales = {
        for (final r in await salesBy(10, first, end)) r['day']: r['total'],
      };
      return [
        for (var i = 0; i < count; i++)
          if (shift(first, i) case final d)
            (
              label: count == 7
                  ? DateFormat('EEE').format(dayOf(d))
                  : i % 5 == 0
                  ? '${dayOf(d).day}'
                  : '',
              from: d,
              until: d,
              total: (sales[d] ?? 0) as int,
            ),
      ];
    }
    final rows = await salesBy(7, from, until);
    if (rows.isEmpty) return [];
    final sales = {for (final r in rows) r['day']: r['total']};
    final a = dayOf('${rows.last['day']}-01'),
        b = dayOf('${rows.first['day']}-01');
    final months = (b.year - a.year) * 12 + b.month - a.month + 1;
    return [
      for (var i = max(0, months - 12); i < months; i++)
        if (DateTime(a.year, a.month + i) case final m)
          (
            label: DateFormat('MMM').format(m),
            from: dateKey(m),
            until: dateKey(DateTime(m.year, m.month + 1, 0)),
            total: (sales[dateKey(m).substring(0, 7)] ?? 0) as int,
          ),
    ];
  }

  Future<List<RowData>> accounts() => db.rows(
    """SELECT * FROM (SELECT p.*,coalesce(sum(b.total-coalesce(pay.amount,0)-$settled),0) balance
 FROM parties p LEFT JOIN bills b ON p.id=b.party AND b.kind IN ('Sale','Purchase','Opening due') AND $live
 LEFT JOIN payments pay ON pay.bill=b.id GROUP BY p.id) WHERE supplier=1 OR balance<>0 ORDER BY supplier DESC,balance DESC,name""",
  );

  String get span {
    if (range == 5) return local('All time');
    String day(String s) => DateFormat('d MMM yyyy').format(dayOf(s));
    return oneDay ? day(from) : '${day(from)} – ${day(until)}';
  }

  void update() {
    if (!mounted) return;
    // A setState callback must not return the future.
    setState(() {
      data = report();
      parties = accounts();
    });
  }

  void show(String a, String b) {
    from = a;
    until = b;
    range = a == b && a == today
        ? 0
        : a == b && a == shift(today, -1)
        ? 1
        : 4;
    update();
  }

  Future<void> period(int i) async {
    final d = businessDate;
    String a = today, b = today;
    if (i == 1) a = b = shift(today, -1);
    if (i == 2) a = shift(today, 1 - d.weekday);
    if (i == 3) a = dateKey(DateTime(d.year, d.month));
    if (i == 5) a = '1900-01-01';
    if (i == 4) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime(2200),
      );
      if (picked == null) return;
      return show(dateKey(picked.start), dateKey(picked.end));
    }
    from = a;
    until = b;
    range = i;
    update();
  }

  Future<void> account(RowData p) async {
    final id = p['id'] as int, supplier = p['supplier'] == 1;
    final due = p['balance'] as int;
    final bills = await db.history(party: id);
    final quantities = await db.rows(
      'SELECT k.name,k.unit,sum(abs(m.delta)) q FROM movements m JOIN bills b ON b.id=m.bill JOIN milks k ON k.id=m.milk WHERE b.party=? AND $live GROUP BY k.id',
      [id],
    );
    Future<void> post(String label, String kind, {String initial = ''}) async {
      final s = await ask(label, initial: initial);
      if (s == null) return;
      final value = positive(s, 'Enter an amount');
      await db.post(
        token(),
        kind,
        [],
        party: id,
        paid: kind == 'Settlement' ? value : 0,
        opening: kind == 'Settlement' ? 0 : value,
      );
    }

    final pay = supplier
        ? tr('Pay supplier', 'भुगतान करें', 'पैसे द्या')
        : tr('Receive payment', 'भुगतान लें', 'पैसे घ्या');
    await sheet<void>(p['name'], (_, done) {
      Widget action(
        Future<void> Function() fn,
        Widget Function(VoidCallback) b,
      ) => b(
        () => attempt(() async {
          await fn();
          done();
          update();
        }),
      );
      return [
        pair(
          supplier
              ? tr('You owe', 'देना है', 'देणे')
              : tr('Owes you', 'लेना है', 'येणे'),
          money(due),
        ),
        for (final r in quantities) pair(r['name'], amount(r['q'], r['unit'])),
        gap,
        if (due > 0)
          action(
            () => post(pay, 'Settlement', initial: decimal(due)),
            (tap) => FilledButton(onPressed: tap, child: Text(pay)),
          ),
        Wrap(
          children: [
            action(
              () => post('Add old balance', 'Opening due'),
              (tap) => TextButton(
                onPressed: tap,
                child: Text(local('Add old balance')),
              ),
            ),
            TextButton(
              onPressed: () =>
                  exportRows('${p['name']} · Due ${money(due)}', bills),
              child: const Text('Share statement'),
            ),
          ],
        ),
        for (final b in bills)
          if (b['original'] == null) entry(b, done),
      ];
    });
  }

  Widget entry(RowData b, [VoidCallback? undone]) {
    final sale = b['kind'] == 'Sale';
    final time = DateTime.fromMillisecondsSinceEpoch(b['stamp']);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => attempt(() async {
        if (!await receipt(b['id'])) return;
        undone?.call();
        update();
      }),
      title: Text(
        b['lines'] ?? (b['kind'] == 'Settlement' ? 'Payment' : 'Old balance'),
        style: style(14, 700),
      ),
      subtitle: Text(
        [
          'MW-${b['id']}',
          if (sale)
            DateFormat('h:mm a').format(time)
          else
            DateFormat('d MMM').format(dayOf(b['day'])),
          if (sale) b['person'],
          if (sale && b['method'] != 'Unspecified') local(b['method'] ?? ''),
        ].where((s) => s != '').join(' · '),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            money(b['kind'] == 'Settlement' ? b['paid'] : b['total']),
            style: style(15, 800),
          ),
          if (b['reversed'] != null)
            Text(tr('Undone', 'वापस लिया', 'पूर्ववत'))
          else if (Store.due(b) > 0)
            Text('Due ${money(Store.due(b))}', style: style(12, 700)),
        ],
      ),
    );
  }

  Widget summary(Report r) {
    final s = r.stats;
    final other = s['sales'] - s['cash'] - s['online'];
    Widget figure(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fit(label, style(12, 600, palette.onSurfaceVariant)),
          fit(value, style(16, 800)),
        ],
      ),
    );
    final sold = r.products.fold(0, (a, p) => a + (p['total'] as int));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${tr('Total sales', 'कुल बिक्री', 'एकूण विक्री')} · $span',
          style: style(13, 600, palette.onSurfaceVariant),
        ),
        fit(money(s['sales']), style(34, 800)),
        const SizedBox(height: 4),
        Row(
          spacing: 8,
          children: [
            figure(local('Cash'), money(s['cash'])),
            figure(local('Online'), money(s['online'])),
            // Older bills saved before Cash and Online existed.
            if (other > 0)
              figure(tr('Not marked', 'दर्ज नहीं', 'नोंद नाही'), money(other)),
            figure(tr('Bills', 'बिल', 'बिले'), '${s['orders']}'),
            figure(tr('Bought', 'खरीद', 'खरेदी'), money(s['purchases'])),
          ],
        ),
        const SizedBox(height: 16),
        SalesChart(r.chart, from, until, show),
        if (r.products.isNotEmpty) ...[
          const SizedBox(height: 8),
          title(tr('What sold most', 'सबसे ज़्यादा बिका', 'सर्वाधिक विक्री')),
          for (final p in r.products)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: p['name'],
                            style: style(14, 700),
                            children: [
                              TextSpan(
                                text:
                                    '  ${amount(p['q'], p['unit'])} · ${money(p['total'])}',
                                style: style(12, 600, palette.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        '${percent(p['total'], sold)}%',
                        style: style(14, 800),
                      ),
                    ],
                  ),
                  FractionallySizedBox(
                    widthFactor: max(.01, p['total'] / sold),
                    child: Container(
                      height: 8,
                      decoration: const BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        title(
          oneDay
              ? tr('Bills', 'बिल', 'बिले')
              : tr('Daily sales', 'रोज़ की बिक्री', 'रोजची विक्री'),
        ),
        if (r.rows.isEmpty)
          Text(
            tr('No sales yet', 'अभी कोई बिक्री नहीं', 'अजून विक्री नाही'),
            style: style(14, 500, palette.onSurfaceVariant),
          ),
      ],
    );
  }

  static String percent(int part, int whole) =>
      whole == 0 ? '0' : decimal((part * 1000 / whole).round(), 1);

  Widget day(RowData r) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => show(r['day'], r['day']),
    title: Text(
      DateFormat('EEE, d MMM').format(dayOf(r['day'])),
      style: style(14, 700),
    ),
    subtitle: Text('${r['orders']} ${tr('bills', 'बिल', 'बिले')}'),
    trailing: Text(money(r['total']), style: style(15, 800)),
  );

  Widget supplierList(List<RowData> rows) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    children: [
      gap,
      Text(
        tr(
          'You owe suppliers',
          'आपूर्तिकर्ताओं को देना है',
          'पुरवठादारांना देणे',
        ),
        style: style(13, 600, palette.onSurfaceVariant),
      ),
      fit(
        money(
          rows
              .where((r) => r['supplier'] == 1)
              .fold(0, (a, r) => a + (r['balance'] as int)),
        ),
        style(34, 800),
      ),
      gap,
      for (final r in rows)
        ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: () => attempt(() => account(r)),
          title: Text(r['name'], style: style(15, 700)),
          subtitle: r['supplier'] == 1 ? null : Text(local('Customer')),
          trailing: Text(money(r['balance']), style: style(16, 800)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Expanded(
              child: segments(['Sales', 'Suppliers'], tab, (v) {
                setState(() => tab = v);
              }),
            ),
            if (tab == 0)
              PopupMenuButton<int>(
                tooltip: 'Dates',
                onSelected: period,
                itemBuilder: (_) => [
                  for (final (i, label) in ranges.indexed)
                    PopupMenuItem(value: i, child: Text(local(label))),
                ],
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
                  child: Row(
                    children: [
                      Text(local(ranges[range]), style: style(14, 700)),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Export',
              icon: const Icon(Icons.ios_share),
              onPressed: () => attempt(
                () async => tab == 0
                    ? exportRows(
                        span,
                        await db.history(from: from, until: until),
                      )
                    : exportRows(local('Suppliers'), await parties),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: tab == 0
            ? loaded(
                data,
                (r) => ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: r.rows.length + 1,
                  itemBuilder: (_, i) => i == 0
                      ? summary(r)
                      : r.rows[i - 1].containsKey('orders')
                      ? day(r.rows[i - 1])
                      : entry(r.rows[i - 1]),
                ),
              )
            : loaded(parties, supplierList),
      ),
    ],
  );

  Widget loaded<T>(Future<T> future, Widget Function(T) body) => FutureBuilder(
    key: ObjectKey(future),
    future: future,
    builder: (_, s) => s.hasError
        ? const Center(child: Text('Unable to read records'))
        : s.hasData
        ? body(s.data as T)
        : const SizedBox.shrink(),
  );
}

/// One column for each day or month. Tapping a column opens it.
class SalesChart extends StatelessWidget {
  const SalesChart(this.bars, this.from, this.until, this.open, {super.key});
  final List<Bar> bars;
  final String from, until;
  final void Function(String from, String until) open;
  @override
  Widget build(BuildContext context) {
    final top = bars.fold(0, (a, b) => max(a, b.total));
    if (top == 0) return const SizedBox.shrink();
    bool chosen(Bar b) =>
        b.from.compareTo(from) >= 0 && b.until.compareTo(until) <= 0;
    // One number only: the chosen day, or the best one in a longer range.
    final marked =
        bars.where(chosen).length == 1 && bars.firstWhere(chosen).total > 0
        ? bars.firstWhere(chosen)
        : bars.reduce((a, b) => b.total > a.total ? b : a);
    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in bars)
            Expanded(
              child: Semantics(
                button: true,
                label: '${b.from}, ${money(b.total)}',
                excludeSemantics: true,
                child: Tooltip(
                  message: '${b.from}  ${money(b.total)}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => open(b.from, b.until),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 18,
                          child: b != marked
                              ? null
                              : OverflowBox(
                                  maxWidth: 90,
                                  child: Text(
                                    money(b.total),
                                    style: style(12, 800),
                                  ),
                                ),
                        ),
                        Container(
                          height: b.total == 0 ? 0 : max(2, 88 * b.total / top),
                          width: bars.length > 12 ? 6 : 24,
                          decoration: BoxDecoration(
                            color: chosen(b) ? accent : const Color(0xff8e9399),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        Container(height: 1, color: palette.outlineVariant),
                        SizedBox(
                          height: 22,
                          child: OverflowBox(
                            maxWidth: 40,
                            child: Text(
                              b.label,
                              style: style(12, 600, palette.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Returns true when the bill was reversed from the receipt.
Future<bool> receipt(int id) async {
  final b = (await db.history(id: id)).single;
  final lines = await db.rows(
    'SELECT m.label,m.delta,m.amount,k.unit FROM movements m JOIN milks k ON k.id=m.milk WHERE bill=?',
    [id],
  );
  final due = Store.due(b);
  final sold = ['Sale', 'Purchase'].contains(b['kind']);
  final content = [
    b['header'] as String,
    'MW-$id · ${b["kind"]}',
    DateFormat('d MMM yyyy · HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(b['stamp'])),
    if (b['person'] != '') b['person'] as String,
    if (b['note'] != '') b['note'] as String,
    for (final r in lines)
      '${r["label"]} · ${amount((r["delta"] as int).abs(), r["unit"])}${sold ? ' = ${money(r["amount"])}' : ''}',
    if (b['kind'] != 'Settlement') 'Total   ${money(b["total"])}',
    if (b['paid'] != 0)
      'Paid   ${money(b["paid"])}${[null, "Unspecified"].contains(b["method"]) ? "" : "   ${b["method"]}"}',
    if (b['settled'] != 0) 'Settled later   ${money(b["settled"])}',
    if (due > 0) 'Due   ${money(due)}',
    if (b['reversed'] != null) 'UNDONE',
  ];
  final undo = await sheet<bool>(
    'Receipt',
    (_, done) => [
      for (final line in content)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(line, style: style(15, 600)),
        ),
      gap,
      FilledButton.icon(
        onPressed: () => attempt(() => document('MW-$id', content)),
        icon: const Icon(Icons.ios_share),
        label: Text(local('Share PDF')),
      ),
      TextButton(
        onPressed: () =>
            attempt(() => document('MW-$id', content, printIt: true)),
        child: const Text('Print or save PDF'),
      ),
      if (['Sale', 'Purchase', 'Settlement'].contains(b['kind']) &&
          b['reversed'] == null &&
          b['settled'] == 0)
        TextButton(
          onPressed: () => done(true),
          child: Text(local('Undo'), style: style(15, 700)),
        ),
    ],
  );
  if (undo != true ||
      !await confirm(
        'Undo MW-$id?',
        b['kind'] == 'Settlement'
            ? 'The payment is cancelled and the amount is due again.'
            : 'This bill is cancelled and no longer counts in your totals.',
      )) {
    return false;
  }
  await db.undo(id);
  notice('MW-$id undone');
  return true;
}
