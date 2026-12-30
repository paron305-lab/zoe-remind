import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';

/// Soft UI (Polish 3c) — walong laki ng letra, at wala nang iba.
/// Bawal ang direktang `fontSize:` sa mga screen (test/core/ui_tokens_test.dart).
/// Sumusunod pa rin ito sa font size ng phone (accessibility).
class ZoeType {
  ZoeType._();

  static const font = 'Poppins';

  static const double display = 26; // "Hi, Aaron"
  static const double h1 = 20; // title ng screen
  static const double h2 = 17; // title ng seksiyon
  static const double title = 15; // title ng row / card
  static const double body = 14; // usapan, notes, button
  static const double label = 13; // chip, label ng field
  static const double caption = 12; // petsa, paliwanag
  static const double tag = 11; // tag, label ng nav

  // Alarm lang (Screen 14).
  static const double alarmTime = 40;
  static const double alarmTitle = 22;
}

/// Handa nang gamitin na text styles. Getters, kaya sumusunod sa dark mode.
class ZoeText {
  ZoeText._();

  static TextStyle _t(double size, FontWeight weight, Color color, [double height = 1.4]) => TextStyle(
        fontFamily: ZoeType.font,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  /// Hint sa field at lumang / tapos na item. Nababasa pa rin (4.5:1).
  static Color get hintColor => ZoeTheme.pick(const Color(0xFF737184), const Color(0xFF9B98AE));

  static TextStyle get display => _t(ZoeType.display, FontWeight.w700, HomeColors.ink, 1.2);
  static TextStyle get h1 => _t(ZoeType.h1, FontWeight.w700, HomeColors.ink, 1.25);
  static TextStyle get h2 => _t(ZoeType.h2, FontWeight.w700, HomeColors.ink, 1.3);
  static TextStyle get title => _t(ZoeType.title, FontWeight.w600, HomeColors.ink, 1.3);
  static TextStyle get body => _t(ZoeType.body, FontWeight.w400, HomeColors.ink);
  static TextStyle get bodySoft => _t(ZoeType.body, FontWeight.w400, HomeColors.inkSoft);
  static TextStyle get bodyStrong => _t(ZoeType.body, FontWeight.w600, HomeColors.ink);
  static TextStyle get button => _t(ZoeType.body, FontWeight.w600, HomeColors.ink, 1.2);
  static TextStyle get buttonSmall => _t(ZoeType.label, FontWeight.w600, HomeColors.ink, 1.2);
  static TextStyle get label => _t(ZoeType.label, FontWeight.w600, HomeColors.ink);
  static TextStyle get section => _t(ZoeType.label, FontWeight.w600, HomeColors.inkSoft);
  static TextStyle get link => _t(ZoeType.label, FontWeight.w600, HomeColors.lavender);
  static TextStyle get chip => _t(ZoeType.label, FontWeight.w500, HomeColors.inkSoft, 1.2);
  static TextStyle get caption => _t(ZoeType.caption, FontWeight.w400, HomeColors.inkSoft);
  static TextStyle get captionStrong => _t(ZoeType.caption, FontWeight.w600, HomeColors.ink);
  static TextStyle get tag => _t(ZoeType.tag, FontWeight.w600, HomeColors.ink, 1.2);
  static TextStyle get nav => _t(ZoeType.tag, FontWeight.w500, HomeColors.inkSoft, 1.2);
  static TextStyle get field => _t(ZoeType.body, FontWeight.w500, HomeColors.ink);
  static TextStyle get hint => _t(ZoeType.body, FontWeight.w400, hintColor);
  static TextStyle get stat => _t(ZoeType.h1, FontWeight.w700, HomeColors.ink, 1.3);

  /// Tapos na item: may guhit, malabo nang kaunti pero nababasa.
  static TextStyle done(TextStyle base) => base.copyWith(
        color: hintColor,
        decoration: TextDecoration.lineThrough,
        decorationColor: hintColor,
      );
}