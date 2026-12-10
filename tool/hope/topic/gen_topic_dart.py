"""ZoeHope H2a — isinusulat ang Dart mula sa Python prototype (iisang source).

    python tool/hope/topic/gen_topic_dart.py

  • lib/ai/hope/topic_rules.dart        → ang bahaging GENERATED (RULES ng topic_proto.py)
  • lib/ai/hope/bench/topic_bench_data.dart → dev / hold1 / hold2 (bench_sets.py)

Pagkatapos: python tool/hope/topic/topic_proto.py at flutter test test/hope/ — dapat pareho ang numero.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from topic_proto import RULES, ROOT  # noqa: E402
from bench_sets import TOPICS, NONE, CMD_START, H, H2  # noqa: E402

RULES_DART = ROOT / "lib" / "ai" / "hope" / "topic_rules.dart"
BENCH_DART = ROOT / "lib" / "ai" / "hope" / "bench" / "topic_bench_data.dart"
BEGIN = "    // ── GENERATED: python tool/hope/topic/gen_topic_dart.py (huwag i-edit dito) ──\n"
END = "    // ── END GENERATED ──"


def rules_block() -> str:
    out = []
    for topic, rules in RULES.items():
        out.append(f"    '{topic}': [")
        for pat, w in rules:
            if '"' in pat:
                raise SystemExit(f'may " sa pattern (hindi kaya ng r"…"): {pat}')
            ws = {"fp3": "TopicRule.firstPerson3", "fp2": "TopicRule.firstPerson2"}.get(w, str(w))
            out.append(f'      TopicRule(r"{pat}", {ws}),')
        out.append("    ],")
    return "\n".join(out) + "\n"


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("$", "\\$") + '"'


def bench_dart() -> str:
    L = ["""// GENERATED: python tool/hope/topic/gen_topic_dart.py (source: tool/hope/topic/bench_sets.py)
// ZoeHope H2a — topic bench (gaya ng R0 RAG bench).
//
// Tatlong set, LAHAT bagong mensahe (wala sa phrase bank):
//   • [topicBenchDev]   300 topic + 50 none — dito NI-TUNE ang keywords (kaya mataas).
//   • [topicBenchHold1]  50 topic + 15 none — nakita na rin habang nag-tune (kontaminado).
//   • [topicBenchHold2]  50 topic + 15 none — HINDI pinag-tune-an: ito ang tapat na sukat.
// Ang mga utos ("remind me…") ay wala rito — sa ChatRouter iyon (H2b).

/// Isang tanong sa bench. [topic] null = walang Wave 1 topic (dapat hindi sigurado).
class TopicCase {
  const TopicCase(this.text, this.topic, [this.lang = '']);
  final String text;
  final String? topic;

  /// 'e' / 't' / 'b' (English / Tagalog / Taglish) — para sa ulat lang.
  final String lang;
}
""", "const topicBenchDev = <TopicCase>["]
    for t, by in TOPICS.items():
        for lang, msgs in by.items():
            for m in msgs:
                L.append(f"  TopicCase({q(m)}, '{t}', '{lang}'),")
    for i, (m, lang) in enumerate(NONE):
        if i < CMD_START:
            L.append(f"  TopicCase({q(m)}, null, '{lang}'),")
    L.append("];\n")
    for name, data in (("topicBenchHold1", H), ("topicBenchHold2", H2)):
        L.append(f"const {name} = <TopicCase>[")
        for m, t in data:
            L.append(f"  TopicCase({q(m)}, {'null' if t is None else repr(t)}),")
        L.append("];\n")
    return "\n".join(L)


def main() -> None:
    s = RULES_DART.read_text(encoding="utf-8")
    i = s.index(BEGIN) + len(BEGIN)
    j = s.index(END)
    RULES_DART.write_text(s[:i] + rules_block() + s[j:], encoding="utf-8")
    BENCH_DART.write_text(bench_dart(), encoding="utf-8")
    n = sum(len(r) for r in RULES.values())
    print(f"✔ {RULES_DART.relative_to(ROOT)}: {n} rules · {BENCH_DART.relative_to(ROOT)}")


if __name__ == "__main__":
    main()