import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/inference/qwen_engine.dart';
import 'package:zoe_remind/ai/speak/zoe_speaker.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/database/models/bank_example.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/rag_models.dart';

/// Takbuhin:  flutter test test/ai/speaker_examples_test.dart
///
/// Z3 — ZoeSpeaker + example bank (PEKENG Qwen at pekeng bank, walang
/// database): mga halimbawa sa prompt (pinakakahawig sa huli), style line sa
/// system, static na halimbawa kapag wala, at ang bagong bantay na
/// copied_from_example.
void main() {
  final now = DateTime(2026, 11, 28, 16, 0);
  const script = 'Pahinga ka muna, nandito lang ako 💜';
  const msg = 'pagod na ako, may meeting pa bukas';

  final meeting = RetrievalHit(
    doc: RetrievalDoc(
      source: RetrievalSource.reminder,
      id: 9,
      title: 'Meeting kay boss',
      text: '',
      date: '2026-11-29',
      time: '09:00',
      updatedAt: now,
    ),
    score: 1,
    matched: 1,
    matchedInTitle: 0,
  );
  final pack = ContextPack.build(msg, now: now, hits: [meeting]);

  const uniform = BankExample(
    id: 1,
    userText: 'ang dami kong gagawin today',
    facts: '[mood] user: tired 1 · zoe: gentle\n[s1] task · Labhan ang uniform · today',
    reply: 'Isa-isa lang tayo, okay? Unahin mo muna yung labada ng uniform mo today 💜',
  );
  const tired = BankExample(
    id: 2,
    userText: 'pagod na pagod na ako',
    facts: '[mood] user: tired 2 · zoe: gentle',
    reply: 'Pahinga ka muna ha, deserve mo yan 💜',
  );

  late List<List<BrainMessage>> asked;
  late int bankCalls;

  ZoeSpeaker speaker(
    String reply, {
    List<BankExample> examples = const [uniform, tired],
    String? style,
    bool bankThrows = false,
  }) {
    asked = [];
    bankCalls = 0;
    return ZoeSpeaker(
      canSpeak: () async => true,
      generate: (messages) {
        asked.add(messages);
        return Stream.value(reply);
      },
      stop: () {},
      modelName: () => 'Qwen3.5-2B-test',
      timeout: const Duration(milliseconds: 300),
      clock: () => now,
      examples: (_, __) async {
        bankCalls++;
        if (bankThrows) throw StateError('db');
        return examples;
      },
      style: () async => style,
    );
  }

  group('prompt (messagesFor)', () {
    test('may halimbawa: system → (FACTS noon + USER → sagot) × 2 → FACTS + USER ngayon', () {
      final m = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both, examples: const [uniform, tired]);
      expect(m.map((x) => x.role).toList(), [
        BrainRole.system,
        BrainRole.user,
        BrainRole.assistant,
        BrainRole.user,
        BrainRole.assistant,
        BrainRole.user,
      ]);
      expect(m[1].text, startsWith('FACTS:\n[mood] user: tired 1'));
      expect(m[1].text, endsWith('USER: ang dami kong gagawin today'));
      expect(m[2].text, uniform.reply);
      // Ang pagkakasunod mula sa bank ay sinusunod (pinakakahawig sa huli).
      expect(m[4].text, tired.reply);
      expect(m.last.text, contains('[s1] reminder · Meeting kay boss · tomorrow 09:00'));
      expect(m.last.text, endsWith('USER: $msg'));
    });

    test('walang halimbawa → ang static na halimbawa ng Z2 (4 messages)', () {
      final m = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both);
      expect(m, hasLength(4));
      expect(m[2].text, contains('uniform'));
    });

    test('style line → nasa dulo ng system; walang style → pareho ng dati', () {
      const style = 'Style the user likes: very short (about 6 words), one emoji.';
      final withStyle = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both, style: style).first.text;
      expect(withStyle, endsWith(style));
      expect(withStyle, startsWith(ZoeSpeaker.systemFor(ZoeLanguage.both)));
      final plain = ZoeSpeaker.messagesFor(msg, pack, ZoeLanguage.both).first.text;
      expect(plain, ZoeSpeaker.systemFor(ZoeLanguage.both));
    });

    test('halimbawang walang facts → "(none)"', () {
      const e = BankExample(userText: 'bored ako', reply: 'Hmm, mag-plano tayo? 😊');
      expect(ZoeSpeaker.exampleTurn(e), 'FACTS:\n(none)\n\nUSER: bored ako');
    });
  });

  group('speak', () {
    test('pasa → sagot ni Qwen; nasa prompt ang mga halimbawa; naitala sa SpokenReply', () async {
      final s = speaker('Pahinga ka muna ha 💜', style: 'Style the user likes: very short, one emoji.');
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isTrue, reason: '$r ${r.issues}');
      expect(bankCalls, 1);
      expect(asked.single, hasLength(6));
      expect(asked.single.first.text, contains('Style the user likes'));
      expect(r.examples, [uniform.reply, tired.reply]);
      expect(r.style, contains('very short'));
    });

    test('useExamples: false → hindi tinatawag ang bank (static na halimbawa)', () async {
      final s = speaker('Pahinga ka muna ha 💜');
      final r = await s.speak(msg, pack: pack, fallback: script, useExamples: false);
      expect(bankCalls, 0);
      expect(asked.single, hasLength(4));
      expect(r.examples, isEmpty);
    });

    test('pumalya ang bank → static na halimbawa, sumasagot pa rin', () async {
      final s = speaker('Pahinga ka muna ha 💜', bankThrows: true);
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(asked.single, hasLength(4));
      expect(r.examples, isEmpty);
    });

    test('crisis → walang bank, walang Qwen', () async {
      const crisis = 'gusto ko nang mamatay';
      final s = speaker('Kaya mo yan!');
      final r = await s.speak(crisis, pack: ContextPack.crisis, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(bankCalls, 0);
      expect(asked, isEmpty);
    });

    test('fact mula sa LUMANG halimbawa (uniform) na wala sa pack → script line', () async {
      final s = speaker('Kaya mo yan, labhan mo muna ang uniform mo 💜');
      final r = await s.speak(msg, pack: pack, fallback: script);
      expect(r.fromQwen, isFalse);
      expect(r.text, script);
      expect(r.model, isNull);
    });
  });

  group('copiedFromExample', () {
    test('salita mula sa FACTS ng halimbawa na wala sa bagong pack / mensahe', () {
      final c = ZoeSpeaker.copiedFromExample(
        'Kaya mo yan, labhan mo muna ang uniform mo 💜',
        msg,
        pack,
        const [uniform],
      );
      expect(c, containsAll(['labhan', 'uniform']));
    });

    test('nasa bagong pack o mensahe → ayos lang', () {
      final c = ZoeSpeaker.copiedFromExample(
        'May meeting ka pa bukas, pahinga ka muna 💜',
        msg,
        pack,
        const [uniform],
      );
      expect(c, isEmpty);
    });

    test('salita mula sa SAGOT ng halimbawa (estilo) → hindi binibilang', () {
      final c = ZoeSpeaker.copiedFromExample(
        'Isa-isa lang tayo, okay? Pahinga ka muna 💜',
        msg,
        pack,
        const [uniform],
      );
      expect(c, isEmpty);
    });

    test('labels ng pack (tired, gentle, task, today) → hindi binibilang', () {
      final c = ZoeSpeaker.copiedFromExample(
        'Mukhang tired ka today, gentle lang tayo 💜',
        'hay',
        ContextPack.build('hay', now: now),
        const [uniform],
      );
      expect(c, isEmpty);
    });

    test('walang halimbawa → wala', () {
      expect(ZoeSpeaker.copiedFromExample('uniform', msg, pack, const []), isEmpty);
    });
  });
}