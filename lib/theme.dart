import 'package:material_ui/material_ui.dart';

/// Coo design tokens: warm, Airbnb-style neutrals with Coo coral as the brand colour.
abstract final class CooColors {
  static const brand = Color(0xFFFF5A4E);
  static const brandDark = Color(0xFFE8434F);
  static const brandSoft = Color(0xFFFFF1EF);
  static const sun = Color(0xFFFFC845);
  static const sunSoft = Color(0xFFFFF2CC);
  static const teal = Color(0xFF2A9E8F);
  static const tealSoft = Color(0xFFE8F7F4);
  static const lilacSoft = Color(0xFFE7E9FF);
  static const peachSoft = Color(0xFFFFE3DC);
  static const cream = Color(0xFFFFF6EE);
  static const ink = Color(0xFF222222);
  static const muted = Color(0xFF717171);
  static const line = Color(0xFFEBEBEB);
  static const soft = Color(0xFFF7F7F7);
  static const white = Color(0xFFFFFFFF);
  static const danger = Color(0xFFD93B3B);
}

const String cooFont = 'PlusJakartaSans';

/// Text styles, named by role.
abstract final class CooText {
  static const display = TextStyle(
    fontFamily: cooFont,
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: CooColors.ink,
  );
  static const title = TextStyle(
    fontFamily: cooFont,
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: CooColors.ink,
  );
  static const heading = TextStyle(
    fontFamily: cooFont,
    fontSize: 18,
    height: 1.33,
    fontWeight: FontWeight.w700,
    color: CooColors.ink,
  );
  static const body = TextStyle(
    fontFamily: cooFont,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: CooColors.ink,
  );
  static const bodyBold = TextStyle(
    fontFamily: cooFont,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: CooColors.ink,
  );
  static const small = TextStyle(
    fontFamily: cooFont,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: CooColors.ink,
  );
  static const smallBold = TextStyle(
    fontFamily: cooFont,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w700,
    color: CooColors.ink,
  );
  static const caption = TextStyle(
    fontFamily: cooFont,
    fontSize: 11.5,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: CooColors.ink,
  );
}

abstract final class CooRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
}

ThemeData buildCooTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: CooColors.brand,
    primary: CooColors.brand,
    surface: CooColors.white,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: cooFont,
    scaffoldBackgroundColor: CooColors.white,
    splashFactory: InkSparkle.splashFactory,
    dividerColor: CooColors.line,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: CooColors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: CooColors.brandSoft,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => CooText.caption.copyWith(
          color: s.contains(WidgetState.selected)
              ? CooColors.brand
              : CooColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? CooColors.brand
              : CooColors.muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: CooText.body.copyWith(color: const Color(0xFFA0A0A0)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CooRadius.sm),
        borderSide: const BorderSide(color: Color(0xFFB0B0B0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CooRadius.sm),
        borderSide: const BorderSide(color: Color(0xFFB0B0B0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CooRadius.sm),
        borderSide: const BorderSide(color: CooColors.ink, width: 2),
      ),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: CooColors.white,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: CooColors.brand,
      headerForegroundColor: CooColors.white,
    ),
  );
}
