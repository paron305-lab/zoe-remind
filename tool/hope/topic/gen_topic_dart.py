"""ZoeHope H2a + H4b — isinusulat ang Dart mula sa Python prototype (iisang source).

    python tool/hope/topic/gen_topic_dart.py

  • lib/ai/hope/topic_rules.dart        → dalawang bahaging GENERATED:
        GENERATED 2 — topics, stop, other, first, zero, ties (H4b)
        GENERATED   — RULES ng topic_proto.py
  • lib/ai/hope/bench/topic_bench_data.dart → dev / hold1 / hold2 (bench_sets.py + bench_w2.py)

Pagkatapos: python tool/hope/topic/topic_proto.py at flutter test test/hope/ — dapat pareho ang numero.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from topic_proto import RULES, ROOT, STOP, OTHER, FIRST, ZERO, TIES  # noqa: E402
from bench_sets import TOPICS, NONE, CMD_START, H, H2  # noqa: E402

RULES_DART = ROOT / "lib" / "ai" / "hope" / "topic_rules.dart"
BENCH_DART = ROOT / "lib" / "ai" / "hope" / "bench" / "topic_bench_data.dart"
BEGIN = "    // ── GENERATED: python tool/hope/topic/gen_topic_dart.py (huwag i-edit dito) ──\n"
END = "    // ── END GENERATED ──"
BEGIN2 = "  // ── GENERATED 2: python tool/hope/topic/gen_topic_dart.py (huwag i-edit dito) ──\n"
END2 = "  // ── END GENERATED 2 ──"


def raw(pat: str) -> str:
    """Python regex → Dart raw string r"…" (bawal ang ")."""
    if '"' in pat:
        raise SystemExit(f'may " sa pattern (hindi kaya ng r"…"): {pat}')
    return f'r"{pat}"'


def rules_block() -> str:
    out = []
    for topic, rules in RULES.items():
        out.append(f"    '{topic}': [")
        for pat, w in rules:
            ws = {"fp3": "TopicRule.firstPerson3", "fp2": "TopicRule.firstPerson2"}.get(w, str(w))
            out.append(f'      TopicRule({raw(pat)}, {ws}),')
        out.append("    ],")
    return "\n".join(out) + "\n"


def q1(s: str) -> str:
    """Dart string na may ' sa loob → "…"; kung wala → '…'."""
    return f'"{s}"' if "'" in s else f"'{s}'"


def block2() -> str:
    topics = ", ".join(f"'{t}'" for t in RULES)
    stop = sorted(STOP)
    lines = [
        "  /// Ang 14 na topic (Wave 1 + Wave 2), pareho ng pagkakasunod sa RULES ng",
        "  /// topic_proto.py — ito rin ang ayos kapag pantay ang iskor.",
        f"  static const topics = [{topics}];",
        "",
        "  /// Mga salitang hindi binibilang sa FTS / pagkukumpara ng phrase.",
        "  static const stop = {",
    ]
    row = []
    for w in stop:
        row.append(q1(w))
        if len(", ".join(row)) > 96:
            lines.append("    " + ", ".join(row) + ",")
            row = []
    if row:
        lines.append("    " + ", ".join(row) + ",")
    lines += [
        "  };",
        "",
        "  /// Tungkol sa ibang tao (\"my mom\", \"si kuya\", \"yung kapatid ko\").",
        f"  static final other = RegExp({raw(OTHER.pattern)});",
        "",
        "  /// Tungkol sa user mismo.",
        f"  static final first = RegExp({raw(FIRST.pattern)});",
        "",
        "  /// Topic → 0 kapag tumama (\"I'll be back\" ≠ comeback, \"work out\" ≠ trabaho…).",
        "  static final zero = <String, RegExp>{",
    ]
    for topic, rx in ZERO:
        lines.append(f"    '{topic}': RegExp({raw(rx)}),")
    lines += ["  };", "", "  /// Magkalapit na topic (H4b) — tingnan ang [TopicTie].", "  static final ties = <TopicTie>["]
    for w, l, need, bad in TIES:
        b = "" if bad is None else f", {raw(bad)}"
        lines.append(f"    TopicTie('{w}', '{l}', {raw(need)}{b}),")
    lines.append("  ];")
    return "\n".join(lines) + "\n"


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("$", "\\$") + '"'


def bench_dart() -> str:
    L = ["""// GENERATED: python tool/hope/topic/gen_topic_dart.py (source: tool/hope/topic/bench_sets.py + bench_w2.py)
// ZoeHope H2a + H4b — topic bench (gaya ng R0 RAG bench). 14 topics.
//
// Tatlong set, LAHAT bagong mensahe (wala sa phrase bank):
//   • [topicBenchDev]   843 topic + 87 none — dito NI-TUNE ang keywords (kaya mataas).
//   • [topicBenchHold1] 142 topic + 23 none — nakita na rin habang nag-tune (kontaminado).
//   • [topicBenchHold2] 140 topic + 25 none — HINDI pinag-tune-an: ito ang tapat na sukat.
// Ang mga utos ("remind me…") ay wala rito — sa ChatRouter iyon (H2b).

/// Isang tanong sa bench. [topic] null = walang topic (dapat hindi sigurado).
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


def replace_block(s: str, begin: str, end: str, body: str) -> str:
    i = s.index(begin) + len(begin)
    j = s.index(end)
    return s[:i] + body + s[j:]


def main() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    s = RULES_DART.read_text(encoding="utf-8")
    s = replace_block(s, BEGIN2, END2, block2())
    s = replace_block(s, BEGIN, END, rules_block())
    RULES_DART.write_text(s, encoding="utf-8", newline="\n")
    BENCH_DART.write_text(bench_dart(), encoding="utf-8", newline="\n")
    n = sum(len(r) for r in RULES.values())
    print(f"✔ {RULES_DART.relative_to(ROOT).as_posix()}: {len(RULES)} topics · {n} rules · "
          f"{len(TIES)} ties · {BENCH_DART.relative_to(ROOT).as_posix()}")


if __name__ == "__main__":
    main()