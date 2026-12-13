import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/hope_action.dart';
import 'package:zoe_remind/ai/hope/offer_reply.dart';

/// Takbuhin:  flutter test test/hope/offer_reply_test.dart
///
/// ZoeHope H3b — OfferReply: sagot ng user sa alok ni Zoe.
///   • lahat ng intents ng assets_src/hope/answers/h3.json (yes / no / later /
///     task / steps / reminder / rest / break / save_win)
///   • picks ("yung una", "second one", "yung huli") · "bago" · pangalan ng task
void main() {
  final h3 = jsonDecode(File('assets_src/hope/answers/h3.json').readAsStringSync()) as Map<String, dynamic>;
  final intents = h3['intents'] as Map<String, dynamic>;

  test('h3.json: lahat ng intent', () {
    final miss = <String>[];
    var n = 0;
    intents.forEach((intent, langs) {
      (langs as Map<String, dynamic>).forEach((lang, list) {
        for (final text in (list as List).cast<String>()) {
          n++;
          final got = OfferReply.of(text);
          final ok = switch (intent) {
            'yes' => got?.kind == OfferKind.yes,
            'no' || 'later' => got?.skips ?? false,
            _ => got?.kind == OfferKind.action && got?.action == HopeAction.fromTag(intent),
          };
          if (!ok) miss.add('$intent/$lang "$text" → $got');
        }
      });
    });
    expect(n, greaterThan(600));
    expect(miss, isEmpty, reason: miss.take(20).join('\n'));
  });

  group('of()', () {
    test('pagkakasunod: "remind me later" = reminder, "break it down" = steps, "okay lang, go" = yes', () {
      expect(OfferReply.of('remind me later')!.action, HopeAction.reminder);
      expect(OfferReply.of('break it down')!.action, HopeAction.steps);
      expect(OfferReply.of('break reminder')!.action, HopeAction.takeBreak);
      expect(OfferReply.of('okay lang, go')!.kind, OfferKind.yes);
      expect(OfferReply.of('okay lang')!.kind, OfferKind.no);
    });

    test('"hindi, task na lang" → task; "ayaw ko ng task" → no', () {
      expect(OfferReply.of('hindi, task na lang')!.action, HopeAction.task);
      expect(OfferReply.of('ayaw ko ng task')!.kind, OfferKind.no);
    });

    test('hindi sagot: mahaba, kuwento, tanong na walang action', () {
      expect(OfferReply.of('ang dami ko pang gagawin'), isNull);
      expect(OfferReply.of('pero ang hirap talaga'), isNull);
      expect(OfferReply.of('pwede ba?'), isNull);
      expect(OfferReply.of('sige pero kasi sobrang dami talaga ng kailangan kong tapusin ngayon'), isNull);
      expect(OfferReply.of(''), isNull);
    });

    test('"sige pero mamaya na" → later (skip)', () {
      final a = OfferReply.of('sige pero mamaya na')!;
      expect(a.kind, OfferKind.later);
      expect(a.skips, isTrue);
    });

    test('may emoji / bantas', () {
      expect(OfferReply.of('sige 💜')!.kind, OfferKind.yes);
      expect(OfferReply.of('Hatiin natin!!')!.action, HopeAction.steps);
    });
  });

  group('pick() / isNew() / pickFrom()', () {
    final picks = [for (final x in h3['picks'] as List) x as Map<String, dynamic>];

    test('h3.json picks', () {
      final miss = [
        for (final p in picks)
          if (OfferReply.pick(p['text'] as String) != p['index']) '${p['text']} → ${OfferReply.pick(p['text'] as String)}',
      ];
      expect(miss, isEmpty, reason: miss.join('\n'));
    });

    test('hindi pagpili', () {
      expect(OfferReply.pick('report'), isNull);
      expect(OfferReply.pick('una sa lahat pagod ako'), isNull);
    });

    test('isNew', () {
      for (final t in ['bago', 'new one', 'iba na lang', 'something else', 'ibang task']) {
        expect(OfferReply.isNew(t), isTrue, reason: t);
      }
      expect(OfferReply.isNew('labada'), isFalse);
    });

    test('pickFrom: ayon sa ayos, sa pangalan, o wala', () {
      const titles = ['Labada', 'Email kay boss', 'Grocery'];
      expect(OfferReply.pickFrom('yung pangalawa', titles), 'Email kay boss');
      expect(OfferReply.pickFrom('yung huli', titles), 'Grocery');
      expect(OfferReply.pickFrom('number 3', titles), 'Grocery');
      expect(OfferReply.pickFrom('labada na lang', titles), 'Labada');
      expect(OfferReply.pickFrom('email', titles), 'Email kay boss');
      expect(OfferReply.pickFrom('third', const ['Labada']), isNull); // lampas
      expect(OfferReply.pickFrom('thesis', titles), isNull);
      expect(OfferReply.pickFrom('yung una', const []), isNull);
    });
  });

  // ───────────── H4b: 📝 note ─────────────
  test('H4b h4.json: lahat ng note intent → note sa decision (task ↔ note ayon sa topic)', () {
    final h4 = jsonDecode(File('assets_src/hope/answers/h4.json').readAsStringSync()) as Map<String, dynamic>;
    final note = (h4['intents'] as Map<String, dynamic>)['note'] as Map<String, dynamic>;
    final miss = <String>[];
    var n = 0;
    note.forEach((lang, list) {
      for (final text in (list as List).cast<String>()) {
        n++;
        final got = OfferReply.of(text);
        final fit = got?.action == null
            ? null
            : TopicActions.fit(got!.action!, {HopeAction.note, HopeAction.reminder});
        if (got?.kind != OfferKind.action || fit != HopeAction.note) miss.add('$lang "$text" → $got');
      }
    });
    expect(n, greaterThanOrEqualTo(60));
    expect(miss, isEmpty, reason: miss.take(20).join('\n'));
  });

  test('H4b: "pros and cons" / "note it" = note; "ilista mo ang mabuti at hindi" ay hindi tanggi', () {
    expect(OfferReply.of('pros and cons please')!.action, HopeAction.note);
    expect(OfferReply.of('note it')!.action, HopeAction.note);
    expect(OfferReply.of('ilista mo ang mabuti at hindi')!.kind, OfferKind.action);
    expect(OfferReply.of('isulat mo na lang')!.action, HopeAction.task); // h3: task pa rin
    expect(OfferReply.of('ayoko ng note')!.kind, OfferKind.no);
  });
}