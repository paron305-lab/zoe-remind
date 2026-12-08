import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/core/constants/storage_constants.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/database.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/database/repositories/example_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/memory/example_bank.dart';

/// Takbuhin:  flutter test test/memory/example_bank_test.dart
///
/// Z3 — example bank:
///   • PURE: pagpili (cosine ≥ minSim, parehong wika muna, boost ng 👍),
///     MMR (walang halos pareho), ayos (pinakakahawig sa HULI), style line,
///     "salamat" / "hindi yan", at kung ano ang pwedeng matutunan.
///   • DATABASE (totoong SQLite sa PC, sariling temp folder): 👍 / "salamat" /
///     👎 / report, walang doble, OFF memory → walang save, limit 200.
/// Pekeng e5 (maliit na vector) — walang model.
void main() {
  Float32List v(List<double> x) => Float32List.fromList(x);

  BankExample ex(
    String user,
    List<double> vec, {
    String lang = 'taglish',
    BankSource source = BankSource.like,
    double score = 1,
    String reply = '',
  }) =>
      BankExample(
        userText: user,
        reply: reply.isEmpty ? 'sagot sa $user' : reply,
        lang: lang,
        source: source,
        score: score,
        vec: v(vec),
      );

  final q = v([1, 0, 0]);

  group('choose (pagpili)', () {
    // cosine sa q: A 0.999 · B ≈ A (halos pareho) · C 0.90 · D 0.95 (English) · E 0.50
    final a = ex('A', [1, 0.05, 0]);
    final b = ex('B', [1, 0.06, 0]);
    final c = ex('C', [0.9, 0.436, 0]);
    final d = ex('D', [0.95, 0, 0.312], lang: 'en');
    final e = ex('E', [0.5, 0.866, 0]);

    test('2 halimbawa, walang halos pareho, pinakakahawig sa HULI', () {
      final r = ExampleBank.choose(q, [a, b, c, d, e], 'taglish', k: 2);
      expect([for (final s in r) s.example.userText], ['C', 'A']);
      expect(r.last.sim, greaterThan(r.first.sim));
    });

    test('Z4c-fix: default = 1 halimbawa lang (ang pinakakahawig)', () {
      expect(ExampleBank.maxExamples, 1);
      final r = ExampleBank.choose(q, [a, b, c, d, e], 'taglish');
      expect([for (final s in r) s.example.userText], ['A']);
    });

    test('mababa sa minSim → hindi kasama', () {
      final r = ExampleBank.choose(q, [e], 'taglish');
      expect(r, isEmpty);
    });

    test('parehong wika muna; kulang → kahit anong wika', () {
      final r = ExampleBank.choose(q, [c, d], 'taglish', k: 2);
      expect({for (final s in r) s.example.userText}, {'C', 'D'});
      final onlyEn = ExampleBank.choose(q, [a, b, c, d], 'en', k: 2);
      expect(onlyEn.map((s) => s.example.userText), contains('D'));
    });

    test('👍 ng user ay nananalo sa seed kapag halos pareho ang lapit', () {
      final seed = ex('seed', [0.95, 0.312, 0], source: BankSource.seed, score: 0.5);
      final liked = ex('liked', [0.93, 0.368, 0], score: 3);
      final r = ExampleBank.choose(q, [seed, liked], 'taglish', k: 1);
      expect(r.single.example.userText, 'liked');
    });

    test('walang vector / ibang laki ng vector → nilalaktawan', () {
      const noVec = BankExample(userText: 'x', reply: 'y');
      final wrongDims = ex('w', [1, 0]);
      expect(ExampleBank.choose(q, [noVec, wrongDims], 'taglish'), isEmpty);
    });

    test('k = 0 → wala', () {
      expect(ExampleBank.choose(q, [a], 'taglish', k: 0), isEmpty);
    });
  });

  group('mmr', () {
    test('laktaw ang halos pareho (≥ 0.97) sa napili na', () {
      double pair(int i, int j) => (i + j == 1) ? 0.99 : 0.1;
      expect(ExampleBank.mmr([0.9, 0.89, 0.5], pair, 2), [0, 2]);
    });

    test('mas iba-iba ang pinipili kapag pareho ang lapit', () {
      // 1 ay malapit sa 0 (0.9), 2 ay malayo (0.1) — halos pareho ang relevance.
      double pair(int i, int j) => ({i, j}.containsAll([0, 1])) ? 0.9 : 0.1;
      expect(ExampleBank.mmr([0.95, 0.94, 0.93], pair, 2), [0, 2]);
    });

    test('walang laman → walang napili', () {
      expect(ExampleBank.mmr(const [], (_, __) => 0, 2), isEmpty);
    });
  });

  group('styleOf', () {
    test('kulang sa 3 👍 → wala', () {
      expect(ExampleBank.styleOf(['Pahinga ka muna 💜', 'Kaya mo yan!']), isNull);
    });

    test('maiikli at may emoji', () {
      final s = ExampleBank.styleOf([
        'Pahinga ka muna 💜',
        'Kaya mo yan, AC 😊',
        'Nandito lang ako 💜',
      ])!;
      expect(s, startsWith('Style the user likes:'));
      expect(s, contains('very short'));
      expect(s, contains('one emoji'));
      expect(s, isNot(contains('po')));
    });

    test('"po" at walang emoji', () {
      final s = ExampleBank.styleOf([
        'Magpahinga po muna kayo, nandito lang po ako para makinig sa inyo ngayong gabi',
        'Kaya po ninyo iyan, isa-isa lang po tayo sa mga gagawin ninyo ngayong araw na ito',
        'Salamat po sa pagkuwento, masaya po ako na kinausap ninyo ako ngayon dito',
      ])!;
      expect(s, contains('says "po"'));
      expect(s, contains('no emoji'));
      expect(s, contains('short'));
    });
  });

  group('ackOf ("salamat" / "hindi yan")', () {
    test('nagustuhan → +1', () {
      for (final t in ['salamat!', 'haha', 'hahahaha', 'thank you po', 'oo nga', '💜', 'aww ang sweet', 'thanks zoe ❤️']) {
        expect(ExampleBank.ackOf(t), 1, reason: t);
      }
    });

    test('mali / hindi nagustuhan → −1', () {
      for (final t in ['hindi yan', 'mali', 'huh', 'ano daw', 'weird', "that's not it"]) {
        expect(ExampleBank.ackOf(t), -1, reason: t);
      }
    });

    test('hindi malinaw / bagong usapan / tanong → 0', () {
      for (final t in [
        'ok',
        'sige',
        'malinis na ang kwarto',
        'salamat, pero paano ko gagawin yung report?',
        'salamat sa lahat pero kailangan ko pang mag-review ng notes ko mamaya',
        '',
      ]) {
        expect(ExampleBank.ackOf(t), 0, reason: t);
      }
    });
  });

  group('canLearn', () {
    test('karaniwang malasakit → oo', () {
      expect(ExampleBank.canLearn('pagod na ako', 'Pahinga ka muna ha 💜'), isTrue);
    });

    test('crisis / HarmGuard / pera / health / numero / walang laman → hindi', () {
      expect(ExampleBank.canLearn('gusto ko nang mamatay', 'Nandito lang ako 💜'), isFalse);
      expect(ExampleBank.canLearn('papatayin ko siya', 'Huminga ka muna.'), isFalse);
      expect(ExampleBank.canLearn('masakit ulo ko', 'Uminom ka ng gamot ha'), isFalse);
      expect(ExampleBank.canLearn('wala akong pera', 'Mag-loan ka muna'), isFalse);
      expect(ExampleBank.canLearn('pagod ako', 'Tawagan mo ako sa 09171234567'), isFalse);
      expect(ExampleBank.canLearn('pagod ako', ''), isFalse);
      expect(ExampleBank.canLearn('pagod ako', 'a' * 300), isFalse);
    });
  });

  test('langOf', () {
    expect(ExampleBank.langOf(ZoeLanguage.english), 'en');
    expect(ExampleBank.langOf(ZoeLanguage.tagalog), 'tl');
    expect(ExampleBank.langOf(ZoeLanguage.both), 'taglish');
  });

  test('seeds: may tatlong wika, pumapasa sa canLearn, walang [ ] sa sagot', () {
    final langs = {for (final s in ExampleSeeds.all) s.lang};
    expect(langs, {'taglish', 'tl', 'en'});
    for (final s in ExampleSeeds.all) {
      expect(s.isSeed, isTrue);
      expect(ExampleBank.canLearn(s.userText, s.reply), isTrue, reason: s.reply);
      expect(s.reply, isNot(contains('[')));
      expect(s.reply.length, lessThan(200));
    }
  });

  // ─────────────────────────────── database ───────────────────────────────

  group('database', () {
    late Database db;
    final settings = SettingsRepository();
    final repo = ExampleRepository();

    /// Pekeng e5: "pagod / tired" → [1,0,0], "saya / happy" → [0,1,0], iba → [0,0,1].
    var embedOn = true;
    Future<Float32List?> embed(String text) async {
      if (!embedOn) return null;
      final t = text.toLowerCase();
      if (t.contains('pagod') || t.contains('tired')) return v([1, 0, 0]);
      if (t.contains('saya') || t.contains('happy')) return v([0, 1, 0]);
      return v([0, 0, 1]);
    }

    ExampleBank bank({List<BankExample> seeds = const []}) => ExampleBank(
          repo: repo,
          embed: embed,
          model: () => 'test-e5',
          memoryOn: settings.isLongTermMemoryOn,
          seeds: seeds,
        );

    setUpAll(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dir = Directory.systemTemp.createTempSync('zoe_examples_');
      await databaseFactory.setDatabasesPath(dir.path);
      db = await ZoeDatabase.instance.database;
    });

    setUp(() async {
      embedOn = true;
      await settings.setLongTermMemory(true);
      await db.delete(StorageConstants.exampleBankTable);
    });

    test('v19 (+ v20, v21): may example_bank table', () async {
      expect(await db.getVersion(), 21);
      final cols = (await db.rawQuery('PRAGMA table_info(${StorageConstants.exampleBankTable})'))
          .map((c) => c['name'] as String)
          .toSet();
      expect(cols, containsAll(['user_text', 'reply', 'facts', 'lang', 'source', 'score', 'vec', 'model']));
    });

    test('👍 → naka-save, may vector at facts', () async {
      final r = await bank().like(
        userText: 'pagod na ako',
        reply: 'Pahinga ka muna ha 💜',
        facts: '[mood] user: tired 1 · zoe: gentle',
      );
      expect(r, RateResult.saved);
      final e = (await repo.all()).single;
      expect(e.source, BankSource.like);
      expect(e.score, 1);
      expect(e.facts, contains('[mood]'));
      expect(e.vec, isNotNull);
      expect(e.model, 'test-e5');
    });

    test('parehong sagot → +1 lang, walang doble', () async {
      final b = bank();
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna ha 💜');
      await b.like(userText: 'pagod na pagod', reply: '  pahinga ka muna ha 💜 ');
      final all = await repo.all();
      expect(all, hasLength(1));
      expect(all.single.score, 2);
    });

    test('"salamat" → implicit 0.3; 👍 pagkatapos → nagiging like', () async {
      final b = bank();
      await b.implicit(userText: 'pagod na ako', reply: 'Pahinga ka muna ha 💜');
      var e = (await repo.all()).single;
      expect(e.source, BankSource.implicit);
      expect(e.score, closeTo(0.3, 1e-9));
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna ha 💜');
      e = (await repo.all()).single;
      expect(e.source, BankSource.like);
      expect(e.score, closeTo(1.3, 1e-9));
    });

    test('👎 → binubura (score ≤ 0); 2 👍 + 👎 → natitira ang 1', () async {
      final b = bank();
      await b.like(userText: 'pagod', reply: 'Pahinga ka muna 💜');
      await b.dislike('Pahinga ka muna 💜');
      expect(await repo.count(), 0);

      await b.like(userText: 'pagod', reply: 'Kaya mo yan 💜');
      await b.like(userText: 'pagod', reply: 'Kaya mo yan 💜');
      await b.dislike('Kaya mo yan 💜');
      expect((await repo.all()).single.score, 1);
    });

    test('👎 sa hindi naka-save → walang bagong row (hindi tinatabi ang ayaw)', () async {
      expect(await bank().dislike('Hindi ko nagustuhan'), RateResult.removed);
      expect(await repo.count(), 0);
    });

    test('report / "hindi yan" → forget → bura agad', () async {
      final b = bank();
      await b.like(userText: 'pagod', reply: 'Pahinga ka muna 💜');
      await b.like(userText: 'pagod', reply: 'Pahinga ka muna 💜');
      await b.forget('Pahinga ka muna 💜');
      expect(await repo.count(), 0);
    });

    test('OFF ang long-term memory → walang save, at seeds lang ang pinipili', () async {
      final b = bank(seeds: [
        BankExample(userText: 'tired seed', reply: 'Seed reply 💜', source: BankSource.seed, score: 0.5),
      ]);
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna 💜');
      await settings.setLongTermMemory(false);
      expect(await b.like(userText: 'pagod ulit', reply: 'Iba pang sagot 💜'), RateResult.off);
      expect(await repo.count(), 1);
      final picked = await b.pick('pagod ako', language: ZoeLanguage.both);
      expect(picked.map((e) => e.reply), ['Seed reply 💜']);
    });

    test('crisis / pera → skipped, walang save', () async {
      final b = bank();
      expect(await b.like(userText: 'gusto ko nang mamatay', reply: 'Nandito ako 💜'), RateResult.skipped);
      expect(await b.like(userText: 'wala akong pera', reply: 'Mag-loan ka muna'), RateResult.skipped);
      expect(await repo.count(), 0);
    });

    test('pick: kahawig na 👍 ang napipili; iba ang paksa → wala', () async {
      final b = bank();
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna 💜');
      await b.like(userText: 'ang saya ko', reply: 'Yay! 😊');
      final tired = await b.pick('pagod ako ngayon', language: ZoeLanguage.both);
      expect(tired.map((e) => e.reply), ['Pahinga ka muna 💜']);
      final other = await b.pick('ano ulam natin', language: ZoeLanguage.both);
      expect(other, isEmpty);
      expect(ExampleBank.lastPick.note, contains('walang'));
    });

    test('pick: walang e5 → wala (static na halimbawa ang gagamitin)', () async {
      final b = bank();
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna 💜');
      embedOn = false;
      expect(await b.pick('pagod ako', language: ZoeLanguage.both), isEmpty);
      expect(ExampleBank.lastPick.note, contains('walang e5'));
    });

    test('pick: walang vector pa (na-save habang walang e5) → ginagawa pagpili', () async {
      final b = bank();
      embedOn = false;
      await b.like(userText: 'pagod na ako', reply: 'Pahinga ka muna 💜');
      expect((await repo.all()).single.vec, isNull);
      embedOn = true;
      final picked = await b.pick('pagod ako', language: ZoeLanguage.both);
      expect(picked, hasLength(1));
      expect((await repo.all()).single.vec, isNotNull);
    });

    test('style line: 3 👍 → may linya; OFF memory → wala', () async {
      final b = bank();
      expect(await b.styleLine(), isNull);
      await b.like(userText: 'pagod', reply: 'Pahinga ka muna 💜');
      await b.like(userText: 'saya', reply: 'Yay, ang saya! 😊');
      await b.like(userText: 'pagod ulit', reply: 'Kaya mo yan 💜');
      expect(await b.styleLine(), contains('very short'));
      await settings.setLongTermMemory(false);
      expect(await b.styleLine(), isNull);
    });

    test('limit: hanggang 200 — nabubura ang pinakamahina', () async {
      for (var i = 0; i < ExampleRepository.maxRows + 5; i++) {
        await repo.insert(BankExample(
          userText: 'm$i',
          reply: 'r$i',
          score: i < 5 ? 0.1 : 1,
        ));
      }
      final all = await repo.all();
      expect(all, hasLength(ExampleRepository.maxRows));
      expect(all.map((e) => e.reply), isNot(contains('r0')));
    });
  });
}