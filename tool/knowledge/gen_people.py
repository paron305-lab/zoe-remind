#!/usr/bin/env python3
"""Zoe Knowledge H6d-2b — GE8 mga tao ng bawat bansa: kasalukuyang pinuno, kilalang tao, pambansang bayani.

Takbuhin (mula sa project root, PAGKATAPOS ng gen_world_places.py at gen_ph_physical.py):
    python tool/knowledge/gen_people.py
    python tool/knowledge/check_knowledge.py

Binabasa: tool/knowledge/people_data.py (hand-checked) + mga pangalan ng bansa (gen_world_geo).
Sinusulat: assets_src/knowledge/geography/ge8_people.json

Mga patakaran (plan §4b): pinuno = as_of 2026-12, "Noong Disyembre 2026…", may paalalang puwedeng nagbago;
kilalang tao = facts lang (sino, kailan, bakit kilala); walang hatol sa pinagtatalunang gobyerno.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import gen_world_places as W   # noqa: E402
import people_data as P        # noqa: E402

slug, dedup, join_en, join_tl = W.slug, W.dedup, W.join_en, W.join_tl
E = W.entry
AS_OF = P.AS_OF
CHANGE_EN = 'Leaders can change; this was checked in December 2026.'
CHANGE_TL = 'Puwedeng magbago ang pinuno; sinuri ito noong Disyembre 2026.'

# Sino ang "leader" kapag may hiwalay na pinuno ng estado at gobyerno
LEADER_IS_HOG_PRES = set('DEU ITA AUT IND ISR IRL GRC PRT HUN CZE SVK SVN HRV EST LVA FIN ISL MLT ALB ARM GEO MKD MNE BGR '
                         'PAK BGD NPL SGP TTO DMA BRB FJI MUS VUT IRQ ETH POL CPV TLS TGO MDA STP SRB'.split()) - {'SRB'}
LEADER_IS_HOS_MON = set('QAT KWT BHR SWZ JOR MAR MCO VAT'.split())
MONARCH = {'King', 'Queen', 'Emperor', 'Grand Duke', 'Prince', 'Co-Princes', 'Pope', 'Sultan', 'Emir', 'Captains Regent'}


def load_taken():
    W.load_taken()
    for p in ('ge4_world_physical', 'ge5_ph_physical', 'ge6_map', 'ge7_world_cities'):
        f = W.OUT / f'{p}.json'
        if f.exists():
            for e in json.loads(f.read_text(encoding='utf-8'))['entries']:
                for q in e['q']['en'] + e['q']['tl']:
                    W.TAKEN.add(W.qnorm(q))


def tl_title(t):
    return P.TITLE_TL.get(t, t)


def with_note(a_en, a_tl, n_en, n_tl):
    """Idagdag ang tala sa sagot kung kasya; kung hindi, sa 'more'."""
    if n_en and len(a_en) + len(n_en) < 299 and len(a_tl) + len(n_tl) < 299:
        return a_en + ' ' + n_en, a_tl + ' ' + n_tl, {'en': CHANGE_EN, 'tl': CHANGE_TL}
    more = {'en': (n_en + ' ' if n_en else '') + CHANGE_EN, 'tl': (n_tl + ' ' if n_tl else '') + CHANGE_TL}
    return a_en, a_tl, more


HS_TL = {'AND': 'ang Obispo ng Urgell (Josep-Lluís Serrano Pentinat) at ang Presidente ng France (Emmanuel Macron)',
         'BIH': 'isang tatlong-miyembrong presidency nina Denis Bećirović, Željka Cvijanović at Željko Komšić'}


def leaders(disp):
    out = []
    for iso in W.G.STATES:
        hs_t, hs_n, hg_t, hg_n, n_en, n_tl = P.LEADERS[iso]
        en, bare0, tl = disp[iso]
        s = slug(bare0)
        bare = en if en.startswith('the ') else bare0     # sa tanong: "the Philippines"
        hs_n = hs_n[:-1] if hs_n.endswith('.') else hs_n
        gg = None
        if n_en.startswith('GG:'):
            gg, n_en, n_tl = n_en[3:], '', ''
        kw = [bare0, tl, hs_n.split(' (')[0], 'leader', 'pinuno']
        hs_low = hs_t.lower()
        # ── isang pinuno lang ──
        if hg_t is None:
            plural = hs_t in ('Co-Princes', 'Co-Presidents', 'Captains Regent')
            if iso == 'CHE':
                a_en = f'As of December 2026, Switzerland is led by {hs_n}.'
                a_tl = 'Noong Disyembre 2026, pinamumunuan ang Switzerland ng pitong-miyembrong Federal Council; si Guy Parmelin ang presidente nito para sa 2026.'
            elif iso == 'HTI':
                a_en = 'As of December 2026, Haiti has no president; Prime Minister Alix Didier Fils-Aimé leads the country.'
                a_tl = 'Noong Disyembre 2026, walang presidente ang Haiti; si Punong Ministro Alix Didier Fils-Aimé ang namumuno sa bansa.'
                n_en = n_en.replace('Haiti has no president. ', '')
                n_tl = n_tl.replace('Walang presidente ang Haiti. ', '')
            elif plural:
                a_en = f'As of December 2026, the {hs_low} of {en} are {hs_n}.'
                a_tl = f'Noong Disyembre 2026, ang {tl_title(hs_t)} ng {tl} ay sina {hs_n.replace(" and ", " at ")}.'
            else:
                both = ' He is both head of state and head of government.' if hs_t in ('President', 'Acting President') else ''
                both_tl = ' Siya ang pinuno ng estado at ng gobyerno.' if both else ''
                if iso in ('MEX', 'NAM', 'SUR', 'PER', 'CRI', 'TZA', 'VEN', 'MHL'):
                    both = both.replace('He is', 'She is')
                a_en = f'As of December 2026, the {hs_low} of {en} is {hs_n}.{both}'
                a_tl = f'Noong Disyembre 2026, ang {tl_title(hs_t).lower() if hs_t == "President" else tl_title(hs_t)} ng {tl} ay si {hs_n}.{both_tl}'
            a_en, a_tl, more = with_note(a_en, a_tl, n_en, n_tl)
            title_q = {'Co-Princes': 'co-princes', 'Captains Regent': 'captains regent', 'Federal Council': 'president',
                       'Prime Minister (acting head)': 'prime minister', 'Co-Presidents': 'president'}.get(hs_t, hs_low.split(' (')[0])
            q_en = [f'Who is the leader of {bare}?', f'Who {"are" if plural else "is"} the {title_q} of {bare}?', f'Who runs {bare}?', f'Who is the head of state of {bare}?']
            if hs_t in ('Sultan',) or iso in ('BRN', 'OMN'):
                q_en.append(f'Who is the prime minister of {bare}?')
            if hs_t in ('Acting President', 'Transitional President'):
                q_en.append(f'Who is the president of {bare}?')
            q_tl = [f'Sino ang pinuno ng {tl}?', f'Sino ang {"pangulo" if "President" in hs_t else tl_title(hs_t).split(" (")[0].lower()} ng {tl}?']
            out.append(E(f'ge8.{s}_leader.who', f'{s}_leader', 'who', q_en, q_tl, a_en, a_tl, kw + [hs_t], ['wikipedia'], as_of=AS_OF, more=more))
            continue
        # ── pinuno ng estado ──
        lead_hos = (hs_t not in MONARCH and iso not in LEADER_IS_HOG_PRES) or iso in LEADER_IS_HOS_MON or iso in ('IRN', 'AFG', 'CHN', 'PRK', 'VNM', 'LAO', 'CUB')
        title_q = {'Co-Princes': 'co-prince', 'Presidency': 'president', 'Supreme Leader': 'supreme leader'}.get(hs_t, hs_low.split(' (')[0])
        if gg:
            a_en = f'As of December 2026, the head of state of {en} is King Charles III. He is represented in the country by Governor-General {gg}.'
            a_tl = f'Noong Disyembre 2026, si Haring Charles III ang pinuno ng estado ng {tl}. Kinakatawan siya sa bansa ni Governor-General {gg}.'
            q_en = [f'Who is the head of state of {bare}?', f'Who is the king of {bare}?', f'Who is the governor-general of {bare}?']
            q_tl = [f'Sino ang pinuno ng estado ng {tl}?', f'Sino ang hari ng {tl}?']
            kw += ['Charles III', 'Governor-General', gg]
        elif iso in ('LCA',):
            a_en = f'As of December 2026, the head of state of {en} is King Charles III, represented by a governor-general.'
            a_tl = f'Noong Disyembre 2026, si Haring Charles III ang pinuno ng estado ng {tl}, kinakatawan ng isang governor-general.'
            q_en = [f'Who is the head of state of {bare}?', f'Who is the king of {bare}?']
            q_tl = [f'Sino ang pinuno ng estado ng {tl}?', f'Sino ang hari ng {tl}?']
        else:
            if hs_t in ('Co-Princes', 'Presidency'):
                a_en = f'As of December 2026, the head of state of {en} is {hs_n}.'
                a_tl = f'Noong Disyembre 2026, ang pinuno ng estado ng {tl} ay {HS_TL.get(iso, hs_n)}.'
            else:
                a_en = f'As of December 2026, the {hs_low} of {en} is {hs_n}.'
                a_tl = f'Noong Disyembre 2026, ang {tl_title(hs_t).lower() if hs_t in ("President", "King") else tl_title(hs_t)} ng {tl} ay si {hs_n}.'
            q_en = [f'Who is the {title_q} of {bare}?', f'Who is the head of state of {bare}?']
            q_tl = [f'Sino ang {"pangulo" if hs_t == "President" else tl_title(hs_t).split(" (")[0].lower()} ng {tl}?', f'Sino ang pinuno ng estado ng {tl}?']
            if hs_t in ('King', 'Queen', 'Emperor', 'Sultan', 'Emir', 'Grand Duke', 'Prince'):
                q_en.append(f'Who rules {bare}?')
        if lead_hos:
            q_en.insert(0, f'Who is the leader of {bare}?')
            q_tl.insert(0, f'Sino ang pinuno ng {tl}?')
        note_hs = (n_en, n_tl) if (lead_hos or iso in ('IRN', 'AND', 'BIH', 'LIE', 'LUX', 'NOR', 'MYS', 'SWZ', 'TGO', 'EST', 'KHM')) else ('', '')
        a1, a2, more = with_note(a_en, a_tl, *note_hs)
        out.append(E(f'ge8.{s}_head_of_state.who', f'{s}_head_of_state', 'who', q_en, q_tl, a1, a2, kw + [hs_t], ['wikipedia'], as_of=AS_OF, more=more))
        # ── pinuno ng gobyerno ──
        hg_low = hg_t.lower().split(' (')[0]
        title_g = {'Taoiseach (Prime Minister)': 'taoiseach', 'Premier': 'premier', 'Chancellor': 'chancellor',
                   'President of the Council of Ministers': 'president of the council of ministers', 'Minister of State': 'minister of state',
                   'Head of Government': 'head of government', 'Chair of the Council of Ministers': 'chair of the council of ministers',
                   'President of the Governorate': 'president of the governorate', 'President': 'president'}.get(hg_t, hg_low)
        a_en = f'As of December 2026, the {hg_t.lower() if not hg_t.startswith("Taoiseach") else "Taoiseach (prime minister)"} of {en} is {hg_n}, the head of government.'
        if iso == 'IRN':
            a_en = f'As of December 2026, the president of Iran is {hg_n}. He heads the government, under the supreme leader.'
        a_tl = f'Noong Disyembre 2026, ang {tl_title(hg_t)} ng {tl} ay si {hg_n}, ang pinuno ng gobyerno.'
        if iso == 'IRN':
            a_tl = f'Noong Disyembre 2026, ang pangulo ng Iran ay si {hg_n}. Siya ang pinuno ng gobyerno, sa ilalim ng supreme leader.'
        q_en = [f'Who is the {title_g} of {bare}?', f'Who is the head of government of {bare}?']
        q_tl = [f'Sino ang {tl_title(hg_t).split(" (")[0].lower()} ng {tl}?', f'Sino ang pinuno ng gobyerno ng {tl}?']
        if hg_t.startswith(('Prime Minister', 'Taoiseach', 'Premier', 'Chancellor', 'President of the Council')) and title_g != 'prime minister':
            q_en.append(f'Who is the prime minister of {bare}?')
        if not lead_hos:
            q_en.insert(0, f'Who is the leader of {bare}?')
            q_tl.insert(0, f'Sino ang pinuno ng {tl}?')
        note_hg = ('', '') if note_hs[0] else (n_en, n_tl)
        a1, a2, more = with_note(a_en, a_tl, *note_hg)
        out.append(E(f'ge8.{s}_head_of_government.who', f'{s}_head_of_government', 'who', q_en, q_tl, a1, a2,
                     [bare0, tl, hg_n, hg_t, 'prime minister', 'punong ministro'], ['wikipedia'], as_of=AS_OF, more=more))
    return out


# ─────────────────────────── kilalang tao ───────────────────────────
def span(b, d):
    def one(y):
        c = y.startswith('c')
        y = y[1:] if c else y
        n = int(y)
        return c, n
    if not b and d:
        c, n = one(d)
        return f'died {n}', f'namatay {n}'
    cb, nb = one(b)
    pre_en, pre_tl = ('c. ', 'mga ') if cb else ('', '')
    if not d:
        return f'born {nb}', f'ipinanganak {nb}'
    cd, nd = one(d)
    if nb < 0:
        return f'{pre_en}{-nb}–{-nd} BC', f'{pre_tl}{-nb}–{-nd} BK'
    if nd < 1000 and nb < 1000:
        return f'{pre_en}{nb}–{nd}', f'{pre_tl}{nb}–{nd}'
    return f'{pre_en}{nb}–{nd}', f'{pre_tl}{nb}–{nd}'


ORDINALS = ('first ', 'founding ', 'second ', 'third ', 'fourth ')
FORMER = {'Óscar Arias': ('former president', 'dating presidente'), 'Ellen Johnson Sirleaf': ('former president', 'dating presidente'),
          'Joyce Banda': ('former president', 'dating presidente'), 'Mohamed Nasheed': ('former president', 'dating presidente'),
          'Vigdís Finnbogadóttir': ('former president', 'dating presidente'), 'Mahathir Mohamad': ('former prime minister', 'dating punong ministro'),
          'George Weah': ('football player and former president', 'manlalaro ng football at dating presidente'),
          'Fiamē Naomi Mataʻafa': ('former prime minister', 'dating punong ministro'),
          'Lech Wałęsa': ('labor leader and former president', 'pinuno ng manggagawa at dating presidente'),
          'Evo Morales': ('former president', 'dating presidente')}


# May sariling entry na sa k1 packs — kasama pa rin sa listahan ng bansa, pero walang dobleng entry
# (dalawang halos magkaparehong sagot → walang malinaw na panalo → hindi "sure").
K1_HAS = {'José Rizal', 'Andrés Bonifacio', 'Albert Einstein', 'Alexander the Great', 'Galileo Galilei', 'Gregor Mendel',
          'Mahatma Gandhi', 'Marie Curie', 'Napoleon Bonaparte', 'Nelson Mandela', 'Hammurabi', 'Johannes Gutenberg',
          'Dmitri Mendeleev'}   # Mendeleev: nasa sc2.periodic_table; inaagaw ng pangalan niya ang "sino si Mendel"


def people(disp):
    out, by_iso, seen = [], {}, {}
    rows = [ln.split('|') for ln in P.PEOPLE_TXT.strip().splitlines() if ln.strip()]
    for r in rows:
        iso, name = r[0], r[1]
        by_iso.setdefault(iso, [])
        if name not in by_iso[iso]:
            by_iso[iso].append(name)
        if r[4] == '—' or name in seen or name in K1_HAS:
            continue
        seen[name] = iso
        _, _, b, d, role_en, role_tl, k_en, k_tl = r
        en, bare, tl = disp[iso]
        living = not d
        sp_en, sp_tl = span(b, d)
        verb = 'is' if living else 'was'
        if name in FORMER:
            role_en, role_tl = FORMER[name]
        if role_en.startswith(ORDINALS):
            verb = 'was'
        if role_en.startswith(ORDINALS):
            r_en = f'the {role_en} of {en}'
            r_tl = f'{role_tl} ng {tl}'
        else:
            art = 'an' if role_en[0].lower() in 'aeiou' else 'a'
            r_en = f'{art} {role_en}'
            r_tl = role_tl
        a_en = f'{name} ({sp_en}) {verb} {r_en}, known for {k_en}.'
        a_tl = f'Si {name} ({sp_tl}) ay {r_tl}, kilala sa {k_tl}.'
        if len(a_en) > 300 or len(a_tl) > 300:
            sys.exit(f'mahaba: {name}')
        q_en = [f'Who {verb} {name}?', f'What is {name} known for?', f'Tell me about {name}']
        q_tl = [f'Sino si {name}?', f'Ano ang kilala kay {name}?']
        out.append(E(f'ge8.{slug(name)}.who', slug(name), 'who', q_en, q_tl, a_en, a_tl,
                     [name, bare, tl, role_en.split(' and ')[0]] + name.split()[-1:], ['wikipedia']))
    for iso, gid, name, qe, qt, ae, at in P.GROUPS:
        by_iso.setdefault(iso, []).append(name)
        out.append(E(f'ge8.{gid}.who', gid, 'who', qe, qt, ae, at, [name, disp[iso][1]], ['wikipedia']))
    # listahan bawat bansa
    for iso in W.G.STATES:
        names = dedup(by_iso.get(iso, []))
        if not names:
            continue
        en, bare0, tl = disp[iso]
        s = slug(bare0)
        bare = en if en.startswith('the ') else bare0
        a_en = f'Some well-known people linked to {en}: {join_en(names)}.'
        a_tl = f'Ilan sa mga kilalang tao na kaugnay ng {tl}: {join_tl(names)}.'
        out.append(E(f'ge8.{s}_famous_people.who', f'{s}_famous_people', 'who',
                     [f'Who are famous people from {bare}?', f'Famous people from {bare}', f'Who is the most famous person from {bare}?'],
                     [f'Sino ang mga sikat na tao mula sa {tl}?', f'Sikat na tao sa {tl}'],
                     a_en, a_tl, [bare0, tl, 'famous people', 'sikat'] + names[:5], ['wikipedia']))
    return out


def heroes(disp):
    out = []
    for iso, name, ae, at in P.HEROES:
        if iso == 'PHL':     # ph9.national_hero.who (k1)
            continue
        en, bare0, tl = disp[iso]
        s = slug(bare0)
        bare = en if en.startswith('the ') else bare0
        out.append(E(f'ge8.{s}_national_hero.who', f'{s}_national_hero', 'who',
                     [f'Who is the national hero of {bare}?', f'Who is the father of the nation of {bare}?', f'Who founded {bare}?'],
                     [f'Sino ang pambansang bayani ng {tl}?', f'Sino ang ama ng bansa ng {tl}?'],
                     ae, at, [bare0, tl, name, 'national hero', 'pambansang bayani', 'father of the nation'], ['wikipedia']))
    return out


# Ibang tawag sa bansa ("USA", "UK", "Amerika", "England") → sa tanong at keywords ng mga pinuno.
LEADER_AKA = {     # ISO: (EN, TL)
    'USA': (['the USA', 'America'], ['Amerika', 'US']), 'GBR': (['the UK', 'England'], ['UK', 'Inglatera']),
    'ARE': (['the UAE'], ['UAE']), 'KOR': (['Korea'], ['Korea']), 'RUS': (['Russia'], ['Rusya']), 'PHL': (['the Philippines'], ['Pilipinas']),
}


def add_aliases(entries, disp):
    for e in entries:
        if not e:
            continue
        for iso, (aka_en, aka_tl) in LEADER_AKA.items():
            if not e['id'].startswith((f'ge8.{slug(disp[iso][1])}_leader', f'ge8.{slug(disp[iso][1])}_head_of')):
                continue
            hog = '_head_of_government' in e['id']
            king = iso in ('GBR',) and not hog
            t_en = 'king' if king else ('prime minister' if hog else 'president')
            t_tl = 'hari' if king else ('prime minister' if hog else 'presidente')
            qe = [f'Who is the {t_en} of {a}?' for a in aka_en]
            qt = [f'Sino ang {t_tl} ng {a}?' for a in aka_tl]
            e['q']['en'] = dedup(e['q']['en'][:3] + qe)[:5]
            e['q']['tl'] = dedup(qt + e['q']['tl'])[:3]
            e['keywords'] = dedup(e['keywords'] + [a.replace('the ', '') for a in aka_en] + aka_tl + [t_en, t_tl])
    return entries


def main():
    load_taken()
    disp, _ = W.load_countries()
    entries = [e for e in add_aliases(leaders(disp), disp) + people(disp) + heroes(disp) if e]
    W.write('ge8_people', entries, 'H6d-2b — generated by tool/knowledge/gen_people.py. Leaders checked against the Wikipedia list of current '
                                   'heads of state and government and news (Dec 21, 2026); notable people and national heroes hand-written '
                                   'in own words. Facts only, no verdicts on contested governments.')
    if W.SKIPPED:
        print(f'  laktaw: {len(W.SKIPPED)} — {", ".join(W.SKIPPED[:20])}')


if __name__ == '__main__':
    main()