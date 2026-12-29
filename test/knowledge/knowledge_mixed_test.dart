import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_answer.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_compare.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_detector.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_parts.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_repo.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_shorthand.dart';
import 'package:zoe_remind/ai/knowledge/knowledge_vectors.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/knowledge/knowledge_mixed_test.dart
///
/// Polish 2b (totoong zoe_knowledge.db): text-speak, kuwento + tanong, listahan,
/// paghahambing, checker, at e5 vectors (pekeng vector dito; ang totoong e5 ay
/// sinusukat ng tool/knowledge/build_knowledge_vectors.py).
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late KnowledgeRepo repo;
  late KnowledgeAnswerer k;

  setUpAll(() {
    repo = KnowledgeRepo(dbPath: File('assets/zoe_knowledge.db').absolute.path);
    k = KnowledgeAnswerer(repo);
  });
  tearDownAll(() => repo.close());

  Future<List<String>> mixed(String q) async => [for (final p in (await k.mixed(q))?.pieces ?? const <KnowledgePiece>[]) p.item.uid];

  Future<String?> single(String q) async {
    final ask = KnowledgeDetector.read(q);
    if (ask == null || ask.personal) return null;
    final h = await repo.search(ask, limit: 1);
    return h.isNotEmpty && h.first.sure ? h.first.item.uid : null;
  }

  test('text-speak → buong salita, tanong lang ang ginagalaw', () {
    expect(KnowledgeShorthand.expand('wat is dna'), 'what is dna');
    expect(KnowledgeShorthand.expand('y is the sky blue'), 'why is the sky blue');
    expect(KnowledgeShorthand.expand('cno c bonifacio'), 'sino si bonifacio');
    expect(KnowledgeShorthand.expand('anu b ung inflation'), 'ano ba yung inflation');
    expect(KnowledgeShorthand.expand('san francisco'), 'san francisco');
    expect(KnowledgeShorthand.expand('what does bet mean'), 'what does bet mean');
  });

  test('text-speak → tamang sagot', () async {
    expect(await single('wat is dna'), 'sc1.dna.what');
    expect(await single('pno mag budget'), 'fl1.budget.how');
    expect(await single('bkt asul ang langit'), 'sc3.sky_blue.why');
  });

  test('"tayo / us" sa pangkalahatan ay hindi personal; sariling plano ay personal', () {
    expect(KnowledgeDetector.read('how do vaccines protect us')!.personal, isFalse);
    expect(KnowledgeDetector.read('bakit tayo humihikab')!.personal, isFalse);
    expect(KnowledgeDetector.read('ano ang plano natin bukas')?.personal ?? true, isTrue);
    expect(KnowledgeDetector.read('ano ang wifi password ko')!.personal, isTrue);
  });

  test('kuwento + tanong → ang paksa ng kuwento', () async {
    expect(await mixed('may assignment ako tungkol sa inflation, ano ba yun?'), ['fl7.inflation.define']);
    expect(await mixed('nagbabasa ako about black holes, what are they?'), ['sc5.black_hole.what']);
    expect(await mixed('hindi ko alam kung ano ang dna, ano ba yun?'), ['sc1.dna.what']);
    expect(await mixed("i don't know what photosynthesis is"), ['sc1.photosynthesis.what']);
  });

  test('damdamin / usapan → hindi tanong ng kaalaman', () async {
    for (final q in [
      'hindi ko alam kung ano ang gagawin ko', 'hindi ko alam kung ano ang pipiliin ko', "I don't know where to start",
      "I don't sleep enough", 'what if they find out I\'m not that good?', "how's life", 'bagong simula ito',
    ]) {
      expect(await mixed(q), isEmpty, reason: q);
      expect(await single(q), isNull, reason: q);
    }
  });

  test('listahan at hanggang 5 tanong', () async {
    final a = await k.mixed('ano ang dna, rna, at protein?');
    expect([for (final p in a!.pieces) p.item.uid], ['sc1.dna.what', 'sc1b.proteins.define']);
    expect(a.missing, ['ano ang rna']);
    expect(await mixed('ano ang capital ng japan, china, korea, thailand at vietnam?'), hasLength(5));
    expect(await mixed('what is gravity? what is inertia? what is friction? what is momentum?'), hasLength(4));
    expect(KnowledgeParts.maxParts, 5);
  });

  group('paghahambing (code, numero ng db)', () {
    Future<String?> say(String q, [ZoeLanguage lang = ZoeLanguage.tagalog]) async => (await k.mixed(q))?.compared?.call(lang);

    test('laki, tao, taas, haba, layo', () async {
      expect(await say('ano mas malaki, jupiter o saturn?'), 'Mas malaki ang Jupiter kaysa Saturn.');
      expect(await say('is canada bigger than china?', ZoeLanguage.english), 'Yes. Canada is bigger than China.');
      expect(await say('mas malaki ba ang china kaysa canada?'), 'Hindi. Mas malaki ang Canada kaysa China.');
      expect(await say('alin mas maraming tao, japan o pilipinas?'), 'Mas maraming tao sa Japan kaysa Pilipinas.');
      expect(await say('mas mataas ba ang mount everest kaysa mount apo?'), 'Oo. Mas mataas ang Mount Everest kaysa Mount Apo.');
      expect(await say('which is longer, the nile or the amazon?', ZoeLanguage.english), 'Nile is longer than Amazon.');
      expect(await say('which is closer to the sun, mars or venus?', ZoeLanguage.english), 'Venus is closer to the Sun than Mars.');
    });
    test('nasa sagot ang hatol at ang dalawang datos', () async {
      final a = await k.mixed('is canada bigger than china?');
      final t = KnowledgeAnswerer.compose(a!, ZoeLanguage.english).split('\n\n');
      expect(t, hasLength(3));
      expect(t[1], contains('9,980,000'));
      expect(t[2], contains('9,560,000'));
    });
    test('walang numero o magkaibang yunit → walang hatol', () async {
      expect(await say('mas malaki ba ang jupiter kaysa canada?'), isNull);
      expect(await say('mas masarap ba ang mangga kaysa saging?'), isNull);
      expect(KnowledgeCompare.measure(CompareBy.people, 'In 2025, Japan had about 123 million people.'), (123e6, 'people'));
    });
  });

  test('CHECKER: mas tiyak ang entry kaysa sa tinanong → hindi "sure"', () async {
    expect(await single('what is tesla'), isNull); // Tesla coil lang ang nasa db
    expect(await single('paano humihinga'), isNull); // isda / aso lang
    expect(await single('sino si mama'), isNull);
    expect(await single('ano ang algebra'), 'al0.algebra.define');
  });

  group('KnowledgeVectors', () {
    const dims = 4;
    ByteData blob(List<int> ids, List<List<double>> v) {
      final d = ByteData(12 + ids.length * (12 + dims));
      d.setUint32(0, 0x32564b5a, Endian.little);
      d.setInt32(4, ids.length, Endian.little);
      d.setInt32(8, dims, Endian.little);
      for (var i = 0; i < ids.length; i++) {
        final s = v[i].map((x) => x.abs()).reduce(max) / 127;
        d.setInt32(12 + i * 4, ids[i], Endian.little);
        d.setFloat32(12 + ids.length * 4 + i * 4, s, Endian.little);
        for (var j = 0; j < dims; j++) {
          d.setInt8(12 + ids.length * 12 + i * dims + j, (v[i][j] / s).round());
        }
      }
      return d;
    }

    KnowledgeVectors vec({bool enabled = true, String version = 'v1', double zAsk = 1.2, Float32List? q}) => KnowledgeVectors(
          info: () async => '{"enabled": $enabled, "knowledge": "$version", "model": "m", "z_ask": $zAsk, "z_chat": 9}',
          blob: () async => blob([11, 22, 33, 44], [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, .9, .1, 0]]),
          embed: (_) async => q ?? Float32List.fromList([1, 0, 0, 0]),
          model: 'm',
        );

    test('pinakamalapit muna', () async {
      final near = await vec().nearest('what is x', version: 'v1', asked: true);
      expect(near.first.id, 11);
      expect(near, hasLength(3));
    });
    test('kulang sa threshold / kuwentuhan → wala', () async {
      expect(await vec(zAsk: 5).nearest('what is x', version: 'v1', asked: true), isEmpty);
      expect(await vec().nearest('ang pulang planeta', version: 'v1', asked: false), isEmpty);
    });
    test('dalawang row ang isang entry → isang beses lang lumalabas', () async {
      final v = KnowledgeVectors(
        info: () async => '{"enabled": true, "knowledge": "v1", "model": "m", "z_ask": 0, "z_chat": 0}',
        blob: () async => blob([11, 22, 11], [[.9, .1, 0, 0], [0, 1, 0, 0], [1, 0, 0, 0]]),
        embed: (_) async => Float32List.fromList([1, 0, 0, 0]),
        model: 'm',
      );
      expect([for (final n in await v.nearest('what is x', version: 'v1', asked: true)) n.id], [11, 22]);
    });
    test('usapan, panlasa at presyo → hindi hinahanap', () {
      bool ok(String q, {bool asked = false}) => KnowledgeVectors.worth(q, asked: asked);
      expect(ok('yung sakit na galing sa lamok'), isTrue);
      expect(ok('the red planet'), isTrue);
      expect(ok('grabe ang dami kong trabaho'), isFalse);
      expect(ok('I failed the exam again'), isFalse);
      expect(ok('ano ang masarap na ulam', asked: true), isFalse);
      expect(ok('what is the meaning of osmosis', asked: true), isTrue);
    });
    test('OFF: hindi pumasa, ibang version, walang file → walang error', () async {
      expect(await vec(enabled: false).nearest('what is x', version: 'v1', asked: true), isEmpty);
      expect(await vec().nearest('what is x', version: 'v2', asked: true), isEmpty);
      final none = KnowledgeVectors(info: () async => throw StateError('wala'), blob: () async => ByteData(0), embed: (_) async => null, model: 'm');
      expect(await none.nearest('what is x', version: 'v1', asked: true), isEmpty);
      expect(none.note, startsWith('OFF'));
    });
  });
}