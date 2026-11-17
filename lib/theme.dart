import 'package:material_ui/material_ui.dart';

/// Coo's colours for one theme (light or dark). Names describe the role, not the shade:
/// [surface] is the background of screens and cards (white in light, near-black in dark),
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
    required this.cream,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.surface,
    required this.danger,
    required this.fieldBorder,
    required this.hint,
    required this.chipBorder,
    required this.checkRing,
    required this.shadow,
  });

  final Brightness brightness;
  final Color brand, brandDark, brandSoft;
  final Color sun, sunSoft, teal, tealSoft, lilacSoft, peachSoft, cream;
  final Color ink, muted, line, soft, surface, danger;
  final Color fieldBorder, hint, chipBorder, checkRing, shadow;

  static const light = CooPalette(
    brightness: Brightness.light,
    brand: Color(0xFFFF5A4E),
    brandDark: Color(0xFFE8434F),
    brandSoft: Color(0xFFFFF1EF),
    sun: Color(0xFFFFC845),
    sunSoft: Color(0xFFFFF2CC),
    teal: Color(0xFF2A9E8F),
    tealSoft: Color(0xFFE8F7F4),
    lilacSoft: Color(0xFFE7E9FF),
    peachSoft: Color(0xFFFFE3DC),
    cream: Color(0xFFFFF6EE),
    ink: Color(0xFF222222),
    muted: Color(0xFF717171),
    line: Color(0xFFEBEBEB),
    soft: Color(0xFFF7F7F7),
    surface: Color(0xFFFFFFFF),
    danger: Color(0xFFD93B3B),
    fieldBorder: Color(0xFFB0B0B0),
    hint: Color(0xFFA0A0A0),
    chipBorder: Color(0xFFDDDDDD),
    checkRing: Color(0xFFCFCFCF),
    shadow: Color(0x1F000000),
  );

  /// Warm, soft dark: the same coral and teal, lifted slightly so they read on dark,
  /// with tinted cards instead of pastels.
  static const dark = CooPalette(
    brightness: Brightness.dark,
    brand: Color(0xFFFF6A5E),
    brandDark: Color(0xFFFF8F84),
    brandSoft: Color(0xFF3A2523),
    sun: Color(0xFFFFCF5C),
    sunSoft: Color(0xFF362E1C),
    teal: Color(0xFF45C2B1),
    tealSoft: Color(0xFF1C3330),
    lilacSoft: Color(0xFF2A2B42),
    peachSoft: Color(0xFF3A2925),
    cream: Color(0xFF2A231F),
    ink: Color(0xFFF3EFEB),
    muted: Color(0xFFA9A29C),
    line: Color(0xFF3A3532),
    soft: Color(0xFF2A2522),
    surface: Color(0xFF1B1816),
    danger: Color(0xFFFF7070),
    fieldBorder: Color(0xFF5A534E),
    hint: Color(0xFF7D7570),
    chipBorder: Color(0xFF4A4440),
    checkRing: Color(0xFF5A534E),
    shadow: Color(0x66000000),
  );
}

/// Coo design tokens: warm, Airbnb-style neutrals with Coo coral as the brand colour.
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
  static Color get cream => _p.cream;
  static Color get ink => _p.ink;
  static Color get muted => _p.muted;
  static Color get line => _p.line;
  static Color get soft => _p.soft;

  /// Screen and card background (white in light, near-black in dark).
  static Color get white => _p.surface;
  static Color get danger => _p.danger;
  static Color get fieldBorder => _p.fieldBorder;
  static Color get hint => _p.hint;
  static Color get chipBorder => _p.chipBorder;
  static Color get checkRing => _p.checkRing;
  static Color get shadow => _p.shadow;

  /// Text and icons on coral or teal: white in both themes.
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
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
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
    scaffoldBackgroundColor: p.surface,
    canvasColor: p.surface,
    splashFactory: InkSparkle.splashFactory,
    dividerColor: p.line,
    iconTheme: IconThemeData(color: p.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: p.surface,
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
