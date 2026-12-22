#!/usr/bin/env python3
"""Zoe Knowledge H6d-3 — mga lungsod, bundok, pulo, lawa, ilog, dagat ng 195 bansa + map concepts.

Takbuhin (mula sa project root):
    python tool/knowledge/gen_world_places.py
    python tool/knowledge/check_knowledge.py

Binabasa:
    assets_src/knowledge/raw/world_places_2026-12-21.json   (Natural Earth 1:10m — bansa ng bawat lugar,
                                                             kinuwenta ni Claude gamit ang shapely)
    assets_src/knowledge/raw/wikidata_2026-12-20.json       (mga pangalan ng bansa, sa gen_world_geo)
    tool/knowledge/world_places_data.py                     (hand-checked: lungsod, ilog, lawa, notes)
Sinusulat:
    assets_src/knowledge/geography/ge7_world_cities.json   (GE7)
    assets_src/knowledge/geography/ge4_world_physical.json (GE4)
    assets_src/knowledge/geography/ge6_map.json            (GE6)

Huwag i-edit ang output JSON nang direkta — baguhin dito at takbuhin ulit.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import gen_world_geo as G           # noqa: E402  (mga pangalan ng bansa, helpers)
import world_places_data as D       # noqa: E402

ROOT = G.ROOT
RAW = ROOT / 'assets_src' / 'knowledge' / 'raw'
OUT = ROOT / 'assets_src' / 'knowledge' / 'geography'
MINE = {'ge7_world_cities', 'ge4_world_physical', 'ge6_map', 'ge5_ph_physical', 'ge8_people'}
join_en, join_tl, slug, dedup, qnorm = G.join_en, G.join_tl, G.slug, G.dedup, G.qnorm

# ─────────────────────────── entry (kapareho ng gen_world_geo, sariling TAKEN) ───────────────────────────
TAKEN: set[str] = set()
SEEN_Q: set[str] = set()
SEEN_ID: set[str] = set()
SKIPPED: list[str] = []


def load_taken():
    for f in (ROOT / 'assets_src' / 'knowledge').glob('*/*.json'):
        if f.parent.name == 'raw' or f.stem in MINE:
            continue
        for e in json.loads(f.read_text(encoding='utf-8')).get('entries', []):
            for q in e.get('q', {}).get('en', []) + e.get('q', {}).get('tl', []):
                TAKEN.add(qnorm(q))


def entry(eid, topic, typ, q_en, q_tl, a_en, a_tl, keywords, src, as_of=None, more=None):
    if eid in SEEN_ID:
        SKIPPED.append(eid + ' (id)')
        return None
    q_en = [q for q in dedup(q_en) if qnorm(q) not in TAKEN and qnorm(q) not in SEEN_Q][:5]
    q_tl = [q for q in dedup(q_tl) if qnorm(q) not in TAKEN and qnorm(q) not in SEEN_Q][:3]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < 3:
        SKIPPED.append(eid)
        return None
    SEEN_ID.add(eid)
    for q in q_en + q_tl:
        SEEN_Q.add(qnorm(q))
    for lang, a in (('en', a_en), ('tl', a_tl)):
        if len(a) > 300:
            sys.exit(f'{eid}: sagot ({lang}) {len(a)} > 300: {a}')
    if more:
        for lang in ('en', 'tl'):
            if len(more[lang]) > 600:
                sys.exit(f'{eid}: more ({lang}) > 600')
    e = {'id': eid, 'topic': topic, 'type': typ, 'q': {'en': q_en, 'tl': q_tl}, 'a': {'en': a_en, 'tl': a_tl}}
    if more:
        e['more'] = more
    e['keywords'] = dedup(keywords)
    e['src'] = src
    if not as_of:
        yrs = [int(y) for y in re.findall(r'\b(20[2-9]\d)\b', a_en + ' ' + (more or {}).get('en', ''))]
        if yrs:
            as_of = str(max(yrs))
    if as_of:
        e['as_of'] = as_of
    return e


# ─────────────────────────── bansa ───────────────────────────
def load_countries():
    by_iso, extra = G.load()
    disp = {}
    for iso in G.STATES:
        en, bare, tl = G.names(iso, by_iso[iso])
        disp[iso] = (en, bare, tl)
    return disp, extra


def c_en(isos, disp, the=True, cap=8):
    xs = [disp[i][0] if the else disp[i][1] for i in isos if i in disp]
    if len(xs) > cap:
        return ', '.join(xs[:cap - 1]) + ' and others'
    return join_en(xs) if xs else ''


def c_tl(isos, disp, cap=8):
    xs = [disp[i][2] for i in isos if i in disp]
    if len(xs) > cap:
        return ', '.join(xs[:cap - 1]) + ' at iba pa'
    return join_tl(xs) if xs else ''


# ─────────────────────────── pangalan ng lugar ───────────────────────────
SMALL = {'of', 'de', 'del', 'la', 'le', 'du', 'des', 'do', 'da', 'dos', 'al', 'and', 'the', 'el', 'des', 'en'}
ABBR = [(r'\bMTS?\s?\.', 'Mountains'), (r'\bMts\s?\.', 'Mountains'), (r'\bMTS\b', 'Mountains'), (r'\bRa\.', 'Range'), (r'\bPlat\.', 'Plateau'), (r'\bPen\.', 'Peninsula'), (r'\bCord\.', 'Cordillera'), (r'\bRA\.', 'Range'),
        (r'\bRa\.', 'Range'), (r'\bPLAT\.', 'Plateau'), (r'\bPlat\.', 'Plateau'), (r'\bPEN\.', 'Peninsula'),
        (r'\bPen\.', 'Peninsula'), (r'\bCORD\.', 'Cordillera'), (r'\bCord\.', 'Cordillera'), (r'\bArch\.', 'Archipelago'),
        (r'\bIS\.', 'Islands'), (r'\bIs\.', 'Islands'), (r'\bI\.', 'Island')]
NAME_FIX = {
    'HONSHÜ': 'Honshu', 'HOKKAIDÖ': 'Hokkaido', 'KYÜSHÜ': 'Kyushu', 'Corse': 'Corsica', 'Sardegna': 'Sardinia',
    'Sicilia': 'Sicily', 'Cheju I.': 'Jeju Island', 'DESIERTO DE ATACAMA': 'Atacama Desert',
    'RUB’ AL KHALI': "Rub' al Khali (Empty Quarter)", 'APPENNINI': 'Apennine Mountains', 'CHAÎNE ANNAMITIQUE': 'Annamite Range',
    'KJØLEN MOUNTAINS': 'Scandinavian Mountains', 'ELBURZ MTS.': 'Alborz Mountains', 'HAUT ATLAS': 'High Atlas',
    'PÉNINSULE D’UNGAVA': 'Ungava Peninsula', 'PEN. DE YUCATÁN': 'Yucatán Peninsula', 'ALTI-PLANICIE MEXICANA': 'Mexican Plateau',
    'PENÍNSULA IBÉRICA': 'Iberian Peninsula', 'PLANALTO DO MATO GROSSO': 'Mato Grosso Plateau', 'PLANALTO CENTRAL': 'Brazilian Central Plateau',
    'ISLAS CANARIAS': 'Canary Islands', 'ARCHIPIÉLAGO DE COLÓN': 'Galápagos Islands', 'NOUVELLE-CALÉDONIE': 'New Caledonia',
    'ÎLES MARQUESAS': 'Marquesas Islands', 'Îles Kerguelen': 'Kerguelen Islands', 'Føroyar': 'Faroe Islands',
    'Pelopónnisos': 'Peloponnese', 'Idhän Murzuq': 'Murzuq Desert', '‘Erg Chech': 'Erg Chech', '‘Erg Iguidi': 'Erg Iguidi',
    'Qeqertarsuaq': 'Disko Island', 'Kangertittivaq': 'Scoresby Sound', 'ISLAND OF NEWFOUNDLAND': 'Newfoundland',
    'ELLESMERE  ISLAND': 'Ellesmere Island', 'Estrecho de Magellanes': 'Strait of Magellan', 'Golfo de California': 'Gulf of California',
    'Bahía de Campeche': 'Bay of Campeche', 'Golfo de Panamá': 'Gulf of Panama', 'Golfe du Lion': 'Gulf of Lion', 'Bo Hai': 'Bohai Sea',
    'Inner Sea': 'Seto Inland Sea', 'Lago Titicaca': 'Lake Titicaca', 'Lago de Nicaragua': 'Lake Nicaragua',
    'Represa de Sobradinho': 'Sobradinho Reservoir', 'Lake Eyre North': 'Lake Eyre (Kati Thanda)', 'KOREA': 'Korean Peninsula',
    'FLORIDA': 'Florida Peninsula', 'BALKAN PEN.': 'Balkan Peninsula', 'SCANDINAVIA': 'Scandinavian Peninsula',
    'Cà Mau Point': 'Cà Mau Peninsula', 'Is. de Panamá': 'Isthmus of Panama', 'Istmo de Tehuantepec': 'Isthmus of Tehuantepec',
    'ISTHMUS OF KRA': 'Kra Isthmus', 'ARABIAN PENINSULA': 'Arabian Peninsula', 'INDOCHINA PENINSULA': 'Indochinese Peninsula',
    'GREAT RIFT VALLEY': 'Great Rift Valley', 'Hawai‘i': 'Hawaii (Big Island)', 'Kaua‘i': 'Kauai', 'O‘ahu': 'Oahu',
    'Moloka‘i': 'Molokai', 'Läna‘i': 'Lanai', 'Ni‘ihau': 'Niihau', 'Savai‘i': "Savai'i", 'Éfaté': 'Efate', 'Golfo San Jorge': 'Gulf of San Jorge',
    'Golfo de Guayaquil': 'Gulf of Guayaquil', 'Golfo de Tehuantepec': 'Gulf of Tehuantepec', 'Golfo San Matías': 'Gulf of San Matías',
    'Golfo de Penas': 'Gulf of Penas', 'Golfo Corcovado': 'Gulf of Corcovado', 'Baia de Maputo': 'Maputo Bay', 'Bahía Blanca': 'Bahía Blanca Bay',
    'Gulf of Khambhät': 'Gulf of Khambhat', 'Gulf of Olen‘k': 'Olenyok Gulf', 'Vil\'kitskogo Strait': 'Vilkitsky Strait',
    'La Pérouse Strait': 'La Pérouse Strait (Soya Strait)', 'S. Nevada': 'Sierra Nevada (Spain)', 'SIERRA NEVADA': 'Sierra Nevada (USA)',
    'Cord. Cantábrica': 'Cantabrian Mountains', 'Er Rif': 'Rif Mountains', 'Kopet Dag Mts .': 'Kopet Dag', 'Böhmerwald': 'Bohemian Forest',
    'Erzgebirge': 'Ore Mountains (Erzgebirge)', 'Hardanger-vidda': 'Hardangervidda', 'Finnmarks-vidda': 'Finnmarksvidda',
    'S. Dourada': 'Serra Dourada', 'S. de Pakaraima': 'Pakaraima Mountains', 'S. do Cachimbo': 'Serra do Cachimbo',
    'S. do Piaui': 'Serra do Piauí', 'S. dos Gradaús': 'Serra dos Gradaús', 'Arvalli Ra.': 'Aravalli Range', 'Chota Nägpur Plateau': 'Chota Nagpur Plateau',
    'SIKHOTE-ALIN’ RANGE': 'Sikhote-Alin Range', 'Plat. du Tademaït': 'Tademaït Plateau', 'Stavropol’ Plateau': 'Stavropol Plateau',
    'Bol’shezemel’skaya Tundra': 'Bolshezemelskaya Tundra', 'Yam Alin’ Range': 'Yam-Alin Range', 'P’yagina Pen.': 'Pyagina Peninsula',
    'Kotel’nyy I.': 'Kotelny Island', 'Novaya Sibir’ I.': 'New Siberia Island', 'Bol’shevik I.': 'Bolshevik Island',
    'Bol’shoy Begichev I.': 'Bolshoy Begichev Island', 'Greem Bell I.': 'Graham Bell Island', 'Zemlya Georga I.': 'Prince George Land',
    'Dângrêk Ra.': 'Dângrêk Mountains', 'Chaîne des Mongos': 'Bongo Massif', 'Jabal Nafüsah': 'Nafusa Mountains', 'Tihāmah': 'Tihamah',
    'Alföld': 'Great Hungarian Plain', 'Ilha de Marajó': 'Marajó Island', 'Isla de Chiloé': 'Chiloé Island', 'Myeik Arch.': 'Mergui Archipelago',
    'Vatnajökull': 'Vatnajökull glacier', 'CORDILLERA  REAL': 'Cordillera Real', 'Jabal al Abyad Plateau': 'Jebel Abyad Plateau',
    'Jilf al Kabir Plateau': 'Gilf Kebir Plateau', 'Libyan Plateau': 'Libyan Plateau', 'Hasa Plain': 'Al-Hasa Plain',
    'N.I. Volcanic Plateau': 'Volcanic Plateau (North Island)', 'GREAT LAKES': 'Great Lakes', 'Vale of Kashmir': 'Kashmir Valley',
    'Wilhelmina Gebergte': 'Wilhelmina Mountains', 'Lac Moeru': 'Lake Mweru', 'Qinghai Hu': 'Qinghai Lake', 'Lago Argentino': 'Lake Argentino', 'Sea of Japan': 'Sea of Japan', 'Lake Turkana': 'Lake Turkana',
}
# Huwag gawin (kapangalan ng bansa, rehiyon, PH = nasa GE5, o mali ang klase)
SKIP_NAMES = {'Cumberland Sound', 'GREENLAND', 'JAPAN', 'NEW ZEALAND', 'PHILIPPINES', 'FIJI', 'VANUATU', 'SAMOA IS.', 'SOLOMON ISANDS', 'BAHAMA ISLANDS',
              'ARCHIPEL DES COMORES', 'ILHAS DE CABO VERDE', 'ICELAND', 'MADAGASCAR', 'SRI LANKA', 'CUBA', 'Jamaica', 'Cyprus',
              'Malta', 'Trinidad', 'INDIA', 'LABRADOR', 'Nova Scotia', 'CENTRAL AMERICA', 'PUNJAB', 'Big Bend', 'Inner Seas',
              'Sargasso Sea', 'IRELAND', 'GREAT BRITAIN', 'Niue', 'Bonaparte', 'Batu Is.', 'Lyakhov Islands', 'WEST INDIES',
              'MALAY ARCHIPELAGO', 'MELANESIA', 'CANADIAN SHIELD', 'Transantarctic Mountains', 'Sarïr Kalanshiyu ar Ramli al Kabi',
              'Calabria', 'Selwyn Ra.', 'Buckland Tableland', 'Coastal Plain', 'COASTAL PLAIN', 'Campos Sertão', 'Entre Rios',
              'GREATER SUNDA ISLANDS', 'Hiva Oa', 'Nuku Hiva', 'Ua Pou', 'Raiatea', 'Moorea', 'Bora Bora', 'Tahiti',
              'Spitsbergen', 'Puerto Rico', 'Guam', 'Rota', 'Saipan', 'Tutuila',
              'CORD. CENTRAL', 'CORD. OCCIDENTAL', 'CORDILLERA OCCIDENTAL', 'CORDILLERA ORIENTAL', 'Central Highlands', 'Southern Ghats'}
PH_ISO = 'PHL'
ADM1_SKIP = {'Nord', 'Sud', 'Centre', 'Est', 'Ouest', 'Littoral', 'Maritime', 'Capital', 'Central', 'Northern', 'Southern', 'Eastern', 'Western'}
LAKE_SKIP = {'Georgian Bay', 'Lake Eyre South', 'Lake Kariba ', 'North Arm'}

TYPE_TL = {
    'Range/mtn': ('mountain range', 'kabundukan'), 'Desert': ('desert', 'disyerto'), 'Island': ('island', 'pulo'),
    'Island group': ('group of islands', 'kapuluan'), 'Plateau': ('plateau', 'talampas'), 'Plain': ('plain', 'kapatagan'),
    'Basin': ('basin', 'malawak na lunas (basin)'), 'Delta': ('river delta', 'delta ng ilog'), 'Pen/cape': ('peninsula', 'tangway'),
    'Peninsula': ('peninsula', 'tangway'), 'Valley': ('valley', 'lambak'), 'Lowland': ('lowland', 'mababang kapatagan'),
    'Isthmus': ('isthmus, a narrow strip of land joining two larger areas', 'isthmus, makitid na lupang nagdurugtong sa dalawang malaking lupain'),
    'Tundra': ('tundra region', 'tundra'), 'Wetlands': ('wetland', 'latian'), 'Gorge': ('gorge', 'bangin (gorge)'),
    'Foothills': ('foothill region', 'paanan ng kabundukan'), 'Depression': ('low basin (depression)', 'lubak (depression)'),
    'Lake': ('lake region', 'grupo ng lawa'),
    'sea': ('sea', 'dagat'), 'gulf': ('gulf', 'golpo'), 'bay': ('bay', 'look'), 'strait': ('strait', 'kipot'),
    'channel': ('channel', 'kanal (channel)'), 'sound': ('sound, a wide inlet of the sea', 'sound (malapad na look)'),
    'fjord': ('fjord, a long narrow inlet between cliffs', 'fjord (mahaba at makitid na look sa pagitan ng bangin)'),
    'lagoon': ('lagoon', 'lagoon (danaw)'), 'inlet': ('inlet', 'makitid na look'), 'ocean': ('ocean', 'karagatan'),
}
PLURAL_END = ('Mountains', 'Alps', 'Hills', 'Highlands', 'Ghats', 'Islands', 'Andes', 'Himalayas', 'Pamirs', 'Pyrenees',
              'Rockies', 'Plains', 'Pampas', 'Llanos', 'Ranges', 'Downs', 'Narrows', 'Gorges', 'Yungas', 'Selvas',
              'Lakes', 'Passages', 'Islands)', 'Vosges', 'Ardennes', 'Sudetes', 'Cyclades', 'Moluccas', 'Hebrides', 'Mountains (Erzgebirge)')
DISPUTE = {   # (EN, TL) — dagdag sa sagot; walang hatol
    'Crimea': ('Crimea is internationally recognized as part of Ukraine; Russia has controlled and claimed it since 2014.',
               'Kinikilala ng karamihan ng mundo na bahagi ng Ukraine ang Crimea; kontrolado at inaangkin ito ng Russia mula 2014.'),
    'Kuril Islands': ('Russia controls them; Japan claims the four southernmost islands, which it calls the Northern Territories.',
                      'Kontrolado ng Russia; inaangkin ng Hapon ang apat na pinakatimog na pulo, na tinatawag nitong Northern Territories.'),
    'Iturup': ('It is one of the southern Kuril islands controlled by Russia and claimed by Japan.',
               'Isa ito sa mga timog na pulo ng Kuril na kontrolado ng Russia at inaangkin ng Hapon.'),
    'Falkland Islands': ('They are a British overseas territory; Argentina claims them and calls them the Islas Malvinas.',
                         'Teritoryo ito ng United Kingdom; inaangkin ito ng Argentina at tinatawag na Islas Malvinas.'),
    'East Falkland': ('The Falklands are a British overseas territory claimed by Argentina.', 'Teritoryo ng UK ang Falklands na inaangkin ng Argentina.'),
    'West Falkland': ('The Falklands are a British overseas territory claimed by Argentina.', 'Teritoryo ng UK ang Falklands na inaangkin ng Argentina.'),
    'Kashmir Valley': ('Kashmir is disputed between India and Pakistan (and partly China).', 'Pinagtatalunan ng India at Pakistan (at bahagi ng Tsina) ang Kashmir.'),
    'Karakoram Range': ('Part of it lies in Kashmir, which is disputed between India, Pakistan and China.',
                        'Ang bahagi nito ay nasa Kashmir, na pinagtatalunan ng India, Pakistan at Tsina.'),
    'Sea of Japan': ('Korea calls it the East Sea, and the naming is disputed.', 'Tinatawag itong East Sea ng Korea, at pinagtatalunan ang pangalan.'),
    'Persian Gulf': ('Some Arab countries call it the Arabian Gulf.', 'Tinatawag itong Arabian Gulf ng ilang bansang Arabo.'),
    'Taiwan Strait': ('It separates mainland China from Taiwan.', 'Hinahati nito ang mainland ng Tsina at ang Taiwan.'),
    'Golan': None,
}
REGION_OVERRIDE = {
    'Crimea': ('Crimea is a peninsula on the northern coast of the Black Sea. It is internationally recognized as part of Ukraine; Russia has controlled and claimed it since 2014.',
               'Ang Crimea ay tangway sa hilagang baybayin ng Black Sea. Kinikilala ng karamihan ng mundo na bahagi ito ng Ukraine; kontrolado at inaangkin ito ng Russia mula 2014.'),
}
MARINE_FIX = {   # hand-checked na kapitbahay
    'Sea of Japan': 'JPN RUS PRK KOR', 'Philippine Sea': 'PHL JPN PLW', 'South China Sea': 'CHN VNM PHL MYS BRN IDN SGP KHM THA',
    'Taiwan Strait': 'CHN', 'Celebes Sea': 'PHL IDN MYS', 'Mediterranean Sea': 'ESP FRA MCO ITA MLT SVN HRV BIH MNE ALB GRC TUR CYP SYR LBN ISR PSE EGY LBY TUN DZA MAR',
    'Caribbean Sea': 'MEX BLZ GTM HND NIC CRI PAN COL VEN CUB JAM HTI DOM TTO GRD VCT LCA DMA ATG KNA BRB',
    'Red Sea': 'EGY SDN ERI DJI SAU YEM ISR JOR', 'Black Sea': 'TUR BGR ROU UKR RUS GEO', 'Baltic Sea': 'SWE FIN RUS EST LVA LTU POL DEU DNK',
    'Persian Gulf': 'IRN IRQ KWT SAU BHR QAT ARE OMN', 'North Sea': 'GBR NOR DNK DEU NLD BEL FRA',
    'Arabian Sea': 'IND PAK IRN OMN YEM SOM MDV', 'Andaman Sea': 'MMR THA IDN IND', 'Gulf of Thailand': 'THA KHM VNM MYS',
    'Adriatic Sea': 'ITA SVN HRV BIH MNE ALB', 'Caspian Sea': 'RUS KAZ TKM IRN AZE', 'Gulf of Mexico': 'USA MEX CUB',
    'Coral Sea': 'AUS PNG SLB VUT', 'Gulf of Guinea': 'LBR CIV GHA TGO BEN NGA CMR GNQ GAB STP', 'Sargasso Sea': '',
}
MARINE_TL = {'Mediterranean Sea': 'Dagat Mediteraneo', 'Black Sea': 'Black Sea (Dagat Itim)', 'Red Sea': 'Red Sea (Dagat Pula)',
             'Caspian Sea': 'Dagat Caspian', 'Dead Sea': 'Dead Sea (Dagat Patay)', 'South China Sea': 'South China Sea (Dagat Timog Tsina)'}


def clean(name: str) -> str:
    if name in NAME_FIX:
        return NAME_FIX[name]
    n = re.sub(r'\s+', ' ', name).strip()
    letters = [ch for ch in n if ch.isalpha()]
    if letters and sum(ch.isupper() for ch in letters) > len(letters) * 0.6:
        n = ' '.join(w.lower() if (i and w.lower() in SMALL) else w.capitalize() for i, w in enumerate(n.lower().split()))
        n = re.sub(r"(?<=[’'])([a-z])", lambda m: m.group(1).lower(), n)
    for pat, rep in ABBR:
        n = re.sub(pat, rep, n, flags=re.I) if pat.startswith(r'\bMTS') else re.sub(pat, rep, n)
    n = n.replace('’', "'").replace('‘', '').strip()
    return n


def is_plural(n):
    return n.endswith(PLURAL_END) or (n.endswith('s') and n.split()[-1] in {'Islands', 'Mountains', 'Hills', 'Highlands'})


def the_(n, cla):
    """'the' sa EN kapag kailangan (the Alps, the Sahara, the Gobi Desert …)."""
    if cla in ('Island',) and not n.startswith(('Isle', 'Island')):
        return n
    if n.startswith(('Lake ', 'Mount ', 'Mt ')) or cla == 'peak':
        return n
    if cla == 'lake' and not n.endswith(('Sea', 'Reservoir')):
        return n
    return 'the ' + n


# ─────────────────────────── GE7 — mga lungsod ───────────────────────────
def city_index(raw):
    idx = {}
    cols = raw['cities_cols']
    for row in raw['cities']:
        c = dict(zip(cols, row))
        for key in {c['name'], c['ascii']} | set(x for x in c['alt'].split('|') if x):
            idx.setdefault((c['iso'], key.lower()), c)
    return idx


def find_city(idx, iso, name):
    for k in (D.CITY_NE.get(name, name), name, re.sub(r'[^\x00-\x7f]', '', name)):
        c = idx.get((iso, k.lower()))
        if c:
            return c
    return None


def capitals_of(iso):
    kw = G.CAPITAL_KW.get(iso)
    return kw or []


def ge7(disp, raw, by_iso):
    idx = city_index(raw)
    out, used = [], []
    for iso in G.STATES:
        spec = D.CITIES.get(iso)
        if spec is None:     # PH — nasa GE3
            continue
        en, bare, tl = disp[iso]
        biggest, others = spec.split('|')
        big = [x for x in biggest.split('+') if x]
        oth = [x for x in others.split(',') if x]
        caps = capitals_of(iso) or [x['en'] for x in (by_iso[iso].get('capital') or [])][:1]
        caps = [G.CAPITAL_FIX.get(iso, c) if c not in big + oth else c for c in caps]
        cap = caps[0] if caps else None
        if iso == 'GNQ':
            cap = 'Ciudad de la Paz'
        s = slug(bare)
        # 1) pinakamalalaking lungsod
        if len(big) == 1 and not oth:
            a_en = f'{big[0]} is the main city of {en}' + (', and the capital.' if big[0] == cap else '.')
            a_tl = f'Ang {big[0]} ang pangunahing lungsod ng {tl}' + (' at ang kabisera nito.' if big[0] == cap else '.')
        else:
            if len(big) == 1:
                a_en = f'The largest city of {en} is {big[0]}' + (', the capital.' if big[0] == cap else '.')
                a_tl = f'Ang pinakamalaking lungsod ng {tl} ay {big[0]}' + (', ang kabisera.' if big[0] == cap else '.')
            else:
                a_en = f'The largest cities of {en} are {join_en(big)}, close in size.'
                a_tl = f'Ang pinakamalalaking lungsod ng {tl} ay {join_tl(big)}, halos magkasinlaki.'
            if oth:
                a_en += f' Other big cities include {join_en(oth)}.'
                a_tl += f' Kasama sa iba pang malalaking lungsod ang {join_tl(oth)}.'
            if cap and cap not in big + oth and iso not in ('VAT', 'MCO', 'SGP'):
                a_en += f' The capital is {cap}.'
                a_tl += f' Ang kabisera ay {cap}.'
        out.append(entry(f'ge7.{s}_cities.what', f'{s}_cities', 'what',
                         [f'What is the largest city in {bare}?', f'What are the biggest cities in {bare}?',
                          f'Biggest city of {bare}', f'Main cities of {bare}'],
                         [f'Ano ang pinakamalaking lungsod sa {tl}?', f'Anong malalaking lungsod ang nasa {tl}?'],
                         a_en, a_tl, [bare, tl, 'largest city', 'biggest city', 'lungsod'] + big + oth,
                         ['natural_earth', 'un_wup']))
        # 2) nasaan ang bawat lungsod (kabisera + iba pa)
        names = dedup(([cap] if cap else []) + big + oth)
        for nm in names:
            c = find_city(idx, iso, nm)
            if c:
                used.append(c)
            adm1 = (c or {}).get('adm1') or ''
            if adm1 and (adm1.lower() in nm.lower() or nm.lower() in adm1.lower() or len(adm1) > 30
                         or adm1.startswith('City of') or adm1.endswith(('iaus', 'os', 'City')) or adm1 in ADM1_SKIP):
                adm1 = ''
            role_en, role_tl = [], []
            if nm == cap:
                role_en.append(f'the capital of {en}'); role_tl.append(f'kabisera ng {tl}')
            if nm in big and len(names) > 1:
                role_en.append('its largest city' if len(big) == 1 else 'one of its largest cities')
                role_tl.append('pinakamalaking lungsod nito' if len(big) == 1 else 'isa sa pinakamalalaking lungsod nito')
            elif nm in oth:
                role_en.append(f'one of the largest cities of {en}'); role_tl.append(f'isa sa malalaking lungsod ng {tl}')
            if not role_en:
                role_en.append(f'a city in {en}'); role_tl.append(f'lungsod sa {tl}')
            loc_en = f' It is in {adm1}.' if adm1 else ''
            loc_tl = f' Nasa {adm1} ito.' if adm1 else ''
            if nm == cap and iso in ('VAT', 'MCO', 'SGP'):
                a_en = f'{nm} is a city-state: the city and the country are the same.'
                a_tl = f'Ang {nm} ay city-state: iisa ang lungsod at ang bansa.'
            else:
                a_en = f'{nm} is {" and ".join(role_en)}.{loc_en}'
                a_tl = f'Ang {nm} ay {" at ".join(role_tl)}.{loc_tl}'
            more = None
            if nm in D.CITY_NOTE and D.CITY_NOTE[nm]:
                n_en, n_tl = D.CITY_NOTE[nm]
                if len(a_en) + len(n_en) < 290 and len(a_tl) + len(n_tl) < 290:
                    a_en, a_tl = a_en + ' ' + n_en, a_tl + ' ' + n_tl
                else:
                    more = {'en': n_en, 'tl': n_tl}
            if iso == 'GNQ' and nm == 'Malabo':
                more = {'en': 'It was the capital until a January 2026 decree moved the capital to Ciudad de la Paz.',
                        'tl': 'Ito ang kabisera hanggang ilipat ng isang dekreto noong Enero 2026 ang kabisera sa Ciudad de la Paz.'}
            qn = f'{nm}, {bare}' if nm in D.CITY_AMBIG else nm
            q_en = [f'Where is {qn}?', f'What country is {qn} in?', f'Which country is {nm} in?' if nm not in D.CITY_AMBIG else f'Where is {nm} in {bare}?']
            q_tl = [f'Saan ang {qn}?', f'Saang bansa ang {qn}?']
            out.append(entry(f'ge7.city_{slug(nm)}_{iso.lower()}.where', f'city_{slug(nm)}', 'where', q_en, q_tl,
                             a_en, a_tl, [nm, bare, tl, 'city', 'lungsod'] + ([adm1] if adm1 else []),
                             ['natural_earth'], more=more,
                             as_of='2026' if iso == 'GNQ' and nm in ('Malabo', 'Ciudad de la Paz') else None))
    out += world_city_records()
    return [e for e in out if e], used


def world_city_records():
    R = []
    R.append(entry('ge7.largest_cities_world.what', 'largest_cities_world', 'what',
                   ['What is the largest city in the world?', 'What is the most populous city in the world?',
                    'Biggest city in the world', 'Is Tokyo still the largest city in the world?'],
                   ['Ano ang pinakamalaking lungsod sa mundo?', 'Anong lungsod ang may pinakamaraming tao sa mundo?'],
                   'In the UN World Urbanization Prospects 2025, Jakarta is the most populous city, with about 42 million people, followed by Dhaka (about 37 million) and Tokyo (about 33 million).',
                   'Sa UN World Urbanization Prospects 2025, Jakarta ang lungsod na may pinakamaraming tao, mga 42 milyon, kasunod ang Dhaka (mga 37 milyon) at Tokyo (mga 33 milyon).',
                   ['Jakarta', 'Dhaka', 'Tokyo', 'largest city', 'pinakamalaking lungsod', 'world'], ['un_wup'], as_of='2025',
                   more={'en': 'The 2025 edition counts cities in a new, uniform way, so Tokyo, the leader in earlier editions, dropped to third. The UN expects Dhaka to become the largest city by 2050.',
                         'tl': 'Bagong paraan ng pagbilang ng lungsod ang ginamit sa 2025 na edisyon, kaya bumaba sa ikatlo ang Tokyo, na nangunguna dati. Inaasahan ng UN na Dhaka ang magiging pinakamalaki pagsapit ng 2050.'}))
    R.append(entry('ge7.top10_cities.what', 'top10_cities', 'what',
                   ['What are the ten largest cities in the world?', 'Top 10 most populous cities', 'List of the biggest cities in the world'],
                   ['Ano ang sampung pinakamalaking lungsod sa mundo?', 'Top 10 na lungsod sa mundo'],
                   'In the UN 2025 ranking, the ten largest cities are Jakarta, Dhaka, Tokyo, New Delhi, Shanghai, Guangzhou, Cairo, Manila, Kolkata and Seoul. Cairo is the only one outside Asia.',
                   'Sa ranggo ng UN noong 2025, ang sampung pinakamalaking lungsod ay Jakarta, Dhaka, Tokyo, New Delhi, Shanghai, Guangzhou, Cairo, Manila, Kolkata at Seoul. Cairo lang ang wala sa Asya.',
                   ['top 10', 'largest cities', 'Manila', 'Jakarta', 'world'], ['un_wup'], as_of='2025'))
    R.append(entry('ge7.manila_world_rank.what', 'manila_world_rank', 'what',
                   ['World rank of Manila by population', 'Is Manila one of the largest cities in the world?',
                    'What is Manila ranked among world cities?'],
                   ['Isa ba ang Maynila sa pinakamalalaking lungsod sa mundo?', 'Pang-ilan ang Maynila sa mundo?'],
                   'Yes. In the UN World Urbanization Prospects 2025, the Manila urban area ranks eighth in the world by population.',
                   'Oo. Sa UN World Urbanization Prospects 2025, ikawalo sa mundo ang urban area ng Maynila ayon sa dami ng tao.',
                   ['Manila', 'Maynila', 'rank', 'largest cities', 'world'], ['un_wup'], as_of='2025'))
    R.append(entry('ge7.megacity.define', 'megacity', 'define',
                   ['What is a megacity?', 'How many megacities are there?', 'Define megacity'],
                   ['Ano ang megacity?', 'Ilan ang megacity sa mundo?'],
                   'A megacity is a city with 10 million people or more. The UN counted 33 megacities in 2025, 19 of them in Asia.',
                   'Ang megacity ay lungsod na may 10 milyong tao o higit pa. 33 ang megacity na binilang ng UN noong 2025, at 19 dito ay nasa Asya.',
                   ['megacity', '10 million', 'lungsod'], ['un_wup'], as_of='2025'))
    R.append(entry('ge7.highest_capital.what', 'highest_capital', 'what',
                   ['What is the highest capital city in the world?', 'Which capital is the highest above sea level?'],
                   ['Ano ang pinakamataas na kabisera sa mundo?', 'Anong kabisera ang pinakamataas mula sa dagat?'],
                   'La Paz, Bolivia\'s seat of government, is the highest, at about 3,600 m. Among official capitals, Quito in Ecuador is highest, at about 2,850 m.',
                   'Ang La Paz, upuan ng gobyerno ng Bolivia, ang pinakamataas, mga 3,600 m. Sa mga opisyal na kabisera, Quito sa Ecuador ang pinakamataas, mga 2,850 m.',
                   ['La Paz', 'Quito', 'highest capital', 'kabisera'], ['natural_earth']))
    R.append(entry('ge7.northernmost_capital.what', 'northernmost_capital', 'what',
                   ['What is the northernmost capital in the world?', 'What is the southernmost capital in the world?'],
                   ['Ano ang pinakahilagang kabisera sa mundo?', 'Ano ang pinakatimog na kabisera sa mundo?'],
                   'Reykjavík, Iceland, is the northernmost capital of a country. Wellington, New Zealand, is the southernmost.',
                   'Ang Reykjavík sa Iceland ang pinakahilagang kabisera ng isang bansa. Ang Wellington sa New Zealand ang pinakatimog.',
                   ['Reykjavík', 'Wellington', 'capital', 'kabisera', 'northernmost', 'southernmost'], ['natural_earth']))
    R.append(entry('ge7.capital_changes.what', 'capital_changes', 'what',
                   ['Which countries moved their capital?', 'Which countries changed their capital city?', 'Is Indonesia moving its capital?'],
                   ['Anong mga bansa ang naglipat ng kabisera?', 'Lilipat ba ng kabisera ang Indonesia?'],
                   'Examples: Brazil moved to Brasília (1960), Nigeria to Abuja (1991), Kazakhstan to Astana (1997), Myanmar to Naypyidaw (2006) and Equatorial Guinea to Ciudad de la Paz (2026 decree).',
                   'Halimbawa: lumipat ang Brazil sa Brasília (1960), Nigeria sa Abuja (1991), Kazakhstan sa Astana (1997), Myanmar sa Naypyidaw (2006) at Equatorial Guinea sa Ciudad de la Paz (dekreto 2026).',
                   ['capital', 'kabisera', 'Brasília', 'Abuja', 'Astana', 'Naypyidaw', 'Nusantara'], ['natural_earth'], as_of='2026',
                   more={'en': 'Indonesia is building Nusantara on Borneo as its new capital; by law Jakarta stays the capital until a presidential decree makes the move official.',
                         'tl': 'Itinatayo ng Indonesia ang Nusantara sa Borneo bilang bagong kabisera; ayon sa batas, Jakarta pa rin ang kabisera hangga\'t walang dekreto ng presidente na opisyal na naglilipat.'}))
    return R


# ─────────────────────────── GE4 — anyong lupa at tubig ───────────────────────────
PEAK_FIX = {'Mount Everest': ('Mount Everest', 8849), 'Cerro Aconcagua': ('Aconcagua', 6961), 'Kanchenjunga': ('Kangchenjunga', 8586),
            'Pik Imeni Ismail Samani': ('Ismoil Somoni Peak', 7495), 'Pik Pobeda': ('Jengish Chokusu (Pik Pobedy)', 7439),
            'Nowshak': ('Noshaq', 7492), 'Nevado Ojos del Salado': ('Ojos del Salado', 6893), 'Gongga Shan': ('Mount Gongga', 7556),
            'Muztag Feng': ('Muztagh Ata', 7546), 'Mount Kilimanjaro': ('Mount Kilimanjaro', 5895), 'Kilimanjaro': ('Mount Kilimanjaro', 5895),
            'Mt. McKinley': ('Denali', 6190), 'Mount McKinley': ('Denali', 6190), 'Denali': ('Denali', 6190),
            'Mont Blanc': ('Mont Blanc', 4806), 'Elbrus': ('Mount Elbrus', 5642), 'Gora El’brus': ('Mount Elbrus', 5642),
            'Mount Kosciuszko': ('Mount Kosciuszko', 2228), 'Puncak Jaya': ('Puncak Jaya', 4884), 'Mount Kinabalu': ('Mount Kinabalu', 4095),
            'Fuji-san': ('Mount Fuji', 3776), 'Fuji': ('Mount Fuji', 3776), 'Mauna Kea': ('Mauna Kea', 4207)}
PEAK_PREFIX = ('Cerro ', 'Volcán ', 'Nevado ', 'Pico ', 'Monte ', 'Mont ')
PEAK_NOTE = {
    'Mount Everest': ('It is the highest mountain on Earth above sea level; its height of 8,848.86 m was agreed by China and Nepal in 2020.',
                      'Ito ang pinakamataas na bundok sa mundo mula sa dagat; ang taas nitong 8,848.86 m ay pinagkasunduan ng Tsina at Nepal noong 2020.'),
    'K2': ('It is the second-highest mountain in the world. Its Pakistani side is in the part of Kashmir that Pakistan administers.',
           'Ito ang ikalawang pinakamataas na bundok sa mundo. Ang panig nito sa Pakistan ay nasa bahagi ng Kashmir na hawak ng Pakistan.'),
    'Aconcagua': ('It is the highest mountain outside Asia and the highest in the Americas.',
                  'Ito ang pinakamataas na bundok sa labas ng Asya at sa buong Americas.'),
    'Mount Kilimanjaro': ('It is the highest mountain in Africa and the tallest free-standing mountain in the world.',
                          'Ito ang pinakamataas na bundok sa Africa at pinakamataas na bundok na nag-iisa (hindi bahagi ng kabundukan).'),
    'Denali': ('It is the highest mountain in North America.', 'Ito ang pinakamataas na bundok sa North America.'),
    'Mount Elbrus': ('It is often listed as the highest mountain in Europe.', 'Madalas itong ituring na pinakamataas na bundok sa Europa.'),
    'Ojos del Salado': ('It is the highest volcano in the world.', 'Ito ang pinakamataas na bulkan sa mundo.'),
    'Mauna Kea': ('Measured from its base on the ocean floor, it is over 10,000 m tall, taller than Everest.',
                  'Kung susukatin mula sa paanan nito sa sahig ng dagat, lampas 10,000 m ito, mas mataas pa sa Everest.'),
    'Puncak Jaya': ('It is the highest mountain in Oceania and on any island.', 'Ito ang pinakamataas na bundok sa Oceania at sa anumang pulo.'),
    'Mount Fuji': ('It is an active volcano and the highest mountain in Japan.', 'Isa itong aktibong bulkan at pinakamataas na bundok sa Hapon.'),
    'Mont Blanc': ('It is the highest mountain of the Alps, on the border of France and Italy.', 'Ito ang pinakamataas na bundok sa Alps, sa hangganan ng France at Italya.'),
}


def peak_name(n):
    if n in PEAK_FIX:
        return PEAK_FIX[n]
    nm = n
    for p in PEAK_PREFIX:
        if nm.startswith(p) and len(nm) > len(p) + 3:
            nm = nm[len(p):]
            break
    return nm.replace('’', "'"), None


def where_en(isos, terrs, disp, region=None):
    t = [x[1] for x in terrs if x and x[0] and x[1] and x[1] not in {disp[i][1] for i in isos if i in disp}]
    base = c_en(isos, disp)
    if t and len(isos) == 1:
        return f'{t[0]} ({disp[isos[0]][1]})', f'{t[0]} ({disp[isos[0]][2]})'
    return base, c_tl(isos, disp)


def ge4(disp, raw):
    out = []
    # ── bundok ──
    peaks = [p for p in raw['peaks'] if p['cla'] == 'mountain' and p['isos'] and p['elev']]
    best = {}
    for p in peaks:
        i = p['isos'][0]
        if i not in best or p['elev'] > best[i]['elev']:
            best[i] = p
    pick = [p for p in peaks if p['sr'] <= 5] + [p for p in best.values() if p['sr'] > 5]
    seen = set()
    for p in sorted(pick, key=lambda p: -p['elev']):
        nm, fixed = peak_name(p['name'])
        if nm in seen or PH_ISO in p['isos'][:1]:
            continue
        seen.add(nm)
        elev = fixed or p['elev']
        isos = [i for i in p['isos'] if i in disp][:3]
        if not isos:
            continue
        w_en, w_tl = c_en(isos, disp), c_tl(isos, disp)
        if len(isos) > 1:
            loc_en, loc_tl = f'on the border of {w_en}', f'sa hangganan ng {w_tl}'
        elif p.get('terr') and p['terr'] != disp[isos[0]][1]:
            loc_en, loc_tl = f'in {p["terr"]} ({disp[isos[0]][1]})', f'sa {p["terr"]} ({disp[isos[0]][2]})'
        else:
            loc_en, loc_tl = f'in {w_en}', f'sa {w_tl}'
        is_volc = 'Volcán' in p['name'] or 'Volcano' in p['name']
        kind_en, kind_tl = ('volcano', 'bulkan') if is_volc else ('mountain', 'bundok')
        a_en = f'{nm} is a {kind_en} {loc_en}, about {elev:,} meters high.'
        a_tl = f'Ang {nm} ay {kind_tl} {loc_tl}, mga {elev:,} metro ang taas.'
        if nm in PEAK_NOTE:
            a_en += ' ' + PEAK_NOTE[nm][0]
            a_tl += ' ' + PEAK_NOTE[nm][1]
        qn = nm if nm.startswith(('Mount', 'Mt')) or ' ' in nm else nm
        alias = [p['name']] if p['name'] != nm else []
        out.append(entry(f'ge4.peak_{slug(nm)}.what', f'peak_{slug(nm)}', 'what',
                         [f'Where is {qn}?', f'How high is {qn}?', f'How tall is {qn}?', f'Which country is {qn} in?'],
                         [f'Saan ang {qn}?', f'Gaano kataas ang {qn}?'],
                         a_en, a_tl, [nm, 'mountain', 'bundok', 'height', 'taas'] + alias + [disp[i][1] for i in isos],
                         ['natural_earth']))
    # ── kabundukan, pulo, disyerto, atbp. ──
    SR = {'Range/mtn': 4, 'Island': 5, 'Island group': 5, 'Desert': 5, 'Plateau': 4, 'Plain': 3, 'Basin': 4, 'Delta': 4,
          'Pen/cape': 3, 'Valley': 4, 'Lowland': 3, 'Isthmus': 3, 'Tundra': 2, 'Wetlands': 5, 'Gorge': 4, 'Foothills': 3,
          'Depression': 5, 'Lake': 4}
    seen = set()
    for r in sorted(raw['regions'], key=lambda r: (r['sr'], r['name'])):
        cla = r['cla']
        if cla not in SR or r['sr'] > SR[cla] or not r['isos'] or r['name'] in SKIP_NAMES:
            continue
        if PH_ISO in r['isos'][:1]:
            continue
        nm = clean(r['name'])
        if nm == 'Iberian Peninsula':
            cla = 'Pen/cape'
        if cla == 'Island group' and not is_plural(nm) and not nm.endswith(('s', 'Archipelago')):
            cla = 'Island'
        key = nm.lower()
        if key in seen:
            continue
        seen.add(key)
        isos = [i for i in r['isos'] if i in disp]
        if not isos:
            continue
        t_en, t_tl = TYPE_TL[cla]
        terr = [x[1] for x in r.get('terrs') or [] if x and x[0] and x[1]]
        terr = [t for t in terr if t not in {disp[i][1] for i in isos} and t not in {'France', 'Norway'}]
        if terr and len(isos) == 1 and cla in ('Island', 'Island group'):
            w_en = f'{terr[0]}, a territory of {disp[isos[0]][0]}'
            w_tl = f'{terr[0]}, teritoryo ng {disp[isos[0]][2]}'
            if terr[0] == 'Greenland':
                w_en = 'Greenland, part of the Kingdom of Denmark'; w_tl = 'Greenland, bahagi ng Kaharian ng Denmark'
        else:
            w_en, w_tl = c_en(isos, disp), c_tl(isos, disp)
        pl = is_plural(nm)
        art = 'an' if t_en[0] in 'aeiou' else 'a'
        the_n = the_(nm, cla)
        Name = the_n[0].upper() + the_n[1:]
        if cla in ('Island', 'Island group') and terr and len(isos) == 1:
            a_en = f'{Name} {"are" if pl else "is"} {"a group of islands" if pl else art + " " + t_en} in {w_en}.'
        else:
            cross = len(isos) > 1 and cla in ('Range/mtn', 'Desert', 'Plateau', 'Plain', 'Basin')
            if pl:
                kind = {'Range/mtn': 'a mountain range', 'Island group': 'a group of islands'}.get(cla, t_en + 's')
                a_en = f'{Name} are {kind} {"stretching across" if cross else "in"} {w_en}.'
            else:
                a_en = f'{Name} is {art} {t_en} {"stretching across" if cross else "in"} {w_en}.'
        a_tl = f'Ang {nm} ay {t_tl} sa {w_tl}.'
        if nm in REGION_OVERRIDE:
            a_en, a_tl = REGION_OVERRIDE[nm]
        more = None
        if nm in DISPUTE and DISPUTE[nm] and nm not in REGION_OVERRIDE:
            a_en += ' ' + DISPUTE[nm][0]
            a_tl += ' ' + DISPUTE[nm][1]
        if len(a_en) > 300 or len(a_tl) > 300:
            sys.exit(f'mahaba: {nm}')
        n_q = the_n
        qs_en = [f'Where {"are" if pl else "is"} {n_q}?', f'Which countries {"are" if pl else "is"} {n_q} in?' if len(isos) > 1
                 else f'Which country {"are" if pl else "is"} {n_q} in?', f'What {"are" if pl else "is"} {n_q}?']
        qs_tl = [f'Saan ang {nm}?', f'Saang bansa ang {nm}?']
        alias = [r['name']] if r['name'] != nm else []
        out.append(entry(f'ge4.{slug(nm)}.where', slug(nm), 'where', qs_en, qs_tl, a_en, a_tl,
                         [nm, t_en.split(',')[0], t_tl.split(' (')[0]] + alias + [disp[i][1] for i in isos[:6]],
                         ['natural_earth'], more=more))
    # ── lawa ──
    seen = set()
    for l in sorted(raw['lakes'], key=lambda l: -l['km2']):
        if not l['isos'] or l['name'] in SKIP_NAMES or PH_ISO in l['isos'][:1]:
            continue
        if not (l['sr'] <= 3 or l['km2'] >= 2500):
            continue
        nm = clean(l['name'])
        if nm.lower() in seen or ' Bay' in nm or nm.startswith(('Zalew', 'Kakhovka')) or nm in LAKE_SKIP:
            continue
        seen.add(nm.lower())
        isos = [i for i in l['isos'] if i in disp]
        if not isos:
            continue
        res = bool(l.get('dam')) or 'Reservoir' in nm or 'Represa' in l['name'] or 'Vodokhranilishche' in l['name']
        kind_en, kind_tl = ('reservoir (man-made lake)', 'imbakan ng tubig (gawang-taong lawa)') if res else ('lake', 'lawa')
        w_en, w_tl = c_en(isos, disp), c_tl(isos, disp)
        border = len(isos) > 1
        a_en = f'{nm} is a {kind_en} {"shared by" if border else "in"} {w_en}.'
        a_tl = f'Ang {nm} ay {kind_tl} {"na hati ng" if border else "sa"} {w_tl}.'
        ar = D.LAKE_AREA.get(nm)
        if ar:
            a_en += f' It covers about {ar:,} square kilometers.'
            a_tl += f' Mga {ar:,} kilometro kuwadrado ang lawak nito.'
        if D.LAKE_NOTE.get(nm):
            n_en, n_tl = D.LAKE_NOTE[nm]
            if len(a_en) + len(n_en) < 299 and len(a_tl) + len(n_tl) < 299:
                a_en, a_tl = a_en + ' ' + n_en, a_tl + ' ' + n_tl
        q = nm
        out.append(entry(f'ge4.lake_{slug(nm)}.where', f'lake_{slug(nm)}', 'where',
                         [f'Where is {q}?', f'Which country is {q} in?' if not border else f'Which countries share {q}?',
                          f'How big is {q}?'],
                         [f'Saan ang {q}?', f'Gaano kalaki ang {q}?'],
                         a_en, a_tl, [nm, 'lake', 'lawa'] + ([l['name']] if l['name'] != nm else []) + [disp[i][1] for i in isos[:5]],
                         ['natural_earth']))
    # ── ilog (hand) ──
    for (n, n_tl, isos, km, mouth, mouth_tl, note) in D.RIVERS:
        isos = isos.split()
        if 'FRA' in isos and n == 'Maroni':
            w_en, w_tl = 'Suriname and French Guiana (France)', 'Suriname at French Guiana (France)'
        else:
            w_en, w_tl = c_en(isos, disp), c_tl(isos, disp)
        bare = n.split(' (')[0]
        rn = bare if bare.endswith('River') or bare in ('Blue Nile', 'White Nile', 'Rio Grande') else f'{bare} River'
        the_rn = 'the ' + rn
        a_en = f'{the_rn[0].upper() + the_rn[1:]} is about {km:,} km long. It flows through {w_en} and ends in the {mouth}.' \
            if not mouth.endswith(('River', 'Basin', 'inland)')) and not mouth.startswith(('Lake', 'Nile', 'Sistan', 'Aral', 'Okavango', 'Juba', 'Shatt', 'Río', 'Gulf of Ob', 'Mississippi')) \
            else f'{the_rn[0].upper() + the_rn[1:]} is about {km:,} km long. It flows through {w_en} and ends in {mouth}.'
        a_tl = f'Mga {km:,} km ang haba ng {n_tl}. Dumadaloy ito sa {w_tl} at nagtatapos sa {mouth_tl}.'
        if len(isos) == 1:
            a_en = a_en.replace('flows through', 'flows through')
        more = {'en': note, 'tl': D.RIVER_NOTE_TL[n]} if note else None
        q_en = [f'Where is {the_rn}?', f'How long is {the_rn}?', f'Which countries does {the_rn} flow through?'
                if len(isos) > 1 else f'Which country is {the_rn} in?', f'Where does {the_rn} end?']
        q_tl = [f'Saan dumadaloy ang {n_tl}?', f'Gaano kahaba ang {n_tl}?']
        out.append(entry(f'ge4.river_{slug(bare)}.where', f'river_{slug(bare)}', 'where', q_en, q_tl, a_en, a_tl,
                         [bare, 'river', 'ilog', n_tl] + [disp[i][1] for i in isos if i in disp][:6], ['natural_earth'], more=more))
    # ── dagat, golpo, look, kipot ──
    seen = set()
    for m in sorted(raw['marine'], key=lambda m: (m['sr'], m['name'])):
        if m['sr'] > 5 and m['cla'] not in ('strait',):
            continue
        if m['sr'] > 6 or m['name'] in SKIP_NAMES or m['cla'] == 'ocean':
            continue
        nm = clean(m['name'])
        if nm in ('Philippine Sea', 'Sulu Sea', 'Celebes Sea') or nm.lower() in seen:
            continue      # nasa GE5
        seen.add(nm.lower())
        isos = (MARINE_FIX.get(nm) or ' '.join(m['isos'])).split()
        isos = [i for i in isos if i in disp]
        if not isos:
            continue
        t_en, t_tl = TYPE_TL[m['cla']]
        art = 'an' if t_en[0] in 'aeiou' else 'a'
        the_n = nm if nm.startswith(('Lake', 'Bay of', 'Gulf of')) is False and nm.startswith(('the ',)) else 'the ' + nm
        Name = the_n[0].upper() + the_n[1:]
        w_en, w_tl = c_en(isos, disp, cap=9), c_tl(isos, disp, cap=9)
        if nm == 'Caspian Sea':
            a_en = 'The Caspian Sea is the largest lake in the world, about 371,000 square kilometers. It is shared by Russia, Kazakhstan, Turkmenistan, Iran and Azerbaijan.'
            a_tl = 'Ang Dagat Caspian ang pinakamalaking lawa sa mundo, mga 371,000 kilometro kuwadrado. Hati rito ang Russia, Kazakhstan, Turkmenistan, Iran at Azerbaijan.'
        else:
            a_en = f'{Name} is {art} {t_en}. ' + (f'It touches the coast of {w_en}.' if len(isos) > 1 else f'It is off the coast of {w_en}.')
            ntl = MARINE_TL.get(nm, nm)
            a_tl = f'Ang {ntl} ay {t_tl}. ' + (f'Nasa baybayin ito ng {w_tl}.' if len(isos) > 1 else f'Nasa baybayin ito ng {w_tl}.')
        if nm == 'South China Sea':
            a_en += ' Several countries have overlapping claims there.'
            a_tl += ' May magkakapatong na pag-angkin dito ang ilang bansa.'
        more = None
        if nm in DISPUTE and DISPUTE[nm]:
            if len(a_en) + len(DISPUTE[nm][0]) < 299:
                a_en += ' ' + DISPUTE[nm][0]; a_tl += ' ' + DISPUTE[nm][1]
            else:
                more = {'en': DISPUTE[nm][0], 'tl': DISPUTE[nm][1]}
        if nm == 'South China Sea':
            more = {'en': 'The Philippines calls the part within its exclusive economic zone the West Philippine Sea. In 2016, an arbitral tribunal under the UN Convention on the Law of the Sea ruled that China\'s "nine-dash line" claim has no legal basis; China rejects the ruling.',
                    'tl': 'West Philippine Sea ang tawag ng Pilipinas sa bahaging nasa loob ng exclusive economic zone nito. Noong 2016, nagpasya ang isang arbitral tribunal sa ilalim ng UN Convention on the Law of the Sea na walang legal na batayan ang "nine-dash line" ng Tsina; hindi tinatanggap ng Tsina ang pasya.'}
        qs_en = [f'Where is {the_n}?', f'Which countries border {the_n}?', f'What is {the_n}?']
        qs_tl = [f'Saan ang {MARINE_TL.get(nm, nm)}?', f'Anong mga bansa ang nasa tabi ng {nm}?']
        out.append(entry(f'ge4.sea_{slug(nm)}.where', f'sea_{slug(nm)}', 'where', qs_en, qs_tl, a_en, a_tl,
                         [nm, t_en.split(',')[0], t_tl.split(' (')[0]] + [disp[i][1] for i in isos[:6]], ['natural_earth'], more=more))
    out += world_records()
    return [e for e in out if e]


def world_records():
    W = [
        ('largest_lake', ['What is the largest lake in the world?', 'Biggest lake in the world', 'What is the largest freshwater lake?'],
         ['Ano ang pinakamalaking lawa sa mundo?', 'Pinakamalaking lawang tubig-tabang?'],
         'The Caspian Sea, about 371,000 km², is the largest lake in the world, though its water is salty. The largest freshwater lake by area is Lake Superior in North America.',
         'Ang Dagat Caspian, mga 371,000 km², ang pinakamalaking lawa sa mundo, kahit maalat ang tubig nito. Ang pinakamalaking lawang tubig-tabang ayon sa lawak ay Lake Superior sa North America.',
         ['largest lake', 'Caspian', 'Superior', 'lawa']),
        ('deepest_lake', ['What is the deepest lake in the world?', 'What is the oldest lake in the world?'],
         ['Ano ang pinakamalalim na lawa sa mundo?', 'Pinakamatandang lawa sa mundo?'],
         'Lake Baikal in Russia is the deepest lake in the world, about 1,640 m, and also the oldest, about 25 million years old.',
         'Ang Lawa ng Baikal sa Russia ang pinakamalalim na lawa sa mundo, mga 1,640 m, at ito rin ang pinakamatanda, mga 25 milyong taon.',
         ['Baikal', 'deepest lake', 'lawa', 'malalim']),
        ('largest_rainforest', ['What is the largest rainforest in the world?', 'Where is the Amazon rainforest?'],
         ['Ano ang pinakamalaking rainforest sa mundo?', 'Saan ang Amazon rainforest?'],
         'The Amazon is the largest tropical rainforest, covering about 5.5 million km² in nine countries; about 60% of it is in Brazil.',
         'Ang Amazon ang pinakamalaking tropical rainforest, mga 5.5 milyong km² sa siyam na bansa; mga 60% nito ay nasa Brazil.',
         ['Amazon', 'rainforest', 'gubat', 'Brazil']),
        ('longest_range', ['What is the longest mountain range in the world?', 'How long are the Andes?'],
         ['Ano ang pinakamahabang kabundukan sa mundo?', 'Gaano kahaba ang Andes?'],
         'The Andes in South America are the longest mountain range on land, about 7,000 km, through seven countries from Venezuela to Chile and Argentina.',
         'Ang Andes sa South America ang pinakamahabang kabundukan sa lupa, mga 7,000 km, sa pitong bansa mula Venezuela hanggang Chile at Argentina.',
         ['Andes', 'longest mountain range', 'kabundukan']),
        ('largest_peninsula', ['What is the largest peninsula in the world?'], ['Ano ang pinakamalaking tangway sa mundo?', 'Pinakamalaking peninsula?'],
         'The Arabian Peninsula is the largest peninsula in the world, about 3.2 million km², home to Saudi Arabia, Yemen, Oman, the UAE, Qatar, Bahrain and Kuwait.',
         'Ang Arabian Peninsula ang pinakamalaking tangway sa mundo, mga 3.2 milyong km², kinaroroonan ng Saudi Arabia, Yemen, Oman, UAE, Qatar, Bahrain at Kuwait.',
         ['Arabian Peninsula', 'peninsula', 'tangway']),
        ('great_barrier_reef', ['What is the largest coral reef in the world?', 'Where is the Great Barrier Reef?'],
         ['Ano ang pinakamalaking coral reef sa mundo?', 'Saan ang Great Barrier Reef?'],
         'The Great Barrier Reef off Queensland, Australia, is the largest coral reef system, over 2,300 km long. It can be seen from space.',
         'Ang Great Barrier Reef sa baybayin ng Queensland, Australia, ang pinakamalaking sistema ng coral reef, lampas 2,300 km ang haba. Nakikita ito mula sa kalawakan.',
         ['Great Barrier Reef', 'coral reef', 'Australia', 'bahura']),
        ('longest_coastline', ['Which country has the longest coastline?', 'Longest coastline in the world'],
         ['Anong bansa ang may pinakamahabang baybayin?'],
         'Canada has the longest coastline of any country, over 200,000 km, because of its many Arctic islands. Indonesia and Norway also have very long coastlines.',
         'Canada ang may pinakamahabang baybayin sa lahat ng bansa, lampas 200,000 km, dahil sa maraming pulo nito sa Arctic. Napakahaba rin ng baybayin ng Indonesia at Norway.',
         ['coastline', 'Canada', 'baybayin']),
        ('driest_place', ['What is the driest place on Earth?', 'What is the driest desert?'],
         ['Ano ang pinakatuyong lugar sa mundo?', 'Pinakatuyong disyerto?'],
         'The Atacama Desert in Chile is the driest non-polar desert; some weather stations there have almost never recorded rain. The McMurdo Dry Valleys in Antarctica are even drier.',
         'Ang Atacama Desert sa Chile ang pinakatuyong disyertong hindi nasa polo; halos walang naitalang ulan sa ilang istasyon doon. Mas tuyo pa ang McMurdo Dry Valleys sa Antarctica.',
         ['Atacama', 'driest', 'tuyo', 'disyerto']),
        ('coldest_place', ['What is the coldest place on Earth?', 'Lowest temperature ever recorded'],
         ['Ano ang pinakamalamig na lugar sa mundo?', 'Pinakamababang temperaturang naitala?'],
         'The lowest air temperature measured on the ground is −89.2 °C, at Vostok Station in Antarctica on July 21, 1983.',
         'Ang pinakamababang temperatura ng hangin na nasukat sa lupa ay −89.2 °C, sa Vostok Station sa Antarctica noong Hulyo 21, 1983.',
         ['coldest', 'Antarctica', 'Vostok', 'malamig']),
        ('hottest_place', ['What is the hottest place on Earth?', 'Highest temperature ever recorded'],
         ['Ano ang pinakamainit na lugar sa mundo?', 'Pinakamataas na temperaturang naitala?'],
         'The official record is 56.7 °C in Death Valley, California, USA, on July 10, 1913, though some scientists doubt it. Ground surfaces in deserts like the Lut in Iran get even hotter.',
         'Ang opisyal na rekord ay 56.7 °C sa Death Valley, California, USA, noong Hulyo 10, 1913, kahit may mga siyentipikong nagdududa. Mas umiinit pa ang lupa sa mga disyerto gaya ng Lut sa Iran.',
         ['hottest', 'Death Valley', 'mainit', 'temperature']),
        ('wettest_place', ['What is the wettest place on Earth?', 'Where does it rain the most?'],
         ['Saan ang pinakamaulang lugar sa mundo?'],
         'Mawsynram and nearby Cherrapunji in Meghalaya, India, get the most rain on average, about 11,000–12,000 mm a year, mostly during the monsoon.',
         'Ang Mawsynram at kalapit na Cherrapunji sa Meghalaya, India, ang may pinakamaraming ulan sa karaniwan, mga 11,000–12,000 mm bawat taon, karamihan sa tag-ulan.',
         ['wettest', 'rain', 'ulan', 'Mawsynram', 'India']),
        ('largest_cave', ['What is the largest cave in the world?', 'Where is Son Doong cave?'],
         ['Ano ang pinakamalaking kuweba sa mundo?', 'Saan ang Son Doong?'],
         'Hang Son Doong in Phong Nha-Ke Bang National Park, Vietnam, is the largest known cave passage in the world. It was explored and measured in 2009.',
         'Ang Hang Son Doong sa Phong Nha-Ke Bang National Park, Vietnam, ang pinakamalaking kilalang daanan ng kuweba sa mundo. Ginalugad at sinukat ito noong 2009.',
         ['Son Doong', 'cave', 'kuweba', 'Vietnam']),
        ('victoria_falls', ['Where is Victoria Falls?', 'What is the largest waterfall in the world?'],
         ['Saan ang Victoria Falls?', 'Pinakamalaking talon sa mundo?'],
         'Victoria Falls is on the Zambezi River between Zambia and Zimbabwe. About 1.7 km wide and 108 m high, it is often called the largest single curtain of falling water.',
         'Nasa Ilog Zambezi ang Victoria Falls, sa pagitan ng Zambia at Zimbabwe. Mga 1.7 km ang lapad at 108 m ang taas, at madalas tawaging pinakamalaking iisang tabing ng bumabagsak na tubig.',
         ['Victoria Falls', 'waterfall', 'talon', 'Zambia', 'Zimbabwe']),
        ('niagara_falls', ['Where is Niagara Falls?', 'What is Niagara Falls?'],
         ['Saan ang Niagara Falls?'],
         'Niagara Falls is a group of three waterfalls on the Niagara River, on the border of Canada (Ontario) and the United States (New York).',
         'Ang Niagara Falls ay grupo ng tatlong talon sa Ilog Niagara, sa hangganan ng Canada (Ontario) at Estados Unidos (New York).',
         ['Niagara Falls', 'waterfall', 'talon']),
        ('iguazu_falls', ['Where are the Iguazu Falls?', 'What are the Iguazu Falls?'], ['Saan ang Iguazu Falls?'],
         'The Iguazu Falls are about 275 waterfalls on the Iguazu River, on the border of Argentina and Brazil.',
         'Ang Iguazu Falls ay mga 275 talon sa Ilog Iguazu, sa hangganan ng Argentina at Brazil.', ['Iguazu', 'waterfall', 'talon']),
        ('most_volcanoes', ['Which country has the most active volcanoes?', 'Which country has the most volcanoes?'],
         ['Anong bansa ang may pinakamaraming aktibong bulkan?'],
         'Indonesia has the most historically active volcanoes of any country, about 76 that have erupted in recorded history, followed by Japan.',
         'Indonesia ang may pinakamaraming bulkang pumutok sa naitalang kasaysayan, mga 76, kasunod ang Hapon.',
         ['volcano', 'bulkan', 'Indonesia', 'Japan']),
        ('largest_delta', ['What is the largest river delta in the world?'], ['Ano ang pinakamalaking delta sa mundo?', 'Pinakamalaking delta ng ilog?'],
         'The Ganges–Brahmaputra Delta in Bangladesh and India is the largest river delta in the world. The Sundarbans mangrove forest lies on it.',
         'Ang Ganges–Brahmaputra Delta sa Bangladesh at India ang pinakamalaking delta ng ilog sa mundo. Nandito ang Sundarbans, isang bakawanang gubat.',
         ['delta', 'Ganges', 'Brahmaputra', 'Sundarbans']),
        ('largest_archipelago', ['What is the largest archipelago in the world?', 'Which country has the most islands?'],
         ['Ano ang pinakamalaking kapuluan sa mundo?', 'Anong bansa ang may pinakamaraming pulo?'],
         'The Malay Archipelago, which includes Indonesia and the Philippines, is the largest archipelago. Indonesia counts over 17,000 islands; Sweden and Norway count even more, mostly tiny skerries.',
         'Ang Malay Archipelago, kasama ang Indonesia at Pilipinas, ang pinakamalaking kapuluan. Lampas 17,000 pulo ang binibilang ng Indonesia; mas marami pa sa Sweden at Norway, karamihan maliliit na batuhan.',
         ['archipelago', 'kapuluan', 'Indonesia', 'islands', 'pulo']),
        ('grand_canyon', ['Where is the Grand Canyon?', 'How deep is the Grand Canyon?'], ['Saan ang Grand Canyon?'],
         'The Grand Canyon is in Arizona, USA. The Colorado River carved it; it is about 446 km long and up to 1.8 km deep.',
         'Nasa Arizona, USA, ang Grand Canyon. Ang Ilog Colorado ang umukit dito; mga 446 km ang haba at hanggang 1.8 km ang lalim.',
         ['Grand Canyon', 'Colorado', 'Arizona', 'bangin']),
        ('sahara_size', ['How big is the Sahara Desert?', 'Which countries does the Sahara cover?', 'What is the largest hot desert?'],
         ['Gaano kalaki ang Sahara?', 'Ano ang pinakamalaking mainit na disyerto?'],
         'The Sahara is the largest hot desert, about 9 million km², nearly the size of the United States. It covers much of Algeria, Libya, Egypt, Niger, Chad, Mali, Mauritania and Sudan.',
         'Ang Sahara ang pinakamalaking mainit na disyerto, mga 9 milyong km², halos kasinlaki ng Estados Unidos. Sakop nito ang malaking bahagi ng Algeria, Libya, Egypt, Niger, Chad, Mali, Mauritania at Sudan.',
         ['Sahara', 'desert', 'disyerto', 'Africa']),
        ('antarctica', ['What is Antarctica?', 'Who owns Antarctica?', 'Does anyone live in Antarctica?'],
         ['Ano ang Antarctica?', 'Kanino ang Antarctica?'],
         'Antarctica is the ice-covered continent around the South Pole. No country owns it; the 1959 Antarctic Treaty keeps it for peace and science, and only researchers live there.',
         'Ang Antarctica ay kontinenteng nababalot ng yelo sa paligid ng South Pole. Walang bansang may-ari nito; itinatabi ito ng Antarctic Treaty ng 1959 para sa kapayapaan at agham, at mga mananaliksik lang ang nakatira roon.',
         ['Antarctica', 'South Pole', 'continent', 'kontinente']),
    ]
    return [entry(f'ge4.{k}.what', k, 'what', qe, qt, ae, at, kw, ['natural_earth'], as_of=AS_OF.get(k)) for k, qe, qt, ae, at, kw in W]


AS_OF = {'largest_archipelago': '2026', 'archipelago': '2026', 'population_density': '2026'}


# ─────────────────────────── GE6 — map concepts + bawat bansa sa mapa ───────────────────────────
LANDLOCKED = set('AFG AND ARM AUT AZE BLR BTN BOL BWA BFA BDI CAF TCD CZE SWZ ETH HUN KAZ KGZ LAO LSO LIE LUX MWI MLI MDA '
                 'MNG NPL NER MKD PRY RWA SMR SRB SVK SSD CHE TJK TKM UGA UZB VAT ZMB ZWE'.split())
CASPIAN = {'AZE', 'KAZ', 'TKM'}
DOUBLE_LL = {'LIE', 'UZB'}
EQUATOR = set('ECU COL BRA STP GAB COG COD UGA KEN SOM MDV IDN KIR'.split())
PRIME = set('GBR FRA ESP DZA MLI BFA TGO GHA'.split())
ISLAND_NATIONS = set('ATG BHS BHR BRB CPV COM CUB CYP DMA DOM FJI GRD HTI ISL IDN IRL JAM JPN KIR MDG MDV MLT MHL MUS FSM '
                     'NRU NZL PLW PNG PHL KNA LCA VCT WSM STP SYC SGP SLB LKA TLS TON TTO TUV GBR VUT BRN'.split())


COAST_FIX = {'DNK': 'North Sea, Baltic Sea', 'FRA': 'Atlantic Ocean, English Channel, Mediterranean Sea',
             'GBR': 'Atlantic Ocean, North Sea, Irish Sea, English Channel', 'NZL': 'Pacific Ocean, Tasman Sea',
             'CHL': 'Pacific Ocean', 'NOR': 'North Sea, Norwegian Sea, Barents Sea', 'NLD': 'North Sea',
             'RUS': 'Arctic Ocean, Pacific Ocean, Baltic Sea, Black Sea, Sea of Okhotsk',
             'PHL': 'Philippine Sea, South China Sea, Sulu Sea, Celebes Sea'}


def ge6(disp, raw):
    out = []
    box = raw['country_box']
    seas = {}
    for m in raw['marine']:
        if m['cla'] in ('ocean', 'sea', 'gulf', 'bay') and m['sr'] <= 2 and m['name'] not in SKIP_NAMES:
            nm = clean(m['name'])
            nm = {'North Atlantic Ocean': 'Atlantic Ocean', 'South Atlantic Ocean': 'Atlantic Ocean',
                  'North Pacific Ocean': 'Pacific Ocean', 'South Pacific Ocean': 'Pacific Ocean', 'Indian Ocean': 'Indian Ocean'}.get(nm, nm)
            for i in (MARINE_FIX.get(nm) or ' '.join(m['isos'])).split():
                if nm not in seas.setdefault(i, []):
                    seas[i].append(nm)
    for iso in G.STATES:
        en, bare, tl = disp[iso]
        En = en[0].upper() + en[1:]
        s = slug(bare)
        b = box.get(iso)
        # 1) hemisphere
        if b:
            lat, lon = b['cy'], b['cx']
            ns = 'both' if iso in EQUATOR else ('Northern' if lat > 0 else 'Southern')
            ew = 'both' if iso in PRIME | {'FJI', 'KIR', 'RUS'} else ('Eastern' if lon > 0 else 'Western')
            if iso == 'KIR':
                a_en = 'Kiribati is the only country in all four hemispheres: it crosses both the equator and the 180° meridian.'
                a_tl = 'Ang Kiribati lang ang bansang nasa apat na hemisphere: tumatawid ito sa ekwador at sa 180° meridian.'
            else:
                if ns == 'both':
                    p_en, p_tl = 'crosses the equator, so it is in both the Northern and Southern hemispheres', 'tumatawid sa ekwador, kaya nasa Northern at Southern hemisphere'
                else:
                    p_en = f'is in the {ns} Hemisphere, {"north" if ns == "Northern" else "south"} of the equator'
                    p_tl = f'nasa {ns} Hemisphere, {"hilaga" if ns == "Northern" else "timog"} ng ekwador'
                if ew == 'both':
                    q_en = 'it also spans both the Eastern and Western hemispheres' + (' (the prime meridian crosses it)' if iso in PRIME else ' (it crosses the 180° meridian)')
                    q_tl = 'nasa Eastern at Western hemisphere din ito' + (' (dumadaan dito ang prime meridian)' if iso in PRIME else ' (tumatawid ito sa 180° meridian)')
                else:
                    q_en = f'and in the {ew} Hemisphere'
                    q_tl = f'at nasa {ew} Hemisphere'
                a_en = f'{En} {p_en}; {q_en}.' if ew == 'both' else f'{En} {p_en}, {q_en}.'
                a_tl = f'Ang {tl} ay {p_tl}; {q_tl}.' if ew == 'both' else f'Ang {tl} ay {p_tl}, {q_tl}.'
            out.append(entry(f'ge6.{s}_hemisphere.where', f'{s}_hemisphere', 'where',
                             [f'Which hemisphere is {bare} in?', f'Is {bare} north or south of the equator?', f'Is {bare} in the northern hemisphere?'],
                             [f'Nasa anong hemisphere ang {tl}?', f'Nasa hilaga ba o timog ng ekwador ang {tl}?'],
                             a_en, a_tl, [bare, tl, 'hemisphere', 'equator', 'ekwador'], ['natural_earth']))
        # 2) landlocked / baybayin
        if iso in LANDLOCKED:
            a_en = f'Yes. {En} is landlocked: it has no coast on the open sea.'
            a_tl = f'Oo. Walang dagat ang {tl}: wala itong baybayin sa bukas na dagat (landlocked).'
            if iso in CASPIAN:
                a_en += ' It does border the Caspian Sea, which is a lake.'
                a_tl += ' Katabi nito ang Dagat Caspian, pero lawa iyon.'
            if iso in DOUBLE_LL:
                a_en += ' It is doubly landlocked: all its neighbors are landlocked too.'
                a_tl += ' Doble pa: landlocked din lahat ng kapitbahay nito.'
            if iso == 'BOL':
                a_en += ' It lost its coast to Chile in the War of the Pacific (1879–1884).'
                a_tl += ' Nawala ang baybayin nito sa Chile sa War of the Pacific (1879–1884).'
            if iso == 'ETH':
                a_en += ' It lost its coast when Eritrea became independent in 1993.'
                a_tl += ' Nawala ang baybayin nito nang maging malaya ang Eritrea noong 1993.'
        else:
            sl = COAST_FIX[iso].split(', ') if iso in COAST_FIX else seas.get(iso, [])[:5]
            island = iso in ISLAND_NATIONS
            if sl:
                a_en = (f'No. {En} is {"an island country" if island else "a coastal country"}; its coasts face '
                        f'{join_en(["the " + x for x in sl])}.')
                a_tl = f'Hindi. {"Bansang pulo" if island else "May baybayin"} ang {tl}; nakaharap ang baybayin nito sa {join_tl(sl)}.'
            else:
                a_en = f'No. {En} is {"an island country" if island else "a coastal country"} with a coastline on the sea.'
                a_tl = f'Hindi. {"Bansang pulo" if island else "May baybayin"} ang {tl} na may baybayin sa dagat.'
        out.append(entry(f'ge6.{s}_landlocked.what', f'{s}_landlocked', 'what',
                         [f'Is {bare} landlocked?', f'Does {bare} have a coastline?', f'Does {bare} have a sea?'],
                         [f'Landlocked ba ang {tl}?', f'May dagat ba ang {tl}?'],
                         a_en, a_tl, [bare, tl, 'landlocked', 'coast', 'baybayin', 'dagat'], ['natural_earth']))
    out.append(entry('ge6.landlocked_count.what', 'landlocked_count', 'what',
                     ['How many countries are landlocked?', 'What is a landlocked country?', 'Which is the largest landlocked country?'],
                     ['Ilang bansa ang walang dagat?', 'Ano ang landlocked na bansa?'],
                     f'A landlocked country has no coast on the open sea. Of the 195 countries, {len(LANDLOCKED)} are landlocked; Kazakhstan is the largest. Liechtenstein and Uzbekistan are doubly landlocked.',
                     f'Ang landlocked na bansa ay walang baybayin sa bukas na dagat. Sa 195 bansa, {len(LANDLOCKED)} ang landlocked; Kazakhstan ang pinakamalaki. Doble ang Liechtenstein at Uzbekistan.',
                     ['landlocked', 'Kazakhstan', 'dagat'], ['natural_earth']))
    for k, qe, qt, ae, at, kw in D.MAP_CONCEPTS:
        out.append(entry(f'ge6.{k}', k.split('.')[0], k.split('.')[1], qe, qt, ae, at, kw, ['natural_earth'], as_of=AS_OF.get(k.split('.')[0])))
    return [e for e in out if e]


def write(pack, entries, note):
    data = {'pack': pack, 'subject': 'geography', 'cutoff': G.CUTOFF, 'note': note, 'entries': entries}
    f = OUT / f'{pack}.json'
    f.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'✓ {f.relative_to(ROOT).as_posix()}: {len(entries)} entries')


def main():
    load_taken()
    disp, _ = load_countries()
    by_iso, _ = G.load()
    raw = json.loads(sorted(RAW.glob('world_places_*.json'))[-1].read_text(encoding='utf-8'))
    e7, used = ge7(disp, raw, by_iso)
    e4 = ge4(disp, raw)
    e6 = ge6(disp, raw)
    base = 'H6d-3 — generated by tool/knowledge/gen_world_places.py from Natural Earth 1:10m (countries per feature computed with shapely); '
    write('ge7_world_cities', e7, base + 'city lists hand-checked; world ranking from UN WUP 2025. Templates in own words, Dec 2026.')
    write('ge4_world_physical', e4, base + 'rivers, lake areas and records hand-written. Templates in own words, Dec 2026.')
    write('ge6_map', e6, base + 'hemispheres, landlocked list and map concepts hand-written. Own words, Dec 2026.')
    if SKIPPED:
        print(f'  laktaw: {len(SKIPPED)} — {", ".join(SKIPPED[:15])}…')
    if '--trim' in sys.argv:
        return used


if __name__ == '__main__':
    main()