import 'package:flutter/material.dart';

/// Soft UI (Polish 3c) — lahat ng sukat ng app, isang lugar lang.
/// Bawal ang direktang `BorderRadius.circular(...)` sa mga screen
/// (test/core/ui_tokens_test.dart).

/// Bilog ng mga sulok.
class ZoeRadius {
  ZoeRadius._();

  static const tag = BorderRadius.all(Radius.circular(8));
  static const icon = BorderRadius.all(Radius.circular(10));
  static const small = BorderRadius.all(Radius.circular(12)); // field, maliit na button
  static const button = BorderRadius.all(Radius.circular(14));
  static const card = BorderRadius.all(Radius.circular(16));
  static const bubble = BorderRadius.all(Radius.circular(18));
  static const hero = BorderRadius.all(Radius.circular(20)); // hero card, dialog
  static const pill = BorderRadius.all(Radius.circular(999));
  static const check = BorderRadius.all(Radius.circular(6));
  static const bar = BorderRadius.all(Radius.circular(3));

  /// Chat input: bilugan kahit 4 na linya.
  static const inputCorner = Radius.circular(22);

  /// Bottom sheet, at laman ng onboarding.
  static const sheet = BorderRadius.vertical(top: Radius.circular(24));

  /// Header na may gradient (Home, Notes, History).
  static const header = BorderRadius.vertical(bottom: Radius.circular(24));

  /// Bubble ni Zoe / ng user (matulis sa gilid ng nagsasalita).
  static const zoeBubble = BorderRadius.only(
    topLeft: Radius.circular(18),
    topRight: Radius.circular(18),
    bottomRight: Radius.circular(18),
    bottomLeft: Radius.circular(6),
  );
  static const userBubble = BorderRadius.only(
    topLeft: Radius.circular(18),
    topRight: Radius.circular(18),
    bottomLeft: Radius.circular(18),
    bottomRight: Radius.circular(6),
  );
}

/// Taas ng mga pinipindot. Maliit tingnan, pero laging [tap] ang napipindot.
class ZoeSize {
  ZoeSize._();

  static const double tap = 48;
  static const double button = 44;
  static const double buttonSmall = 36;
  static const double iconButton = 40;
  static const double chip = 32;
  static const double tag = 22;
  static const double field = 44;
  static const double search = 40;
  static const double segmented = 36;
  static const double check = 20;
  static const double iconBox = 36;
  static const double fab = 48;
  static const double nav = 64;
  static const double navZoe = 52;
  static const double appBar = 56;
  static const double row = 58;

  // Alarm lang: malaki para sa bagong gising.
  static const double alarmPrimary = 56;
  static const double alarmSecondary = 48;
}

class ZoeSpace {
  ZoeSpace._();

  /// Gilid ng bawat screen.
  static const double screen = 16;

  /// Pagitan ng mga card.
  static const double gap = 10;

  /// Pagitan ng mga seksiyon.
  static const double section = 20;

  /// Loob ng card / hero.
  static const double card = 14;
  static const double hero = 16;

  static const screenSides = EdgeInsets.symmetric(horizontal: screen);
}

/// Bilis ng galaw. Banayad, walang talbog.
class ZoeMotion {
  ZoeMotion._();

  static const press = Duration(milliseconds: 100);
  static const select = Duration(milliseconds: 200);
  static const sheet = Duration(milliseconds: 250);
  static const done = Duration(milliseconds: 300);
}