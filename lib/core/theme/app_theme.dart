import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';

/// Material theme para sa light at dark mode.
/// Fixed na kulay dito (hindi ang ZoeTheme getters) kasi parehong theme
/// ay ginagawa nang sabay ng MaterialApp.
class AppTheme {
  AppTheme._();

  static const _lavender = Color(0xFF8B7FE0);
  static const _lavenderDark = Color(0xFFA596F2);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  static const _lightBg = Color(0xFFFFF8EC);
  static const _lightInk = Color(0xFF2B2A3D);

  static const _darkBg = Color(0xFF16151F);
  static const _darkCard = Color(0xFF221F30);
  static const _darkInk = Color(0xFFF2F0FA);

  static ThemeData light() => _build(
        brightness: Brightness.light,
        bg: _lightBg,
        card: Colors.white,
        ink: _lightInk,
        primary: _lavender,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        bg: _darkBg,
        card: _darkCard,
        ink: _darkInk,
        primary: _lavenderDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color bg,
    required Color card,
    required Color ink,
    required Color primary,
  }) {
    final dark = brightness == Brightness.dark;
    final base = dark ? ThemeData.dark() : ThemeData.light();
    final tint = dark ? const Color(0xFF2E2A48) : const Color(0xFFEDEAFB);
    const solid = Color(0xFF6E5BD6);
    WidgetStateColor onOff(Color on, Color off) =>
        WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? on : off);
    const shape = RoundedRectangleBorder(borderRadius: ZoeRadius.card);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: ZoeType.font,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _lavender,
        brightness: brightness,
        primary: primary,
        onPrimary: Colors.white,
        secondary: _mint,
        error: _coral,
        surface: card,
        onSurface: ink,
      ),
      // 3c: dating nawawala ang Poppins dito (Roboto ang lumalabas sa onboarding,
      // dialog at picker) dahil ang base theme ay walang font.
      textTheme: base.textTheme.apply(fontFamily: ZoeType.font, bodyColor: ink, displayColor: ink),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      cardTheme: CardThemeData(color: card, elevation: 0, shape: shape),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.hero),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.sheet),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.card),
      ),
      // Orasan at kalendaryo ng phone, sa kulay ni Zoe.
      timePickerTheme: TimePickerThemeData(
        backgroundColor: card,
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.hero),
        dialBackgroundColor: tint,
        dialHandColor: solid,
        dialTextColor: onOff(Colors.white, ink),
        hourMinuteColor: onOff(solid, tint),
        hourMinuteTextColor: onOff(Colors.white, ink),
        hourMinuteShape: const RoundedRectangleBorder(borderRadius: ZoeRadius.small),
        dayPeriodColor: onOff(solid, Colors.transparent),
        dayPeriodTextColor: onOff(Colors.white, ink),
        dayPeriodShape: const RoundedRectangleBorder(borderRadius: ZoeRadius.small),
        dayPeriodBorderSide: BorderSide(color: tint, width: 1.5),
        entryModeIconColor: ink,
        helpTextStyle: TextStyle(fontFamily: ZoeType.font, fontSize: ZoeType.label, fontWeight: FontWeight.w600, color: ink),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.hero),
        headerBackgroundColor: tint,
        headerForegroundColor: ink,
        dayForegroundColor: onOff(Colors.white, ink),
        dayBackgroundColor: onOff(solid, Colors.transparent),
        todayForegroundColor: onOff(Colors.white, primary),
        todayBackgroundColor: onOff(solid, Colors.transparent),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? primary : solid,
          textStyle: const TextStyle(fontFamily: ZoeType.font, fontSize: ZoeType.body, fontWeight: FontWeight.w600),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}