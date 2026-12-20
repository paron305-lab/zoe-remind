#!/usr/bin/env python3
"""Zoe Knowledge H6d-1 — gumagawa ng GE2 (regions + provinces) at GE3 (PH cities) packs.

Takbuhin (mula sa project root):
    python tool/knowledge/gen_ph_geo.py
    python tool/knowledge/check_knowledge.py

Binabasa:
    assets_src/knowledge/raw/psgc_*.json      (PSA PSGC — regions, provinces, cities, barangay counts)
    assets_src/knowledge/raw/wikidata_*.json  (capital, populasyon 2024 POPCEN)
Sinusulat:
    assets_src/knowledge/geography/ge2_ph_provinces.json
    assets_src/knowledge/geography/ge3_ph_cities.json

Ang mga sagot ay template sa sariling salita. Ang mga fact na mali o kulang sa Wikidata
ay nasa OVERRIDES / CAPITALS sa ibaba (na-check sa PSA, Dis 2026). Huwag i-edit ang
output JSON nang direkta — baguhin dito at takbuhin ulit.
"""
from __future__ import annotations

import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / 'assets_src' / 'knowledge' / 'raw'
OUT = ROOT / 'assets_src' / 'knowledge' / 'geography'
PSGC_AS_OF = '2026-06'        # PSGC 2Q 2026 (3Q 2026 = parehong bilang)
POP_AS_OF = '2024-07'         # 2024 POPCEN, Proclamation 973
CUTOFF = '2026-12'

# ─────────────────────────── hand-checked facts ───────────────────────────
# PSGC region code → (slug, EN name, TL name, roman/code, island group, regional center or None)
REGIONS = {
    '1300000000': ('ncr', 'National Capital Region (Metro Manila)', 'Pambansang Punong Rehiyon (Metro Manila)', 'NCR', 'Luzon', None),
    '1400000000': ('car', 'Cordillera Administrative Region (CAR)', 'Cordillera Administrative Region (CAR)', 'CAR', 'Luzon', 'Baguio City'),
    '0100000000': ('ilocos', 'Ilocos Region (Region I)', 'Rehiyon ng Ilocos (Region I)', 'Region I', 'Luzon', 'San Fernando City, La Union'),
    '0200000000': ('cagayan_valley', 'Cagayan Valley (Region II)', 'Lambak ng Cagayan (Region II)', 'Region II', 'Luzon', 'Tuguegarao City'),
    '0300000000': ('central_luzon', 'Central Luzon (Region III)', 'Gitnang Luzon (Region III)', 'Region III', 'Luzon', 'San Fernando City, Pampanga'),
    '0400000000': ('calabarzon', 'Calabarzon (Region IV-A)', 'Calabarzon (Region IV-A)', 'Region IV-A', 'Luzon', 'Calamba City'),
    '1700000000': ('mimaropa', 'Mimaropa (Region IV-B)', 'Mimaropa (Region IV-B)', 'Region IV-B', 'Luzon', 'Calapan City'),
    '0500000000': ('bicol', 'Bicol Region (Region V)', 'Rehiyon ng Bikol (Region V)', 'Region V', 'Luzon', 'Legazpi City'),
    '0600000000': ('western_visayas', 'Western Visayas (Region VI)', 'Kanlurang Bisaya (Region VI)', 'Region VI', 'Visayas', 'Iloilo City'),
    '1800000000': ('nir', 'Negros Island Region (NIR)', 'Negros Island Region (NIR)', 'NIR', 'Visayas', None),
    '0700000000': ('central_visayas', 'Central Visayas (Region VII)', 'Gitnang Bisaya (Region VII)', 'Region VII', 'Visayas', 'Cebu City'),
    '0800000000': ('eastern_visayas', 'Eastern Visayas (Region VIII)', 'Silangang Bisaya (Region VIII)', 'Region VIII', 'Visayas', 'Tacloban City'),
    '0900000000': ('zamboanga_peninsula', 'Zamboanga Peninsula (Region IX)', 'Tangway ng Zamboanga (Region IX)', 'Region IX', 'Mindanao', 'Pagadian City'),
    '1000000000': ('northern_mindanao', 'Northern Mindanao (Region X)', 'Hilagang Mindanao (Region X)', 'Region X', 'Mindanao', 'Cagayan de Oro City'),
    '1100000000': ('davao_region', 'Davao Region (Region XI)', 'Rehiyon ng Davao (Region XI)', 'Region XI', 'Mindanao', 'Davao City'),
    '1200000000': ('soccsksargen', 'Soccsksargen (Region XII)', 'Soccsksargen (Region XII)', 'Region XII', 'Mindanao', 'Koronadal City'),
    '1600000000': ('caraga', 'Caraga (Region XIII)', 'Caraga (Region XIII)', 'Region XIII', 'Mindanao', 'Butuan City'),
    '1900000000': ('barmm', 'Bangsamoro Autonomous Region in Muslim Mindanao (BARMM)', 'Bangsamoro Autonomous Region in Muslim Mindanao (BARMM)', 'BARMM', 'Mindanao', 'Cotabato City'),
}
REGION_ALIASES = {
    'ncr': ['NCR', 'Metro Manila', 'Kamaynilaan'], 'car': ['CAR', 'Cordillera'],
    'ilocos': ['Region 1', 'Region I', 'Ilocos Region'], 'cagayan_valley': ['Region 2', 'Region II', 'Cagayan Valley'],
    'central_luzon': ['Region 3', 'Region III', 'Central Luzon'], 'calabarzon': ['Region 4A', 'Region IV-A', 'Calabarzon'],
    'mimaropa': ['Region 4B', 'Region IV-B', 'Mimaropa'], 'bicol': ['Region 5', 'Region V', 'Bicol'],
    'western_visayas': ['Region 6', 'Region VI', 'Western Visayas'], 'nir': ['NIR', 'Negros Island Region', 'Region 18'],
    'central_visayas': ['Region 7', 'Region VII', 'Central Visayas'], 'eastern_visayas': ['Region 8', 'Region VIII', 'Eastern Visayas'],
    'zamboanga_peninsula': ['Region 9', 'Region IX', 'Zamboanga Peninsula'], 'northern_mindanao': ['Region 10', 'Region X', 'Northern Mindanao'],
    'davao_region': ['Region 11', 'Region XI', 'Davao Region'], 'soccsksargen': ['Region 12', 'Region XII', 'Soccsksargen'],
    'caraga': ['Region 13', 'Region XIII', 'Caraga'], 'barmm': ['BARMM', 'Bangsamoro'],
}
# Wikidata QID ng region → PSGC code. Sa IX at BARMM, iba ang hangganan noong census (Hulyo 2024)
# kaysa ngayon (lumipat ang Sulu noong 2025) → walang region-population entry para sa dalawa.
REGION_QID = {
    'Q806550': '1900000000', 'Q13662': '0500000000', 'Q13615': '0200000000', 'Q13704': '1600000000',
    'Q13617': '0300000000', 'Q13669': '0700000000', 'Q13606': '1400000000', 'Q13694': '1100000000',
    'Q13675': '0800000000', 'Q12933': '0100000000', 'Q13580': '1300000000', 'Q17081785': '1800000000',
    'Q13690': '1000000000', 'Q13650': '0400000000', 'Q13658': '1700000000', 'Q13701': '1200000000',
    'Q13665': '0600000000', 'Q13682': '0900000000',
}
REGION_POP_SKIP = {'0900000000', '1900000000'}

# Kabisera ng province — mula sa Wikidata, pero ito ang huling salita (na-check, Dis 2026).
CAPITALS = {
    'Abra': 'Bangued', 'Apayao': 'Kabugao', 'Benguet': 'La Trinidad', 'Ifugao': 'Lagawe', 'Kalinga': 'City of Tabuk',
    'Mountain Province': 'Bontoc', 'Ilocos Norte': 'City of Laoag', 'Ilocos Sur': 'City of Vigan',
    'La Union': 'City of San Fernando', 'Pangasinan': 'Lingayen', 'Batanes': 'Basco', 'Cagayan': 'Tuguegarao City',
    'Isabela': 'City of Ilagan', 'Nueva Vizcaya': 'Bayombong', 'Quirino': 'Cabarroguis', 'Aurora': 'Baler',
    'Bataan': 'City of Balanga', 'Bulacan': 'City of Malolos', 'Nueva Ecija': 'City of Palayan',
    'Pampanga': 'City of San Fernando', 'Tarlac': 'City of Tarlac', 'Zambales': 'Iba', 'Batangas': 'Batangas City',
    'Cavite': 'City of Trece Martires', 'Laguna': 'Santa Cruz', 'Quezon': 'City of Lucena', 'Rizal': 'City of Antipolo',
    'Marinduque': 'Boac', 'Occidental Mindoro': 'Mamburao', 'Oriental Mindoro': 'City of Calapan',
    'Palawan': 'City of Puerto Princesa', 'Romblon': 'Romblon', 'Albay': 'City of Legazpi', 'Camarines Norte': 'Daet',
    'Camarines Sur': 'Pili', 'Catanduanes': 'Virac', 'Masbate': 'City of Masbate', 'Sorsogon': 'City of Sorsogon',
    'Aklan': 'Kalibo', 'Antique': 'San Jose de Buenavista', 'Capiz': 'City of Roxas', 'Guimaras': 'Jordan',
    'Iloilo': 'City of Iloilo', 'Negros Occidental': 'City of Bacolod', 'Negros Oriental': 'City of Dumaguete',
    'Siquijor': 'Siquijor', 'Bohol': 'City of Tagbilaran', 'Cebu': 'City of Cebu', 'Biliran': 'Naval',
    'Eastern Samar': 'City of Borongan', 'Leyte': 'City of Tacloban', 'Northern Samar': 'Catarman',
    'Samar': 'City of Catbalogan', 'Southern Leyte': 'City of Maasin', 'Sulu': 'Jolo',
    'Zamboanga del Norte': 'City of Dipolog', 'Zamboanga del Sur': 'City of Pagadian', 'Zamboanga Sibugay': 'Ipil',
    'Bukidnon': 'City of Malaybalay', 'Camiguin': 'Mambajao', 'Lanao del Norte': 'Tubod',
    'Misamis Occidental': 'City of Oroquieta', 'Misamis Oriental': 'City of Cagayan De Oro',
    'Davao de Oro': 'Nabunturan', 'Davao del Norte': 'City of Tagum', 'Davao del Sur': 'City of Digos',
    'Davao Occidental': 'Malita', 'Davao Oriental': 'City of Mati', 'Cotabato': 'City of Kidapawan',
    'Sarangani': 'Alabel', 'South Cotabato': 'City of Koronadal', 'Sultan Kudarat': 'Isulan',
    'Agusan del Norte': 'City of Cabadbaran', 'Agusan del Sur': 'Prosperidad', 'Dinagat Islands': 'San Jose',
    'Surigao del Norte': 'City of Surigao', 'Surigao del Sur': 'City of Tandag', 'Basilan': 'City of Lamitan',
    'Lanao del Sur': 'City of Marawi', 'Maguindanao del Norte': 'Datu Odin Sinsuat',
    'Maguindanao del Sur': 'Buluan', 'Tawi-Tawi': 'Bongao',
}
# Nagkapalit ang Cebu at Bohol sa Wikidata (PSA: Bohol 1,412,726 noong 2024).
POP_OVERRIDES = {'Cebu': 3400522, 'Bohol': 1412726}

# HUC (labas sa NCR) → province kung saan ito nakapuwesto (heograpiya lang; hiwalay ito sa province).
HUC_IN = {
    'City of Baguio': 'Benguet', 'City of Angeles': 'Pampanga', 'City of Olongapo': 'Zambales',
    'City of Lucena': 'Quezon', 'City of Puerto Princesa': 'Palawan', 'City of Iloilo': 'Iloilo',
    'City of Bacolod': 'Negros Occidental', 'City of Cebu': 'Cebu', 'City of Lapu-Lapu': 'Cebu',
    'City of Mandaue': 'Cebu', 'City of Tacloban': 'Leyte', 'City of Zamboanga': None,
    'City of Cagayan De Oro': 'Misamis Oriental', 'City of Iligan': 'Lanao del Norte', 'City of Davao': 'Davao del Sur',
    'City of General Santos': 'South Cotabato', 'City of Butuan': 'Agusan del Norte',
}
OFFICIAL_NAME = {'Island Garden City of Samal': 'Island Garden City of Samal',
                 'Science City of Muñoz': 'Science City of Muñoz'}
ICC = {'City of Cotabato', 'City of Dagupan', 'City of Ormoc', 'Ormoc City', 'City of Santiago'}
NAGA_HUC = 'City of Naga'   # Camarines Sur: HUC mula 21 Nob 2026 (Proclamation 1267, plebisito)

SPECIAL_DISPLAY = {
    # Maikling pangalan sa tanong/keywords: ang "Science" at "Island" ay nagpapalito sa ibang paksa
    # ("ano ang mixture sa science" → Muñoz). Ang opisyal na pangalan ay nasa sagot lang (OFFICIAL_NAME).
    'Island Garden City of Samal': 'Samal City',
    'Science City of Muñoz': 'Muñoz City',
    'City of Cagayan De Oro': 'Cagayan de Oro City', 'City of Sto. Tomas': 'Santo Tomas City',
    'City of Manila': 'Manila', 'Quezon City': 'Quezon City', 'Pasay City': 'Pasay City',
    'City of Lapu-Lapu': 'Lapu-Lapu City', 'City of San Jose Del Monte': 'San Jose del Monte City',
    'City of Isabela': 'Isabela City',
}


# ─────────────────────────── helpers ───────────────────────────
def slug(s: str) -> str:
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    s = re.sub(r'[^a-z0-9]+', '_', s).strip('_')
    return s


def fmt(n: int) -> str:
    return f'{n:,}'


def base_name(psgc_name: str) -> str:
    if psgc_name in SPECIAL_DISPLAY:
        return SPECIAL_DISPLAY[psgc_name].split(' City')[0] if psgc_name != 'City of Manila' else 'Manila'
    n = psgc_name
    for pre in ('City of ',):
        if n.startswith(pre):
            n = n[len(pre):]
    return re.sub(r' City$', '', n)


def city_disp(psgc_name: str) -> str:
    if psgc_name in SPECIAL_DISPLAY:
        return SPECIAL_DISPLAY[psgc_name]
    b = base_name(psgc_name)
    return f'{b} City'


def plural(n: int, one: str, many: str) -> str:
    return f'{"no" if n == 0 else n} {one if n == 1 else many}'


def tl_count(n: int, noun: str) -> str:
    return f'walang {noun}' if n == 0 else f'{n} {noun}'


def join_en(xs: list[str]) -> str:
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' and ' + xs[-1]


def join_tl(xs: list[str]) -> str:
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' at ' + xs[-1]


def qnorm(q: str) -> str:
    q = re.sub(r'[^\w\s]', ' ', q.lower())
    return re.sub(r'\s+', ' ', q).strip()


GENERATED = {'ge2_ph_provinces', 'ge3_ph_cities'}
TAKEN: set[str] = set()   # mga tanong na nasa ibang (hand-written) pack na → hindi uulitin


def load_taken() -> None:
    for f in (ROOT / 'assets_src' / 'knowledge').glob('*/*.json'):
        if f.parent.name == 'raw' or f.stem in GENERATED:
            continue
        for e in json.loads(f.read_text(encoding='utf-8')).get('entries', []):
            for q in e.get('q', {}).get('en', []) + e.get('q', {}).get('tl', []):
                TAKEN.add(qnorm(q))


def entry(eid, topic, typ, q_en, q_tl, a_en, a_tl, keywords, src, as_of=None, more=None):
    q_en = [q for q in q_en if qnorm(q) not in TAKEN]
    q_tl = [q for q in q_tl if qnorm(q) not in TAKEN]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < 3:
        sys.exit(f'{eid}: kulang ang tanong matapos alisin ang mga dobleng tanong')
    e = {'id': eid, 'topic': topic, 'type': typ,
         'q': {'en': dedup(q_en), 'tl': dedup(q_tl)},
         'a': {'en': a_en, 'tl': a_tl}}
    if more:
        e['more'] = more
    e['keywords'] = dedup(keywords)
    e['src'] = src
    if as_of:
        e['as_of'] = as_of
    for lang in ('en', 'tl'):
        if len(e['a'][lang]) > 300:
            sys.exit(f'{eid}: sagot ({lang}) {len(e["a"][lang])} > 300')
    return e


def dedup(xs):
    seen, out = set(), []
    for x in xs:
        k = x.lower()
        if x and k not in seen:
            seen.add(k)
            out.append(x)
    return out


def latest(pattern: str) -> Path:
    files = sorted(RAW.glob(pattern))
    if not files:
        sys.exit(f'walang {RAW / pattern}')
    return files[-1]


# ─────────────────────────── load ───────────────────────────
def wd_name(r: dict) -> str | None:
    lab = r['label']
    if lab.get('en'):
        return lab['en']
    for a in lab.get('alt', []):
        if a.startswith('Province of '):
            return a[len('Province of '):]
    return lab.get('tl')


def norm(s: str) -> str:
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'\s+province$', '', s.replace('province of ', '')).strip()


def load():
    psgc = json.loads(latest('psgc_*.json').read_text(encoding='utf-8'))
    wd = json.loads(latest('wikidata_*.json').read_text(encoding='utf-8'))
    by_name: dict[str, dict] = {}
    for r in wd['ph_provinces']:
        names = {wd_name(r) or '', r['label'].get('tl') or ''}
        for a in r['label'].get('alt', []):
            for pre in ('Province of ', 'Lalawigan ng ', 'Probinsya ng ', 'Probinsiya ng '):
                if a.startswith(pre):
                    names.add(a[len(pre):])
        for n in names:
            if n:
                by_name.setdefault(norm(n), r)
    region_pop = {}
    for r in wd['ph_regions']:
        code = REGION_QID.get(r['qid'])
        if code and r.get('population') and code not in REGION_POP_SKIP:
            region_pop[code] = int(r['population']['value'])
    provinces = []
    for reg in psgc['regions']:
        for p in reg['provinces']:
            w = by_name.get(norm(p['name']))
            if not w:
                sys.exit(f'Walang Wikidata para sa {p["name"]}')
            pop = POP_OVERRIDES.get(p['name'], int(w['population']['value']))
            if (w['population'].get('pit') or '')[:7] != POP_AS_OF and p['name'] not in POP_OVERRIDES:
                sys.exit(f'{p["name"]}: populasyon ay {w["population"].get("pit")}, hindi 2024 census')
            provinces.append({**p, 'region': reg['code'], 'pop': pop})
    return psgc, provinces, region_pop


# ─────────────────────────── GE2: regions ───────────────────────────
def region_entries(psgc, provinces, region_pop) -> list[dict]:
    out = []
    for reg in psgc['regions']:
        code = reg['code']
        s, en, tl, rcode, group, center = REGIONS[code]
        aliases = REGION_ALIASES[s]
        provs = [p['name'] for p in reg['provinces']]
        ind = [city_disp(c['name']) if c['type'] == 'city' else c['name'] for c in reg['independent']]
        nm = aliases[-1] if not aliases[-1].startswith('Region') else en
        short = {'ncr': 'Metro Manila', 'car': 'the Cordillera', 'barmm': 'BARMM'}.get(s, aliases[-1])
        # what
        if s == 'ncr':
            a_en = (f'{en} is the capital region of the Philippines, on Luzon. It has no provinces: it is made up of '
                    f'16 cities and 1 municipality (Pateros). Manila, the national capital, is one of its cities.')
            a_tl = (f'Ang {tl} ang punong rehiyon ng Pilipinas, nasa Luzon. Wala itong province: binubuo ito ng '
                    f'16 na lungsod at 1 bayan (Pateros). Isa sa mga lungsod nito ang Maynila, ang kabisera ng bansa.')
            more = {'en': 'Cities of Metro Manila: ' + join_en([x for x in ind if x != 'Pateros']) + '.',
                    'tl': 'Mga lungsod ng Metro Manila: ' + join_tl([x for x in ind if x != 'Pateros']) + '.'}
        else:
            extra_en = f' Independent cities there: {join_en(ind)}.' if ind else ''
            extra_tl = f' May mga hiwalay (independent) na lungsod din: {join_tl(ind)}.' if ind else ''
            a_en = f'{en} is a region in {group}. Its {plural(len(provs), "province is", "provinces are")} {join_en(provs)}.'
            a_tl = f'Ang {tl} ay rehiyon sa {group}. Ang {"province nito ay" if len(provs) == 1 else "mga province nito ay"} {join_tl(provs)}.'
            more = None
            if len(a_en + extra_en) <= 300 and len(a_tl + extra_tl) <= 300:
                a_en, a_tl = a_en + extra_en, a_tl + extra_tl
            elif ind:
                more = {'en': extra_en.strip(), 'tl': extra_tl.strip()}
            if s == 'barmm':
                more = {'en': ('Sulu is no longer part of BARMM: after the 2024 Supreme Court ruling, Executive Order 91 (2025) '
                               'placed Sulu under Region IX. BARMM also has the Special Geographic Area (8 towns from former Cotabato villages) '
                               'and Cotabato City.'),
                        'tl': ('Hindi na bahagi ng BARMM ang Sulu: matapos ang pasya ng Korte Suprema noong 2024, inilagay ito sa Region IX '
                               'ng Executive Order 91 (2025). Kasama rin sa BARMM ang Special Geographic Area (8 bayan mula sa dating mga '
                               'barangay ng Cotabato) at ang Cotabato City.')}
            if s == 'nir':
                more = {'en': 'The Negros Island Region was created by Republic Act 12000 in 2024, taking Negros Occidental and Bacolod from '
                              'Western Visayas and Negros Oriental and Siquijor from Central Visayas.',
                        'tl': 'Nilikha ang Negros Island Region ng Republic Act 12000 noong 2024. Kinuha nito ang Negros Occidental at Bacolod '
                              'mula sa Western Visayas, at ang Negros Oriental at Siquijor mula sa Central Visayas.'}
        out.append(entry(
            f'ge2.{s}.what', s, 'what',
            ([f'What cities make up Metro Manila?', 'Does Metro Manila have provinces?', 'What is the National Capital Region made of?']
             if s == 'ncr' else [f'What is {aliases[0]}?', f'What provinces are in {aliases[-1]}?', f'What is {aliases[-1]}?']),
            (['Anong mga lungsod ang bumubuo sa Metro Manila?', 'May probinsya ba sa Metro Manila?']
             if s == 'ncr' else [f'Ano ang {aliases[0]}?', f'Anong mga province ang nasa {aliases[-1]}?', f'Ano-ano ang probinsya sa {aliases[0]}?']),
            a_en, a_tl, aliases + [en, tl, group] + provs, ['psa_psgc'] + (['official_gazette'] if s in ('barmm', 'nir') else []),
            as_of=PSGC_AS_OF, more=more))
        # regional center
        if center:
            c_tl = center
            out.append(entry(
                f'ge2.{s}_center.where', f'{s}_center', 'where',
                [f'What is the regional center of {aliases[-1]}?', f'Where is the regional center of {aliases[0]}?'],
                [f'Ano ang regional center ng {aliases[-1]}?', f'Saan ang sentro ng {aliases[0]}?',
                 f'Kabisera ng {aliases[0]} region'],
                (f'{center} is the regional center of {en}, where most regional offices of national agencies are. '
                 f'Regions have no governor; only BARMM has its own regional government.') if s != 'barmm' else
                (f'Cotabato City is the seat of the Bangsamoro regional government. BARMM is the only region with its own '
                 f'elected regional government.'),
                (f'Ang {c_tl} ang regional center ng {tl}, kung saan naroon ang karamihan ng regional office ng mga ahensya. '
                 f'Walang gobernador ang rehiyon; ang BARMM lang ang may sariling pamahalaang panrehiyon.') if s != 'barmm' else
                ('Ang Cotabato City ang upuan ng pamahalaan ng Bangsamoro. Ang BARMM lang ang rehiyong may sariling '
                 'inihahalal na pamahalaang panrehiyon.'),
                aliases + [center, 'regional center', 'sentro'], ['psa_psgc']))
        # LGU counts
        n_c = sum(p['n_cities'] for p in reg['provinces'] + reg['special']) + sum(1 for c in reg['independent'] if c['type'] == 'city')
        n_m = sum(p['n_municipalities'] for p in reg['provinces'] + reg['special']) + sum(1 for c in reg['independent'] if c['type'] != 'city')
        n_b = sum(p['n_barangays'] for p in reg['provinces'] + reg['special']) + sum(c['n_barangays'] or 0 for c in reg['independent'])
        np_ = len(reg['provinces'])
        out.append(entry(
            f'ge2.{s}_lgus.what', f'{s}_lgus', 'what',
            [f'How many cities and towns are in {aliases[-1]}?', f'How many barangays are in {aliases[0]}?'],
            [f'Ilang lungsod at bayan ang nasa {aliases[-1]}?', f'Ilan ang barangay sa {aliases[0]}?',
             f'ilang probinsya meron sa {aliases[0]}'],
            (f'According to the PSGC (June 2026), {en} has {plural(np_, "province", "provinces")}, '
             f'{plural(n_c, "city", "cities")}, {plural(n_m, "municipality", "municipalities")} and {fmt(n_b)} barangays.'),
            (f'Ayon sa PSGC (Hunyo 2026), ang {tl} ay may {np_} province, {n_c} lungsod, '
             f'{n_m} bayan (municipality) at {fmt(n_b)} barangay.'),
            aliases + ['barangay', 'municipality', 'lungsod', 'bayan'], ['psa_psgc'], as_of=PSGC_AS_OF))
        # population
        if code in region_pop:
            pop = region_pop[code]
            out.append(entry(
                f'ge2.{s}_population.what', f'{s}_population', 'what',
                [f'What is the population of {aliases[-1]}?', f'How many people live in {aliases[0]}?'],
                [f'Ilan ang populasyon ng {aliases[-1]}?', f'Ilang tao ang nakatira sa {aliases[0]}?'],
                f'In the 2024 census (July 1, 2024), {en} had a population of {fmt(pop)}.',
                f'Ayon sa census noong 2024 (Hulyo 1, 2024), {fmt(pop)} ang populasyon ng {tl}.',
                aliases + ['population', 'populasyon', '2024 census', 'POPCEN'], ['psa'], as_of=POP_AS_OF))
    return out


# ─────────────────────────── GE2: provinces ───────────────────────────
def province_entries(psgc, provinces) -> list[dict]:
    out = []
    city_names = {c['name'] for p in provinces for c in p['cities']}
    huc_names = {c['name'] for r in psgc['regions'] for c in r['independent'] if c['type'] == 'city'}
    huc_by_prov: dict[str, list[str]] = {}
    for c, p in HUC_IN.items():
        if p:
            huc_by_prov.setdefault(p, []).append(city_disp(c))
    for p in provinces:
        name = p['name']
        s = slug(name)
        _, ren, rtl, rcode, group, _ = REGIONS[p['region']]
        kw = [name, ren.split(' (')[0], rcode]
        cap = CAPITALS[name]
        if cap in huc_names:
            cap_d, cap_kind_en, cap_kind_tl = city_disp(cap), 'a highly urbanized city', 'isang highly urbanized city'
        elif cap in city_names:
            cap_d, cap_kind_en, cap_kind_tl = city_disp(cap), 'a component city', 'isang component city'
        else:
            cap_d, cap_kind_en, cap_kind_tl = cap, 'a municipality', 'isang bayan (municipality)'
        pq = f'{name}' if name.endswith('Province') else f'{name}'
        # where
        note_en = note_tl = ''
        if name == 'Sulu':
            note_en = ' Sulu moved from BARMM to Region IX in 2025 (Executive Order 91).'
            note_tl = ' Lumipat ang Sulu mula BARMM papuntang Region IX noong 2025 (Executive Order 91).'
        elif name == 'Palawan':
            note_en = ' Palawan is the largest province by land area.'
            note_tl = ' Ang Palawan ang pinakamalaking province sa lawak ng lupa.'
        elif p['region'] == '1800000000':
            note_en = ' This region was created in 2024.'
            note_tl = ' Nilikha ang rehiyong ito noong 2024.'
        out.append(entry(
            f'ge2.{s}.where', s, 'where',
            [f'Where is {pq}?', f'What region is {pq} in?'],
            [f'Saan ang {pq}?', f'Saang region ang {pq}?', f'Nasaan ang probinsya ng {pq}?'],
            f'{name} is a province in {ren}, in the {group} island group. Its capital is {cap_d}.{note_en}',
            f'Ang {name} ay province sa {rtl}, sa pangkat ng pulo ng {group}. Ang kabisera nito ay {cap_d}.{note_tl}',
            kw + [group, cap_d], ['psa_psgc'] + (['official_gazette'] if name == 'Sulu' else []),
            as_of='2025' if name == 'Sulu' else None))
        # capital
        cap_note_en = cap_note_tl = ''
        if cap in huc_names:
            cap_note_en = ' As a highly urbanized city, it runs independently of the province even though the provincial capitol is there.'
            cap_note_tl = ' Dahil highly urbanized city ito, hiwalay ito sa province kahit nandoon ang kapitolyo.'
        out.append(entry(
            f'ge2.{s}_capital.what', f'{s}_capital', 'what',
            [f'What is the capital of {pq}?', f'Capital of {pq} province'],
            [f'Ano ang kabisera ng {pq}?', f'Saan ang kapitolyo ng {pq}?', f'capital ng {pq}'],
            f'The capital of {name} is {cap_d}, {cap_kind_en}.{cap_note_en}',
            f'Ang kabisera ng {name} ay {cap_d}, {cap_kind_tl}.{cap_note_tl}',
            kw + [cap_d, 'capital', 'kabisera', 'kapitolyo'], ['psa_psgc', 'wikidata']))
        # population
        hucs = huc_by_prov.get(name, [])
        ex_en = f' This count excludes {join_en(hucs)}, which {"is" if len(hucs) == 1 else "are"} counted separately as highly urbanized.' if hucs else ''
        ex_tl = f' Hindi kasama rito ang {join_tl(hucs)}, na hiwalay na binibilang bilang highly urbanized city.' if hucs else ''
        if name == 'Camarines Sur':
            ex_en = ' This count includes Naga City, which became a highly urbanized city in November 2026.'
            ex_tl = ' Kasama rito ang Naga City, na naging highly urbanized city noong Nobyembre 2026.'
        out.append(entry(
            f'ge2.{s}_population.what', f'{s}_population', 'what',
            [f'What is the population of {pq}?', f'How many people live in {pq}?'],
            [f'Ilan ang populasyon ng {pq}?', f'Ilang tao ang nakatira sa {pq}?', f'population ng {pq}'],
            f'In the 2024 census (July 1, 2024), {name} had a population of {fmt(p["pop"])}.{ex_en}',
            f'Ayon sa census noong 2024 (Hulyo 1, 2024), {fmt(p["pop"])} ang populasyon ng {name}.{ex_tl}',
            kw + ['population', 'populasyon', '2024 census'], ['psa', 'wikidata'], as_of=POP_AS_OF))
        # LGU counts
        out.append(entry(
            f'ge2.{s}_lgus.what', f'{s}_lgus', 'what',
            [f'How many towns are in {pq}?', f'How many barangays does {pq} have?'],
            [f'Ilan ang bayan sa {pq}?', f'Ilang barangay mayroon ang {pq}?', f'ilang munisipyo sa {pq}'],
            (f'According to the PSGC (June 2026), {name} has {plural(p["n_cities"], "city", "cities")}, '
             f'{plural(p["n_municipalities"], "municipality", "municipalities")} and {fmt(p["n_barangays"])} barangays.'),
            (f'Ayon sa PSGC (Hunyo 2026), ang {name} ay may {p["n_municipalities"]} bayan (municipality), '
             f'{fmt(p["n_barangays"])} barangay at {tl_count(p["n_cities"], "lungsod").replace("walang lungsod", "walang lungsod (city)")}.')
            if p['n_cities'] else
            (f'Ayon sa PSGC (Hunyo 2026), ang {name} ay may {p["n_municipalities"]} bayan (municipality) at '
             f'{fmt(p["n_barangays"])} barangay; wala itong lungsod (city).'),
            kw + ['municipality', 'bayan', 'barangay', 'town'], ['psa_psgc'], as_of=PSGC_AS_OF))
        # cities
        cl = [city_disp(c['name']) for c in p['cities']]
        if cl:
            a_en = f'{name} has {plural(len(cl), "city", "cities")}: {join_en(cl)}.'
            a_tl = f'May {len(cl)} lungsod ang {name}: {join_tl(cl)}.'
        else:
            a_en = f'{name} has no cities; all its local governments are municipalities (towns).'
            a_tl = f'Walang lungsod ang {name}; puro bayan (municipality) ang mga lokal na pamahalaan nito.'
        if hucs:
            a_en += f' {join_en(hucs)} {"is" if len(hucs) == 1 else "are"} also there but independent.'
            a_tl += f' Nandoon din ang {join_tl(hucs)} pero hiwalay ito sa province.'
        out.append(entry(
            f'ge2.{s}_cities.what', f'{s}_cities', 'what',
            [f'What cities are in {pq}?', f'Cities in {pq}'],
            [f'Anong mga lungsod ang nasa {pq}?', f'Ano-ano ang city sa {pq}?'],
            a_en, a_tl, kw + cl + ['city', 'lungsod'], ['psa_psgc'], as_of=PSGC_AS_OF))
    return out


# ─────────────────────────── GE2: whole country ───────────────────────────
def national_entries(psgc, provinces) -> list[dict]:
    t = psgc['totals_psa']
    by_pop = sorted(provinces, key=lambda p: p['pop'])
    big, small = by_pop[-1], by_pop[0]
    most_b = max(provinces, key=lambda p: p['n_barangays'])
    most_m = max(provinces, key=lambda p: p['n_municipalities'])
    most_c = max(provinces, key=lambda p: p['n_cities'])
    hucs = [city_disp(c['name']) for r in psgc['regions'] for c in r['independent']
            if c['type'] == 'city' and c['name'] != 'City of Isabela']
    E = []
    E.append(entry('ge2.ph_barangays.what', 'ph_barangays', 'what',
        ['How many barangays are in the Philippines?', 'Number of barangays in the Philippines'],
        ['Ilan ang barangay sa Pilipinas?', 'Ilang barangay meron sa buong Pilipinas?'],
        f'According to the PSGC (September 2026), the Philippines has {fmt(t["barangays"])} barangays, the smallest unit of local government.',
        f'Ayon sa PSGC (Setyembre 2026), {fmt(t["barangays"])} ang barangay sa Pilipinas, ang pinakamaliit na yunit ng lokal na pamahalaan.',
        ['barangay', 'Philippines', 'PSGC'], ['psa_psgc'], as_of='2026-09'))
    E.append(entry('ge2.ph_municipalities.what', 'ph_municipalities', 'what',
        ['How many municipalities are in the Philippines?', 'How many cities are in the Philippines?'],
        ['Ilan ang bayan sa Pilipinas?', 'Ilan ang lungsod sa Pilipinas?', 'ilang munisipyo sa pilipinas'],
        f'According to the PSGC (September 2026), the Philippines has {t["cities"]} cities and {fmt(t["municipalities"])} municipalities (towns).',
        f'Ayon sa PSGC (Setyembre 2026), may {t["cities"]} lungsod at {fmt(t["municipalities"])} bayan (municipality) ang Pilipinas.',
        ['municipality', 'city', 'bayan', 'lungsod'], ['psa_psgc'], as_of='2026-09'))
    E.append(entry('ge2.city_kinds.define', 'city_kinds', 'define',
        ['What is a highly urbanized city?', 'What is the difference between HUC, ICC and component city?', 'What is an HUC?'],
        ['Ano ang highly urbanized city?', 'Ano ang pagkakaiba ng HUC at component city?'],
        ('A highly urbanized city (HUC) is independent of any province. An independent component city (ICC) is also outside '
         'provincial control because its charter says so. A component city is under its province.'),
        ('Ang highly urbanized city (HUC) ay hiwalay sa anumang province. Hiwalay din sa province ang independent component '
         'city (ICC) dahil iyon ang sabi ng charter nito. Ang component city ay sakop ng province nito.'),
        ['HUC', 'ICC', 'component city', 'highly urbanized', 'Local Government Code'], ['psa_psgc', 'official_gazette'],
        more={'en': 'Under the Local Government Code (RA 7160), a city can become highly urbanized if it has at least 200,000 people '
                    'and enough yearly income, after a presidential proclamation and a plebiscite.',
              'tl': 'Sa Local Government Code (RA 7160), puwedeng maging highly urbanized ang lungsod kung may 200,000 o higit na '
                    'tao at sapat na kita, sa pamamagitan ng proklamasyon ng Pangulo at plebisito.'}))
    E.append(entry('ge2.huc_list.what', 'huc_list', 'what',
        ['How many highly urbanized cities are in the Philippines?', 'List of highly urbanized cities', 'What are the HUCs?'],
        ['Ilan ang highly urbanized city sa Pilipinas?', 'Ano-ano ang HUC sa Pilipinas?'],
        ('The Philippines has 34 highly urbanized cities as of November 2026: 16 in Metro Manila and 18 elsewhere. '
         'Naga City became the 34th after its plebiscite on November 21, 2026.'),
        ('May 34 highly urbanized city ang Pilipinas noong Nobyembre 2026: 16 sa Metro Manila at 18 sa labas nito. '
         'Naging ika-34 ang Naga City matapos ang plebisito noong Nobyembre 21, 2026.'),
        ['HUC', 'highly urbanized city', 'Naga'], ['psa_psgc', 'official_gazette'], as_of='2026-11',
        more={'en': 'Outside Metro Manila: ' + join_en([h for h in hucs if h not in METRO_DISPLAY(psgc)] + ['Naga City']) + '.',
              'tl': 'Sa labas ng Metro Manila: ' + join_tl([h for h in hucs if h not in METRO_DISPLAY(psgc)] + ['Naga City']) + '.'}))
    E.append(entry('ge2.sulu_region.when', 'sulu_region', 'when',
        ['Is Sulu part of BARMM?', 'When did Sulu leave BARMM?', 'What region is Sulu now?'],
        ['Kasama pa ba ang Sulu sa BARMM?', 'Bakit wala na ang Sulu sa BARMM?', 'Kailan lumipat ang Sulu sa Region 9?'],
        ('No. In 2024 the Supreme Court ruled that Sulu is not part of BARMM, since Sulu voted no in the 2019 plebiscite. '
         'In 2025, Executive Order 91 placed Sulu under Region IX (Zamboanga Peninsula).'),
        ('Hindi na. Noong 2024, ipinasya ng Korte Suprema na hindi bahagi ng BARMM ang Sulu, dahil bumoto ng hindi ang Sulu sa '
         'plebisito noong 2019. Noong 2025, inilagay ng Executive Order 91 ang Sulu sa Region IX (Zamboanga Peninsula).'),
        ['Sulu', 'BARMM', 'Region IX', 'Executive Order 91', 'Supreme Court', '2019 plebiscite'],
        ['official_gazette', 'psa_psgc'], as_of='2025', ))
    E[-1]['years'] = [2019, 2025]
    E.append(entry('ge2.sawata_rename.what', 'sawata_rename', 'what',
        ['What is the new name of San Isidro, Davao del Norte?', 'Where is Sawata?'],
        ['Ano ang bagong pangalan ng San Isidro sa Davao del Norte?', 'Saan ang bayan ng Sawata?'],
        ('The town of San Isidro in Davao del Norte was renamed Sawata after a plebiscite on April 11, 2026 '
         '(Republic Act 11814). Its old Barangay Sawata became Barangay Poblacion.'),
        ('Ang bayan ng San Isidro sa Davao del Norte ay naging Sawata matapos ang plebisito noong Abril 11, 2026 '
         '(Republic Act 11814). Ang dating Barangay Sawata ay naging Barangay Poblacion.'),
        ['Sawata', 'San Isidro', 'Davao del Norte', 'RA 11814'], ['psa_psgc'], as_of='2026-04'))
    E.append(entry('ge2.pateros.what', 'pateros', 'what',
        ['What is Pateros?', 'Is Pateros a city?', 'Why is Pateros not a city?'],
        ['Ano ang Pateros?', 'Lungsod ba ang Pateros?'],
        'Pateros is the only municipality (town) in Metro Manila; all the other 16 local governments there are cities. It is known for balut and its old duck-raising industry.',
        'Ang Pateros ang tanging bayan (municipality) sa Metro Manila; lungsod ang 16 na iba pa roon. Kilala ito sa balut at sa dating industriya ng pag-aalaga ng itik.',
        ['Pateros', 'Metro Manila', 'municipality', 'balut'], ['psa_psgc'], as_of=PSGC_AS_OF))
    E.append(entry('ge2.most_populous_province.what', 'most_populous_province', 'what',
        ['What is the most populous province in the Philippines?', 'Which province has the smallest population?'],
        ['Anong probinsya ang may pinakamaraming tao?', 'Anong probinsya ang may pinakakaunting tao?'],
        (f'In the 2024 census, {big["name"]} had the largest population among provinces ({fmt(big["pop"])}), and '
         f'{small["name"]} the smallest ({fmt(small["pop"])}). Highly urbanized cities are counted apart from provinces.'),
        (f'Sa census noong 2024, {big["name"]} ang province na may pinakamaraming tao ({fmt(big["pop"])}), at '
         f'{small["name"]} ang may pinakakaunti ({fmt(small["pop"])}). Hiwalay na binibilang ang mga highly urbanized city.'),
        [big['name'], small['name'], 'most populous', 'population'], ['psa'], as_of=POP_AS_OF))
    E.append(entry('ge2.most_lgus_province.what', 'most_lgus_province', 'what',
        ['Which province has the most barangays?', 'Which province has the most towns?', 'Which province has the most cities?'],
        ['Anong probinsya ang may pinakamaraming barangay?', 'Anong probinsya ang may pinakamaraming bayan?'],
        (f'According to the PSGC (June 2026), {most_b["name"]} has the most barangays ({fmt(most_b["n_barangays"])}), '
         f'{most_m["name"]} the most municipalities ({most_m["n_municipalities"]}) and {most_c["name"]} the most cities ({most_c["n_cities"]}).'),
        (f'Ayon sa PSGC (Hunyo 2026), {most_b["name"]} ang may pinakamaraming barangay ({fmt(most_b["n_barangays"])}), '
         f'{most_m["name"]} ang may pinakamaraming bayan ({most_m["n_municipalities"]}) at {most_c["name"]} ang may pinakamaraming lungsod ({most_c["n_cities"]}).'),
        [most_b['name'], most_m['name'], most_c['name'], 'barangay', 'municipality'], ['psa_psgc'], as_of=PSGC_AS_OF))
    return E


def METRO_DISPLAY(psgc) -> set[str]:
    reg = next(r for r in psgc['regions'] if r['code'] == '1300000000')
    return {city_disp(c['name']) for c in reg['independent'] if c['type'] == 'city'}


# ─────────────────────────── GE3: cities ───────────────────────────
def city_entries(psgc, provinces) -> list[dict]:
    prov_names = {p['name'] for p in provinces}
    region_of = {p['name']: p['region'] for p in provinces}
    rows = []  # (psgc_name, kind, province or None, region code, n_barangays)
    for p in provinces:
        for c in p['cities']:
            kind = 'icc' if c['name'] in ICC else 'cc'
            if c['name'] == NAGA_HUC and p['name'] == 'Camarines Sur':
                kind = 'naga'
            rows.append((c['name'], kind, p['name'], p['region'], c['n_barangays']))
    for r in psgc['regions']:
        for c in r['independent']:
            if c['type'] != 'city':
                continue
            if r['code'] == '1300000000':
                rows.append((c['name'], 'ncr', None, r['code'], c['n_barangays']))
            elif c['name'] == 'City of Isabela':
                rows.append((c['name'], 'isabela', 'Basilan', r['code'], c['n_barangays']))
            else:
                rows.append((c['name'], 'huc', HUC_IN.get(c['name']), r['code'], c['n_barangays']))
    bases: dict[str, int] = {}
    for n, *_ in rows:
        bases[base_name(n)] = bases.get(base_name(n), 0) + 1
    out = []
    dup_groups: dict[str, list] = {}
    for n, kind, prov, rcode, nb in rows:
        b = base_name(n)
        dup = bases[b] > 1
        disp = city_disp(n)
        s = slug(city_disp(n) + ('_' + prov if dup and prov else ''))
        _, ren, rtl, rc, group, _ = REGIONS[rcode]
        qn = city_disp(n) + (f', {prov}' if dup and prov else '')
        q_en = [f'Where is {qn}?', f'What province is {qn} in?']
        q_tl = [f'Saan ang {qn}?', f'Saang probinsya ang {qn}?']
        if not dup and b not in prov_names and b not in ('Manila', 'Quezon') and kind != 'ncr':
            q_tl.append(f'nasaan ang {b} city')
        if kind == 'ncr':
            a_en = f'{disp} is one of the 16 cities of Metro Manila (NCR). It is a highly urbanized city, so it belongs to no province.'
            a_tl = f'Ang {disp} ay isa sa 16 na lungsod ng Metro Manila (NCR). Highly urbanized city ito, kaya wala itong province.'
            if n == 'City of Manila':
                a_en += ' Manila is the capital of the Philippines.'
                a_tl = ('Ang Maynila ay isa sa 16 na lungsod ng Metro Manila (NCR) at ang kabisera ng Pilipinas. '
                        'Highly urbanized city ito, kaya wala itong province.')
                q_tl.append('Saan ang Maynila?')
            as_of = PSGC_AS_OF
        elif kind == 'huc':
            if prov:
                a_en = f'{disp} is a highly urbanized city in {prov}, {ren}. It is independent of the province of {prov}.'
                a_tl = f'Ang {disp} ay highly urbanized city sa {prov}, {rtl}. Hiwalay ito sa province ng {prov}.'
            else:
                a_en = f'{disp} is a highly urbanized city in {ren}. It does not belong to any province.'
                a_tl = f'Ang {disp} ay highly urbanized city sa {rtl}. Hindi ito sakop ng anumang province.'
            as_of = None
        elif kind == 'naga':
            a_en = (f'{disp} is in Camarines Sur, {ren}. It became a highly urbanized city after a plebiscite on November 21, 2026 '
                    f'(Proclamation 1267); before that it was an independent component city.')
            a_tl = (f'Ang {disp} ay nasa Camarines Sur, {rtl}. Naging highly urbanized city ito matapos ang plebisito noong '
                    f'Nobyembre 21, 2026 (Proclamation 1267); dati itong independent component city.')
            as_of = '2026-11'
        elif kind == 'icc':
            a_en = f'{disp} is in {prov}, {ren}. It is an independent component city, so the province does not govern it.'
            a_tl = f'Ang {disp} ay nasa {prov}, {rtl}. Independent component city ito, kaya hindi ito sakop ng province.'
            as_of = None
        elif kind == 'isabela':
            a_en = (f'{disp} is on Basilan island. It is a component city of Basilan, but for regional services it belongs to '
                    f'Region IX (Zamboanga Peninsula), not BARMM.')
            a_tl = (f'Ang {disp} ay nasa pulo ng Basilan. Component city ito ng Basilan, pero sa mga serbisyong panrehiyon ay '
                    f'nasa Region IX (Zamboanga Peninsula) ito, hindi sa BARMM.')
            as_of = None
        else:
            cap = ' It is the provincial capital.' if CAPITALS.get(prov) == n else ''
            cap_tl = ' Ito ang kabisera ng province.' if CAPITALS.get(prov) == n else ''
            a_en = f'{disp} is a component city of {prov}, in {ren}.{cap}'
            a_tl = f'Ang {disp} ay component city ng {prov}, sa {rtl}.{cap_tl}'
            as_of = None
        # Payat na keywords: ang pangalan ng lungsod isang beses lang (hal. "Lapu-Lapu City"), para hindi
        # matabunan ang tanong tungkol sa tao na kapangalan nito ("sino si Lapu-Lapu?").
        if n in OFFICIAL_NAME:
            a_en += f' Its official name is {OFFICIAL_NAME[n]}.'
            a_tl += f' Ang opisyal na pangalan nito ay {OFFICIAL_NAME[n]}.'
        kw = [city_disp(n)] + ([prov] if prov else []) + [ren.split(' (')[0]]
        out.append(entry(f'ge3.{s}.where', s, 'where', q_en, q_tl, a_en, a_tl, kw,
                         ['psa_psgc'] + (['official_gazette'] if kind == 'naga' else []), as_of=as_of))
        out.append(entry(f'ge3.{s}_barangays.what', f'{s}_barangays', 'what',
            [f'How many barangays are in {qn}?', f'Number of barangays in {qn}'],
            [f'Ilan ang barangay sa {qn}?', f'Ilang barangay mayroon ang {qn}?'],
            f'According to the PSGC (June 2026), {disp} has {fmt(nb)} barangays.',
            f'Ayon sa PSGC (Hunyo 2026), may {fmt(nb)} barangay ang {disp}.',
            ['barangay'] + ([prov] if prov else []), ['psa_psgc'], as_of=PSGC_AS_OF))
        if dup:
            dup_groups.setdefault(b, []).append((city_disp(n), prov, ren))
    for b, items in sorted(dup_groups.items()):
        s = slug(b + '_city')
        places_en = [f'{prov} ({ren.split(" (")[0]})' for _, prov, ren in items]
        places_tl = places_en
        out.append(entry(f'ge3.{s}.where', s, 'where',
            [f'Where is {b} City?', f'Which {b} City?'],
            [f'Saan ang {b} City?', f'Ilan ang {b} City sa Pilipinas?'],
            f'There are {len(items)} cities named {b} City: in {join_en(places_en)}.',
            f'May {len(items)} lungsod na {b} City: sa {join_tl(places_tl)}.',
            [b, f'{b} City'] + [p for _, p, _ in items], ['psa_psgc'], as_of=PSGC_AS_OF))
    return out


def main() -> None:
    load_taken()
    psgc, provinces, region_pop = load()
    ge2 = region_entries(psgc, provinces, region_pop) + province_entries(psgc, provinces) + national_entries(psgc, provinces)
    ge3 = city_entries(psgc, provinces)
    note = ('H6d-1 — generated by tool/knowledge/gen_ph_geo.py from PSA PSGC 2Q 2026 + 2024 POPCEN (via Wikidata, '
            'checked against PSA). Templates in own words, Dec 2026.')
    for pack, ents in (('ge2_ph_provinces', ge2), ('ge3_ph_cities', ge3)):
        data = {'pack': pack, 'subject': 'geography', 'cutoff': CUTOFF, 'note': note, 'entries': ents}
        f = OUT / f'{pack}.json'
        f.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
        print(f'✓ {f.relative_to(ROOT).as_posix()}: {len(ents)} entries')


if __name__ == '__main__':
    main()