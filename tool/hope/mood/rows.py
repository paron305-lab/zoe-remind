"""ZoeHope H5b-2 — katulong ng events.py at quiet.py.

Sa dalawang file na iyon, bawat linya ay magkakatabing (English, Tagalog,
Taglish), para makita agad kung pareho ang ibig sabihin. Ginagawa ito ng
[by_lang] na kapareho ng anyo ng heavy.py / light.py:

    lines[wika][<tono> o "any"][style] = [linya, …]

Kapag may biro ang linya: (humor, English, Tagalog, Taglish).
"""

LANGS = ("english", "tagalog", "both")
STYLES = ("default", "malambing", "diretso")


def _cell(rows: list, i: int) -> list:
    """Ika-[i] na wika ng bawat hilera. May 4 na laman = may tag ng biro."""
    out = []
    for r in rows:
        if len(r) == 4:
            out.append((r[0], r[1 + i]))
        elif len(r) == 3:
            out.append(r[i])
        else:
            raise ValueError(f"dapat 3 wika: {r}")
    return out


def by_lang(rows: dict) -> dict:
    """{tono: {style: [(en, tl, mix)]}} → {wika: {tono: {style: [linya]}}}"""
    return {lang: {tone: {st: _cell(styles[st], i) for st in STYLES}
                   for tone, styles in rows.items()}
            for i, lang in enumerate(LANGS)}


def users(rows: dict) -> dict:
    """{tono: (en, tl, mix)} → {wika: {tono: halimbawa}}"""
    return {lang: {tone: r[i] for tone, r in rows.items()} for i, lang in enumerate(LANGS)}


def phrases(rows: list) -> dict:
    """[(en, tl, mix)] → {wika: [parirala]}"""
    return {lang: [r[i] for r in rows] for i, lang in enumerate(LANGS)}


def openers(rows: dict) -> dict:
    """{mood: {style: [(en, tl, mix)]}} → {wika: {style: {mood: [simula]}}}"""
    return {lang: {st: {mood: [r[i] for r in styles[st]] for mood, styles in rows.items()}
                   for st in STYLES}
            for i, lang in enumerate(LANGS)}