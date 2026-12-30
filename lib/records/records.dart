part of '../main.dart';

Future<RowData> totals(String from, String until) async => (await db.rows(
  """
WITH entries AS (
 SELECT b.*,coalesce(p.amount,0) paid,(SELECT sum(delta) FROM movements WHERE bill=b.id) ml,
 coalesce((SELECT sum(amount) FROM allocations a WHERE invoice=b.id AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=a.payment)),0) settled
 FROM bills b LEFT JOIN payments p ON p.bill=b.id
 WHERE b.day BETWEEN ? AND ? AND b.original IS NULL AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=b.id)
)
SELECT coalesce(sum(ml) FILTER(WHERE kind='Purchase'),0) bought,
 coalesce(-sum(ml) FILTER(WHERE kind='Sale'),0) sold,
 coalesce(-sum(ml) FILTER(WHERE kind='Wastage'),0) waste,
 count(*) FILTER(WHERE kind='Sale') orders,
 coalesce(sum(total) FILTER(WHERE kind='Sale'),0) sales,
 coalesce(sum(total) FILTER(WHERE kind='Purchase'),0) purchases,
 coalesce(sum(total-paid-settled) FILTER(WHERE kind='Sale' OR (kind='Opening due' AND party IN (SELECT id FROM parties WHERE supplier=0))),0) dues,
 coalesce(sum(total-paid-settled) FILTER(WHERE kind='Purchase' OR (kind='Opening due' AND party IN (SELECT id FROM parties WHERE supplier=1))),0) payable,
 coalesce(sum(paid) FILTER(WHERE kind='Sale' OR (kind='Settlement' AND party IN (SELECT id FROM parties WHERE supplier=0))),0) received,
 CASE WHEN count(*) FILTER(WHERE kind='Sale' AND cost IS NULL)=0 THEN coalesce(sum(cost) FILTER(WHERE kind='Sale'),0) END cogs
 FROM entries
 """,
  [from, until],
)).single;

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
  String from = today, until = today, search = '';
  late Future<List<RowData>> data = fetch();
  Future<List<RowData>> fetch() async {
    if (tab == 0) {
      final stats = await totals(from, until);
      final opening = await db.number(
        'SELECT sum(delta) FROM movements m JOIN bills b ON m.bill=b.id WHERE b.day<? OR (b.day=? AND b.kind=?)',
        [from, from, 'Opening stock'],
      );
      final stock = await db.number('SELECT sum(stock) FROM milks');
      return [
        {...stats, 'opening': opening, 'stock': stock},
        ...await db.history(from: from, until: until, search: search),
      ];
    }
    if (tab == 1) {
      return db.rows(
        """SELECT p.*,coalesce(sum(b.total-coalesce(pay.amount,0)-coalesce((SELECT sum(amount) FROM allocations a WHERE invoice=b.id AND NOT EXISTS(SELECT 1 FROM bills r WHERE r.original=a.payment)),0)),0) balance
 FROM parties p LEFT JOIN bills b ON p.id=b.party AND b.kind IN ('Sale','Purchase','Opening due') AND b.day BETWEEN ? AND ? AND NOT EXISTS(SELECT 1 FROM bills WHERE original=b.id)
 LEFT JOIN payments pay ON pay.bill=b.id WHERE instr(lower(p.name||' '||p.phone),lower(?))>0 GROUP BY p.id ORDER BY balance DESC,p.name""",
        [from, until, search],
      );
    }
    throw StateError('Unknown tab');
  }

  String get span => range == 5 ? local('All time') : '$from – $until';

  void update() {
    if (!mounted) return;
    // A setState callback must not return the future.
    setState(() {
      data = fetch();
    });
  }

  Future<void> period(int i) async {
    final d = businessDate;
    String a = today, b = today;
    if (i == 1) a = b = dateKey(DateTime(d.year, d.month, d.day - 1));
    if (i == 2) a = dateKey(DateTime(d.year, d.month, d.day - d.weekday + 1));
    if (i == 3) a = dateKey(DateTime(d.year, d.month));
    if (i == 5) a = '1900-01-01';
    if (i == 4) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: DateTime(2200),
      );
      if (picked == null) return;
      a = dateKey(picked.start);
      b = dateKey(picked.end);
    }
    from = a;
    until = b;
    range = i;
    update();
  }

  Future<void> account(RowData p) async {
    final id = p['id'], supplier = p['supplier'] == 1;
    final bills = await db.history(party: id, from: from, until: until);
    final valid = bills.where(
      (r) => r['reversed'] == null && r['original'] == null,
    );
    final paid = valid.fold<int>(0, (s, b) => s + (b['paid'] as int));
    final value = valid
        .where((b) => ['Purchase', 'Sale'].contains(b['kind']))
        .fold<int>(0, (s, b) => s + (b['total'] as int));
    final quantities = await db.rows(
      """SELECT label,sum(abs(delta)) q FROM movements m JOIN bills b ON b.id=m.bill WHERE b.party=? AND b.day BETWEEN ? AND ? AND b.original IS NULL AND NOT EXISTS(SELECT 1 FROM bills WHERE original=b.id) GROUP BY label""",
      [id, from, until],
    );
    final due = valid.fold(0, (s, b) => s + Store.due(b));
    await sheet<void>(
      p['name'],
      (_, done) => [
        Text('${p['phone']}   $span'),
        pair(
          supplier ? 'Supplied' : 'Purchased',
          liters(quantities.fold(0, (s, r) => s + (r['q'] as int))),
        ),
        for (final r in quantities) pair(r['label'], liters(r['q'])),
        pair('Value', money(value)),
        pair('Payments in period', money(paid)),
        pair('Still due on period bills', money(due)),
        if (due > 0)
          FilledButton(
            onPressed: () async {
              final s = await ask(
                supplier ? 'Pay supplier' : 'Receive payment',
                initial: decimal(due),
              );
              if (s == null) return;
              await attempt(() async {
                await db.post(
                  token(),
                  'Settlement',
                  [],
                  party: id,
                  paid: parse(s),
                  from: from,
                  until: until,
                );
                done();
                update();
              });
            },
            child: Text(supplier ? 'Pay supplier' : 'Receive payment'),
          ),
        TextButton(
          onPressed: () =>
              exportRows('${p['name']} · $span · Due ${money(due)}', bills),
          child: const Text('Share statement'),
        ),
        for (final b in bills) entry(b, done),
      ],
    );
  }

  Widget entry(RowData b, [VoidCallback? undone]) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => attempt(() async {
      if (!await receipt(b['id'])) return;
      undone?.call();
      update();
    }),
    title: Text('MW-${b["id"]}  ·  ${b["kind"]}', style: style(14, 700)),
    subtitle: Text('${b["day"]}  ${b["person"]} ${b["labels"] ?? ""}'),
    trailing: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          b['kind'] == 'Settlement'
              ? money(b['paid'])
              : b['total'] == 0
              ? liters(b['volume'] ?? 0)
              : money(b['total']),
          style: style(15, 800),
        ),
        if (b['reversed'] != null)
          const Text('Reversed')
        else if (Store.due(b) > 0)
          Text(
            'Due ${money(Store.due(b))}',
            style: style(
              12,
              700,
              palette.brightness == Brightness.dark
                  ? Colors.amber
                  : const Color(0xff845000),
            ),
          ),
      ],
    ),
  );
  Widget figure(String label, String value) => Expanded(
    child: Container(
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fit(label, style(12, 600, palette.onSurfaceVariant)),
          fit(value, style(17, 800)),
        ],
      ),
    ),
  );
  Widget overview(RowData s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          figure(tr('Sales', 'बिक्री', 'विक्री'), money(s['sales'])),
          figure(tr('Purchases', 'खरीद', 'खरेदी'), money(s['purchases'])),
          figure(
            tr('Profit', 'लाभ', 'नफा'),
            s['cogs'] == null ? '—' : money(s['sales'] - s['cogs']),
          ),
        ],
      ),
      Row(
        children: [
          figure(tr('To collect', 'लेना है', 'येणे'), money(s['dues'])),
          figure(tr('To pay', 'देना है', 'देणे'), money(s['payable'])),
          figure(
            tr('Stock now', 'मौजूदा स्टॉक', 'सध्याचा साठा'),
            liters(s['stock']),
          ),
        ],
      ),
      ExpansionTile(
        dense: true,
        shape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 6),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 6),
        title: Text(local('More'), style: style(14, 700)),
        children: [
          pair('Opening stock', liters(s['opening'])),
          pair('Purchased', liters(s['bought'])),
          pair('Sold', '${liters(s['sold'])} · ${s["orders"]}'),
          pair('Wastage', liters(s['waste'])),
          pair('Payments received', money(s['received'])),
          pair(
            'Cost of goods sold',
            s['cogs'] == null ? 'Unknown' : money(s['cogs']),
          ),
          Text(
            s['cogs'] == null
                ? 'Profit is hidden because some milk has no known cost.'
                : 'Profit is estimated from average cost, before other expenses.',
            style: style(12, 500, palette.onSurfaceVariant),
          ),
        ],
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: title('Records')),
                PopupMenuButton<int>(
                  tooltip: 'Dates',
                  onSelected: period,
                  itemBuilder: (_) => [
                    for (final (i, label) in ranges.indexed)
                      PopupMenuItem(value: i, child: Text(local(label))),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '${range == 4 ? span : local(ranges[range])} ▾',
                      style: style(15, 700, palette.primary),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Export',
                  icon: const Icon(Icons.ios_share),
                  onPressed: () async {
                    final rows = await data;
                    await exportRows(
                      span,
                      tab == 0 ? rows.skip(1).toList() : rows,
                    );
                  },
                ),
              ],
            ),
            segments(['Overview', 'Accounts'], tab, (v) {
              // Debts outlive the day, so accounts open on everything owed.
              final enter = v == 1 && tab != 1 && range == 0;
              final leave = v != 1 && tab == 1 && range == 5;
              tab = v;
              if (enter) {
                period(5);
              } else if (leave) {
                period(0);
              } else {
                update();
              }
            }),
            gap,
            TextField(
              onChanged: (v) {
                search = v;
                update();
              },
              decoration: const InputDecoration(
                isDense: true,
                prefixIcon: Icon(Icons.search),
                hintText: 'Receipt, name or milk',
              ),
            ),
          ],
        ),
      ),
      if (tab == 1)
        strip([
          const SizedBox(width: 8),
          for (final supplier in [false, true])
            TextButton.icon(
              onPressed: () async {
                await editParty(supplier);
                update();
              },
              icon: const Icon(Icons.person_add_alt),
              label: Text(local(supplier ? 'Add supplier' : 'Add customer')),
            ),
        ]),
      Expanded(
        child: FutureBuilder(
          future: data,
          builder: (c, s) {
            if (s.hasError) {
              return const Center(child: Text('Unable to read records'));
            }
            if (s.connectionState != ConnectionState.done) {
              return const SizedBox.shrink();
            }
            final rows = s.data!;
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
              itemCount: rows.length + 1,
              itemBuilder: (c, i) {
                if (i == rows.length) {
                  return rows.isEmpty || (tab == 0 && i == 1)
                      ? const Center(child: Text('No activity in this period'))
                      : gap;
                }
                final r = rows[i];
                if (tab == 0 && i == 0) return overview(r);
                if (tab == 1) {
                  return ListTile(
                    onTap: () => account(r),
                    title: Text(r['name']),
                    subtitle: Text(
                      r['supplier'] == 1 ? 'Supplier' : 'Customer',
                    ),
                    trailing: Text(money(r['balance']), style: style(16, 800)),
                  );
                }
                return entry(r);
              },
            );
          },
        ),
      ),
    ],
  );
}

/// Returns true when the bill was reversed from the receipt.
Future<bool> receipt(int id) async {
  final b = (await db.history(id: id)).single;
  final lines = await db.rows('SELECT * FROM movements WHERE bill=?', [id]);
  final due = Store.due(b);
  final content = [
    b['header'] as String,
    'MW-$id · ${b["kind"]}',
    DateFormat('d MMM yyyy · HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(b['stamp'])),
    if (b['person'] != '') b['person'] as String,
    if (b['note'] != '') b['note'] as String,
    for (final r in lines)
      '${r["label"]} · ${pack(r["ml"])} × ${r["units"]} @ ${money(r["price"])} = ${money(r["amount"])}',
    'Quantity   ${liters((b["volume"] as int? ?? 0).abs())}',
    if (b['kind'] != 'Settlement') 'Total   ${money(b["total"])}',
    'Paid   ${money(b["paid"])}${[null, "Unspecified"].contains(b["method"]) ? "" : "   ${b["method"]}"}',
    if (b['settled'] != 0) 'Settled later   ${money(b["settled"])}',
    'Outstanding   ${money(due)}',
    if (b['reversed'] != null)
      'REVERSED'
    else if (['Sale', 'Purchase'].contains(b['kind']))
      due == 0
          ? 'Paid'
          : due == b['total']
          ? 'Unpaid'
          : 'Partially paid',
  ];
  final undo = await sheet<bool>(
    'Receipt',
    (_, done) => [
      for (final line in content)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(line, style: style(16, 600)),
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
          child: Text(local('Undo'), style: style(15, 700, palette.error)),
        ),
    ],
  );
  if (undo != true ||
      !await confirm(
        'Undo MW-$id?',
        b['kind'] == 'Settlement'
            ? 'The payment is cancelled and the amount is due again. Both entries stay in your records.'
            : 'This adds a reversing entry and restores the stock. Both entries stay in your records.',
      )) {
    return false;
  }
  await db.undo(id);
  notice('MW-$id reversed');
  return true;
}
