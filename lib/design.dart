part of 'main.dart';

const pine = Color(0xff163d32),
    mint = Color(0xffddf1e5),
    canvas = Color(0xfff8f9f5);
ThemeData theme(bool dark) {
  final colors =
      ColorScheme.fromSeed(
        seedColor: pine,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: dark ? mint : pine,
        onPrimary: dark ? pine : Colors.white,
        surface: dark ? const Color(0xff192a24) : Colors.white,
        onSurface: dark ? canvas : const Color(0xff17211d),
        onSurfaceVariant: dark
            ? const Color(0xffb4c6bd)
            : const Color(0xff586a61),
        outlineVariant: dark
            ? const Color(0xff36493f)
            : const Color(0xffe3e8e2),
      );
  final base = ThemeData(
    colorScheme: colors,
    visualDensity: VisualDensity.compact,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['Deva'],
  );
  return base.copyWith(
    scaffoldBackgroundColor: dark ? const Color(0xff101d18) : canvas,
    textTheme: base.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: dark ? pine : mint,
      elevation: 0,
      labelTextStyle: WidgetStatePropertyAll(style(12, 700)),
    ),
    listTileTheme: const ListTileThemeData(dense: true, minVerticalPadding: 2),
    dividerColor: colors.outlineVariant,
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: style(15, 800),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        textStyle: style(15, 700),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

TextStyle style(double size, [int weight = 600, Color? color]) => TextStyle(
  fontFamily: 'Manrope',
  fontFamilyFallback: const ['Deva'],
  fontSize: size,
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  fontVariations: [FontVariation('wght', weight.toDouble())],
  fontFeatures: const [FontFeature.tabularFigures()],
  letterSpacing: size > 20 ? -.7 : 0,
  color: color,
);
ColorScheme get palette => Theme.of(root.currentContext!).colorScheme;
const gap = SizedBox(height: 12), space = SizedBox(width: 10);
Widget title(String s) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Text(local(s), style: style(17, 800)),
);
Widget fit(String s, TextStyle font) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(s, style: font),
);
Widget valueText(String s, TextStyle font) => Builder(
  builder: (c) => AnimatedSwitcher(
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(c) ? 0 : 140,
    ),
    child: Text(s, key: ValueKey(s), style: font),
  ),
);
Widget pair(String a, String b) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(child: Text(local(a))),
      Flexible(child: fit(b, style(15, 800))),
    ],
  ),
);
Widget strip(List<Widget> children) => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    children: [
      for (final w in children)
        Padding(padding: const EdgeInsets.only(right: 8), child: w),
    ],
  ),
);
Widget chip(String label, bool active, VoidCallback tap) => ChoiceChip(
  showCheckmark: false,
  selected: active,
  label: Text(
    local(label),
    style: style(13, 700, active ? pine : palette.onSurface),
  ),
  backgroundColor: palette.surface,
  selectedColor: mint,
  side: BorderSide(
    color: active ? const Color(0xff98c1aa) : palette.outlineVariant,
  ),
  shape: const StadiumBorder(),
  onSelected: (_) => tap(),
);
Widget segments(List<String> labels, int index, ValueChanged<int> change) =>
    Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.outlineVariant.withValues(alpha: .75),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          for (final (i, l) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: GestureDetector(
                  onTap: () => change(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? palette.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: i == index
                          ? const [
                              BoxShadow(
                                color: Color(0x13000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: fit(
                      local(l),
                      style(
                        14,
                        800,
                        i == index ? palette.primary : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
Future<T?> sheet<T>(
  String label,
  List<Widget> Function(StateSetter update, void Function([T? result]) done)
  body,
) {
  return showModalBottomSheet<T>(
    context: root.currentContext!,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: StatefulBuilder(
          builder: (ctx, update) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                title(label),
                ...body(update, ([v]) => Navigator.pop(ctx, v)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirm(String label, String message) async =>
    await sheet<bool>(
      label,
      (_, done) => [
        Text(message),
        gap,
        FilledButton(
          onPressed: () => done(true),
          child: Text(local('Confirm')),
        ),
        TextButton(onPressed: () => done(false), child: Text(local('Cancel'))),
      ],
    ) ??
    false;
Widget field(
  String label,
  String initial,
  ValueChanged<String> change, {
  bool number = false,
  bool secret = false,
  bool focus = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7),
  child: TextFormField(
    initialValue: initial,
    autofocus: focus,
    obscureText: secret,
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: InputDecoration(labelText: local(label)),
    onChanged: change,
  ),
);
Future<String?> ask(
  String label, {
  String initial = '',
  bool number = true,
  bool secret = false,
}) async {
  var text = initial;
  return sheet<String>(
    label,
    (_, done) => [
      field(
        label,
        initial,
        (s) => text = s,
        number: number,
        secret: secret,
        focus: true,
      ),
      gap,
      FilledButton(
        onPressed: () => done(text.trim()),
        child: Text(local('Continue')),
      ),
    ],
  );
}

class Orbit extends CustomPainter {
  Orbit(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 48);
    final ink = Paint()..color = color;
    c.drawPath(
      Path()
        ..moveTo(24, 2)
        ..cubicTo(19, 11, 9, 21, 9, 29)
        ..cubicTo(9, 50, 39, 50, 39, 29)
        ..cubicTo(39, 21, 29, 11, 24, 2),
      ink,
    );
    c.translate(24, 26);
    c.rotate(-.4);
    final oval = Rect.fromCenter(center: Offset.zero, width: 47, height: 14);
    c.drawOval(
      oval,
      ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    c.clipRect(const Rect.fromLTWH(-14, 0, 28, 12));
    c.drawOval(oval, ink..color = color == pine ? canvas : pine);
  }

  @override
  bool shouldRepaint(Orbit old) => old.color != color;
}

Widget logo(double size) =>
    CustomPaint(size: Size.square(size), painter: Orbit(palette.primary));

class Pasture extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 190, size.height / 96);
    final p = Paint();
    c.drawCircle(const Offset(127, 38), 22, p..color = const Color(0xffffdf9c));
    for (final (x, y) in [
      (87.0, 19.0),
      (163.0, 29.0),
      (69.0, 33.0),
      (177.0, 11.0),
    ]) {
      c.drawLine(Offset(x - 3, y), Offset(x + 3, y), p..color = mint);
      c.drawLine(Offset(x, y - 3), Offset(x, y + 3), p);
    }
    c.drawPath(
      Path()
        ..moveTo(0, 94)
        ..quadraticBezierTo(75, 55, 190, 36)
        ..lineTo(190, 96)
        ..lineTo(0, 96),
      p..color = const Color(0xff80b599),
    );
    c.drawPath(
      Path()
        ..moveTo(0, 96)
        ..quadraticBezierTo(70, 36, 190, 86)
        ..lineTo(190, 96),
      p..color = const Color(0xff48846b),
    );
    for (final x in [77.0, 85.0, 170.0]) {
      final y = x > 100 ? 49.0 : 66.0;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, y - 10),
          width: 7,
          height: x == 85 ? 19 : 26,
        ),
        p..color = const Color(0xff275748),
      );
      c.drawRect(Rect.fromLTWH(x - 1, y - 6, 2, 9), p);
    }
    c.drawPath(
      Path()
        ..moveTo(42, 96)
        ..quadraticBezierTo(125, 61, 190, 59)
        ..lineTo(190, 96),
      p..color = const Color(0xff2b6551),
    );
    for (var i = 0; i < 5; i++) {
      c.drawPath(
        Path()
          ..moveTo(64 + i * 26.0, 96)
          ..quadraticBezierTo(126 + i * 12.0, 70, 190, 63 + i * 4.0),
        p
          ..color = const Color(0xff60987a)
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(Pasture old) => false;
}

String local(String label) {
  const words = <String, (String, String)>{
    'Settings': ('सेटिंग्स', 'सेटिंग्ज'),
    'Records': ('रिकॉर्ड', 'नोंदी'),
    'Overview': ('सारांश', 'सारांश'),
    'Sales': ('बिक्री', 'विक्री'),
    'Purchases': ('खरीद', 'खरेदी'),
    'Accounts': ('खाते', 'खाती'),
    'Today': ('आज', 'आज'),
    'Yesterday': ('कल', 'काल'),
    'This week': ('इस सप्ताह', 'हा आठवडा'),
    'This month': ('इस महीने', 'हा महिना'),
    'All time': ('अब तक', 'आतापर्यंत'),
    'Add supplier': ('आपूर्तिकर्ता जोड़ें', 'पुरवठादार जोडा'),
    'Add customer': ('ग्राहक जोड़ें', 'ग्राहक जोडा'),
    'Edit or add old balance': (
      'बदलें या पुराना बकाया जोड़ें',
      'बदला किंवा जुनी बाकी जोडा',
    ),
    'Old balance · optional': ('पुराना बकाया · वैकल्पिक', 'जुनी बाकी · ऐच्छिक'),
    'Add old balance · optional': (
      'पुराना बकाया जोड़ें · वैकल्पिक',
      'जुनी बाकी जोडा · ऐच्छिक',
    ),
    'More': ('और देखें', 'आणखी पहा'),
    'Custom': ('अवधि चुनें', 'कालावधी निवडा'),
    'Counter': ('काउंटर', 'काउंटर'),
    'Paid': ('भुगतान', 'पैसे दिले'),
    'Unpaid': ('उधार', 'उधार'),
    'Partial': ('आंशिक', 'अंशतः'),
    'Opening stock': ('शुरुआती स्टॉक', 'सुरुवातीचा साठा'),
    'Purchased': ('खरीद', 'खरेदी'),
    'Sold': ('बिक्री', 'विक्री'),
    'Wastage': ('बर्बादी', 'नासाडी'),
    'Stock now': ('मौजूदा स्टॉक', 'सध्याचा साठा'),
    'Payments received': ('प्राप्त भुगतान', 'मिळालेले पैसे'),
    'Customer dues': ('ग्राहक बकाया', 'ग्राहक येणे'),
    'Supplier payables': ('आपूर्तिकर्ता बकाया', 'पुरवठादार देणे'),
    'Cost of goods sold': ('बेचे गए दूध की लागत', 'विकलेल्या दुधाची किंमत'),
    'Est. gross profit': ('अनुमानित सकल लाभ', 'अंदाजे ढोबळ नफा'),
    'Activity': ('लेनदेन', 'व्यवहार'),
    'Manage stock': ('स्टॉक प्रबंधन', 'साठा व्यवस्थापन'),
    'Milk & opening stock': ('दूध और स्टॉक', 'दूध आणि साठा'),
    'Save': ('सहेजें', 'जतन करा'),
    'Cancel': ('रद्द करें', 'रद्द करा'),
    'Continue': ('आगे बढ़ें', 'पुढे जा'),
    'Confirm': ('पुष्टि करें', 'पुष्टी करा'),
    'Suppliers': ('आपूर्तिकर्ता', 'पुरवठादार'),
    'Appearance': ('रूप', 'स्वरूप'),
    'Data & privacy': ('डेटा और गोपनीयता', 'डेटा आणि गोपनीयता'),
    'Name': ('नाम', 'नाव'),
    'Shop name': ('दुकान का नाम', 'दुकानाचे नाव'),
    'Receipt': ('रसीद', 'पावती'),
    'Undo': ('वापस लें', 'पूर्ववत करा'),
    'Restore backup': ('बैकअप वापस लाएँ', 'बॅकअप परत आणा'),
    'Share PDF': ('PDF साझा करें', 'PDF शेअर करा'),
    'Cash': ('नकद', 'रोख'),
    'Other': ('अन्य', 'इतर'),
    'Unspecified': ('अनिर्दिष्ट', 'अनिर्दिष्ट'),
    'Method ⌄': ('माध्यम ⌄', 'पद्धत ⌄'),
    'en': ('English', 'English'),
    'hi': ('हिन्दी', 'हिन्दी'),
    'mr': ('मराठी', 'मराठी'),
  };
  final pair = words[label];
  if (pair == null) return label;
  if (['hi', 'mr', 'en'].contains(label)) return pair.$1;
  return tr(label, pair.$1, pair.$2);
}
