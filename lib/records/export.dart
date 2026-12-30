part of '../main.dart';

Future<void> share(String name, String mime, Uint8List bytes) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mime)],
      fileNameOverrides: [name],
      sharePositionOrigin: const Rect.fromLTWH(10, 10, 1, 1),
    ),
  );
}

Future<void> document(
  String name,
  List<String> lines, {
  bool printIt = false,
}) async {
  final doc = pw.Document();
  final font = pw.Font.ttf(await rootBundle.load('assets/manrope.ttf'));
  final deva = pw.Font.ttf(
    await rootBundle.load('assets/notosansdevanagari.ttf'),
  );
  doc.addPage(
    pw.MultiPage(
      maxPages: 5000,
      build: (_) => [
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Text(
              line,
              style: pw.TextStyle(
                font: font,
                fontFallback: [deva],
                fontSize: 12,
              ),
            ),
          ),
      ],
    ),
  );
  final bytes = await doc.save();
  if (printIt) {
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  } else {
    await share('$name.pdf', 'application/pdf', bytes);
  }
}

String csvCell(dynamic v) {
  var s = v?.toString() ?? '';
  if (v is String && RegExp(r'^\s*[=+@-]').hasMatch(s)) s = "'$s";
  return '"${s.replaceAll('"', '""')}"';
}

Future<void> exportRows(String heading, List<RowData> rows) async {
  if (rows.isEmpty) {
    notice('No records to export');
    return;
  }
  await sheet<void>(
    'Export',
    (_, done) => [
      FilledButton(
        onPressed: () {
          done();
          attempt(
            () => document('MilkyWay', [
              settings['shop']!,
              heading,
              for (final r in rows)
                r.containsKey('balance')
                    ? '${r["name"]} · ${money(r["balance"])}'
                    : 'MW-${r["id"]} · ${r["day"]} · ${r["kind"]} ${r["person"]} · ${liters(r["volume"] ?? 0)} · ${money(r["total"])} · Paid ${money(r["paid"])} · ${r["reversed"] != null ? "Reversed" : "Due ${money(Store.due(r))}"}',
            ]),
          );
        },
        child: const Text('Share PDF'),
      ),
      gap,
      OutlinedButton(
        onPressed: () {
          done();
          attempt(() async {
            final csv = [
              rows.first.keys.join(','),
              for (final r in rows) r.values.map(csvCell).join(','),
            ].join('\r\n');
            await share(
              'milky-way.csv',
              'text/csv',
              Uint8List.fromList(utf8.encode(csv)),
            );
          });
        },
        child: const Text('Share CSV · minor units and ml'),
      ),
    ],
  );
}

Future<SecretKey> derive(String s, List<int> salt) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 600000,
  bits: 256,
).deriveKeyFromPassword(password: s, nonce: salt);
Future<bool> verifyPin() async {
  final s = await ask('Enter PIN', secret: true);
  if (s == null) return false;
  final pin = await secure.read(key: 'pin');
  if (pin == null) return false;
  final parts = pin.split('.');
  final bytes = await (await derive(
    s,
    base64Decode(parts.first),
  )).extractBytes();
  final ok = base64Encode(bytes) == parts.last;
  if (!ok) notice('Incorrect PIN');
  return ok;
}

Future<void> setPin() async {
  if (await secure.containsKey(key: 'pin')) {
    if (!await verifyPin()) return;
    if (await confirm(
      'Remove PIN?',
      'Anyone with device access will be able to open your ledger.',
    )) {
      await secure.delete(key: 'pin');
      await db.pref('lock', 'no');
    }
    return;
  }
  final s = await ask('New PIN · 6–12 digits', secret: true);
  if (s == null) return;
  if (!RegExp(r'^\d{6,12}$').hasMatch(s) ||
      await ask('Repeat PIN', secret: true) != s) {
    throw StateError('Check PIN and try again');
  }
  final salt = AesGcm.with256bits().newNonce();
  final key = await derive(s, salt);
  await secure.write(
    key: 'pin',
    value: '${base64Encode(salt)}.${base64Encode(await key.extractBytes())}',
  );
  await db.pref('lock', 'yes');
}

const tables = [
  'preferences',
  'milks',
  'packs',
  'parties',
  'rates',
  'bills',
  'movements',
  'payments',
  'allocations',
];
Future<Uint8List> encodeBackup(String password) async {
  final data = await db.transaction(
    () async => {
      for (final table in tables)
        table: await db.rows('SELECT * FROM $table ORDER BY rowid'),
    },
  );
  final aes = AesGcm.with256bits(), salt = AesGcm.with256bits().newNonce();
  final box = await aes.encrypt(
    utf8.encode(jsonEncode(data)),
    secretKey: await derive(password, salt),
  );
  return Uint8List.fromList([1, ...salt, ...box.concatenation()]);
}

Future<void> backup() async {
  final password = await ask(
    'Backup password · 10+ characters',
    secret: true,
    number: false,
  );
  if (password == null) return;
  if (password.length < 10) throw StateError('Use at least 10 characters');
  if (await ask('Repeat password', secret: true, number: false) != password) {
    throw StateError('Passwords differ');
  }
  await FilePicker.saveFile(
    fileName: 'MilkyWay-$today.mw',
    bytes: await encodeBackup(password),
  );
}

Future<void> restore() async {
  final files = await FilePicker.pickFiles();
  if (files.isEmpty) return;
  final bytes = await files.first.readAsBytes();
  final password = await ask('Backup password', secret: true, number: false);
  if (password == null) return;
  if (bytes.first != 1) throw StateError('Unsupported backup');
  final aes = AesGcm.with256bits();
  final key = await derive(password, bytes.sublist(1, 13));
  final List<int> plain;
  try {
    plain = await aes.decrypt(
      SecretBox.fromConcatenation(
        bytes.sublist(13),
        nonceLength: 12,
        macLength: 16,
      ),
      secretKey: key,
    );
  } catch (_) {
    throw StateError('Wrong password or damaged backup');
  }
  final data = jsonDecode(utf8.decode(plain)) as RowData;
  if (!await confirm(
    'Replace shop data?',
    'This replaces all business records on this device with the selected backup. Make a current backup first.',
  )) {
    return;
  }
  await replaceData(data);
  notice('Restored');
}

Future<void> replaceData(RowData data) async {
  final lock = settings['lock'] ?? 'no';
  await db.transaction(() async {
    for (final table in tables.reversed) {
      await db.customStatement('DELETE FROM $table');
    }
    for (final table in tables) {
      final names = (await db.rows('PRAGMA table_info($table)'))
          .map((r) => r['name'])
          .toList();
      for (final row in data[table] as List) {
        await db.customStatement(
          'INSERT INTO $table VALUES (${List.filled(names.length, "?").join(",")})',
          [for (final n in names) row[n]],
        );
      }
    }
    await db.pref('lock', lock);
    if ((await db.rows('PRAGMA foreign_key_check')).isNotEmpty ||
        (await db.rows('PRAGMA integrity_check')).first.values.first != 'ok' ||
        (await db.prefs())['ready'] != 'yes' ||
        await db.number(
              'SELECT count(*) FROM milks m WHERE stock<>coalesce((SELECT sum(delta) FROM movements WHERE milk=m.id),0)',
            ) !=
            0) {
      throw StateError('Invalid backup');
    }
  });
}
