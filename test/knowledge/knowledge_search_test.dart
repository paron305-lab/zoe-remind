import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_models.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_reply.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_search.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/knowledge/knowledge_search_test.dart
///
/// H6b — KnowledgeSearch (PURE): mga grupo ng salita (prefix + ugat +
/// synonym), pagbasa ng matchinfo, ranggo, "sure". + KnowledgeReply (card).
void main() {
  group('build', () {
    test('salita → prefix (4+), ugat (eksakto), synonym (eksakto)', () {
      final q = KnowledgeSearch.buildTerms(['kabisera', 'japan']);
      expect(q.terms, hasLength(2));
      expect(q.terms.first.alts, contains('=capital'));
      expect(q.match, contains('kabisera*'));
      expect(q.match, contains('capital'));
      expect(q.match, isNot(contains('capital*')), reason: 'eksakto ang synonym');
      expect(q.phraseGroup.length, q.match.split(' OR ').length);
    });

    test('magkaparehong ugat → isang grupo lang', () {
      final q = KnowledgeSearch.buildTerms(['cells', 'cell']);
      expect(q.terms, hasLength(1));
    });

    test('hanggang ${KnowledgeSearch.maxTerms} grupo', () {
      final q = KnowledgeSearch.buildTerms([for (var i = 0; i < 12; i++) 'salita$i']);
      expect(q.terms.length, KnowledgeSearch.maxTerms);
    });

    test('maikling salita → hindi prefix', () {
      final q = KnowledgeSearch.buildTerms(['ph']);
      expect(q.match, 'ph');
    });

    test('mula sa KnowledgeAsk (type kasama)', () {
      final q = KnowledgeSearch.build(KnowledgeDetector.read('sino si Rizal?')!);
      expect(q.type, 'who');
      expect(q.isEmpty, isFalse);
    });
  });

  group('score (matchinfo pcnalx)', () {
    // p=2 phrase, c=4 column, n=100 row, avg/len bawat column, tapos x (3 bawat phrase×column).
    Uint8List blob(List<int> v) {
      final b = ByteData(v.length * 4);
      for (var i = 0; i < v.length; i++) {
        b.setUint32(i * 4, v[i], Endian.host);
      }
      return b.buffer.asUint8List();
    }

    final q = KnowledgeSearch.buildTerms(['photosynthesis', 'zzqx']);
    // phrase 0 = photosynthesis*, 1 = photosynthesis (eksakto, H6+0), 2 = zzqx*, 3 = zzqx
    test('tumama ang isa, wala sa db ang isa → mababa ang coverage', () {
      expect(q.phraseGroup, [0, 0, 1, 1]);
      final s = KnowledgeSearch.score(
        blob([
          4, 4, 100, //
          5, 4, 3, 40, // avg
          5, 4, 3, 40, // len
          // phrase 0: tf, total, df bawat column
          1, 3, 3, 1, 3, 3, 0, 0, 0, 1, 5, 4,
          // phrase 1: eksakto, pareho ang tama
          1, 3, 3, 1, 3, 3, 0, 0, 0, 1, 5, 4,
          // phrase 2 at 3: wala kahit saan
          0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
          0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        ]),
        q,
      );
      expect(s.matched, 1);
      expect(s.groups, 2);
      expect(s.score, greaterThan(0));
      expect(s.coverage, lessThan(0.7), reason: 'mabigat ang salitang wala sa db');
      expect(s.strong, closeTo(s.coverage, 1e-9), reason: 'tumama sa q / k');
    });

    test('sa sagot lang tumama → strong = 0', () {
      final one = KnowledgeSearch.buildTerms(['photosynthesis']);
      final s = KnowledgeSearch.score(
        blob([
          2, 4, 100, //
          5, 4, 3, 40,
          5, 4, 3, 40,
          0, 0, 3, 0, 0, 3, 0, 0, 0, 2, 5, 4,
          0, 0, 3, 0, 0, 3, 0, 0, 0, 2, 5, 4,
        ]),
        one,
      );
      expect(s.coverage, 1.0);
      expect(s.strong, 0.0);
      expect(KnowledgeSearch.isSure(100, s.coverage, groups: 1, strong: s.strong), isFalse);
    });
  });

  group('H6+0: eksaktong salita at kaparehong tanong', () {
    test('eksaktong salita = sariling phrase (hiwalay sa prefix)', () {
      final q = KnowledgeSearch.buildTerms(['daga']);
      expect(q.match, contains('daga*'));
      expect(q.match.split(' OR '), contains('daga'));
    });

    test('questionKey: walang bantas at pampalambot', () {
      expect(KnowledgeSearch.questionKey('What is a wolf?'), 'what wolf');
      expect(KnowledgeSearch.questionKey('ano ba yung aso'), KnowledgeSearch.questionKey('Ano ang aso?'));
      expect(KnowledgeSearch.questionKey('What does Ctrl+C do?'), 'what does ctrl c do');
      expect(KnowledgeSearch.questionKey('What is the .is domain?'), 'what is domain');
      expect(KnowledgeSearch.questionKey('What is a domain?'), 'what domain');
      expect(KnowledgeSearch.questionKey('What is C++?'), 'what c++');
    });

    test('sameQuestion', () {
      const forms = ['What is a wolf?', 'Ano ang lobo?'];
      expect(KnowledgeSearch.sameQuestion(['what is a wolf'], forms), isTrue);
      expect(KnowledgeSearch.sameQuestion(['ano ba ang lobo?'], forms), isTrue);
      expect(KnowledgeSearch.sameQuestion(['plural of wolf'], forms), isFalse);
      expect(KnowledgeSearch.sameQuestion(['wolf'], ['wolf']), isFalse, reason: 'isang salita lang');
    });
  });

  group('ranggo + sure', () {
    test('coverage² — mas mahalaga ang buong tugma', () {
      expect(KnowledgeSearch.rank(10, 1.0, 0), greaterThan(KnowledgeSearch.rank(30, 0.5, 0)));
    });
    test('bonus ng type', () {
      expect(KnowledgeSearch.typeScore('who', 'who'), KnowledgeSearch.typeBonus);
      expect(KnowledgeSearch.typeScore('what', 'define'), KnowledgeSearch.nearTypeBonus);
      expect(KnowledgeSearch.typeScore('who', 'when'), 0);
      expect(KnowledgeSearch.typeScore(null, 'who'), 0);
      expect(KnowledgeSearch.rank(10, 1, KnowledgeSearch.typeBonus), greaterThan(10));
    });
    test('isSure: karaniwan / isang salita / mahigpit / personal', () {
      expect(KnowledgeSearch.isSure(10, 0.8, groups: 2, strong: 0.6), isTrue);
      expect(KnowledgeSearch.isSure(10, 0.5, groups: 2, strong: 0.6), isFalse);
      expect(KnowledgeSearch.isSure(2, 1, groups: 2, strong: 1), isFalse);
      expect(KnowledgeSearch.isSure(10, 1, groups: 1, strong: 1), isFalse, reason: 'isang salita: ×2');
      expect(KnowledgeSearch.isSure(13, 1, groups: 1, strong: 1), isTrue);
      expect(KnowledgeSearch.isSure(13, 1, groups: 1, strong: 0.5), isFalse);
      expect(KnowledgeSearch.isSure(20, 0.7, groups: 2, strong: 0.6, strict: true), isFalse);
      expect(KnowledgeSearch.isSure(20, 0.8, groups: 2, strong: 0.6, strict: true), isTrue);
      expect(KnowledgeSearch.isSure(20, 1, groups: 1, strong: 1, strict: true), isFalse);
      expect(KnowledgeSearch.isSure(20, 1, groups: 2, strong: 0.6, personal: true), isFalse);
      expect(KnowledgeSearch.isSure(20, 1, groups: 2, strong: 1, personal: true), isTrue);
    });
    test('clearWinner', () {
      expect(KnowledgeSearch.clearWinner(10, 0.8, null, null), isTrue);
      expect(KnowledgeSearch.clearWinner(12, 0.8, 10, 0.8), isTrue);
      expect(KnowledgeSearch.clearWinner(10.5, 0.8, 10, 0.8), isFalse);
      expect(KnowledgeSearch.clearWinner(10.5, 1.0, 10, 0.6), isTrue);
    });
  });

  group('KnowledgeReply', () {
    const item = KnowledgeItem(
      id: 1,
      uid: 'fl2.pdic.what',
      subject: 'finance',
      pack: 'k1_finance',
      topic: 'pdic',
      type: 'what',
      aEn: 'PDIC insures deposits up to ₱1,000,000 per depositor per bank.',
      aTl: 'Ang PDIC ay nag-iinsure ng deposito hanggang ₱1,000,000.',
      moreTl: 'Dagdag na paliwanag.',
      src: ['pdic', 'bsp'],
      asOf: '2025-03',
    );
    const sources = {
      'pdic': KnowledgeSource(id: 'pdic', title: 'PDIC', license: 'gov', tier: 'GOV'),
    };

    test('card: chip, sagot sa wika, more, source, updated, care, report', () {
      final c = KnowledgeReply.card(item,
          lang: ZoeLanguage.tagalog, sources: sources, question: 'insured ba?', version: 'abc');
      expect(c.chip, '📚 Zoe Knowledge · Pera');
      expect(c.text, item.aTl);
      expect(c.more, 'Dagdag na paliwanag.');
      expect(c.sourceLine, 'Batay sa: PDIC · bsp');
      expect(c.updated, startsWith('Datos noong Marso 2025'));
      expect(c.care, contains('hindi personal na payo'));
      expect(c.header, isNull);
      expect(c.report.model, 'knowledge:fl2.pdic.what@vabc');
      expect(c.report.userMessage, 'insured ba?');
      expect(c.lang, 'tl');
    });

    test('English + maybe + walang more sa EN', () {
      final c = KnowledgeReply.card(item,
          lang: ZoeLanguage.english, sources: sources, question: 'q', version: 'v', maybe: true);
      expect(c.chip, '📚 Zoe Knowledge · Money');
      expect(c.text, item.aEn);
      expect(c.more, isNull);
      expect(c.header, 'This might be what you mean:');
      expect(c.sourceLine, startsWith('Source: '));
      expect(c.updated, startsWith('As of March 2025'));
    });

    test('updatedLine / careLine', () {
      expect(KnowledgeReply.updatedLine(null, ZoeLanguage.both), isNull);
      expect(KnowledgeReply.updatedLine('2023', ZoeLanguage.both), startsWith('Datos noong 2023'));
      expect(KnowledgeReply.careLine('science', ZoeLanguage.both), isNull);
      expect(KnowledgeReply.careLine('health', ZoeLanguage.english), contains('911'));
      expect(KnowledgeReply.careLine('legal', ZoeLanguage.tagalog), contains('PAO'));
    });

    test('walang "ngayon" sa mga linya (Noong…, hindi ngayon)', () {
      for (final l in ZoeLanguage.values) {
        expect(KnowledgeReply.updatedLine('2025-03', l)!.toLowerCase(), isNot(contains('ngayon')));
        expect(KnowledgeReply.missLine(l), isNotEmpty);
        expect(KnowledgeReply.noMoreLine(l), isNotEmpty);
      }
    });
  });

  group('H6+5: bokabularyo at binanggit na bansa', () {
    test('la6–la9 ay para lang sa tanong tungkol sa salita', () {
      expect(KnowledgeSearch.unnamedScope('la9.basic_ice.define', 'bakit lumulutang ang yelo?'), isTrue);
      expect(KnowledgeSearch.unnamedScope('la9.basic_ice.define', 'ano ang Tagalog ng ice?'), isFalse);
      expect(KnowledgeSearch.unnamedScope('la6.en_dense.define', 'what does dense mean'), isFalse);
      expect(KnowledgeSearch.unnamedScope('la8.saw_putok_sa_buho.define', 'kailan pumutok ang pinatubo'), isTrue);
      expect(KnowledgeSearch.unnamedScope('la3.balat.define', 'ano ang balat'), isFalse);
    });

    test('lamang ang bansang binanggit', () {
      const uae = 'hi4.emergency_the_united_arab_emirates.what';
      expect(KnowledgeSearch.scopeFactor(uae, 'emergency number sa dubai'), KnowledgeSearch.namedFactor);
      expect(KnowledgeSearch.scopeFactor(uae, 'emergency number sa japan'), KnowledgeSearch.unnamedFactor);
      expect(KnowledgeSearch.scopeFactor('sc1.cell.define', 'ano ang cell'), 1);
    });

    test('"Tagalog" lang ang natira → hindi sure', () {
      expect(KnowledgeSearch.onlyLanguageName(KnowledgeSearch.buildTerms(['tagalog'])), isTrue);
      expect(KnowledgeSearch.onlyLanguageName(KnowledgeSearch.buildTerms(['tagalog', 'window'])), isFalse);
    });
  });
}
