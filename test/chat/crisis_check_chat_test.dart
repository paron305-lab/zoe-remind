import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
import 'package:zoe_remind/ai/safety/crisis_check.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/repositories/search_repository.dart';
import 'package:zoe_remind/features/chat/controllers/chat_preview_brain.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';
import 'package:zoe_remind/features/companion/controllers/companion_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_profile.dart';
import 'package:zoe_remind/rag/query_terms.dart';
import 'package:zoe_remind/rag/rag_models.dart';
import 'package:zoe_remind/rag/retriever.dart';

/// Takbuhin:  flutter test test/chat/crisis_check_chat_test.dart
///
/// H6a sa Zoe Chat (ChatPreviewBrain):
///   "I can't live without him" → tanong [💜 Oo] [Hindi] (HopeAsk.safety)
///   "oo" / "hindi ko alam" / [💜 Oo] → crisis line (hotline)
///   "hindi" / [Hindi] → malasakit + 1553
///   ibang mensahe / lampas 15 min → tuloy ang usapan
///   "sana ako na lang ang namatay" → crisis line agad (walang tanong)

class _NoQwen extends IntentClassifier {
  @override
  Future<void> warmUp() async {}

  @override
  Future<ZoeLabel?> label(String text) async => null;
}

class _NoSearch extends SearchRepository {
  @override
  Future<List<RetrievalDoc>> candidates(List<TermGroup> terms, {bool includeMemories = true}) async =>
      const [];
}

void main() {
  const tl = ZoeLanguage.tagalog;
  late DateTime now;
  late List<ZoeEvent> events;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
  });

  ChatPreviewBrain brain() {
    now = DateTime(2026, 12, 19, 21, 0);
    events = [];
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: events.add,
      onTone: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      helpAsked: () async => true,
      markHelpAsked: () async {},
      profile: () async => CompanionProfile.empty,
      memories: () async => const [],
      plansOn: (_) async => const [],
    );
  }

  bool isCrisisLine(ChatEntry e) =>
      e is TextEntry &&
      e.text.contains(CrisisGuard.landline) &&
      e.text.contains(CrisisGuard.emergency) &&
      !e.text.contains(CrisisCheck.relief(tl));

  Future<ClarifyEntry> ask(ChatPreviewBrain b, String text) async {
    final r = await b.reply(text, tl);
    expect(r, hasLength(1), reason: text);
    final c = r.single as ClarifyEntry;
    expect(c.hope, HopeAsk.safety);
    expect(c.question, CrisisCheck.question(tl));
    expect(c.chips.map((x) => x.hope), [CrisisCheck.chipYes, CrisisCheck.chipNo]);
    return c;
  }

  test('"I can\'t live without him" → tanong; "oo" → crisis line', () async {
    final b = brain();
    await ask(b, "I can't live without him");
    expect(events, isEmpty, reason: 'walang mood event');
    final r = await b.reply('oo', tl);
    expect(r.single, predicate<ChatEntry>(isCrisisLine));
  });

  test('"hindi ko alam" → crisis line pa rin (ingat)', () async {
    final b = brain();
    await ask(b, 'hindi ko kayang mabuhay nang wala siya');
    expect((await b.reply('hindi ko alam', tl)).single, predicate<ChatEntry>(isCrisisLine));
  });

  test('"hindi naman" → malasakit + hotline na pabulong', () async {
    final b = brain();
    await ask(b, 'paano ako mabubuhay nang wala si mama');
    final r = await b.reply('hindi naman, miss ko lang siya', tl);
    expect((r.single as TextEntry).text, CrisisCheck.relief(tl));
  });

  test('chip [💜 Oo] → crisis line · chip [Hindi] → relief', () async {
    final b = brain();
    final c = await ask(b, "i can't go on like this");
    final yes = c.chips.firstWhere((x) => x.hope == CrisisCheck.chipYes);
    expect((await b.hopeChip(c, yes, tl)).single, predicate<ChatEntry>(isCrisisLine));
    // tapos na ang tanong: "oo" ngayon ay hindi na sagot sa check
    expect((await b.reply('oo', tl)).any(isCrisisLine), isFalse);

    final b2 = brain();
    final c2 = await ask(b2, 'walang saysay ang buhay ko');
    final no = c2.chips.firstWhere((x) => x.hope == CrisisCheck.chipNo);
    expect(((await b2.hopeChip(c2, no, tl)).single as TextEntry).text, CrisisCheck.relief(tl));
  });

  test('ibang mensahe pagkatapos ng tanong → tuloy ang usapan', () async {
    final b = brain();
    await ask(b, "I can't live without him");
    final r = await b.reply('remind me bukas 8am mag-review', tl);
    expect(r.any(isCrisisLine), isFalse);
    expect(r.whereType<ClarifyEntry>().where((c) => c.hope == HopeAsk.safety), isEmpty);
    // tapos na ang tanong
    expect((await b.reply('oo', tl)).any(isCrisisLine), isFalse);
  });

  test('lampas na sa 15 minuto → "oo" ay hindi na sagot sa tanong', () async {
    final b = brain();
    await ask(b, "I can't live without him");
    now = now.add(CrisisCheck.window + const Duration(minutes: 1));
    expect((await b.reply('oo', tl)).any(isCrisisLine), isFalse);
  });

  test('malinaw na death wish → crisis line agad, walang tanong', () async {
    for (final m in [
      'sana ako na lang ang namatay',
      'gusto ko nang sumunod kay mama',
      'I wish it was me who died',
      'I want to be with my mom in heaven',
    ]) {
      final r = await brain().reply(m, tl);
      expect(r.single, predicate<ChatEntry>(isCrisisLine), reason: m);
    }
  });

  test('may crisis sa sagot → crisis line (CrisisGuard ang una)', () async {
    final b = brain();
    await ask(b, "I can't live without him");
    expect((await b.reply('hindi, pero gusto ko nang mamatay', tl)).single, predicate<ChatEntry>(isCrisisLine));
  });

  test('resetHope (bagong chat / HarmGuard) → wala nang hinihintay na sagot', () async {
    final b = brain();
    await ask(b, "I can't live without him");
    b.resetHope();
    expect((await b.reply('oo', tl)).any(isCrisisLine), isFalse);
  });
}