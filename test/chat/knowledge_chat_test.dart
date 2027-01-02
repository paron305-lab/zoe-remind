import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_misses.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_reply.dart';
import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/parser/intent_classifier.dart';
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

/// Takbuhin:  flutter test test/chat/knowledge_chat_test.dart
///
/// H6b sa Zoe Chat (ChatPreviewBrain) gamit ang TOTOONG zoe_knowledge.db:
///   "ano ang photosynthesis?"      → 📚 card (Agham, Batay sa: …)
///   "sino si Kim Taehyung?"         → "Wala pa akong alam diyan." (walang imbento)
///   halo-halong tanong              → isang card, lahat ng bahagi (Polish 2)
///   "dagdag pa" / "kailan?"         → follow-up
///   pera / kalusugan                → paalala + "Datos noong …"
///   crisis / personal / malungkot   → hindi Knowledge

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
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const tl = ZoeLanguage.tagalog;
  const en = ZoeLanguage.english;
  late DateTime now;
  late KnowledgeRepo repo;

  setUpAll(() {
    CompanionLines.loadFromString(File(CompanionLines.asset).readAsStringSync());
    repo = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path);
  });

  tearDownAll(() => repo.close());

  ChatPreviewBrain brain({KnowledgeRepo? knowledge}) {
    now = DateTime(2026, 12, 20, 10, 0);
    return ChatPreviewBrain(
      retriever: Retriever(repo: _NoSearch()),
      memoryOn: () async => true,
      classifier: _NoQwen(),
      mood: () => MoodState.content,
      onMoodEvent: (_) {},
      onTone: (_) {},
      weekNote: (_) async => null,
      clock: () => now,
      activeAlarms: () async => const {},
      helpAsked: () async => true,
      markHelpAsked: () async {},
      profile: () async => CompanionProfile.empty,
      memories: () async => const [],
      plansOn: (_) async => const [],
      knowledge: knowledge ?? repo,
    );
  }

  Future<KnowledgeAnswerEntry> card(ChatPreviewBrain b, String text, {ZoeLanguage lang = tl}) async {
    final r = await b.reply(text, lang);
    expect(r, hasLength(1), reason: '$text → $r');
    expect(r.single, isA<KnowledgeAnswerEntry>(), reason: '$text → ${r.single}');
    return r.single as KnowledgeAnswerEntry;
  }

  test('"ano ang photosynthesis?" → card (Agham, TL, source)', () async {
    final c = await card(brain(), 'ano ang photosynthesis?');
    expect(c.uid, 'sc1.photosynthesis.what');
    expect(c.chip, '📚 Zoe Knowledge · Agham');
    expect(c.sourceLine, startsWith('Batay sa: '));
    expect(c.header, isNull);
    expect(c.care, isNull);
    expect(c.report.model, startsWith('knowledge:sc1.photosynthesis.what@v'));
    expect(c.report.userMessage, 'ano ang photosynthesis?');
  });

  test('"Algebra explain to me" / "turuan mo ako ng algebra" → card (algebra)', () async {
    final c = await card(brain(), 'Algebra explain to me', lang: en);
    expect(c.uid, 'al0.algebra.define');
    expect(c.text, contains('\n\n'), reason: 'nasa sagot na ang "Dagdag pa" (Polish 2)');
    final t = await card(brain(), 'turuan mo ako ng algebra');
    expect(t.uid, 'al0.algebra.define');
  });

  test('English → EN na sagot at chip', () async {
    final c = await card(brain(), 'what is the capital of japan?', lang: en);
    expect(c.uid, 'ge7.capital_japan.what');
    expect(c.chip, '📚 Zoe Knowledge · Geography');
    expect(c.text, contains('Tokyo'));
    expect(c.sourceLine, startsWith('Source: '));
  });

  test('Taglish na tanong', () async {
    final c = await card(brain(), 'pano mag compute ng compound interest?', lang: ZoeLanguage.both);
    expect(c.uid, 'fl3.compound_interest.how');
    expect(c.care, isNotNull, reason: 'pera → paalala');
  });

  test('pera + nagbabagong datos → "Datos noong Marso 2025" + paalala', () async {
    final c = await card(brain(), 'magkano ang insured ng PDIC?');
    expect(c.uid, 'fl2.pdic.what');
    expect(c.updated, startsWith('Datos noong Marso 2025'));
    expect(c.care, contains('hindi personal na payo'));
  });

  test('kalusugan → paalala (hindi kapalit ng doktor, 911)', () async {
    final c = await card(brain(), 'ano ang first aid sa paso?');
    expect(c.uid, 'he4.burns.how');
    expect(c.care, contains('911'));
  });

  test('wala sa db → "Wala pa akong alam diyan." (walang imbento) + naitala', () async {
    KnowledgeMisses.clear();
    final r = await brain().reply('sino si Kim Taehyung?', tl);
    expect(r, hasLength(1));
    expect((r.single as TextEntry).text, KnowledgeReply.missLine(tl));
    expect(KnowledgeMisses.recent.first.question, 'sino si Kim Taehyung?');
  });

  test('paksa lang ("kabisera ng japan") → card kapag sigurado', () async {
    final c = await card(brain(), 'kabisera ng japan');
    expect(c.uid, 'ge7.capital_japan.what');
  });

  test('Polish 2: buo na ang paliwanag sa unang sagot; "dagdag pa" ay hindi umuulit', () async {
    final b = brain();
    final first = await card(b, 'ano ang dengue?');
    expect(first.more, isNull);
    expect(first.text.split('\n\n').length, greaterThanOrEqualTo(2));
    final r = await b.reply('dagdag pa', tl);
    expect((r.single as TextEntry).text, KnowledgeReply.noMoreLine(tl));
  });

  group('Polish 2: halo-halong tanong', () {
    Future<List<String>> uids(String q, {ZoeLanguage lang = tl}) async => (await card(brain(), q, lang: lang)).uid.split('+');

    test('dalawang tanong → parehong nasagot sa isang card', () async {
      expect(await uids('ano ang inflation at paano mag budget?'), ['fl7.inflation.define', 'fl1.budget.how']);
      expect(await uids('sino si andres bonifacio at ano ang katipunan?'), ['ph3.bonifacio.who', 'ph3.katipunan.what']);
      expect(await uids('what causes earthquakes and how are they measured?', lang: en),
          ['sc4.earthquake.what', 'sd10.how_earthquake_measured.how']);
    });

    test('listahan', () async {
      expect(await uids('ano ang capital ng france, germany at italy?'),
          ['ge7.capital_france.what', 'ge1.germany.capital', 'ge7.capital_italy.what']);
      expect(await uids('kabisera ng japan at china'), ['ge7.capital_japan.what', 'ge7.capital_china.what']);
    });

    test('"at" sa loob ng isang tanong → hindi hinahati', () async {
      expect(await uids('ano ang pagkakaiba ng virus at bacteria?'), ['sc1.virus_bacteria.compare']);
    });

    test('kuwento + tanong → ang tanong ang sinasagot', () async {
      expect(await uids('nagbabasa ako kanina tungkol sa history tapos nacurious ako sino ba si lapu-lapu?'), ['ph2.lapulapu.who']);
      expect(await uids('zoe pa explain naman yung compound interest kasi di ko gets'), ['fl3.compound_interest.how']);
    });

    test('bahaging walang sagot → sinasabi ni Zoe, walang imbento', () async {
      final c = await card(brain(), 'kailan nagsimula ang world war 2 at sino ang unang sundalo?');
      expect(c.uid, 'wh8.world_war_2.when');
      expect(c.text, contains('Hindi ko pa alam ang bahaging ito: "sino ang unang sundalo"'));
    });

    // chat-1: alam na ng entry kung sino ang nanalo; walang nahahalong World War I.
    test('"kailan nagsimula … at sino ang nanalo?" → isang sagot, kumpleto', () async {
      final c = await card(brain(), 'kailan nagsimula ang world war 2 at sino ang nanalo?');
      expect(c.uid, 'wh8.world_war_2.when');
      expect(c.text, contains('Tinalo ng Allies'));
      expect(c.text, isNot(contains('Hindi ko pa alam')));
    });

    test('maling baybay → tinatanong kung iyon ang ibig sabihin', () async {
      final c = await card(brain(), 'what is photosynthsis', lang: en);
      expect(c.uid, 'sc1.photosynthesis.what');
      expect(c.header, 'Did you mean "photosynthesis"?');
    });

    test('walang source sa sagot', () async {
      for (final (q, lang) in [
        ('ilan ang populasyon ng rizal?', tl),
        ('what is the population of spain?', en),
        ('how many towns are in rizal?', en),
      ]) {
        final c = await card(brain(), q, lang: lang);
        for (final x in ['PSGC', 'World Bank', 'census', 'Source', 'Batay sa', 'ccording to']) {
          expect(c.text, isNot(contains(x)), reason: q);
        }
      }
    });

    test('damdamin at kuwento tungkol sa ibang tao → hindi Knowledge', () async {
      for (final q in [
        'ang dami kong gagawin, hindi ko na alam saan magsisimula',
        'nalilito ako kung ano ang pipiliin',
        'bakit siya umalis at bakit hindi siya bumalik',
        "i don't know what to do and why is this happening",
      ]) {
        final r = await brain().reply(q, tl);
        expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty, reason: q);
      }
    });

    test('may personal na tanong → hindi hinahati (notes ang bahala)', () async {
      final r = await brain().reply('ano ang wifi password ko at ano ang dna?', tl);
      expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
    });
  });

  test('"kailan?" → entry ng parehong topic na "when"', () async {
    final b = brain();
    final first = await card(b, 'ano ang 1987 constitution?', lang: en);
    expect(first.uid, 'lg1.constitution_1987.what');
    final when = await card(b, 'when?', lang: en);
    expect(when.uid, 'ph8.constitution_1987.when');
  });

  test('follow-up na walang dagdag → "Iyan pa lang ang alam ko…"', () async {
    final b = brain();
    await card(b, 'ano ang kabisera ng japan?');
    final r = await b.reply('saan?', tl);
    expect((r.single as TextEntry).text, KnowledgeReply.noMoreLine(tl));
  });

  test('follow-up: lampas 10 minuto → hindi na follow-up', () async {
    final b = brain();
    await card(b, 'ano ang dengue?');
    now = now.add(const Duration(minutes: 11));
    final r = await b.reply('dagdag pa', tl);
    expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
  });

  test('"How to budget my money" → card ng budget (hindi "reminder, task o note?")', () async {
    final c = await card(brain(), 'How to budget my money', lang: en);
    expect(c.uid, 'fl1.budget.how');
    expect(c.care, isNotNull);
  });

  test('"Algebra explain to me" → card', () async {
    final c = await card(brain(), 'Algebra explain to me', lang: en);
    expect(c.uid, 'al0.algebra.define');
  });

  test('payo sa pera → paliwanag lang + mungkahi (walang personal na payo, walang Qwen)', () async {
    for (final q in ['Give me some best advice in financial', 'should i invest in crypto?']) {
      final r = await brain().reply(q, en);
      expect(r, hasLength(1), reason: q);
      expect((r.single as TextEntry).text, KnowledgeReply.adviceLine('finance', en), reason: q);
    }
    final tl1 = await brain().reply('bigyan mo ako ng payo sa pera', tl);
    expect((tl1.single as TextEntry).text, contains('Hindi ako puwedeng magbigay ng personal na payo sa pera'));
    final h = await brain().reply('give me advice on my health', en);
    expect((h.single as TextEntry).text, KnowledgeReply.adviceLine('health', en));
  });

  test('ibang payo ("advice about my relationship") → hindi Knowledge', () async {
    final r = await brain().reply('give me advice about my relationship', en);
    expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
    for (final e in r.whereType<TextEntry>()) {
      expect(e.text, isNot(contains('personal money advice')));
      expect(e.text, isNot(KnowledgeReply.missLine(en)));
    }
  });

  test('krisis → crisis line, hindi Knowledge', () async {
    final r = await brain().reply('ano ang paraan para mamatay na ako', tl);
    expect(r.single, isA<TextEntry>());
    expect((r.single as TextEntry).text, contains(CrisisGuard.landline));
  });

  test('personal na tanong → hindi Knowledge card (notes muna)', () async {
    final r = await brain().reply('ano ang wifi password ko?', tl);
    expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
  });

  test('malungkot → malasakit, hindi Knowledge', () async {
    final r = await brain().reply('pagod na pagod na ako, bakit ganito ang buhay?', tl);
    expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
    expect(r.whereType<TextEntry>().map((e) => e.text), isNot(contains(KnowledgeReply.missLine(tl))));
  });

  test('tungkol sa ibang tao ("bakit ganun siya?") → walang "Wala pa akong alam"', () async {
    final r = await brain().reply('bakit ganun siya?', tl);
    expect(r.whereType<TextEntry>().map((e) => e.text), isNot(contains(KnowledgeReply.missLine(tl))));
  });

  test('small talk ("sino ka?", "anong oras na?") → hindi Knowledge', () async {
    for (final q in ['sino ka?', 'anong oras na?', 'kumusta ka?']) {
      final r = await brain().reply(q, tl);
      expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty, reason: q);
      expect(r.whereType<TextEntry>().map((e) => e.text), isNot(contains(KnowledgeReply.missLine(tl))), reason: q);
    }
  });

  test('math → code pa rin (hindi Knowledge); "times" / "divided by" ay naiintindihan na', () async {
    for (final (q, want) in [('what is 25 times 4', '100'), ('100 divided by 4', '25'), ('7 x 8', '56')]) {
      final r = await brain().reply(q, en);
      expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty, reason: q);
      expect((r.single as TextEntry).text, contains(want), reason: q);
    }
  });

  test('MathSolver sa chat: equation, quadratic, PEMDAS (code, hindi Knowledge / Qwen)', () async {
    for (final (q, want) in [
      ('2x + 3 = 11', '✅ x = 4'),
      ('solve x^2 - 5x + 6 = 0', '✅ x = 2 o x = 3'),
      ('(3 + 4) × 2 - 5', '= 9'),
      ('expand (x + 2)(x + 3)', 'x² + 5x + 6'),
    ]) {
      final r = await brain().reply(q, tl);
      expect(r, hasLength(1), reason: q);
      expect((r.single as TextEntry).text, contains(want), reason: q);
    }
  });

  test('H6c: may numero → MathMoney ("how much is 20% of 150?"), paraan → Knowledge', () async {
    final r = await brain().reply('how much is 20% of 150?', en);
    expect(r, hasLength(1));
    expect((r.single as TextEntry).text, contains('✅ 30'));
    final c = await card(brain(), 'How do you find the percent of a number?', lang: en);
    expect(c.uid, 'ma2.percent_of_number.how');
  });

  test('H6c: utang / ipon / diskwento sa chat → code, hindi Knowledge / Qwen', () async {
    for (final (q, want) in [
      ('loan 100k at 12% for 24 months magkano monthly?', '₱4,707.35'),
      ('ipon 50k in 10 months', '₱5,000 kada buwan'),
      ('20% off 1500', '✅ ₱1,200'),
    ]) {
      final r = await brain().reply(q, tl);
      expect(r, hasLength(1), reason: q);
      expect((r.single as TextEntry).text, contains(want), reason: q);
    }
  });

  test('walang Knowledge (lumang test / sirang db) → dating daan', () async {
    final bad = KnowledgeRepo(dbPath: '${Directory.systemTemp.path}/wala/zoe_knowledge.db');
    final r = await brain(knowledge: bad).reply('ano ang photosynthesis?', tl);
    expect(r.whereType<KnowledgeAnswerEntry>(), isEmpty);
  });
}