import 'package:material_ui/material_ui.dart';

/// Coo's colours for one theme (light or dark). Names describe the role, not the shade:
/// [page] is the plain page behind the tiles, [surface] the solid sheets and dialogs,
/// [ink] is the main text, and [onBrand] is text or icons on coral and teal (always white).
class CooPalette {
  const CooPalette({
    required this.brightness,
    required this.brand,
    required this.brandDark,
    required this.brandSoft,
    required this.sun,
    required this.sunSoft,
    required this.teal,
    required this.tealSoft,
    required this.lilacSoft,
    required this.peachSoft,
    required this.pinkSoft,
    required this.cream,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.page,
    required this.surface,
    required this.warning,
    required this.danger,
    required this.fieldBorder,
    required this.hint,
    required this.chipBorder,
    required this.checkRing,
    required this.shadow,
  });

  final Brightness brightness;
  final Color brand, brandDark, brandSoft;
  final Color sun,
      sunSoft,
      teal,
      tealSoft,
      lilacSoft,
      peachSoft,
      pinkSoft,
      cream;
  final Color ink, muted, line, soft, page, surface, danger, warning;
  final Color fieldBorder, hint, chipBorder, checkRing, shadow;

  // Puffy tiles (as My Wallet and My Holiday, Dec 2026): a neutral near-white page, raised tiles and
  // Nestiy green for actions, with Coo's soft pastel panels behind Nestiy (owner, 25 Dec 2026:
  // keep the earlier colourfulness): peach, sun, teal, pink, lilac and cream.
  static const light = CooPalette(
    brightness: Brightness.light,
    brand: Color(0xFF2F8F4E),
    brandDark: Color(0xFF166534),
    brandSoft: Color(0xFFE9F6EC),
    sun: Color(0xFFD65A0F),
    sunSoft: Color(0xFFFFF2CC),
    teal: Color(0xFF2E9B57),
    tealSoft: Color(0xFFE8F7F4),
    lilacSoft: Color(0xFFE7E9FF),
    peachSoft: Color(0xFFFFE3DC),
    pinkSoft: Color(0xFFFFEFF3),
    cream: Color(0xFFFFF6EE),
    ink: Color(0xFF212121),
    muted: Color(0xFF64748B),
    line: Color(0xFFE8E8E8),
    soft: Color(0xFFF6F6F6),
    page: Color(0xFFFAFAFA),
    surface: Color(0xFFFFFFFF),
    danger: Color(0xFFE72608),
    warning: Color(0xFFD65A0F),
    fieldBorder: Color(0xFFD6D6D6),
    hint: Color(0xFF94A3B8),
    chipBorder: Color(0xFFE6E6E6),
    checkRing: Color(0xFFCFCFCF),
    shadow: Color(0x24000000),
  );

  /// My Wallet's dark page (#141A18) with the same puffy tiles in dark greens.
  static const dark = CooPalette(
    brightness: Brightness.dark,
    brand: Color(0xFF3FA862),
    brandDark: Color(0xFF86EFAC),
    brandSoft: Color(0xFF1C3324),
    sun: Color(0xFFFB923C),
    sunSoft: Color(0xFF362E1C),
    teal: Color(0xFF5EE08A),
    tealSoft: Color(0xFF1C3330),
    lilacSoft: Color(0xFF2A2B42),
    peachSoft: Color(0xFF3A2925),
    pinkSoft: Color(0xFF3A2430),
    cream: Color(0xFF2A231F),
    ink: Color(0xFFECEFEC),
    muted: Color(0xFFA7B2AA),
    line: Color(0xFF323A35),
    soft: Color(0xFF1C2420),
    page: Color(0xFF141A18),
    surface: Color(0xFF1C211E),
    danger: Color(0xFFF87171),
    warning: Color(0xFFFB923C),
    fieldBorder: Color(0xFF3D4341),
    hint: Color(0xFF7F8B83),
    chipBorder: Color(0x1AFFFFFF),
    checkRing: Color(0xFF4A524D),
    shadow: Color(0x80000000),
  );
}

/// Coo design tokens: My Wallet's Puffy tiles look, with Nestiy green as the brand colour.
/// They follow the current theme ([CooTheme]); screens rebuild when it changes.
abstract final class CooColors {
  static CooPalette get _p => CooTheme.palette;

  static Color get brand => _p.brand;
  static Color get brandDark => _p.brandDark;
  static Color get brandSoft => _p.brandSoft;
  static Color get sun => _p.sun;
  static Color get sunSoft => _p.sunSoft;
  static Color get teal => _p.teal;
  static Color get tealSoft => _p.tealSoft;
  static Color get lilacSoft => _p.lilacSoft;
  static Color get peachSoft => _p.peachSoft;
  static Color get pinkSoft => _p.pinkSoft;
  static Color get cream => _p.cream;
  static Color get ink => _p.ink;
  static Color get muted => _p.muted;
  static Color get line => _p.line;
  static Color get soft => _p.soft;

  /// Screen and card background (white in light, near-black in dark).
  static Color get white => _p.surface;
  static Color get danger => _p.danger;

  /// The plain page behind the puffy tiles (#FAFAFA light, #141A18 dark).
  static Color get page => _p.page;
  static Color get warning => _p.warning;
  static Color get fieldBorder => _p.fieldBorder;
  static Color get hint => _p.hint;
  static Color get chipBorder => _p.chipBorder;
  static Color get checkRing => _p.checkRing;
  static Color get shadow => _p.shadow;

  /// Text and icons on green: white in both themes.
  static const onBrand = Color(0xFFFFFFFF);
}

/// The current palette. Set by the app from the person's choice (Family › Appearance).
abstract final class CooTheme {
  static CooPalette palette = CooPalette.light;
  static bool get isDark => palette.brightness == Brightness.dark;
}

const String cooFont = 'PlusJakartaSans';

/// Text styles, named by role.
abstract final class CooText {
  static TextStyle _s(
    double size,
    double height,
    FontWeight w, {
    double spacing = 0,
  }) => TextStyle(
    fontFamily: cooFont,
    fontSize: size,
    height: height,
    fontWeight: w,
    letterSpacing: spacing,
    color: CooColors.ink,
  );

  static TextStyle get display => _s(30, 1.2, FontWeight.w800, spacing: -0.3);
  static TextStyle get title => _s(24, 1.25, FontWeight.w800, spacing: -0.2);
  static TextStyle get heading => _s(18, 1.33, FontWeight.w700);
  static TextStyle get body => _s(15, 1.45, FontWeight.w400);
  static TextStyle get bodyBold => _s(15, 1.45, FontWeight.w600);
  static TextStyle get small => _s(13, 1.45, FontWeight.w400);
  static TextStyle get smallBold => _s(13, 1.45, FontWeight.w700);
  static TextStyle get caption => _s(11.5, 1.35, FontWeight.w700);
}

abstract final class CooRadius {
  static const sm = 14.0;
  static const md = 22.0;
  static const lg = 26.0;
}

ThemeData buildCooTheme(CooPalette p) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.brand,
    brightness: p.brightness,
    primary: p.brand,
    onPrimary: CooColors.onBrand,
    surface: p.surface,
    onSurface: p.ink,
  );
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(CooRadius.sm),
    borderSide: BorderSide(color: c, width: w),
  );
  return ThemeData(
    brightness: p.brightness,
    colorScheme: scheme,
    fontFamily: cooFont,
    scaffoldBackgroundColor: p.page,
    canvasColor: p.surface,
    splashFactory: InkSparkle.splashFactory,
    dividerColor: p.line,
    iconTheme: IconThemeData(color: p.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: p.page,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: TextStyle(fontFamily: cooFont, color: p.surface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.brandSoft,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => CooText.caption.copyWith(
          color: s.contains(WidgetState.selected) ? p.brand : p.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? p.brand : p.muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: CooText.body.copyWith(color: p.hint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(p.fieldBorder),
      enabledBorder: border(p.fieldBorder),
      focusedBorder: border(p.ink, 2),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: p.brand,
      headerForegroundColor: CooColors.onBrand,
    ),
    timePickerTheme: TimePickerThemeData(backgroundColor: p.surface),
  );
}

/// The puffy tiles (`docs/puffy-tiles/README.md` in My Wallet): a soft raised pillow on the plain
/// page, with a gentle top-to-bottom gradient, a fine outline, a 3 px darker lip and a soft shadow.
abstract final class Puffy {
  /// [tint]: the same pillow in one of Coo's soft colours.
  static BoxDecoration tile({
    double radius = 22,
    bool shadow = true,
    Color? tint,
  }) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: tint != null
          ? [
              Color.lerp(tint, Colors.black, CooTheme.isDark ? 0.10 : 0.03)!,
              tint,
            ]
          : CooTheme.isDark
          ? const [Color(0xFF242B28), Color(0xFF1B211E)]
          : const [Color(0xFFF3F3F3), Color(0xFFFFFFFF)],
    ),
    border: PuffyRim(dark: CooTheme.isDark),
    boxShadow: shadows(shadow: shadow),
  );

  /// The lip (3 px, no blur) and the soft shadow under a tile.
  static List<BoxShadow> shadows({bool shadow = true}) => [
    BoxShadow(
      color: CooTheme.isDark
          ? const Color(0xFF070B09)
          : const Color(0xFFD6D6D6),
      offset: const Offset(0, 3),
    ),
    if (shadow)
      BoxShadow(
        color: CooTheme.isDark
            ? const Color(0x80000000)
            : const Color(0x24000000),
        offset: const Offset(0, 10),
        blurRadius: 18,
        spreadRadius: -6,
      ),
  ];

  /// A neutral square inside a tile (pictures, icons).
  static BoxDecoration inset({double radius = 16, Color? color}) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color:
            color ??
            (CooTheme.isDark
                ? const Color(0xFF1C2420)
                : const Color(0xFFF6F6F6)),
        boxShadow: [
          BoxShadow(
            color: CooTheme.isDark
                ? const Color(0x1AFFFFFF)
                : const Color(0xFFE8E8E8),
            spreadRadius: 1,
          ),
        ],
      );

  /// Pills and chips: near-white with a fine outline and a small soft shadow.
  static BoxDecoration pill() => BoxDecoration(
    borderRadius: BorderRadius.circular(99),
    color: CooTheme.isDark ? const Color(0xFF1C2320) : const Color(0xFFFCFCFC),
    border: Border.all(
      color: CooTheme.isDark
          ? const Color(0x1AFFFFFF)
          : const Color(0xFFE6E6E6),
    ),
    boxShadow: [
      BoxShadow(
        color: CooTheme.isDark
            ? const Color(0x80000000)
            : const Color(0x1F000000),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
  );

  /// The chosen pill and main buttons: glossy green, dark enough for white text.
  static const gloss = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6FD08B), Color(0xFF2F8F4E)],
  );

  static List<BoxShadow> get greenGlow => [
    BoxShadow(
      color: const Color(0xFF2F8F4E).withValues(alpha: 0.40),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
}

/// The tile's fine outline, drawn inside the edge so it takes no layout room.
class PuffyRim extends BoxBorder {
  const PuffyRim({required this.dark});
  final bool dark;

  @override
  BorderSide get top => BorderSide.none;
  @override
  BorderSide get bottom => BorderSide.none;
  @override
  bool get isUniform => true;
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;
  @override
  ShapeBorder scale(double t) => this;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final radius = borderRadius ?? BorderRadius.zero;
    canvas.drawRRect(
      radius.toRRect(rect).deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = dark ? const Color(0x1AFFFFFF) : const Color(0xFFE8E8E8),
    );
  }
}
