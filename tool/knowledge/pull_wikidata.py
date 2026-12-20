#!/usr/bin/env python3
"""Zoe Knowledge H6d — kumukuha ng datos ng mga bansa + PH provinces/regions sa Wikidata.

Bakit sa PC mo: hindi maabot ni Claude ang query.wikidata.org (blocked sa shell niya).
Wikidata = CC0 → pwedeng gamitin nang buo (tier SHIP). Pero ang mga sagot sa packs ay
isinusulat pa rin sa sariling salita, at may as_of ang nagbabagong datos (populasyon).

Takbuhin (mula sa project root, Python 3.9+, walang pip install):
    python tool/knowledge/pull_wikidata.py            # lahat (~3–6 min, 1 s pahinga bawat query)
    python tool/knowledge/pull_wikidata.py --only countries
    python tool/knowledge/pull_wikidata.py --only ph
    python tool/knowledge/pull_wikidata.py --dry-run  # ipakita lang ang mga query

Lalabas:
    assets_src/knowledge/raw/wikidata_YYYY-MM-DD.json
  + isang coverage report sa terminal (ilan ang may capital, populasyon, atbp.)
  Kapag may assets_src/knowledge/raw/psgc_*.json, ikukumpara rin ang PH provinces
  sa listahan ng PSA (dapat 82) at ipapakita ang hindi tugma.

Pagkatapos: i-commit ang raw file ("h6d raw wikidata") at i-push → babasahin ni Claude sa GitHub.
"""
from __future__ import annotations

import argparse
import datetime as dt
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
USER_AGENT = 'ZoeRemindKnowledge/1.0 (https://github.com/paron305-lab/zoe-remind; offline study app)'
PAUSE_S = 1.0
RETRIES = 4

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
def run(query: str, dry: bool) -> list[dict]:
    q = PREFIXES + query
    if dry:
        print('\n' + query.strip() + '\n')
        return []
    data = urllib.parse.urlencode({'query': q, 'format': 'json'}).encode()
    last = None
    for attempt in range(RETRIES):
        req = urllib.request.Request(ENDPOINT, data=data, method='POST', headers={
            'User-Agent': USER_AGENT,
            'Accept': 'application/sparql-results+json',
            'Content-Type': 'application/x-www-form-urlencoded',
        })
        try:
            with urllib.request.urlopen(req, timeout=90) as r:
                out = json.load(r)['results']['bindings']
            time.sleep(PAUSE_S)
            return out
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as e:
            last = e
            wait = 5 * (attempt + 1)
            if isinstance(e, urllib.error.HTTPError) and e.code == 429:
                wait = int(e.headers.get('Retry-After', 30))
            print(f'  ! {e} — subok ulit in {wait}s', file=sys.stderr)
            time.sleep(wait)
    raise SystemExit(f'Wikidata query failed after {RETRIES} tries: {last}')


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


def fetch_prop(ids: list[str], prop: str, kind: str, dry: bool) -> dict[str, list[dict]]:
    """Lahat ng hindi-deprecated, walang end time (P582) na value ng prop, may rank + point in time."""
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
    for chunk in chunks(ids, 100):
        rows = run(f"""
SELECT ?x {sel} ?rank ?pit WHERE {{
  {values_clause('x', chunk)}
  ?x p:{prop} ?st . ?st wikibase:rank ?rank .
  FILTER(?rank != wikibase:DeprecatedRank)
  FILTER NOT EXISTS {{ ?st pq:P582 ?end }}
  {body}
  OPTIONAL {{ ?st pq:P585 ?pit }}
}}""", dry)
        for b in rows:
            v = val(b, 'v')
            item = {'rank': qid(val(b, 'rank') or 'NormalRank'), 'pit': (val(b, 'pit') or '')[:10] or None}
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
    vals.sort(key=lambda v: v.get('pit') or '', reverse=True)
    seen, uniq = set(), []
    for v in vals:
        key = v.get('id') or (v.get('value'), v.get('lang'))
        if key in seen:
            continue
        seen.add(key)
        uniq.append({k: x for k, x in v.items() if k != 'rank' and x is not None})
    return uniq if many else uniq[0]


def chunks(xs: list, n: int):
    for i in range(0, len(xs), n):
        yield xs[i:i + n]


# ─────────────────────────────── pulls ───────────────────────────────
def pull_entities(ids: list[str], props: list[tuple], many_fields: set[str], dry: bool) -> dict[str, dict]:
    labels = fetch_labels(ids, dry)
    rec = {i: {'qid': i, 'label': labels.get(i, {})} for i in ids}
    for field, prop, kind in props:
        print(f'  · {field} ({prop})')
        got = fetch_prop(ids, prop, kind, dry)
        for i in ids:
            rec[i][field] = best(got.get(i), field in many_fields)
            if field == 'population' and rec[i][field]:
                rec[i][field]['value'] = int(rec[i][field]['value'])
    return rec


def pull_countries(dry: bool) -> list[dict]:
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
    rec = pull_entities(ids, COUNTRY_PROPS, many, dry)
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
    ap.add_argument('--only', choices=['countries', 'ph'])
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()
    today = dt.date.today().isoformat()
    data: dict = {'source': 'wikidata', 'license': 'CC0-1.0', 'endpoint': ENDPOINT,
                  'pulled_at': dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds')}
    if a.only in (None, 'countries'):
        data['countries'] = pull_countries(a.dry_run)
    if a.only in (None, 'ph'):
        data['ph_regions'], data['ph_provinces'] = pull_ph(a.dry_run)
    if a.dry_run:
        return
    print('\nCoverage:')
    if 'countries' in data:
        print('  countries', json.dumps(coverage(data['countries'], [
            'capital', 'continent', 'population', 'area_km2', 'currency', 'official_language',
            'iso3', 'calling_code', 'highest_point', 'demonym', 'un_joined']), ensure_ascii=False))
    if 'ph_provinces' in data:
        for k in ('ph_regions', 'ph_provinces'):
            print(f'  {k}', json.dumps(coverage(data[k], ['capital', 'located_in', 'population', 'area_km2', 'inception'])))
        compare_psgc(data['ph_provinces'])
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    suffix = '' if a.only is None else f'_{a.only}'
    out = RAW_DIR / f'wikidata{suffix}_{today}.json'
    out.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding='utf-8')
    print(f'\n✓ {out} ({out.stat().st_size // 1024} KB)')
    print('  Susunod: git add assets_src/knowledge/raw && git commit -m "h6d raw wikidata" && git push')


if __name__ == '__main__':
    main()