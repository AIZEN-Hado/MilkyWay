part of '../main.dart';

/// Checks licence keys offline. Only the public half ships in the app; the
/// private half comes from the owner's sentence and is never stored.
/// Empty in local and unsigned builds, which then run without a licence.
String licensePublicKey = const String.fromEnvironment('LICENSE_PUBLIC_KEY');

/// Last day a licence works, or null for a lifetime.
typedef Grant = ({String? until});

/// Kept outside the shop database, so a backup or the demo never carries it.
Future<File> Function() licenseFile = () async =>
    File('${(await getApplicationDocumentsDirectory()).path}/license.json');
String phoneCode = '';
Grant? grant;
List<RowData> issued = [];
bool get licensed => licensePublicKey.isEmpty || grant != null;
int? get daysLeft => grant?.until == null
    ? null
    : dayOf(grant!.until!).difference(dayOf(today)).inDays;
bool get expired => licensePublicKey.isNotEmpty && (daysLeft ?? 0) < 0;
String _savedKey = '';

const _letters = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
String encode32(List<int> bytes) {
  final out = StringBuffer();
  var bits = 0, value = 0;
  for (final b in bytes) {
    value = (value << 8 | b) & 0xffff;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(_letters[value >> bits & 31]);
    }
  }
  if (bits > 0) out.write(_letters[value << (5 - bits) & 31]);
  return '$out';
}

/// Forgives spaces, dashes, small letters and look-alikes.
List<int> decode32(String text) {
  final out = <int>[];
  var bits = 0, value = 0;
  for (final c
      in text
          .toUpperCase()
          .replaceAll('O', '0')
          .replaceAll(RegExp('[IL]'), '1')
          .split('')) {
    final n = _letters.indexOf(c);
    if (n < 0) continue;
    value = (value << 5 | n) & 0xffff;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      out.add(value >> bits & 255);
    }
  }
  return out;
}

String groups(String s, int size) => [
  for (var i = 0; i < s.length; i += size)
    s.substring(i, min(i + size, s.length)),
].join('-');

final _epoch = DateTime.utc(2020);
int _dayNumber(String? day) => day == null
    ? 0
    : DateTime.parse('${day}T00:00:00Z').difference(_epoch).inDays;

/// Version, phone code and last day, then a signature over them.
Future<String> makeKey(List<int> secret, String phone, String? until) async {
  final code = decode32(phone);
  if (code.length != 5) throw StateError('Check the phone code');
  final n = _dayNumber(until);
  final body = [1, ...code, n >> 8, n & 255];
  final pair = await Ed25519().newKeyPairFromSeed(secret);
  final signature = await Ed25519().sign(body, keyPair: pair);
  return groups(encode32([...body, ...signature.bytes]), 5);
}

Future<Grant> readKey(String text) async {
  final bytes = decode32(text);
  if (bytes.length != 72 || bytes.first != 1) {
    throw StateError('This key is incomplete. Copy all of it and try again.');
  }
  final ok = await Ed25519().verify(
    bytes.sublist(0, 8),
    signature: Signature(
      bytes.sublist(8),
      publicKey: SimplePublicKey(
        _unhex(licensePublicKey),
        type: KeyPairType.ed25519,
      ),
    ),
  );
  if (!ok) throw StateError('This key is not valid');
  if (encode32(bytes.sublist(1, 6)) != phoneCode) {
    throw StateError('This key was made for another phone');
  }
  final n = bytes[6] << 8 | bytes[7];
  return (until: n == 0 ? null : dateKey(_epoch.add(Duration(days: n))));
}

List<int> _unhex(String s) => [
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
];

/// The private key, or null when the sentence is not the owner's.
Future<List<int>?> ownerSecret(String sentence) async {
  final secret = await Isolate.run(() async {
    final key =
        await Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: 600000,
          bits: 256,
        ).deriveKeyFromPassword(
          password: sentence.trim(),
          nonce: utf8.encode('milkyway-license-v1'),
        );
    return key.extractBytes();
  });
  final pair = await Ed25519().newKeyPairFromSeed(secret);
  final public = (await pair.extractPublicKey()).bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return public == licensePublicKey ? secret : null;
}

Future<void> loadLicense() async {
  if (licensePublicKey.isEmpty) return;
  final file = await licenseFile();
  final data = await file.exists()
      ? jsonDecode(await file.readAsString()) as RowData
      : <String, dynamic>{};
  phoneCode = data['phone'] ?? '';
  _savedKey = data['key'] ?? '';
  issued = [for (final r in data['issued'] ?? []) r as RowData];
  grant = null;
  if (phoneCode.isEmpty) {
    phoneCode = encode32(List.generate(5, (_) => Random.secure().nextInt(256)));
    await _storeLicense();
  } else if (_savedKey.isNotEmpty) {
    try {
      grant = await readKey(_savedKey);
    } on StateError {
      // A key that no longer verifies is asked for again.
    }
  }
}

Future<void> _storeLicense() async {
  final file = await licenseFile();
  // Replace in one step: a half-written file would lock the shop.
  final next = File('${file.path}.new');
  await next.writeAsString(
    jsonEncode({'phone': phoneCode, 'key': _savedKey, 'issued': issued}),
    flush: true,
  );
  await next.rename(file.path);
}

Future<void> activate(String key) async {
  final next = await readKey(key);
  if (next.until != null && next.until!.compareTo(today) < 0) {
    throw StateError('This key ended on ${niceDay(next.until!)}');
  }
  _savedKey = key;
  await _storeLicense();
  grant = next;
}

String niceDay(String day) => DateFormat('d MMM yyyy').format(dayOf(day));
String get licenseLabel => grant?.until == null
    ? tr('Lifetime', 'आजीवन', 'आजीवन')
    : '${tr('until', 'तक', 'पर्यंत')} ${niceDay(grant!.until!)}';

/// Asks for a key: before the first use, after it ends, or to renew early.
class LicensePage extends StatefulWidget {
  const LicensePage(this.done, {super.key});
  final Future<void> Function() done;
  @override
  State<LicensePage> createState() => _LicensePageState();
}

class _LicensePageState extends State<LicensePage> {
  final key = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    key.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() => busy = true);
    await attempt(() async {
      await activate(key.text);
      notice(
        tr('Milky Way is active', 'Milky Way चालू है', 'Milky Way चालू आहे'),
      );
      await widget.done();
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Align(alignment: Alignment.centerLeft, child: logo(44)),
          const SizedBox(height: 20),
          Text(
            expired
                ? '${tr('Licence ended on', 'लाइसेंस समाप्त', 'परवाना संपला')} ${niceDay(grant!.until!)}'
                : tr(
                    'Enter your licence key',
                    'लाइसेंस की डालें',
                    'परवाना की टाका',
                  ),
            style: style(26, 800),
          ),
          gap,
          Text(
            tr(
              'Send this phone code to your provider. They will send back a key.',
              'यह फ़ोन कोड अपने प्रदाता को भेजें। वे आपको की भेजेंगे।',
              'हा फोन कोड तुमच्या पुरवठादाराला पाठवा. ते तुम्हाला की पाठवतील.',
            ),
          ),
          gap,
          Container(
            padding: const EdgeInsets.only(left: 14, right: 4),
            decoration: BoxDecoration(
              border: Border.all(color: palette.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Phone code', 'फ़ोन कोड', 'फोन कोड'),
                        style: style(12, 600, palette.onSurfaceVariant),
                      ),
                      Text(groups(phoneCode, 4), style: style(22, 800)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Share phone code',
                  onPressed: () => attempt(
                    () => shareText(
                      'Milky Way phone code: ${groups(phoneCode, 4)}',
                    ),
                  ),
                  icon: const Icon(Icons.share_outlined),
                ),
                const SizedBox(height: 62),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: key,
            minLines: 2,
            maxLines: 5,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              hintText: tr(
                'Paste key here',
                'की यहाँ पेस्ट करें',
                'की येथे पेस्ट करा',
              ),
              suffixIcon: IconButton(
                tooltip: 'Paste',
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text case final s? when mounted) key.text = s;
                },
                icon: const Icon(Icons.content_paste),
              ),
            ),
          ),
          gap,
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(tr('Activate', 'चालू करें', 'चालू करा')),
          ),
          if (expired) ...[
            gap,
            Text(
              tr(
                'Your data is safe. You can still open Records and save a backup.',
                'आपका डेटा सुरक्षित है। रिकॉर्ड और बैकअप अब भी चलेंगे।',
                'तुमचा डेटा सुरक्षित आहे. नोंदी आणि बॅकअप अजूनही चालतील.',
              ),
            ),
            if (!demo)
              TextButton(
                onPressed: () => attempt(backup),
                child: Text(tr('Save backup', 'बैकअप लें', 'बॅकअप घ्या')),
              ),
          ],
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => attempt(() => openAdmin(widget.done)),
            child: Text(
              'Admin',
              style: style(13, 600, palette.onSurfaceVariant),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> shareText(String text) => SharePlus.instance.share(
  ShareParams(
    text: text,
    sharePositionOrigin: const Rect.fromLTWH(10, 10, 1, 1),
  ),
);

Future<void> openAdmin(Future<void> Function() refresh) async {
  final sentence = await ask('Admin password', number: false, secret: true);
  if (sentence == null || sentence.trim().isEmpty) return;
  notice('Checking…');
  final secret = await ownerSecret(sentence);
  messenger.currentState?.clearSnackBars();
  if (secret == null) throw StateError('Wrong admin password');
  await root.currentState!.push(
    MaterialPageRoute<void>(builder: (_) => AdminPage(secret)),
  );
  await refresh();
}

/// Where the owner makes and renews keys for clients. Works offline.
class AdminPage extends StatefulWidget {
  const AdminPage(this.secret, {super.key});
  final List<int> secret;
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final name = TextEditingController(), phone = TextEditingController();
  static const plans = ['1 month', '1 year', 'Lifetime'];
  int plan = 1;
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> create() async {
    final client = name.text.trim(), code = encode32(decode32(phone.text));
    if (client.isEmpty) throw StateError('Enter the client name');
    if (code.length != 8 || decode32(phone.text).length != 5) {
      throw StateError('The phone code has 8 letters and numbers');
    }
    // Renewing early adds to the time already paid for.
    final old = issued.where((r) => r['phone'] == code).firstOrNull;
    final left = old?['until'] as String?;
    final start = dayOf(
      left != null && left.compareTo(today) > 0 ? left : today,
    );
    final until = switch (plan) {
      0 => dateKey(DateTime(start.year, start.month + 1, start.day)),
      1 => dateKey(DateTime(start.year + 1, start.month, start.day)),
      _ => null,
    };
    final entry = <String, dynamic>{
      'name': client,
      'phone': code,
      'until': until,
      'made': today,
      'key': await makeKey(widget.secret, code, until),
    };
    issued = [entry, ...issued.where((r) => r['phone'] != code)];
    await _storeLicense();
    if (!mounted) return;
    setState(() {
      name.clear();
      phone.clear();
    });
    await show(entry);
  }

  String ends(RowData r) =>
      r['until'] == null ? 'Lifetime' : 'until ${niceDay(r['until'])}';

  Future<void> show(RowData r) => sheet<void>(
    r['name'],
    (_, done) => [
      Text('${groups(r['phone'], 4)} · ${ends(r)}'),
      gap,
      SelectableText(r['key'], style: style(14, 600)),
      gap,
      FilledButton.icon(
        onPressed: () => attempt(
          () => shareText('Your Milky Way licence key:\n\n${r['key']}'),
        ),
        icon: const Icon(Icons.share_outlined),
        label: const Text('Send to client'),
      ),
      gap,
      OutlinedButton(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: r['key']));
          done();
          notice('Key copied');
        },
        child: const Text('Copy key'),
      ),
      TextButton(
        onPressed: () {
          done();
          setState(() {
            name.text = r['name'];
            phone.text = groups(r['phone'], 4);
          });
        },
        child: const Text('Renew or change plan'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Admin', style: style(18, 800)),
      backgroundColor: Colors.white,
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Client name',
            ),
          ),
          gap,
          TextField(
            controller: phone,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Phone code',
            ),
          ),
          gap,
          segments(plans, plan, (i) => setState(() => plan = i)),
          gap,
          FilledButton(
            onPressed: () => attempt(create),
            child: const Text('Create key'),
          ),
          if (grant?.until != null || grant == null)
            TextButton(
              onPressed: () => attempt(() async {
                await activate(await makeKey(widget.secret, phoneCode, null));
                setState(() {});
                notice('This phone is active for life');
              }),
              child: const Text('Unlock this phone'),
            ),
          if (issued.isNotEmpty) title('Clients'),
          for (final r in issued)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r['name'], style: style(15, 700)),
              subtitle: Text(groups(r['phone'], 4)),
              trailing: Text(
                r['until'] != null && r['until'].compareTo(today) < 0
                    ? 'Ended ${niceDay(r['until'])}'
                    : ends(r),
                style: style(13, 700),
              ),
              onTap: () => attempt(() => show(r)),
            ),
        ],
      ),
    ),
  );
}
