part of '../main.dart';

Future<void> form(
  String heading,
  List<Widget> Function(StateSetter set) fields,
  Future<void> Function() save,
) async {
  String error = '';
  bool saving = false;
  await sheet<void>(
    heading,
    (set, done) => [
      ...fields(set),
      if (error.isNotEmpty) Text(error, style: style(14, 700, palette.error)),
      gap,
      FilledButton(
        onPressed: saving
            ? null
            : () async {
                if (saving) return;
                set(() => saving = true);
                try {
                  await save();
                  done();
                } catch (e) {
                  set(() {
                    saving = false;
                    error = problem(e);
                  });
                }
              },
        child: Text(local('Save')),
      ),
    ],
  );
}

Widget options(
  String name,
  String value,
  List<String> values,
  ValueChanged<String> fn,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(name, style: style(14, 700)),
    strip([for (final v in values) chip(v, value == v, () => fn(v))]),
  ],
);
Future<void> business() async {
  final data = {...settings};
  var language = data['language'] ?? 'en', unit = currency;
  await form(
    'Your dairy',
    (set) => [
      for (final (key, name) in [
        ('shop', 'Shop name'),
        ('owner', 'Owner · optional'),
        ('phone', 'Phone · optional'),
        ('address', 'Address · optional'),
        ('hour', 'Business day starts at hour (0–23)'),
      ])
        field(
          name,
          data[key] ?? (key == 'hour' ? '0' : ''),
          (v) => data[key] = v.trim(),
          number: key == 'hour',
        ),
      options('Currency', unit, [
        'INR',
        'USD',
        'GBP',
        'EUR',
      ], (v) => set(() => unit = v)),
      options('Language', language, [
        'en',
        'hi',
        'mr',
      ], (v) => set(() => language = v)),
    ],
    () async {
      if ((data['shop'] ?? '').isEmpty) throw StateError('Enter shop name');
      if ((int.tryParse(data['hour'] ?? '0') ?? 24) < 0 ||
          (int.tryParse(data['hour'] ?? '0') ?? 24) > 23) {
        throw StateError('Enter an hour from 0 to 23');
      }
      if (unit != currency &&
          await db.number('SELECT count(*) FROM bills') > 0) {
        throw StateError('Currency is fixed after the first entry');
      }
      data['language'] = language;
      data['currency'] = unit;
      await db.transaction(() async {
        for (final e in data.entries) {
          await db.pref(e.key, e.value);
        }
      });
    },
  );
}

Future<void> product([Dbmilks? m]) async {
  String name = m?.name ?? '',
      rate = decimal(m?.rate ?? 6000),
      opening = '',
      cost = '';
  bool enabled = m?.enabled ?? true;
  final entries = <List<String>>[
    if (m == null)
      for (final q in [250, 500, 1000, 2000]) ['$q', '']
    else
      for (final p in await (db.select(
        db.packs,
      )..where((p) => p.milk.equals(m.id))).get())
        ['${p.ml}', p.price == null ? '' : decimal(p.price!)],
  ];
  await form(
    'Milk & pricing',
    (set) => [
      field('Name', name, (s) => name = s.trim()),
      field('Selling price per L', rate, (v) => rate = v, number: true),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Show on counter'),
        value: enabled,
        onChanged: (v) => set(() => enabled = v),
      ),
      const Text('Leave prices blank to calculate from the litre rate.'),
      for (final e in entries)
        Row(
          key: ObjectKey(e),
          children: [
            Expanded(
              child: field('ml', e.first, (v) => e[0] = v, number: true),
            ),
            space,
            Expanded(
              child: field('Price', e.last, (v) => e[1] = v, number: true),
            ),
            IconButton(
              onPressed: () => set(() => entries.remove(e)),
              icon: const Icon(Icons.remove_circle_outline),
            ),
          ],
        ),
      TextButton(
        onPressed: () => set(() => entries.add(['', ''])),
        child: const Text('+ Quantity'),
      ),
      if (settings['ready'] != 'yes' || m == null) ...[
        field('Add opening litres', opening, (v) => opening = v, number: true),
        field(
          'Opening cost per L · optional',
          cost,
          (v) => cost = v,
          number: true,
        ),
      ],
    ],
    () => db.transaction(() async {
      if (name.isEmpty || entries.isEmpty || parse(rate) == 0) {
        throw StateError('Check name, price and quantities');
      }
      final id =
          m?.id ??
          await db.addMilk(
            name,
            parse(rate),
            await db.number('SELECT count(*) FROM milks'),
          );
      await db.customStatement(
        'UPDATE milks SET name=?,rate=?,enabled=? WHERE id=?',
        [name, parse(rate), enabled ? 1 : 0, id],
      );
      await db.customStatement('DELETE FROM packs WHERE milk=?', [id]);
      for (final e in entries) {
        final ml = int.tryParse(e.first) ?? 0;
        if (ml < 1 || ml > 99999999) {
          throw StateError('Enter whole millilitres');
        }
        await db.customStatement('INSERT INTO packs VALUES (?,?,?)', [
          id,
          ml,
          e.last.isEmpty ? null : parse(e.last),
        ]);
      }
      if (opening.isNotEmpty && parse(opening, 3) > 0) {
        final q = parse(opening, 3);
        await db.post(token(), 'Opening stock', [
          (
            milk: id,
            ml: q,
            units: 1,
            price: cost.isEmpty ? 0 : proportional(parse(cost), q),
          ),
        ]);
      }
    }),
  );
}

Future<void> editParty(bool supplier, [Dbparties? p]) async {
  String name = p?.name ?? '', phone = p?.phone ?? '', opening = '';
  final milks = await db.select(db.milks).get();
  final rates = <int, String>{
    if (p != null)
      for (final r in await (db.select(
        db.rates,
      )..where((r) => r.party.equals(p.id))).get())
        r.milk: decimal(r.rate),
  };
  await form(
    supplier ? 'Supplier' : 'Customer',
    (set) => [
      field('Name', name, (v) => name = v.trim()),
      field('Phone · optional', phone, (v) => phone = v.trim()),
      if (supplier) ...[
        const Text('Enter a rate for each milk supplied.'),
        for (final m in milks)
          field(
            '${m.name} / L',
            rates[m.id] ?? '',
            (s) => rates[m.id] = s,
            number: true,
          ),
        if (p == null)
          field(
            'Opening payable · optional',
            '',
            (s) => opening = s,
            number: true,
          ),
      ],
    ],
    () => db.transaction(() async {
      if (name.isEmpty) throw StateError('Enter a name');
      int id;
      if (p == null) {
        await db.customStatement(
          'INSERT INTO parties(supplier,name,phone) VALUES (?,?,?)',
          [supplier ? 1 : 0, name, phone],
        );
        id = await db.number('SELECT last_insert_rowid()');
      } else {
        id = p.id;
        await db.customStatement(
          'UPDATE parties SET name=?,phone=? WHERE id=?',
          [name, phone, id],
        );
      }
      await db.customStatement('DELETE FROM rates WHERE party=?', [id]);
      for (final e in rates.entries) {
        if (e.value.isNotEmpty) {
          await db.customStatement('INSERT INTO rates VALUES(?,?,?)', [
            id,
            e.key,
            parse(e.value),
          ]);
        }
      }
      if (opening.isNotEmpty && parse(opening) > 0) {
        await db.post(
          token(),
          'Opening due',
          [],
          party: id,
          opening: parse(opening),
        );
      }
    }),
  );
}

Future<int?> findParty(List<RowData> people) {
  String search = '';
  return sheet<int>(
    'Select supplier',
    (set, done) => [
      field('Search', '', (s) => set(() => search = s.toLowerCase())),
      for (final p in people)
        if ('${p['name']} ${p['phone']}'.toLowerCase().contains(search))
          ListTile(
            title: Text(p['name']),
            subtitle: Text(p['phone']),
            onTap: () => done(p['id']),
          ),
    ],
  );
}

Future<(int?, int)?> customer(int total) async {
  final people = await db.rows(
    "SELECT p.*,max(b.id) recent FROM parties p LEFT JOIN bills b ON b.party=p.id WHERE p.supplier=0 GROUP BY p.id ORDER BY recent DESC,p.id DESC",
  );
  String search = '', paid = '', error = '';
  bool saving = false;
  return sheet<(int?, int)>('Unpaid · ${money(total)}', (set, done) {
    Future<void> select(int? id, {bool create = false}) async {
      if (saving) return;
      saving = true;
      try {
        final amount = paid.isEmpty ? 0 : parse(paid);
        if (amount >= total) throw StateError('Enter less than the total');
        if (create) {
          await db.customStatement(
            "INSERT INTO parties(supplier,name,phone) VALUES(0,?,'')",
            [search.trim()],
          );
          id = await db.number(
            "SELECT id FROM parties WHERE supplier=0 AND name=? AND phone=''",
            [search.trim()],
          );
        }
        done((id, amount));
      } catch (e) {
        set(() => error = problem(e));
      } finally {
        saving = false;
      }
    }

    return [
      field('Amount received · optional', '', (s) => paid = s, number: true),
      field('Search or enter new name', '', (s) => set(() => search = s)),
      if (error.isNotEmpty) Text(error, style: style(14, 700, palette.error)),
      if (search.trim().isNotEmpty)
        ListTile(
          leading: const Icon(Icons.person_add_alt),
          title: Text('Add $search'),
          onTap: () => select(null, create: true),
        ),
      for (final p
          in people
              .where(
                (p) => '${p['name']} ${p['phone']}'.toLowerCase().contains(
                  search.toLowerCase(),
                ),
              )
              .take(20))
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(p['name']),
          trailing: Text(p['phone']),
          onTap: () => select(p['id']),
        ),
      ListTile(
        title: const Text('Anonymous'),
        subtitle: Text(
          'No account to settle later. Recovery may be difficult.',
          style: style(14, 700, palette.error),
        ),
        onTap: () => select(null),
      ),
    ];
  });
}

Future<void> inventory() async {
  final all = await db.select(db.milks).get();
  var m = all.first, kind = 'Wastage', qty = '', note = '';
  await form(
    'Manage stock',
    (set) => [
      strip([
        for (final item in all)
          chip(item.name, item == m, () => set(() => m = item)),
      ]),
      pair('Available', liters(m.stock)),
      options('Movement', kind, [
        'Wastage',
        'Reconcile',
        'Customer return',
        'Supplier return',
        'Add',
        'Remove',
      ], (v) => set(() => kind = v)),
      field(
        kind == 'Reconcile' ? 'Physical stock · L' : 'Litres',
        '',
        (v) => qty = v,
        number: true,
      ),
      field('Reason', '', (s) => note = s),
      const Text(
        'Returns affect stock only. Added stock without cost makes gross profit unavailable until depleted.',
      ),
    ],
    () => db.transaction(() async {
      final current = await db.milk(m.id);
      final delta = kind == 'Reconcile'
          ? parse(qty, 3) - current.stock
          : parse(qty, 3) * (kind == 'Remove' ? -1 : 1);
      if (delta == 0 || note.trim().isEmpty) {
        throw StateError('Enter a change and a reason');
      }
      await db.post(
        token(),
        ['Add', 'Remove', 'Reconcile'].contains(kind) ? 'Adjustment' : kind,
        [(milk: m.id, ml: delta.abs(), units: 1, price: 0)],
        note: '${delta < 0 ? "-" : "+"} $kind · $note',
      );
    }),
  );
}

class Catalogue extends StatelessWidget {
  const Catalogue(this.refresh, {super.key});
  final Future<void> Function() refresh;
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: Future.wait([
      db.select(db.milks).get(),
      db.select(db.parties).get(),
    ]),
    builder: (c, s) {
      if (!s.hasData) return const SizedBox.shrink();
      final ms = s.data![0].cast<Dbmilks>()
        ..sort((a, b) => a.position.compareTo(b.position));
      final ps = s.data![1].cast<Dbparties>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title('Milk & opening stock'),
          for (final (i, m) in ms.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.name),
              subtitle: Text(
                '${money(m.rate)} / L   ·   ${liters(m.stock)}${m.enabled ? "" : "   ·   Hidden"}',
              ),
              onTap: () async {
                await product(m);
                await refresh();
              },
              trailing: i == 0
                  ? const Icon(Icons.edit_outlined)
                  : IconButton(
                      tooltip: 'Move up',
                      icon: const Icon(Icons.arrow_upward),
                      onPressed: () => attempt(() async {
                        final prev = ms[i - 1];
                        await db.transaction(() async {
                          await db.customStatement(
                            'UPDATE milks SET position=? WHERE id=?',
                            [prev.position, m.id],
                          );
                          await db.customStatement(
                            'UPDATE milks SET position=? WHERE id=?',
                            [m.position, prev.id],
                          );
                        });
                        await refresh();
                      }),
                    ),
            ),
          TextButton(
            onPressed: () async {
              await product();
              await refresh();
            },
            child: const Text('+ Add milk'),
          ),
          title('Suppliers'),
          for (final p in ps.where((p) => p.supplier))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(p.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await editParty(true, p);
                await refresh();
              },
            ),
          TextButton(
            onPressed: () async {
              await editParty(true);
              await refresh();
            },
            child: const Text('+ Add supplier'),
          ),
        ],
      );
    },
  );
}

class Setup extends StatelessWidget {
  const Setup(this.refresh, this.switchMode, {super.key});
  final Future<void> Function() refresh, switchMode;
  @override
  Widget build(BuildContext context) {
    final first = settings['shop'] == null;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Row(
              children: [
                logo(40),
                space,
                Text('Milky Way', style: style(24, 800, palette.primary)),
              ],
            ),
            if (first) ...[
              const SizedBox(height: 40),
              Container(
                clipBehavior: Clip.antiAlias,
                height: 210,
                decoration: BoxDecoration(
                  color: pine,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: CustomPaint(painter: Pasture()),
              ),
              const SizedBox(height: 28),
              Text('Your dairy,\nin one place.', style: style(38, 800)),
              gap,
              Text(
                'Sell by the measure, track every litre and keep a clear account. Even offline.',
                style: style(16, 500, palette.onSurfaceVariant),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () async {
                  await business();
                  await refresh();
                },
                child: const Text('Set up my shop'),
              ),
              gap,
              OutlinedButton(
                onPressed: () => attempt(switchMode),
                child: const Text('Try a demo shop'),
              ),
              gap,
              const Text(
                'Demo records stay separate from your shop.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => attempt(() async {
                  await restore();
                  await refresh();
                }),
                child: Text(local('Restore backup')),
              ),
            ] else ...[
              title(settings['shop']!),
              const Text(
                'Tap each milk to set prices and opening litres. You can change your setup later in Settings.',
              ),
              Catalogue(refresh, key: UniqueKey()),
              gap,
              FilledButton(
                onPressed: () => attempt(() async {
                  if (await db.number(
                        'SELECT count(*) FROM milks WHERE enabled=1',
                      ) ==
                      0) {
                    throw StateError('Enable at least one milk');
                  }
                  await db.pref('ready', 'yes');
                  await refresh();
                }),
                child: const Text('Open counter'),
              ),
              TextButton(
                onPressed: () async {
                  await business();
                  await refresh();
                },
                child: const Text('Edit shop details'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Settings extends StatelessWidget {
  const Settings(this.refresh, this.switchMode, {super.key});
  final Future<void> Function() refresh, switchMode;
  Future<void> change(String k, String value) async {
    await db.pref(k, value);
    await refresh();
  }

  Widget toggle(
    String name,
    String key, {
    bool initial = false,
    String? warning,
  }) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(name),
    value: (settings[key] ?? (initial ? 'yes' : 'no')) == 'yes',
    onChanged: (v) => attempt(() async {
      if (v && warning != null && !await confirm(name, warning)) return;
      await change(key, v ? 'yes' : 'no');
    }),
  );
  Widget link(String label, Future<void> Function() fn) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => attempt(fn),
  );
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      title('Settings'),
      link(settings['shop'] ?? 'Business', () async {
        await business();
        await refresh();
      }),
      Catalogue(refresh),
      link('Manage stock', () async {
        await inventory();
        await refresh();
      }),
      title('Counter'),
      options('Default purchase payment', settings['payment'] ?? 'Unpaid', [
        'Unpaid',
        'Partial',
        'Paid',
      ], (v) => change('payment', v)),
      link(
        'Purchase steps · ${settings['steps'] ?? "1,5,10,20,50"} L',
        () async {
          final s = await ask(
            'Whole litres, separated by commas',
            initial: settings['steps'] ?? '1,5,10,20,50',
            number: false,
          );
          if (s == null) return;
          final numbers = s.split(',').map(int.parse).toSet();
          if (numbers.any((v) => v < 1 || v > 99999)) {
            throw StateError('Use positive litre steps');
          }
          await change('steps', numbers.join(','));
        },
      ),
      toggle('Haptic feedback', 'haptics', initial: true),
      toggle(
        'Allow negative stock',
        'negative',
        warning: 'Sales can exceed recorded stock. Cost and profit may become unavailable.',
      ),
      toggle(
        'Automatic checkout · experimental',
        'auto',
        warning: 'A sale will be marked paid after inactivity. Cancel the countdown for credit orders.',
      ),
      if (settings['auto'] == 'yes')
        link('Delay · ${settings['delay'] ?? 8} seconds', () async {
          final s = await ask('Seconds · 5 to 60');
          if (s != null) {
            if (!List.generate(56, (i) => i + 5).contains(int.tryParse(s))) {
              throw StateError('Use 5–60 seconds');
            }
            await change('delay', s);
          }
        }),
      title('Appearance'),
      options('Theme', settings['theme'] ?? 'system', [
        'system',
        'light',
        'dark',
      ], (s) => change('theme', s)),
      toggle('Reduce motion', 'reduce'),
      title('Data & privacy'),
      link(
        'Export all records',
        () async => exportRows('All records', await db.history()),
      ),
      if (!demo) ...[
        link(
          'Encrypted backup · ${settings['backup'] == null ? 'never saved' : 'last ${settings['backup']}'}',
          () async {
            await backup();
            await refresh();
          },
        ),
        link('Restore backup', () async {
          await restore();
          await refresh();
        }),
        link('Try demo shop', switchMode),
      ],
      const Text(
        'Your ledger stays on this device. Shared receipts, reports and backups leave the app only when you choose a destination. Your phone verifies your identity offline. Anyone who can unlock this phone can open the shop. Milky Way never receives your fingerprint or screen lock code.',
      ),
      gap,
      Center(child: logo(42)),
      gap,
    ],
  );
}
