import 'package:zoe_remind/ai/parser/crisis_guard.dart';
import 'package:zoe_remind/ai/safety/harm_guard.dart';
import 'package:zoe_remind/ai/safety/medical_guard.dart';
import 'package:zoe_remind/features/chat/models/chat_entry.dart';

/// chat-2 — Isang palitan: ang sinabi ng user at ang sinagot ni Zoe.
class TalkTurn {
  const TalkTurn(this.you, this.zoe);
  final String you;
  final String zoe;

  int get length => you.length + zoe.length;

  @override
  String toString() => '$you → $zoe';
}

/// chat-2 — Ang huling palitan na ibinibigay kay Qwen, para alam niya kung ano
/// ang pinag-uusapan. PURE (walang database, walang Qwen).
///
/// Dati, ang kasalukuyang mensahe lang ang nakikita ni Qwen, kaya hindi niya
/// maintindihan ang "bakit naman?" o "what do you mean?".
///
/// HINDI kasama (kailanman):
///   • emergency, hotline, mapanganib na mensahe — code lang ang humahawak;
///   • laman ng notes / schedule (AnswerEntry) at mga card;
///   • palitang mas matanda sa [window];
///   • mga palitang nauna sa isang emergency (bagong simula pagkatapos noon).
class TalkTurns {
  TalkTurns._();

  /// Pinakamaraming palitan.
  static const maxTurns = 3;

  /// Haba bawat panig (letra) bago putulin.
  static const youChars = 110;
  static const zoeChars = 130;

  /// Mas matanda rito → ibang usapan na.
  static const window = Duration(minutes: 30);

  /// Kabuuang haba (letra) ayon sa karaniwang bilis ni Qwen sa phone na ito.
  /// Bawat ~4 letra ay isang token na babasahin niya bago sumagot.
  static int budgetFor(Duration? typical) {
    if (typical == null || typical <= const Duration(seconds: 7)) return 420;
    if (typical <= const Duration(seconds: 12)) return 260;
    return 150;
  }

  /// Mga palitan sa [entries] (luma → bago), hindi kasama ang huling mensahe ng
  /// user na sasagutin pa lang.
  static List<TalkTurn> of(List<ChatEntry> entries, {required DateTime now}) {
    final out = <TalkTurn>[];
    // Ang huling mensahe ng user ay ang sasagutin.
    var end = entries.length;
    while (end > 0) {
      final e = entries[end - 1];
      end--;
      if (e is TextEntry && !e.fromZoe) break;
    }
    var said = <String>[]; // mga bubble ni Zoe sa palitang ito (bago → luma)
    var private = false; // may card o laman ng notes → laktawan ang palitan
    for (final e in entries.take(end).toList().reversed) {
      if (now.difference(e.at) > window) break;
      if (e is TextEntry && !e.fromZoe) {
        if (_unsafe(e.text)) break;
        if (said.isNotEmpty && !private) {
          out.add(TalkTurn(_cut(e.text, youChars), _cut(said.reversed.join(' '), zoeChars)));
        }
        said = [];
        private = false;
        if (out.length == maxTurns) break;
        continue;
      }
      if (e is ConfirmEntry || e is AnswerEntry) private = true;
      final text = _zoeText(e);
      if (text != null && _emergency.hasMatch(text)) break;
      if (text != null) said.add(text);
    }
    return out.reversed.toList();
  }

  /// Pinakabagong palitan na kasya sa [budget] (letra). Laging may isa kung mayroon.
  static List<TalkTurn> fit(List<TalkTurn> turns, int budget) {
    final out = <TalkTurn>[];
    var used = 0;
    for (final t in turns.reversed) {
      if (out.isNotEmpty && used + t.length > budget) break;
      out.add(t);
      used += t.length;
    }
    return out.reversed.toList();
  }

  static final _emergency = RegExp(r'\b(?:911|1553|117|hotline)\b', caseSensitive: false);

  static bool _unsafe(String text) =>
      CrisisGuard.matches(text) || MedicalGuard.matches(text) || HarmGuard.check(text) != null;

  /// null = hindi salita ni Zoe (card, notes, listahan ng natatandaan).
  static String? _zoeText(ChatEntry e) => switch (e) {
        TextEntry(:final text) => text.contains('\n') ? null : text,
        ClarifyEntry(:final question) => question,
        KnowledgeAnswerEntry(:final text) => text,
        _ => null,
      };

  static String _cut(String text, int max) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length <= max) return t;
    final part = t.substring(0, max);
    // Sa dulo ng pangungusap kung kaya; kung hindi, sa dulo ng salita.
    final stop = part.lastIndexOf(RegExp(r'[.!?]\s'));
    if (stop > max ~/ 2) return part.substring(0, stop + 1);
    final space = part.lastIndexOf(' ');
    return '${part.substring(0, space > 0 ? space : max).trimRight()}…';
  }
}
