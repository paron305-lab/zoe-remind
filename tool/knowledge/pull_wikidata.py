#!/usr/bin/env python3
"""Zoe Knowledge H6d — kumukuha ng datos ng mga bansa + PH provinces/regions sa Wikidata.

Bakit sa PC mo: hindi maabot ni Claude ang query.wikidata.org (blocked sa shell niya).
Wikidata = CC0 → pwedeng gamitin nang buo (tier SHIP). Pero ang mga sagot sa packs ay
isinusulat pa rin sa sariling salita, at may as_of ang nagbabagong datos (populasyon).

Takbuhin (mula sa project root, Python 3.9+, walang pip install):
    python tool/knowledge/pull_wikidata.py            # lahat (~3–6 min, 1 s pahinga bawat query)
    python tool/knowledge/pull_wikidata.py --only countries
    python tool/knowledge/pull_wikidata.py --only ph
    python tool/knowledge/pull_wikidata.py --only world --api --fast   # ← GAMITIN ITO: i-download ang
                                                                 #   data ng 195 bansa + mga tao (~5–10 min)
    python tool/knowledge/pull_wikidata.py --only world --fast   # countries + pinuno
                                                                 #   + kilalang tao (QLever, ~5–15 min)
    python tool/knowledge/pull_wikidata.py --only world   # pareho, WDQS lang (mabagal)
    python tool/knowledge/pull_wikidata.py --only people  # kilalang tao lang (kung bumagsak sa world)
    python tool/knowledge/pull_wikidata.py --only places  # opsyonal: lungsod + physical (Natural Earth na ang gamit sa H6d-3)
    python tool/knowledge/pull_wikidata.py --dry-run  # ipakita lang ang mga query

Lalabas:
    assets_src/knowledge/raw/wikidata_YYYY-MM-DD.json   (o wikidata_world_YYYY-MM-DD.json, atbp.)
  + isang coverage report sa terminal (ilan ang may capital, populasyon, atbp.)
  Kapag may assets_src/knowledge/raw/psgc_*.json, ikukumpara rin ang PH provinces
  sa listahan ng PSA (dapat 82) at ipapakita ang hindi tugma.

Pagkatapos: i-commit ang raw file ("h6d raw wikidata") at i-push → babasahin ni Claude sa GitHub.
"""
from __future__ import annotations

import argparse
import datetime as dt
import gzip
import hashlib
import http.client
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW_DIR = ROOT / 'assets_src' / 'knowledge' / 'raw'
ENDPOINT = 'https://query.wikidata.org/sparql'
QLEVER = 'https://qlever.cs.uni-freiburg.de/api/wikidata'   # --fast: mas mabilis, timeout ≥ 600 s,
                                                            # datos mula sa lingguhang dump
USE_QLEVER = False
USE_API = False   # --api: i-download ang data ng bawat item (wbgetentities), walang mabigat na query
USER_AGENT = 'ZoeRemindKnowledge/1.0 (https://github.com/paron305-lab/zoe-remind; offline study app)'
PAUSE_S = 1.0
RETRIES = 3

PREFIXES = """PREFIX wd: <http://www.wikidata.org/entity/>
PREFIX wdt: <http://www.wikidata.org/prop/direct/>
PREFIX p: <http://www.wikidata.org/prop/>
PREFIX ps: <http://www.wikidata.org/prop/statement/>
PREFIX psn: <http://www.wikidata.org/prop/statement/value-normalized/>
PREFIX psv: <http://www.wikidata.org/prop/statement/value/>
PREFIX pq: <http://www.wikidata.org/prop/qualifier/>
PREFIX wikibase: <http://wikiba.se/ontology#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX schema: <http://schema.org/>
PREFIX skos: <http://www.w3.org/2004/02/skos/core#>
PREFIX hint: <http://www.bigdata.com/queryHints#>
"""

# 193 UN members + Vatican City (VAT) + State of Palestine (PSE) = 195, by ISO 3166-1 alpha-3.
# (Pinipili ang bansa sa ISO code para hindi mapasama ang "Kingdom of Denmark", "realm of the UK", atbp.)
STATES_ISO3 = '''
AFG AGO ALB AND ARE ARG ARM ATG AUS AUT AZE BDI BEL BEN BFA BGD BGR BHR BHS BIH BLR BLZ BOL BRA
BRB BRN BTN BWA CAF CAN CHE CHL CHN CIV CMR COD COG COL COM CPV CRI CUB CYP CZE DEU DJI DMA DNK
DOM DZA ECU EGY ERI ESP EST ETH FIN FJI FRA FSM GAB GBR GEO GHA GIN GMB GNB GNQ GRC GRD GTM GUY
HND HRV HTI HUN IDN IND IRL IRN IRQ ISL ISR ITA JAM JOR JPN KAZ KEN KGZ KHM KIR KNA KOR KWT LAO
LBN LBR LBY LCA LIE LKA LSO LTU LUX LVA MAR MCO MDA MDG MDV MEX MHL MKD MLI MLT MMR MNE MNG MOZ
MRT MUS MWI MYS NAM NER NGA NIC NLD NOR NPL NRU NZL OMN PAK PAN PER PHL PLW PNG POL PRK PRT PRY
PSE QAT ROU RUS RWA SAU SDN SEN SGP SLB SLE SLV SMR SOM SRB SSD STP SUR SVK SVN SWE SWZ SYC SYR
TCD TGO THA TJK TKM TLS TON TTO TUN TUR TUV TZA UGA UKR URY USA UZB VAT VCT VEN VNM VUT WSM YEM
ZAF ZMB ZWE
'''.split()
UN = 'Q1065'
PH_PROVINCE = 'Q24746'   # province of the Philippines
PH_REGION = 'Q24698'     # region of the Philippines

# (field, property, kind) — kind: item = may label EN/TL · qty = numero (normalized SI)
#                                  str = text · time = petsa
COUNTRY_PROPS = [
    ('capital', 'P36', 'item'),
    ('continent', 'P30', 'item'),
    ('official_language', 'P37', 'item'),
    ('currency', 'P38', 'item'),
    ('population', 'P1082', 'qty'),
    ('area_m2', 'P2046', 'qty'),           # normalized → m²; hatiin sa 1e6 para km²
    ('iso3', 'P298', 'str'),
    ('calling_code', 'P474', 'str'),
    ('driving_side', 'P1622', 'item'),
    ('highest_point', 'P610', 'item'),
    ('demonym', 'P1549', 'str'),           # EN/TL lang ang kinukuha (monolingual text)
    ('borders', 'P47', 'item'),            # sinasala sa listahan ng mga bansa lang
    ('inception', 'P571', 'time'),
    ('anthem', 'P85', 'item'),
    ('motto', 'P1451', 'str'),
    ('government', 'P122', 'item'),        # basic form of government (walang pangalan ng tao)
    ('religion', 'P3075', 'item'),         # opisyal / state religion lang (kaunti ang mayroon)
]
# H6d-2b — kasalukuyang pinuno (walang end time; may start date). 100% review bago isulat.
LEADER_PROPS = [
    ('head_of_state', 'P35', 'item'),
    ('head_of_government', 'P6', 'item'),
    ('office_head_of_state', 'P1906', 'item'),        # hal. "President of the Philippines"
    ('office_head_of_government', 'P1313', 'item'),   # hal. "Prime Minister of Japan"
]
# H6d-2b — kilalang tao: tao (Q5) na mamamayan (P27) ng bansa, ayon sa dami ng Wikipedia
# (sitelinks). Unang subok ≥ 40 sitelinks; kung kulang, 15, tapos 5 (maliliit na bansa).
PEOPLE_PER_COUNTRY = 12
PEOPLE_MIN_LINKS = (40, 15, 5)
PERSON_PROPS = [
    ('born', 'P569', 'time'),
    ('died', 'P570', 'time'),
    ('occupation', 'P106', 'item'),
    ('position_held', 'P39', 'item'),     # kasama ang may end time (dating presidente, atbp.)
    ('citizenship', 'P27', 'item'),
    ('gender', 'P21', 'item'),            # para sa tamang panghalip sa EN ("he/she")
]
# H6d-3 — lugar bawat bansa: (field, mga klase, sukat-prop, min normalized, ilan ang itatabi)
#   normalized: haba sa metro, area sa m², taas sa metro.
PLACE_KINDS = [
    ('cities', ['Q515', 'Q1637706', 'Q200250', 'Q1549591', 'Q5119', 'Q7930989', 'Q1093829',
                'Q494721', 'Q15284', 'Q3957', 'Q486972'], 'P1082', 100_000, 5),
    ('rivers', ['Q4022'], 'P2043', 200_000, 3),
    ('lakes', ['Q23397', 'Q131681'], 'P2046', 100e6, 3),
    ('mountains', ['Q8502', 'Q8072'], 'P2044', 1_000, 4),
    ('islands', ['Q23442'], 'P2046', 500e6, 3),
    ('deserts', ['Q8514'], 'P2046', 1e9, 2),
]
PH_PROPS = [
    ('capital', 'P36', 'item'),
    ('located_in', 'P131', 'item'),        # region ng province
    ('population', 'P1082', 'qty'),
    ('area_m2', 'P2046', 'qty'),
    ('inception', 'P571', 'time'),
    ('highest_point', 'P610', 'item'),
]
ELEVATION = ('elevation_m', 'P2044', 'qty')

RANK_ORDER = {'PreferredRank': 0, 'NormalRank': 1}


# ─────────────────────────────── SPARQL ───────────────────────────────
CACHE_FILE = ROOT / 'build' / 'wikidata_cache.jsonl'   # /build/ ay nasa .gitignore na
_cache: dict[str, list] | None = None


def _cache_load() -> dict[str, list]:
    global _cache
    if _cache is None:
        _cache = {}
        if CACHE_FILE.exists():
            for line in CACHE_FILE.read_text(encoding='utf-8').splitlines():
                k, _, v = line.partition('\t')
                if v:
                    _cache[k] = json.loads(v)
            print(f'  (cache: {len(_cache)} query na natapos na dati — hindi na uulitin)')
    return _cache


def _cache_put(key: str, rows: list) -> None:
    _cache_load()[key] = rows
    CACHE_FILE.parent.mkdir(parents=True, exist_ok=True)
    with CACHE_FILE.open('a', encoding='utf-8') as f:
        f.write(key + '\t' + json.dumps(rows, ensure_ascii=False, separators=(',', ':')) + '\n')


def run(query: str, dry: bool, soft: bool = False) -> list[dict] | None:
    """soft=True → 1 subok lang (hahatiin ng tumawag ang query kapag bumagsak).
    Bawat natapos na query ay naka-save sa build/wikidata_cache.jsonl → kapag pinatay mo
    at pinatakbo ulit, tuloy agad sa natigil."""
    q = PREFIXES + query
    if dry:
        print('\n' + query.strip() + '\n')
        return []
    key = hashlib.sha1(q.encode()).hexdigest()
    if key in _cache_load():
        return _cache[key]
    if USE_QLEVER:
        out = _post(QLEVER, '\n'.join(l for l in q.splitlines() if 'hint:' not in l), tries=1 if soft else 2, timeout=620)
        if out is not None:
            _cache_put(key, out)
            return out
        print('  ! QLever bumagsak sa query na ito → Wikidata (WDQS)', file=sys.stderr)
    out = _post(ENDPOINT, q, tries=1 if soft else RETRIES, timeout=65, soft=soft)
    if out is not None:
        _cache_put(key, out)
        time.sleep(PAUSE_S)
        return out
    if soft:
        return None
    raise SystemExit('Wikidata query failed.\n'
                     'Patakbuhin lang ulit ang parehong command — tuloy ito sa natigil (cache).')


def _post(endpoint: str, q: str, tries: int, timeout: int, soft: bool = False) -> list[dict] | None:
    data = urllib.parse.urlencode({'query': q}).encode()
    for attempt in range(tries):
        req = urllib.request.Request(endpoint, data=data, method='POST', headers={
            'User-Agent': USER_AGENT,
            'Accept': 'application/sparql-results+json',
            'Accept-Encoding': 'gzip',       # ~10× mas maliit → bihira nang maputol
            'Content-Type': 'application/x-www-form-urlencoded',
        })
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                raw = r.read()
                if r.headers.get('Content-Encoding') == 'gzip':
                    raw = gzip.decompress(raw)
            return json.loads(raw)['results']['bindings']
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError, json.JSONDecodeError,
                http.client.HTTPException, OSError, EOFError) as e:
            # HTTPException = hal. IncompleteRead (naputol); OSError = connection reset / timeout
            wait = 5 * (attempt + 1)
            if isinstance(e, urllib.error.HTTPError) and e.code == 429:
                wait = int(e.headers.get('Retry-After', 30))
            elif soft:
                wait = 2
            print(f'  ! {type(e).__name__}: {str(e)[:80]} — {"hahatiin" if soft else "subok ulit"} in {wait}s',
                  file=sys.stderr)
            time.sleep(wait)
    return None


def qid(uri: str) -> str:
    return uri.rsplit('/', 1)[-1]


def val(b: dict, k: str):
    return b[k]['value'] if k in b else None


def values_clause(var: str, ids: list[str]) -> str:
    return f'VALUES ?{var} {{ ' + ' '.join(f'wd:{i}' for i in ids) + ' }'


def fetch_labels(ids: list[str], dry: bool) -> dict[str, dict]:
    out: dict[str, dict] = {i: {} for i in ids}
    for chunk in chunks(ids, 150):
        rows = run(f"""
SELECT ?x ?l ?lang WHERE {{
  {values_clause('x', chunk)}
  ?x rdfs:label ?l . BIND(LANG(?l) AS ?lang) FILTER(?lang IN ("en", "tl", "mul"))
}}""", dry)
        for b in rows:
            out[qid(val(b, 'x'))][val(b, 'lang')] = val(b, 'l')
        # Wikidata "mul" = default label para sa lahat ng wika (maraming lugar na wala nang "en").
        for lab in out.values():
            if 'mul' in lab:
                lab.setdefault('en', lab['mul'])
        rows = run(f"""
SELECT ?x ?a WHERE {{
  {values_clause('x', chunk)}
  ?x skos:altLabel ?a . FILTER(LANG(?a) IN ("en", "tl"))
}}""", dry)
        for b in rows:
            out[qid(val(b, 'x'))].setdefault('alt', []).append(val(b, 'a'))
    return out


def fetch_descriptions(ids: list[str], dry: bool) -> dict[str, dict]:
    """Maikling paglalarawan (EN/TL) — gabay lang ni Claude, hindi kinokopya sa sagot."""
    out: dict[str, dict] = {}
    for chunk in chunks(ids, 150):
        for b in run(f"""
SELECT ?x ?d ?lang WHERE {{
  {values_clause('x', chunk)}
  ?x schema:description ?d . BIND(LANG(?d) AS ?lang) FILTER(?lang IN ("en", "tl"))
}}""", dry) or []:
            out.setdefault(qid(val(b, 'x')), {})[val(b, 'lang')] = val(b, 'd')
    return out


def fetch_prop(ids: list[str], prop: str, kind: str, dry: bool,
               current_only: bool = True) -> dict[str, list[dict]]:
    """Lahat ng hindi-deprecated na value ng prop, may rank + point in time + start/end.
    current_only=True → laktaw ang may end time (P582), hal. dating kabisera / dating pinuno."""
    out: dict[str, list[dict]] = {}
    if kind == 'item':
        sel, body = '?v ?ven ?vtl ?vmul', f"""?st ps:{prop} ?v .
  OPTIONAL {{ ?v rdfs:label ?ven FILTER(LANG(?ven) = "en") }}
  OPTIONAL {{ ?v rdfs:label ?vtl FILTER(LANG(?vtl) = "tl") }}
  OPTIONAL {{ ?v rdfs:label ?vmul FILTER(LANG(?vmul) = "mul") }}"""
    elif kind == 'qty':
        sel, body = '?v ?norm', f"""?st ps:{prop} ?v .
  OPTIONAL {{ ?st psn:{prop}/wikibase:quantityAmount ?norm }}"""
    elif kind == 'time':
        sel, body = '?v', f'?st ps:{prop} ?v .'
    else:  # str / monolingual
        sel, body = '?v ?vlang', f'?st ps:{prop} ?v . BIND(LANG(?v) AS ?vlang)'
    end_filter = 'FILTER NOT EXISTS { ?st pq:P582 ?e0 }' if current_only else ''
    todo = list(chunks(ids, 40))
    while todo:
        chunk = todo.pop(0)
        rows = run(f"""
SELECT ?x {sel} ?rank ?pit ?start ?end WHERE {{
  {values_clause('x', chunk)}
  ?x p:{prop} ?st . ?st wikibase:rank ?rank .
  FILTER(?rank != wikibase:DeprecatedRank)
  {end_filter}
  {body}
  OPTIONAL {{ ?st pq:P585 ?pit }}
  OPTIONAL {{ ?st pq:P580 ?start }}
  OPTIONAL {{ ?st pq:P582 ?end }}
}}""", dry, soft=len(chunk) > 1)
        if rows is None:          # naputol / timeout → hatiin sa dalawa at subukan ulit
            half = len(chunk) // 2
            print(f'  · hinati ang {len(chunk)} → {half} + {len(chunk) - half}', file=sys.stderr)
            todo[:0] = [chunk[:half], chunk[half:]]
            continue
        for b in rows:
            v = val(b, 'v')
            item = {'rank': qid(val(b, 'rank') or 'NormalRank'), 'pit': (val(b, 'pit') or '')[:10] or None,
                    'start': (val(b, 'start') or '')[:10] or None, 'end': (val(b, 'end') or '')[:10] or None}
            if kind == 'item':
                item.update(id=qid(v), en=val(b, 'ven') or val(b, 'vmul'), tl=val(b, 'vtl'))
            elif kind == 'qty':
                item['value'] = float(val(b, 'norm') or v)
            elif kind == 'time':
                item['value'] = v[:10]
            else:
                lang = val(b, 'vlang') or ''
                if lang and lang not in ('en', 'tl'):
                    continue
                item.update(value=v, lang=lang or None)
            out.setdefault(qid(val(b, 'x')), []).append(item)
    return out


def best(vals: list[dict] | None, many: bool) -> object:
    """Preferred rank muna; sa populasyon/area ang pinakabagong point in time."""
    if not vals:
        return [] if many else None
    top = min(RANK_ORDER.get(v['rank'], 1) for v in vals)
    vals = [v for v in vals if RANK_ORDER.get(v['rank'], 1) == top]
    vals.sort(key=lambda v: v.get('pit') or v.get('start') or '', reverse=True)
    seen, uniq = set(), []
    for v in vals:
        key = v.get('id') or (v.get('value'), v.get('lang'))
        if v.get('start') or v.get('end'):
            key = (key, v.get('start'), v.get('end'))   # P39: parehong posisyon, ibang termino
        if key in seen:
            continue
        seen.add(key)
        uniq.append({k: x for k, x in v.items() if k != 'rank' and x is not None})
    return uniq if many else uniq[0]


def chunks(xs: list, n: int):
    for i in range(0, len(xs), n):
        yield xs[i:i + n]



# ─────────────────────── API mode (file download, walang query) ───────────────────────
# ISO3 → Wikidata item. Galing sa h6draw pull (iso3 ng bawat item); Denmark = Q35,
# Netherlands = Q55 (ang bansa sa Europa, hindi ang buong Kingdom Q29999).
COUNTRY_QIDS = dict(x.split(':') for x in """
    AFG:Q889 AGO:Q916 ALB:Q222 AND:Q228 ARE:Q878 ARG:Q414 ARM:Q399 ATG:Q781 AUS:Q408 AUT:Q40
    AZE:Q227 BDI:Q967 BEL:Q31 BEN:Q962 BFA:Q965 BGD:Q902 BGR:Q219 BHR:Q398 BHS:Q778 BIH:Q225
    BLR:Q184 BLZ:Q242 BOL:Q750 BRA:Q155 BRB:Q244 BRN:Q921 BTN:Q917 BWA:Q963 CAF:Q929 CAN:Q16
    CHE:Q39 CHL:Q298 CHN:Q148 CIV:Q1008 CMR:Q1009 COD:Q974 COG:Q971 COL:Q739 COM:Q970 CPV:Q1011
    CRI:Q800 CUB:Q241 CYP:Q229 CZE:Q213 DEU:Q183 DJI:Q977 DMA:Q784 DNK:Q35 DOM:Q786 DZA:Q262
    ECU:Q736 EGY:Q79 ERI:Q986 ESP:Q29 EST:Q191 ETH:Q115 FIN:Q33 FJI:Q712 FRA:Q142 FSM:Q702
    GAB:Q1000 GBR:Q145 GEO:Q230 GHA:Q117 GIN:Q1006 GMB:Q1005 GNB:Q1007 GNQ:Q983 GRC:Q41 GRD:Q769
    GTM:Q774 GUY:Q734 HND:Q783 HRV:Q224 HTI:Q790 HUN:Q28 IDN:Q252 IND:Q668 IRL:Q27 IRN:Q794
    IRQ:Q796 ISL:Q189 ISR:Q801 ITA:Q38 JAM:Q766 JOR:Q810 JPN:Q17 KAZ:Q232 KEN:Q114 KGZ:Q813
    KHM:Q424 KIR:Q710 KNA:Q763 KOR:Q884 KWT:Q817 LAO:Q819 LBN:Q822 LBR:Q1014 LBY:Q1016 LCA:Q760
    LIE:Q347 LKA:Q854 LSO:Q1013 LTU:Q37 LUX:Q32 LVA:Q211 MAR:Q1028 MCO:Q235 MDA:Q217 MDG:Q1019
    MDV:Q826 MEX:Q96 MHL:Q709 MKD:Q221 MLI:Q912 MLT:Q233 MMR:Q836 MNE:Q236 MNG:Q711 MOZ:Q1029
    MRT:Q1025 MUS:Q1027 MWI:Q1020 MYS:Q833 NAM:Q1030 NER:Q1032 NGA:Q1033 NIC:Q811 NLD:Q55 NOR:Q20
    NPL:Q837 NRU:Q697 NZL:Q664 OMN:Q842 PAK:Q843 PAN:Q804 PER:Q419 PHL:Q928 PLW:Q695 PNG:Q691
    POL:Q36 PRK:Q423 PRT:Q45 PRY:Q733 PSE:Q219060 QAT:Q846 ROU:Q218 RUS:Q159 RWA:Q1037 SAU:Q851
    SDN:Q1049 SEN:Q1041 SGP:Q334 SLB:Q685 SLE:Q1044 SLV:Q792 SMR:Q238 SOM:Q1045 SRB:Q403 SSD:Q958
    STP:Q1039 SUR:Q730 SVK:Q214 SVN:Q215 SWE:Q34 SWZ:Q1050 SYC:Q1042 SYR:Q858 TCD:Q657 TGO:Q945
    THA:Q869 TJK:Q863 TKM:Q874 TLS:Q574 TON:Q678 TTO:Q754 TUN:Q948 TUR:Q43 TUV:Q672 TZA:Q924
    UGA:Q1036 UKR:Q212 URY:Q77 USA:Q30 UZB:Q265 VAT:Q237 VCT:Q757 VEN:Q717 VNM:Q881 VUT:Q686
    WSM:Q683 YEM:Q805 ZAF:Q258 ZMB:Q953 ZWE:Q954
""".split())
API = 'https://www.wikidata.org/w/api.php'
UNIT_FACTOR = {   # → normalized (m, m²)
    'Q11573': 1.0, 'Q828224': 1000.0, 'Q3710': 0.3048, 'Q253276': 1609.344,      # m, km, ft, mile
    'Q25343': 1.0, 'Q712226': 1e6, 'Q35852': 1e4, 'Q232291': 2589988.11,         # m², km², ha, sq mi
    'Q81292': 4046.8564224,                                                       # acre
}


def api_get(params: dict) -> dict:
    """Isang GET sa wbgetentities (parang pag-download ng file). May cache + retries."""
    params = {**params, 'format': 'json', 'formatversion': '2', 'maxlag': '5'}
    url = API + '?' + urllib.parse.urlencode(params)
    key = 'api:' + hashlib.sha1(url.encode()).hexdigest()
    if key in _cache_load():
        return _cache[key]
    for attempt in range(RETRIES + 2):
        req = urllib.request.Request(url, headers={'User-Agent': USER_AGENT, 'Accept-Encoding': 'gzip'})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                raw = r.read()
                if r.headers.get('Content-Encoding') == 'gzip':
                    raw = gzip.decompress(raw)
            out = json.loads(raw)
            if 'error' in out:                      # hal. maxlag → hintay at ulit
                raise urllib.error.URLError(out['error'].get('code', 'api error'))
            _cache_put(key, out)
            time.sleep(0.3)
            return out
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError, json.JSONDecodeError,
                http.client.HTTPException, OSError, EOFError) as e:
            wait = 5 * (attempt + 1)
            if isinstance(e, urllib.error.HTTPError) and e.code == 429:
                wait = int(e.headers.get('Retry-After', 30))
            print(f'  ! {type(e).__name__}: {str(e)[:80]} — subok ulit in {wait}s', file=sys.stderr)
            time.sleep(wait)
    raise SystemExit('Wikidata API failed. Patakbuhin lang ulit — tuloy ito sa natigil (cache).')


def get_entities(ids: list[str], props: str, label: str = '') -> dict[str, dict]:
    out: dict[str, dict] = {}
    ids = sorted(set(ids))
    for n, chunk in enumerate(chunks(ids, 50), 1):
        res = api_get({'action': 'wbgetentities', 'ids': '|'.join(chunk), 'props': props,
                       'languages': 'en|tl|mul'})
        for e in (res.get('entities') or {}).values():
            if 'missing' not in e:
                out[e['id']] = e
        if label and n % 20 == 0:
            print(f'  … {label} {min(n * 50, len(ids))}/{len(ids)}')
    return out


def _lab(e: dict) -> dict:
    lab = {k: v['value'] for k, v in (e.get('labels') or {}).items()}
    if 'mul' in lab:
        lab.setdefault('en', lab['mul'])
    lab.pop('mul', None)
    alt = [a['value'] for lng in ('en', 'tl') for a in (e.get('aliases') or {}).get(lng, [])]
    if alt:
        lab['alt'] = alt
    return lab


def _time(dv: dict | None) -> str | None:
    if not dv or dv.get('type') != 'time':
        return None
    t = dv['value']['time'].lstrip('+')
    return t[:10] if not t.startswith('-') else t[:11]


def _quals(c: dict, prop: str) -> str | None:
    for q in (c.get('qualifiers') or {}).get(prop, []):
        if q.get('snaktype') == 'value':
            return _time(q.get('datavalue'))
    return None


def claim_vals(e: dict, prop: str, kind: str, current_only: bool = True) -> list[dict]:
    """Parehong hugis ng fetch_prop(): rank + pit/start/end + id/value. Labels idinadagdag mamaya."""
    out = []
    for c in (e.get('claims') or {}).get(prop, []):
        if c.get('rank') == 'deprecated' or c['mainsnak'].get('snaktype') != 'value':
            continue
        end = _quals(c, 'P582')
        if current_only and end:
            continue
        dv = c['mainsnak']['datavalue']
        item = {'rank': 'PreferredRank' if c.get('rank') == 'preferred' else 'NormalRank',
                'pit': _quals(c, 'P585'), 'start': _quals(c, 'P580'), 'end': end}
        v = dv['value']
        if kind == 'item':
            if dv['type'] != 'wikibase-entityid':
                continue
            item['id'] = v['id']
        elif kind == 'qty':
            amt = float(v['amount'])
            unit = v.get('unit', '1').rsplit('/', 1)[-1]
            item['value'] = amt * UNIT_FACTOR.get(unit, 1.0)
        elif kind == 'time':
            item['value'] = _time(dv)
        elif dv['type'] == 'monolingualtext':
            if v['language'] not in ('en', 'tl'):
                continue
            item.update(value=v['text'], lang=v['language'])
        else:
            item['value'] = v
        out.append(item)
    return out


def records_from_api(ents: dict[str, dict], props: list[tuple], many: set[str],
                     keep_ended: frozenset = frozenset()) -> dict[str, dict]:
    rec = {}
    for i, e in ents.items():
        r = {'qid': i, 'label': _lab(e)}
        desc = {k: v['value'] for k, v in (e.get('descriptions') or {}).items() if k in ('en', 'tl')}
        if desc:
            r['desc'] = desc
        if 'sitelinks' in e:
            r['sitelinks'] = len(e['sitelinks'])
        for field, prop, kind in props:
            r[field] = best(claim_vals(e, prop, kind, current_only=field not in keep_ended), field in many)
        rec[i] = r
    # labels ng mga item na tinutukoy (kabisera, wika, pera…)
    refs = {v['id'] for r in rec.values() for f, _, k in props if k == 'item'
            for v in (r[f] if isinstance(r[f], list) else [r[f]] if r[f] else []) if 'id' in v}
    print(f'  · labels ng {len(refs)} kaugnay na item')
    labs = {i: _lab(e) for i, e in get_entities(list(refs), 'labels', 'labels').items()}
    for r in rec.values():
        for f, _, k in props:
            if k != 'item':
                continue
            for v in (r[f] if isinstance(r[f], list) else [r[f]] if r[f] else []):
                lab = labs.get(v.get('id'), {})
                if lab.get('en'):
                    v['en'] = lab['en']
                if lab.get('tl'):
                    v['tl'] = lab['tl']
    return rec


def pull_countries_api(leaders: bool) -> list[dict]:
    ids = sorted(COUNTRY_QIDS.values())
    print(f'Countries (API download): {len(ids)} bansa…')
    ents = get_entities(ids, 'labels|aliases|descriptions|claims')
    props = COUNTRY_PROPS + (LEADER_PROPS if leaders else [])
    many = {'continent', 'official_language', 'currency', 'borders', 'demonym', 'government', 'capital',
            'head_of_state', 'head_of_government', 'office_head_of_state', 'office_head_of_government',
            'religion'}
    rec = records_from_api(ents, props, many)
    idset = set(ids)
    for i, r in rec.items():
        e = ents[i]
        r['un_member'] = (r.get('iso3') or {}).get('value') not in ('VAT', 'PSE')
        r['un_joined'] = next((_quals(c, 'P580') for c in e.get('claims', {}).get('P463', [])
                               if c['mainsnak'].get('datavalue', {}).get('value', {}).get('id') == UN
                               and not _quals(c, 'P582')), None)
        r['borders'] = [b for b in r['borders'] if b['id'] in idset]
        if r.get('population'):
            r['population']['value'] = int(r['population']['value'])
        if r.get('area_m2'):
            r['area_km2'] = round(r.pop('area_m2')['value'] / 1e6, 1)
        else:
            r.pop('area_m2', None)
    hp = sorted({r['highest_point']['id'] for r in rec.values() if r.get('highest_point')})
    print(f'  · taas ng {len(hp)} highest points')
    hpe = get_entities(hp, 'claims')
    for r in rec.values():
        h = r.get('highest_point')
        if h and h['id'] in hpe:
            el = best(claim_vals(hpe[h['id']], 'P2044', 'qty'), False)
            if el:
                h['elevation_m'] = round(el['value'])
    return sorted(rec.values(), key=lambda r: r['label'].get('en') or r['qid'])


def people_details_api(ids: list[str]) -> dict[str, dict]:
    print(f'  · details ng {len(ids)} tao (API download)…')
    ents = get_entities(ids, 'labels|aliases|descriptions|claims|sitelinks', 'tao')
    return records_from_api(ents, PERSON_PROPS, {'occupation', 'position_held', 'citizenship'},
                            keep_ended=frozenset({'position_held', 'citizenship'}))


# ─────────────────────────────── pulls ───────────────────────────────
def pull_entities(ids: list[str], props: list[tuple], many_fields: set[str], dry: bool,
                  with_desc: bool = False, keep_ended: frozenset = frozenset()) -> dict[str, dict]:
    labels = fetch_labels(ids, dry)
    rec = {i: {'qid': i, 'label': labels.get(i, {})} for i in ids}
    if with_desc:
        for i, d in fetch_descriptions(ids, dry).items():
            rec[i]['desc'] = d
    for field, prop, kind in props:
        print(f'  · {field} ({prop})')
        got = fetch_prop(ids, prop, kind, dry, current_only=field not in keep_ended)
        for i in ids:
            rec[i][field] = best(got.get(i), field in many_fields)
            if field == 'population' and rec[i][field]:
                rec[i][field]['value'] = int(rec[i][field]['value'])
    return rec


def probe_qlever() -> bool:
    """Sinusubok kung kaya ng QLever ang kailangan natin (sitelinks + normalized na sukat)."""
    print('QLever: sinusubok…')
    q = PREFIXES + """
SELECT ?s ?a WHERE { wd:Q928 wikibase:sitelinks ?s .
  wd:Q928 p:P2046 ?st . ?st psn:P2046/wikibase:quantityAmount ?a . } LIMIT 1"""
    rows = _post(QLEVER, q, tries=2, timeout=60, soft=True)
    if rows and val(rows[0], 's') and val(rows[0], 'a'):
        print('  ✓ QLever OK — gagamitin (fallback sa WDQS kapag may bumagsak)')
        return True
    print('  ✗ QLever hindi magamit — WDQS na lang (mabagal)')
    return False


def fetch_country_ids(dry: bool) -> list[str]:
    print('Countries: listahan (195, ayon sa ISO3)…')
    isos = ' '.join(f'"{i}"' for i in STATES_ISO3)
    rows = run(f"""
SELECT DISTINCT ?c ?iso WHERE {{
  VALUES ?iso {{ {isos} }}
  ?c wdt:P298 ?iso .
  FILTER NOT EXISTS {{ ?c wdt:P576 ?gone }}
}}""", dry)
    by_iso: dict[str, str] = {}
    for b in rows:
        by_iso.setdefault(val(b, 'iso'), qid(val(b, 'c')))
    missing = sorted(set(STATES_ISO3) - set(by_iso))
    if missing and not dry:
        print('  ! walang Wikidata item para sa:', ', '.join(missing))
    ids = sorted(set(by_iso.values()))
    print(f'  {len(ids)} bansa (dapat 195)')
    return ids


def pull_countries(dry: bool, leaders: bool = False) -> list[dict]:
    ids = fetch_country_ids(dry)
    rows = run(f"""
SELECT DISTINCT ?c ?joined WHERE {{
  {values_clause('c', ids)}
  ?c p:P463 ?m . ?m ps:P463 wd:{UN} .
  FILTER NOT EXISTS {{ ?m pq:P582 ?end }}
  OPTIONAL {{ ?m pq:P580 ?joined }}
}}""", dry) if ids else []
    joined: dict[str, str | None] = {}
    for b in rows:
        joined.setdefault(qid(val(b, 'c')), (val(b, 'joined') or '')[:10] or None)
    many = {'continent', 'official_language', 'currency', 'borders', 'demonym', 'government', 'capital'}
    props = COUNTRY_PROPS + (LEADER_PROPS if leaders else [])
    many |= {'head_of_state', 'head_of_government', 'office_head_of_state',
             'office_head_of_government', 'religion'}
    rec = pull_entities(ids, props, many, dry)
    idset = set(ids)
    for i, r in rec.items():
        r['un_member'] = (r.get('iso3') or {}).get('value') not in ('VAT', 'PSE')
        r['un_joined'] = joined.get(i)
        r['borders'] = [b for b in r['borders'] if b['id'] in idset]
        if r.get('area_m2'):
            r['area_km2'] = round(r.pop('area_m2')['value'] / 1e6, 1)
        else:
            r.pop('area_m2', None)
    # taas ng pinakamataas na lugar
    hp = sorted({r['highest_point']['id'] for r in rec.values() if r.get('highest_point')})
    if hp:
        print('  · elevation ng highest points')
        el = fetch_prop(hp, ELEVATION[1], 'qty', dry)
        for r in rec.values():
            h = r.get('highest_point')
            if h and best(el.get(h['id']), False):
                h['elevation_m'] = round(best(el[h['id']], False)['value'])
    return sorted(rec.values(), key=lambda r: r['label'].get('en') or r['qid'])


def pull_ph(dry: bool) -> tuple[list[dict], list[dict]]:
    out = []
    for name, cls in (('PH regions', PH_REGION), ('PH provinces', PH_PROVINCE)):
        print(f'{name}: listahan…')
        rows = run(f"""
SELECT DISTINCT ?x WHERE {{
  ?x wdt:P31 wd:{cls} .
  FILTER NOT EXISTS {{ ?x wdt:P576 ?gone }}
  FILTER NOT EXISTS {{ ?x p:P31 ?s . ?s ps:P31 wd:{cls} ; pq:P582 ?end }}
}}""", dry)
        ids = sorted({qid(val(b, 'x')) for b in rows})
        print(f'  {len(ids)} ({"dapat 18" if cls == PH_REGION else "dapat 82"})')
        rec = pull_entities(ids, PH_PROPS, {'located_in', 'capital'}, dry)
        for r in rec.values():
            if r.get('area_m2'):
                r['area_km2'] = round(r.pop('area_m2')['value'] / 1e6, 1)
            else:
                r.pop('area_m2', None)
        out.append(sorted(rec.values(), key=lambda r: r['label'].get('en') or r['qid']))
    return out[0], out[1]


def pull_people(country_ids: list[str], dry: bool) -> dict:
    """H6d-2b — kilalang tao bawat bansa (ayon sa sitelinks). Isang query bawat bansa."""
    print(f'People: kilalang tao bawat bansa ({len(country_ids)} query, ~5–15 min)…')
    by_country: dict[str, list[str]] = {}
    failed: list[str] = []
    for n, c in enumerate(country_ids, 1):
        got: list[str] = []
        for min_links in PEOPLE_MIN_LINKS:
            rows = run(f"""
SELECT ?p ?s WHERE {{
  ?p wdt:P27 wd:{c} .
  ?p wikibase:sitelinks ?s .
  FILTER(?s >= {min_links})
  ?p wdt:P31 wd:Q5 .
}} ORDER BY DESC(?s) LIMIT {PEOPLE_PER_COUNTRY * 2}""", dry, soft=True)
            if rows is None:
                failed.append(c)
                break
            got = []
            for b in rows:
                pid = qid(val(b, 'p'))
                if pid not in got:
                    got.append(pid)
            if len(got) >= PEOPLE_PER_COUNTRY or dry:
                break
        by_country[c] = got[:PEOPLE_PER_COUNTRY * 2]
        if n % 10 == 0:
            print(f'  … {n}/{len(country_ids)}')
    ids = sorted({p for ps in by_country.values() for p in ps})
    print(f'  {len(ids)} tao · details…')
    if USE_API and not dry:
        rec = people_details_api(ids)
    else:
        rec = pull_entities(ids, PERSON_PROPS, {'occupation', 'position_held', 'citizenship'}, dry,
                            with_desc=True, keep_ended=frozenset({'position_held', 'citizenship'}))
    # sitelinks para sa ranggo
    for chunk in ([] if USE_API else chunks(ids, 200)):
        for b in run(f"""
SELECT ?x ?s WHERE {{ {values_clause('x', chunk)} ?x wikibase:sitelinks ?s . }}""", dry) or []:
            rec[qid(val(b, 'x'))]['sitelinks'] = int(val(b, 's'))
    for r in rec.values():
        r['born'] = (r.get('born') or {}).get('value')
        r['died'] = (r.get('died') or {}).get('value')
        r['gender'] = (r.get('gender') or {}).get('en')
        r['living'] = r['died'] is None
        r['position_held'] = r['position_held'][:8]
        r['occupation'] = r['occupation'][:4]
    return {'by_country': by_country, 'people': sorted(rec.values(), key=lambda r: -r.get('sitelinks', 0)),
            'failed_countries': failed}


def pull_places(country_ids: list[str], dry: bool) -> dict:
    """H6d-3 — malalaking lungsod + ilog/lawa/bundok/isla/disyerto bawat bansa."""
    out: dict = {'failed': []}
    for field, classes, prop, min_norm, keep in PLACE_KINDS:
        print(f'Places: {field} ({prop} ≥ {min_norm:g})…')
        cand: dict[str, dict[str, float]] = {}      # bansa → {lugar: normalized}
        cls = ' '.join(f'wd:{q}' for q in classes)
        step = 5 if field == 'cities' else 15
        todo = list(chunks(country_ids, step))
        while todo:
            chunk = todo.pop(0)
            rows = run(f"""
SELECT ?x ?c (MAX(?amt) AS ?m) WHERE {{
  hint:Query hint:optimizer "None" .
  {values_clause('c', chunk)}
  ?x wdt:P17 ?c .
  ?x p:{prop} ?st . ?st psn:{prop}/wikibase:quantityAmount ?amt .
  FILTER(?amt >= {min_norm:.0f})
  VALUES ?cls {{ {cls} }}
  ?x wdt:P31 ?cls .
  FILTER NOT EXISTS {{ ?x wdt:P576 ?gone }}
}} GROUP BY ?x ?c""", dry, soft=True)
            if rows is None and len(chunk) > 1:     # hatiin at subukan ulit
                half = len(chunk) // 2
                todo[:0] = [chunk[:half], chunk[half:]]
                continue
            if rows is None:
                out['failed'].append(f'{field}:{chunk[0]}')
                continue
            for b in rows:
                cand.setdefault(qid(val(b, 'c')), {})[qid(val(b, 'x'))] = float(val(b, 'm'))
        top = {c: [x for x, _ in sorted(d.items(), key=lambda kv: -kv[1])[:keep]] for c, d in cand.items()}
        ids = sorted({x for xs in top.values() for x in xs})
        print(f'  {len(ids)} {field} sa {len(top)} bansa · details…')
        props = [('population' if prop == 'P1082' else 'size', prop, 'qty'),
                 ('country', 'P17', 'item'), ('located_in', 'P131', 'item')]
        if field == 'cities':
            props.append(('is_capital_of', 'P1376', 'item'))
        if field in ('rivers',):
            props.append(('mouth', 'P403', 'item'))
        rec = pull_entities(ids, props, {'country', 'located_in', 'is_capital_of'}, dry, with_desc=True)
        for x in rec.values():
            if x.get('population'):
                x['population']['value'] = int(x['population']['value'])
            if x.get('size'):   # normalized: m / m² → km o km²
                v = x['size']['value']
                x['size'] = {'km': round(v / 1e3, 1)} if prop == 'P2043' else \
                            {'km2': round(v / 1e6, 1)} if prop == 'P2046' else {'m': round(v)}
            x['located_in'] = x['located_in'][:2]
        out[field] = {'by_country': top, 'items': sorted(rec.values(), key=lambda r: r['qid'])}
    return out


# ─────────────────────────────── report ───────────────────────────────
def coverage(rows: list[dict], fields: list[str]) -> dict[str, str]:
    n = len(rows)
    out = {f: f'{sum(1 for r in rows if r.get(f))}/{n}' for f in fields}
    out['label_tl'] = f"{sum(1 for r in rows if r['label'].get('tl'))}/{n}"
    return out


def compare_psgc(provinces: list[dict]) -> None:
    files = sorted(RAW_DIR.glob('psgc_*.json'))
    if not files:
        print('  (walang raw/psgc_*.json — laktaw ang pagkumpara sa PSA)')
        return
    psgc = json.loads(files[-1].read_text(encoding='utf-8'))
    def norm(s: str) -> str:
        return s.lower().replace('province of ', '').replace(' province', '').replace('ñ', 'n').strip()
    psa = {norm(p['name']) for r in psgc['regions'] for p in r['provinces']}
    wd = {norm(p['label'].get('en') or '') for p in provinces}
    print(f'  PSA ({files[-1].name}): {len(psa)} · Wikidata: {len(wd)}')
    if psa - wd:
        print('  Nasa PSA, wala sa Wikidata:', ', '.join(sorted(psa - wd)))
    if wd - psa:
        print('  Nasa Wikidata, wala sa PSA:', ', '.join(sorted(wd - psa)))


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--only', choices=['countries', 'ph', 'world', 'people', 'places'])
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--fast', action='store_true', help='QLever muna (mas mabilis), WDQS kapag bumagsak')
    ap.add_argument('--api', action='store_true',
                    help='i-download ang data ng bawat bansa/tao (wbgetentities) — pinaka-maaasahan')
    a = ap.parse_args()
    global USE_QLEVER, USE_API
    USE_API = a.api and not a.dry_run
    if a.fast and not a.dry_run:
        USE_QLEVER = probe_qlever()
    today = dt.date.today().isoformat()
    data: dict = {'source': 'wikidata', 'license': 'CC0-1.0', 'endpoint': QLEVER + ' + ' + ENDPOINT if USE_QLEVER else ENDPOINT,
                  'pulled_at': dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds')}
    if a.only in (None, 'countries', 'world'):
        if USE_API:
            data['countries'] = pull_countries_api(leaders=a.only == 'world')
        else:
            data['countries'] = pull_countries(a.dry_run, leaders=a.only == 'world')
    if a.only in ('world', 'people', 'places'):
        cids = [c['qid'] for c in data['countries']] if 'countries' in data else fetch_country_ids(a.dry_run)
        if a.only in ('world', 'people'):
            data['people'] = pull_people(cids, a.dry_run)
        if a.only == 'places':     # H6d-3: Natural Earth (public domain) na ang pangunahing source
            data['places'] = pull_places(cids, a.dry_run)
    if a.only in (None, 'ph'):
        data['ph_regions'], data['ph_provinces'] = pull_ph(a.dry_run)
    if a.dry_run:
        return
    print('\nCoverage:')
    if 'countries' in data:
        print('  countries', json.dumps(coverage(data['countries'], [
            'capital', 'continent', 'population', 'area_km2', 'currency', 'official_language',
            'iso3', 'calling_code', 'highest_point', 'demonym', 'un_joined', 'religion']
            + (['head_of_state', 'head_of_government'] if a.only == 'world' else [])), ensure_ascii=False))
        bad = [c['label'].get('en') for c in data['countries'] if a.only == 'world' and not c.get('head_of_state')]
        if bad:
            print('  walang head_of_state:', ', '.join(map(str, bad)))
    if 'people' in data:
        pp = data['people']
        few = [c for c, ps in pp['by_country'].items() if len(ps) < 3]
        print(f"  people {len(pp['people'])} tao · buhay pa {sum(1 for r in pp['people'] if r['living'])} · "
              f"bansang < 3 tao: {len(few)} · bumagsak: {len(pp['failed_countries'])}")
    if 'places' in data:
        pl = data['places']
        for k, _, _, _, _ in PLACE_KINDS:
            if k in pl:
                print(f"  {k}: {len(pl[k]['items'])} sa {len(pl[k]['by_country'])} bansa")
        if pl['failed']:
            print('  bumagsak na chunk (patakbuhin ulit ang --only places):', len(pl['failed']))
    if 'ph_provinces' in data:
        for k in ('ph_regions', 'ph_provinces'):
            print(f'  {k}', json.dumps(coverage(data[k], ['capital', 'located_in', 'population', 'area_km2', 'inception'])))
        compare_psgc(data['ph_provinces'])
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    suffix = '' if a.only is None else f'_{a.only}'
    out = RAW_DIR / f'wikidata{suffix}_{today}.json'
    out.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding='utf-8')
    print(f'\n✓ {out} ({out.stat().st_size // 1024} KB)')
    print('  Susunod: git add assets_src/knowledge/raw && git commit -m "h6d world raw" && git push')


if __name__ == '__main__':
    main()