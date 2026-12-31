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
  var language = data['language'] ?? 'en';
  await form(
    'Your shop',
    (set) => [
      for (final (key, name) in [
        ('shop', 'Shop name'),
        ('phone', 'Phone · optional'),
        ('address', 'Address · optional'),
      ])
        field(name, data[key] ?? '', (v) => data[key] = v.trim()),
      options('Language', language, [
        'en',
        'hi',
        'mr',
      ], (v) => set(() => language = v)),
    ],
    () async {
      if ((data['shop'] ?? '').isEmpty) throw StateError('Enter shop name');
      data['language'] = language;
      await db.transaction(() async {
        for (final e in data.entries) {
          await db.pref(e.key, e.value);
        }
      });
    },
  );
}

/// One product line in a form.
class Line {
  Line([Dbmilks? m, int? rate])
    : name = m?.name ?? '',
      unit = m?.unit ?? 'L',
      price = m == null ? '' : decimal(m.rate),
      rate = rate == null ? '' : decimal(rate);
  String name, unit, price, rate;
}

int positive(String text, String problem) {
  final value = text.trim().isEmpty ? 0 : parse(text);
  if (value == 0) throw StateError(problem);
  return value;
}

/// Creates or updates a product and returns its id. Suppliers share products
/// by name, so the shop has one selling price for each.
Future<int> saveProduct(Line l, {Dbmilks? old, bool enabled = true}) async {
  if (l.name.isEmpty) throw StateError('Enter a product name');
  final price = positive(l.price, 'Enter a selling price for ${l.name}');
  final m =
      old ??
      (await db.select(db.milks).get())
          .where((m) => m.name.toLowerCase() == l.name.toLowerCase())
          .firstOrNull;
  if (m == null) {
    return db.addMilk(
      l.name,
      price,
      await db.number('SELECT max(position)+1 FROM milks'),
      l.unit,
    );
  }
  if (m.unit != l.unit &&
      await db.number('SELECT count(*) FROM movements WHERE milk=?', [m.id]) >
          0) {
    throw StateError('${m.name} already has entries in ${m.unit}');
  }
  await db.customStatement(
    'UPDATE milks SET name=?,rate=?,unit=?,enabled=? WHERE id=?',
    [old == null ? m.name : l.name, price, l.unit, enabled ? 1 : 0, m.id],
  );
  return m.id;
}

Widget unitPicker(Line l, StateSetter set) => segments(
  ['Litre', 'Kg'],
  l.unit == 'kg' ? 1 : 0,
  (i) => set(() => l.unit = i == 1 ? 'kg' : 'L'),
);

Future<void> editProduct([Dbmilks? m]) async {
  final l = Line(m);
  var enabled = m?.enabled ?? true;
  await form(
    'Product',
    (set) => [
      field('Product name', l.name, (s) => l.name = s.trim()),
      unitPicker(l, set),
      field(
        'Selling price',
        l.price,
        (s) => l.price = s,
        number: true,
        suffix: '/ ${l.unit}',
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('We sell this', 'हम यह बेचते हैं', 'आम्ही हे विकतो')),
        value: enabled,
        onChanged: (v) => set(() => enabled = v),
      ),
    ],
    () => db.transaction(() async {
      if (m == null &&
          (await db.select(db.milks).get()).any(
            (x) => x.name.toLowerCase() == l.name.toLowerCase(),
          )) {
        throw StateError('${l.name} is already in the list');
      }
      await saveProduct(l, old: m, enabled: enabled);
    }),
  );
}

/// Everything about a supplier, entered once: name, products and rates.
Future<void> editSupplier([Dbparties? p]) async {
  var name = p?.name ?? '';
  final products = await db.select(db.milks).get()
    ..sort((a, b) => a.position.compareTo(b.position));
  final old = {
    if (p != null)
      for (final r in await (db.select(
        db.rates,
      )..where((r) => r.party.equals(p.id))).get())
        r.milk: r.rate,
  };
  final lines = [
    for (final m in products)
      if (old[m.id] case final r?) Line(m, r),
  ];
  await form(
    'Supplier',
    (set) => [
      field('Supplier name', name, (v) => name = v.trim()),
      for (final l in lines)
        Container(
          key: ObjectKey(l),
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
          decoration: BoxDecoration(
            border: Border.all(color: palette.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: field(
                      'Product name',
                      l.name,
                      (s) => l.name = s.trim(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove product',
                    onPressed: () => set(() => lines.remove(l)),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              unitPicker(l, set),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: field(
                      'Buying rate',
                      l.rate,
                      (s) => l.rate = s,
                      number: true,
                      suffix: '/ ${l.unit}',
                    ),
                  ),
                  Expanded(
                    child: field(
                      'Selling price',
                      l.price,
                      (s) => l.price = s,
                      number: true,
                      suffix: '/ ${l.unit}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      gap,
      Wrap(
        spacing: 8,
        children: [
          for (final m in products.where(
            (m) =>
                m.enabled &&
                !lines.any((l) => l.name.toLowerCase() == m.name.toLowerCase()),
          ))
            ActionChip(
              label: Text('+ ${m.name}', style: style(13, 700)),
              onPressed: () => set(() => lines.add(Line(m))),
            ),
          ActionChip(
            label: Text('+ ${local('Add product')}', style: style(13, 700)),
            onPressed: () => set(() => lines.add(Line())),
          ),
        ],
      ),
    ],
    () => db.transaction(() async {
      if (name.isEmpty) throw StateError('Enter the supplier name');
      if (p == null && lines.isEmpty) throw StateError('Add a product');
      int id;
      if (p == null) {
        if ((await db.select(db.parties).get()).any(
          (x) => x.supplier && x.name.toLowerCase() == name.toLowerCase(),
        )) {
          throw StateError('$name is already in the list');
        }
        id = await db
            .into(db.parties)
            .insert(
              PartiesCompanion.insert(supplier: true, name: name, phone: ''),
            );
      } else {
        id = p.id;
        await db.customStatement('UPDATE parties SET name=? WHERE id=?', [
          name,
          id,
        ]);
      }
      await db.customStatement('DELETE FROM rates WHERE party=?', [id]);
      final used = <int>{};
      for (final l in lines) {
        final product = await saveProduct(l);
        if (!used.add(product)) throw StateError('${l.name} is listed twice');
        await db.customStatement('INSERT INTO rates VALUES(?,?,?)', [
          id,
          product,
          positive(l.rate, 'Enter a buying rate for ${l.name}'),
        ]);
      }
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
      db.select(db.rates).get(),
    ]),
    builder: (c, s) {
      if (!s.hasData) return const SizedBox.shrink();
      final ms = s.data![0].cast<Dbmilks>()
        ..sort((a, b) => a.position.compareTo(b.position));
      final ps = s.data![1].cast<Dbparties>();
      final rs = s.data![2].cast<Dbrates>();
      Widget row(String name, String sub, Future<void> Function() open) =>
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name, style: style(15, 700)),
            subtitle: sub.isEmpty ? null : Text(sub),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await open();
              await refresh();
            },
          );
      Widget add(String label, Future<void> Function() open) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () async {
            await open();
            await refresh();
          },
          icon: const Icon(Icons.add),
          label: Text(local(label)),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title('Suppliers'),
          for (final p in ps.where((p) => p.supplier))
            row(
              p.name,
              [
                for (final m in ms)
                  for (final r in rs)
                    if (r.party == p.id && r.milk == m.id)
                      '${m.name} ${money(r.rate)}/${m.unit}',
              ].join(', '),
              () => editSupplier(p),
            ),
          add('Add supplier', editSupplier),
          title('Products'),
          for (final m in ms)
            row(
              m.name,
              '${money(m.rate)}/${m.unit}${m.enabled ? '' : '  ·  Hidden'}',
              () => editProduct(m),
            ),
          add('Add product', editProduct),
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
                Text('Milky Way', style: style(24, 800)),
              ],
            ),
            if (first) ...[
              const SizedBox(height: 60),
              Text('Your dairy,\nin one place.', style: style(38, 800)),
              const SizedBox(height: 40),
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
                'Add your suppliers and check your selling prices. You only do this once.',
              ),
              Catalogue(refresh, key: UniqueKey()),
              gap,
              FilledButton(
                onPressed: () => attempt(() async {
                  if (await db.number(
                        'SELECT count(*) FROM milks WHERE enabled=1',
                      ) ==
                      0) {
                    throw StateError('Add at least one product');
                  }
                  await db.pref('ready', 'yes');
                  await refresh();
                }),
                child: const Text('Start selling'),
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
  Widget link(String label, Future<void> Function() fn) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: style(15, 700)),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => attempt(fn),
  );
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    children: [
      title('Settings'),
      link(settings['shop'] ?? 'Your shop', () async {
        await business();
        await refresh();
      }),
      if (licensePublicKey.isNotEmpty)
        link(
          '${tr('Licence', 'लाइसेंस', 'परवाना')} · $licenseLabel',
          () => root.currentState!.push(
            MaterialPageRoute<void>(
              builder: (c) => LicensePage(() async {
                if (c.mounted) Navigator.pop(c);
                await refresh();
              }),
            ),
          ),
        ),
      Catalogue(refresh),
      if (!demo) ...[
        title('Data'),
        link(
          'Backup · ${settings['backup'] == null ? 'never saved' : 'last ${settings['backup']}'}',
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
      gap,
    ],
  );
}
