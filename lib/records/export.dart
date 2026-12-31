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

final _devanagari = RegExp(r'[\u0900-\u097f]');
final _lineWidth = PdfPageFormat.a4.availableWidth;

/// The pdf package cannot shape Devanagari: vowel signs and conjuncts print in
/// the wrong place. Let Flutter shape those lines and embed them as pictures.
Future<pw.ImageProvider> shapedLine(String line) async {
  const scale = 3.0;
  final text = TextPainter(
    text: TextSpan(text: line, style: style(12, 600, Colors.black)),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: _lineWidth);
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  text.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_lineWidth * scale).ceil(),
    (text.height * scale).ceil(),
  );
  try {
    final png = await image.toByteData(format: ImageByteFormat.png);
    return pw.MemoryImage(png!.buffer.asUint8List());
  } finally {
    image.dispose();
    picture.dispose();
    text.dispose();
  }
}

Future<void> document(
  String name,
  List<String> lines, {
  bool printIt = false,
}) async {
  final doc = pw.Document();
  // The pdf package ignores variable font axes, so use a static weight.
  final font = pw.Font.ttf(await rootBundle.load('assets/manrope-600.ttf'));
  final images = {
    for (final line in lines)
      if (_devanagari.hasMatch(line)) line: await shapedLine(line),
  };
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      maxPages: 5000,
      build: (_) => [
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: images.containsKey(line)
                ? pw.Image(images[line]!, width: _lineWidth)
                : pw.Text(line, style: pw.TextStyle(font: font, fontSize: 12)),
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
                    : 'MW-${r["id"]} · ${r["day"]} · ${r["kind"]} ${r["person"]}${r["lines"] == null ? "" : " · ${r["lines"]}"} · ${money(r["total"])} · Paid ${money(r["paid"])} · ${r["reversed"] != null ? "Reversed" : "Due ${money(Store.due(r))}"}',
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
            const columns = {
              'id': 'Bill',
              'day': 'Date',
              'kind': 'Type',
              'name': 'Name',
              'person': 'Name',
              'lines': 'Items',
              'total': 'Total',
              'paid': 'Paid',
              'method': 'Method',
              'balance': 'Due',
            };
            final keys = columns.keys
                .where(
                  (k) =>
                      rows.first.containsKey(k) &&
                      !(k == 'id' && rows.first.containsKey('balance')),
                )
                .toList();
            final csv = [
              keys.map((k) => columns[k]).join(','),
              for (final r in rows)
                [
                  for (final k in keys)
                    ['total', 'paid', 'balance'].contains(k)
                        ? decimal(r[k])
                        : csvCell(r[k]),
                ].join(','),
            ].join('\r\n');
            await share(
              'milky-way.csv',
              'text/csv',
              // The byte order mark lets Excel read Hindi, Marathi and ₹.
              Uint8List.fromList(utf8.encode('\ufeff$csv')),
            );
          });
        },
        child: const Text('Share for Excel (CSV)'),
      ),
    ],
  );
}

Future<SecretKey> derive(String s, List<int> salt) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 600000,
  bits: 256,
).deriveKeyFromPassword(password: s, nonce: salt);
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
  notice('Encrypting backup…');
  final saved = await FilePicker.saveFile(
    fileName: 'MilkyWay-$today.mw',
    bytes: await encodeBackup(password),
  );
  if (saved == null) {
    notice('Backup not saved');
    return;
  }
  await db.pref('backup', today);
  notice('Backup saved. Keep the password somewhere safe.');
}

Future<void> restore() async {
  final files = await FilePicker.pickFiles();
  if (files.isEmpty) return;
  final bytes = await files.first.readAsBytes();
  final password = await ask('Backup password', secret: true, number: false);
  if (password == null) return;
  notice('Opening backup…');
  final data = await decodeBackup(bytes, password);
  if (!await confirm(
    'Replace shop data?',
    'This replaces all business records on this device with the selected backup. Make a current backup first.',
  )) {
    return;
  }
  await replaceData(data);
  notice('Restored');
}

Future<RowData> decodeBackup(Uint8List bytes, String password) async {
  // Version byte, salt, nonce and authentication tag.
  if (bytes.length <= 41 || bytes.first != 1) {
    throw StateError('This is not a Milky Way backup');
  }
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
  return jsonDecode(utf8.decode(plain)) as RowData;
}

Future<void> replaceData(RowData data) async {
  await db.transaction(() async {
    for (final table in tables.reversed) {
      await db.customStatement('DELETE FROM $table');
    }
    for (final table in tables) {
      final names = (await db.rows('PRAGMA table_info($table)'))
          .map((r) => r['name'])
          .toList();
      for (final row in data[table] as List) {
        // An older backup lacks newer columns, which then take their default.
        final known = names.where((n) => row.containsKey(n)).toList();
        await db.customStatement(
          'INSERT INTO $table (${known.map((n) => '"$n"').join(",")}) VALUES (${List.filled(known.length, "?").join(",")})',
          [for (final n in known) row[n]],
        );
      }
    }
    await db.customStatement("DELETE FROM preferences WHERE key='lock'");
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
