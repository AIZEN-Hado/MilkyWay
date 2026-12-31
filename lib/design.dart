part of 'main.dart';

/// White, black and one accent.
const ink = Color(0xff111111), accent = Color(0xff2563eb);
ThemeData theme() {
  const colors = ColorScheme.light(
    primary: ink,
    onPrimary: Colors.white,
    secondary: accent,
    onSurface: ink,
    onSurfaceVariant: Color(0xff666666),
    outline: Color(0xff8a8a8a),
    outlineVariant: Color(0xffe2e2e2),
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(
    colorScheme: colors,
    visualDensity: VisualDensity.compact,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['Deva'],
  );
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: const Color(0xffeeeeee),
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
  label: Text(local(label), style: style(13, 700, active ? Colors.white : ink)),
  backgroundColor: palette.surface,
  selectedColor: ink,
  side: BorderSide(color: active ? ink : palette.outlineVariant),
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
  String? suffix,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7),
  child: TextFormField(
    initialValue: initial,
    autofocus: focus,
    obscureText: secret,
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: InputDecoration(
      isDense: true,
      labelText: local(label),
      suffixText: suffix,
    ),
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
    c.drawOval(oval, ink..color = Colors.white);
  }

  @override
  bool shouldRepaint(Orbit old) => old.color != color;
}

Widget logo(double size) =>
    CustomPaint(size: Size.square(size), painter: Orbit(palette.primary));

String local(String label) {
  const words = <String, (String, String)>{
    'Settings': ('सेटिंग्स', 'सेटिंग्ज'),
    'Sales': ('बिक्री', 'विक्री'),
    'Suppliers': ('आपूर्तिकर्ता', 'पुरवठादार'),
    'Supplier': ('आपूर्तिकर्ता', 'पुरवठादार'),
    'Customer': ('ग्राहक', 'ग्राहक'),
    'Products': ('उत्पाद', 'उत्पादने'),
    'Product': ('उत्पाद', 'उत्पादन'),
    'Today': ('आज', 'आज'),
    'Yesterday': ('कल', 'काल'),
    'This week': ('इस सप्ताह', 'हा आठवडा'),
    'This month': ('इस महीने', 'हा महिना'),
    'All time': ('अब तक', 'आतापर्यंत'),
    'Custom': ('अवधि चुनें', 'कालावधी निवडा'),
    'Add supplier': ('आपूर्तिकर्ता जोड़ें', 'पुरवठादार जोडा'),
    'Add product': ('उत्पाद जोड़ें', 'उत्पादन जोडा'),
    'Add old balance': ('पुराना बकाया जोड़ें', 'जुनी बाकी जोडा'),
    'Supplier name': ('आपूर्तिकर्ता का नाम', 'पुरवठादाराचे नाव'),
    'Product name': ('उत्पाद का नाम', 'उत्पादनाचे नाव'),
    'Buying rate': ('खरीद दर', 'खरेदी दर'),
    'Selling price': ('बिक्री दर', 'विक्री दर'),
    'Litre': ('लीटर', 'लिटर'),
    'Kg': ('किलो', 'किलो'),
    'Data': ('डेटा', 'डेटा'),
    'Save': ('सहेजें', 'जतन करा'),
    'Cancel': ('रद्द करें', 'रद्द करा'),
    'Continue': ('आगे बढ़ें', 'पुढे जा'),
    'Confirm': ('पुष्टि करें', 'पुष्टी करा'),
    'Name': ('नाम', 'नाव'),
    'Shop name': ('दुकान का नाम', 'दुकानाचे नाव'),
    'Receipt': ('रसीद', 'पावती'),
    'Undo': ('वापस लें', 'पूर्ववत करा'),
    'Restore backup': ('बैकअप वापस लाएँ', 'बॅकअप परत आणा'),
    'Share PDF': ('PDF साझा करें', 'PDF शेअर करा'),
    'Cash': ('नकद', 'रोख'),
    'Online': ('ऑनलाइन', 'ऑनलाइन'),
    'en': ('English', 'English'),
    'hi': ('हिन्दी', 'हिन्दी'),
    'mr': ('मराठी', 'मराठी'),
  };
  final pair = words[label];
  if (pair == null) return label;
  if (['hi', 'mr', 'en'].contains(label)) return pair.$1;
  return tr(label, pair.$1, pair.$2);
}
