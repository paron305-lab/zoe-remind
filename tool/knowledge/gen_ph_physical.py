#!/usr/bin/env python3
"""Zoe Knowledge H6d-3 — GE5 Pisikal na heograpiya ng Pilipinas (hand-written, Dis 2026).

Takbuhin (mula sa project root):
    python tool/knowledge/gen_ph_physical.py
    python tool/knowledge/check_knowledge.py

Mga source: PHIVOLCS (24 aktibong bulkan, alert levels, PEIS), PAGASA (klima, TCWS, babala sa ulan,
heat index), NAMRIA/NWRB (pulo, ilog, lawa), DENR (protected areas). Lahat sa sariling salita.
Sinusulat: assets_src/knowledge/geography/ge5_ph_physical.json
"""
from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import gen_world_places as W   # noqa: E402  (entry(), TAKEN, write)

import json  # noqa: E402

W.load_taken()
for _p in ('ge4_world_physical', 'ge6_map', 'ge7_world_cities'):   # gawa ng gen_world_places — iwas dobleng tanong
    _f = W.OUT / f'{_p}.json'
    if _f.exists():
        for _e in json.loads(_f.read_text(encoding='utf-8'))['entries']:
            for _q in _e['q']['en'] + _e['q']['tl']:
                W.TAKEN.add(W.qnorm(_q))
E = W.entry
slug = W.slug
OUT: list = []


def add(eid, typ, qe, qt, ae, at, kw, src, as_of=None, more=None):
    OUT.append(E(f'ge5.{eid}.{typ}', eid, typ, qe, qt, ae, at, kw, src, as_of=as_of, more=more))


# ─────────────── 24 aktibong bulkan (PHIVOLCS) ───────────────
# (pangalan, lalawigan EN, lalawigan TL, taas m o None, dagdag EN, dagdag TL)
VOLC = [
    ('Babuyan Claro', 'Babuyan Claro Island, Babuyan Islands, Cagayan', 'pulo ng Babuyan Claro, Babuyan Islands, Cagayan', 1180, '', ''),
    ('Banahaw', 'the border of Laguna and Quezon', 'hangganan ng Laguna at Quezon', 2170,
     'Many pilgrims consider it a sacred mountain.', 'Itinuturing itong banal na bundok ng maraming peregrino.'),
    ('Biliran', 'Biliran Island, Biliran', 'pulo ng Biliran, Biliran', None, '', ''),
    ('Bud Dajo', 'Jolo Island, Sulu', 'pulo ng Jolo, Sulu', 620, '', ''),
    ('Bulusan', 'Sorsogon, Bicol Region', 'Sorsogon, Bicol', 1565,
     'It often has sudden steam-driven (phreatic) eruptions.', 'Madalas itong magkaroon ng biglaang pagputok ng singaw (phreatic).'),
    ('Cabalian', 'Southern Leyte', 'Southern Leyte', None, '', ''),
    ('Cagua', 'mainland Cagayan', 'Cagayan', 1133, '', ''),
    ('Camiguin de Babuyanes', 'Camiguin Island, Babuyan Islands, Cagayan', 'pulo ng Camiguin, Babuyan Islands, Cagayan', 712,
     'It is a different island from Camiguin province in Mindanao.', 'Iba ito sa lalawigan ng Camiguin sa Mindanao.'),
    ('Didicas', 'the Babuyan Islands, Cagayan', 'Babuyan Islands, Cagayan', 228,
     'It rose from the sea as a new island after eruptions in 1952.', 'Umahon ito mula sa dagat bilang bagong pulo matapos pumutok noong 1952.'),
    ('Hibok-Hibok', 'Camiguin Island, Camiguin province', 'pulo ng Camiguin, lalawigan ng Camiguin', 1332,
     'Its 1951 eruption killed about 500 people.', 'Mga 500 ang namatay sa pagputok nito noong 1951.'),
    ('Iraya', 'Batan Island, Batanes', 'pulo ng Batan, Batanes', 1009, '', ''),
    ('Iriga', 'Camarines Sur', 'Camarines Sur', 1196, 'It is also called Mount Asog.', 'Tinatawag din itong Bundok Asog.'),
    ('Isarog', 'Camarines Sur', 'Camarines Sur', 1966, '', ''),
    ('Kanlaon', 'the border of Negros Occidental and Negros Oriental', 'hangganan ng Negros Occidental at Negros Oriental', 2465,
     'It is the highest peak in the Visayas and erupted several times in 2024 and 2025.', 'Ito ang pinakamataas na tuktok sa Visayas at ilang beses pumutok noong 2024 at 2025.'),
    ('Leonard Kniaseff', 'Davao de Oro', 'Davao de Oro', None, 'It is a caldera; its last eruption was about 1,800 years ago.', 'Isa itong caldera; mga 1,800 taon na ang nakalipas mula huling pumutok.'),
    ('Makaturing', 'Lanao del Sur', 'Lanao del Sur', 1940, '', ''),
    ('Matutum', 'South Cotabato', 'South Cotabato', 2286, '', ''),
    ('Musuan', 'Bukidnon', 'Bukidnon', 646, 'It is also called Mount Calayo.', 'Tinatawag din itong Bundok Calayo.'),
    ('Parker', 'South Cotabato and Sarangani', 'South Cotabato at Sarangani', 1824,
     'Lake Holon fills its crater.', 'Nasa bunganga nito ang Lawa ng Holon.'),
    ('Ragang', 'the border of Lanao del Sur and Cotabato', 'hangganan ng Lanao del Sur at Cotabato', 2815,
     'It is also called Blue Mountain.', 'Tinatawag din itong Blue Mountain.'),
    ('Smith', 'Babuyan Island, Cagayan', 'pulo ng Babuyan, Cagayan', 688, '', ''),
    ('Mayon', 'Albay', 'Albay', 2462, 'It is the most active volcano in the country and is known for its near-perfect cone.',
     'Ito ang pinakaaktibong bulkan sa bansa at kilala sa halos perpektong hugis-apa.'),
    ('Pinatubo', 'the border of Zambales, Tarlac and Pampanga', 'hangganan ng Zambales, Tarlac at Pampanga', 1486,
     'Its June 1991 eruption was the second largest of the 20th century.', 'Ang pagputok nito noong Hunyo 1991 ang ikalawang pinakamalaki sa ika-20 siglo.'),
    ('Taal', 'Taal Lake, Batangas', 'Lawa ng Taal, Batangas', 311, 'It is one of the smallest active volcanoes in the world and erupted in January 2020.',
     'Isa ito sa pinakamaliit na aktibong bulkan sa mundo at pumutok noong Enero 2020.'),
]
K1_HAS = {'Mayon', 'Taal', 'Pinatubo'}   # may sariling entry na sa k1_geography (bench: ge5.mayon / ge5.taal / ge5.pinatubo)
for nm, pe, pt, h, ne, nt in VOLC:
    if nm in K1_HAS:
        continue
    hs_en = f', about {h:,} m high' if h else ''
    hs_tl = f', mga {h:,} m ang taas' if h else ''
    ae = f'{nm} Volcano is one of the 24 active volcanoes listed by PHIVOLCS. It is in {pe}{hs_en}.' + (' ' + ne if ne else '')
    at = f'Ang Bulkang {nm} ay isa sa 24 na aktibong bulkan sa listahan ng PHIVOLCS. Nasa {pt} ito{hs_tl}.' + (' ' + nt if nt else '')
    add(f'volcano_{slug(nm)}', 'where', [f'Where is {nm} Volcano?', f'Is {nm} an active volcano?', f'Where is Mount {nm}?', f'How high is {nm} Volcano?'],
        [f'Saan ang Bulkang {nm}?', f'Aktibo ba ang Bulkang {nm}?'], ae, at, [nm, 'volcano', 'bulkan', 'PHIVOLCS'], ['phivolcs'],
        as_of='2025' if nm == 'Kanlaon' else None)
# ─────────────── bundok at kabundukan ───────────────
MTN = [
    ('Mount Dulang-dulang', 'Bukidnon (Kitanglad Range)', 'Bukidnon (Kitanglad Range)', 2938, 'It is the second-highest mountain in the Philippines.', 'Ito ang ikalawang pinakamataas na bundok sa Pilipinas.'),
    ('Mount Pulag', 'the border of Benguet, Ifugao and Nueva Vizcaya', 'hangganan ng Benguet, Ifugao at Nueva Vizcaya', 2926,
     'It is the highest mountain in Luzon, famous for its "sea of clouds" at sunrise.', 'Ito ang pinakamataas na bundok sa Luzon, sikat sa "dagat ng ulap" pagsikat ng araw.'),
    ('Mount Kitanglad', 'Bukidnon', 'Bukidnon', 2899, 'It is part of the protected Mount Kitanglad Range Natural Park.', 'Bahagi ito ng protektadong Mount Kitanglad Range Natural Park.'),
    ('Mount Kalatungan', 'Bukidnon', 'Bukidnon', 2880, '', ''),
    ('Mount Tabayoc', 'Benguet', 'Benguet', 2842, '', ''),
    ('Mount Amuyao', 'Mountain Province', 'Mountain Province', 2702, '', ''),
    ('Mount Halcon', 'Oriental Mindoro', 'Oriental Mindoro', 2582, 'It is the highest mountain in Mindoro.', 'Ito ang pinakamataas na bundok sa Mindoro.'),
    ('Mount Malindang', 'Misamis Occidental', 'Misamis Occidental', 2404, '', ''),
    ('Mount Ugo', 'the border of Benguet and Nueva Vizcaya', 'hangganan ng Benguet at Nueva Vizcaya', 2150, '', ''),
    ('Mount Madia-as', 'Antique', 'Antique', 2117, 'It is the highest mountain on Panay.', 'Ito ang pinakamataas na bundok sa Panay.'),
    ('Mount Mantalingajan', 'southern Palawan', 'timog Palawan', 2085, 'It is the highest mountain in Palawan.', 'Ito ang pinakamataas na bundok sa Palawan.'),
    ('Mount Guiting-Guiting', 'Sibuyan Island, Romblon', 'pulo ng Sibuyan, Romblon', 2058, 'It is known as one of the hardest climbs in the country.', 'Kilala ito bilang isa sa pinakamahirap akyatin sa bansa.'),
    ('Mount Tapulao', 'Zambales', 'Zambales', 2037, 'It is the highest peak of the Zambales Mountains.', 'Ito ang pinakamataas na tuktok ng Zambales Mountains.'),
    ('Mount Hamiguitan', 'Davao Oriental', 'Davao Oriental', 1620, 'Its wildlife sanctuary became a UNESCO World Heritage Site in 2014.', 'Naging UNESCO World Heritage Site ang wildlife sanctuary nito noong 2014.'),
    ('Mount Makiling', 'the border of Laguna and Batangas', 'hangganan ng Laguna at Batangas', 1090, 'It is linked to the legend of Maria Makiling.', 'Kaugnay ito ng alamat ni Maria Makiling.'),
    ('Mount Arayat', 'Pampanga', 'Pampanga', 1026, 'It stands alone in the middle of the Central Luzon plain.', 'Nag-iisa itong nakatayo sa gitna ng kapatagan ng Gitnang Luzon.'),
]
for nm, pe, pt, h, ne, nt in MTN:
    b = nm.replace('Mount ', '')
    add(f'mt_{slug(b)}', 'where', [f'Where is {nm}?', f'How high is {nm}?', f'How tall is {nm}?'], [f'Saan ang Bundok {b}?', f'Gaano kataas ang Bundok {b}?'],
        f'{nm} is in {pe}, about {h:,} m high.' + (' ' + ne if ne else ''),
        f'Nasa {pt} ang Bundok {b}, mga {h:,} m ang taas.' + (' ' + nt if nt else ''),
        [nm, b, 'mountain', 'bundok'], ['namria'])
RANGES = [
    ('Sierra Madre', 'Sierra Madre', 'It is the longest mountain range in the Philippines, over 500 km along the east coast of Luzon from Cagayan to Quezon. It shields much of Luzon from typhoons.',
     'Ito ang pinakamahabang kabundukan sa Pilipinas, lampas 500 km sa silangang baybayin ng Luzon mula Cagayan hanggang Quezon. Hinaharangan nito ang malaking bahagi ng Luzon mula sa bagyo.'),
    ('Cordillera Central', 'Cordillera Central', 'It is the mountain range of northern Luzon where the Cordillera provinces and the rice terraces are. Mount Pulag is its highest peak.',
     'Ito ang kabundukan sa hilagang Luzon kung nasaan ang mga lalawigan ng Cordillera at ang mga hagdan-hagdang palayan. Bundok Pulag ang pinakamataas na tuktok nito.'),
    ('Zambales Mountains', 'Zambales Mountains', 'They run along the west coast of Central Luzon. Mount Pinatubo is part of them.', 'Nasa kanlurang baybayin ng Gitnang Luzon ito. Bahagi nito ang Bulkang Pinatubo.'),
    ('Caraballo Mountains', 'Caraballo Mountains', 'They link the Sierra Madre and the Cordillera Central and separate the Cagayan Valley from Central Luzon.',
     'Pinagdurugtong nito ang Sierra Madre at Cordillera Central at hinahati ang Cagayan Valley at Gitnang Luzon.'),
    ('Kitanglad Range', 'Kitanglad Range', 'It is in Bukidnon and holds several of the country\'s highest peaks, including Dulang-dulang and Kitanglad.',
     'Nasa Bukidnon ito at nandito ang ilan sa pinakamatataas na tuktok ng bansa, kasama ang Dulang-dulang at Kitanglad.'),
    ('Diwata Range', 'Diwata Range', 'It runs along eastern Mindanao, through the Caraga region and Davao Oriental.', 'Nasa silangang Mindanao ito, dumadaan sa Caraga at Davao Oriental.'),
    ('Pantaron Range', 'Pantaron Range', 'It is in central Mindanao (Bukidnon, Davao and Agusan) and is the source of many of Mindanao\'s big rivers.',
     'Nasa gitnang Mindanao ito (Bukidnon, Davao at Agusan) at pinagmumulan ng marami sa malalaking ilog ng Mindanao.'),
]
for nm, ntl, ae, at in RANGES:
    add(f'range_{slug(nm)}', 'where', [f'Where is the {nm}?', f'What is the {nm}?', f'Where are the {nm}?' if nm.endswith('s') else f'How long is the {nm}?'],
        [f'Saan ang {ntl}?', f'Ano ang {ntl}?'], ae, at, [nm, 'mountain range', 'kabundukan'], ['namria'])

# ─────────────── mga pulo ───────────────
# (pangalan, lugar EN, lugar TL, km² o None, ranggo o None, dagdag EN, dagdag TL)
ISL = [
    ('Mindanao', 'southern Philippines', 'timog ng Pilipinas', 97530, 2, 'It is the main island of the Mindanao island group.', 'Ito ang pangunahing pulo ng Mindanao.'),
    ('Samar', 'Eastern Visayas (Samar, Northern Samar, Eastern Samar)', 'Silangang Visayas (Samar, Northern Samar, Eastern Samar)', 13429, 3, '', ''),
    ('Negros', 'Negros Island Region (Negros Occidental and Negros Oriental)', 'Negros Island Region (Negros Occidental at Negros Oriental)', 13309, 4, '', ''),
    ('Palawan', 'Palawan province, MIMAROPA', 'lalawigan ng Palawan, MIMAROPA', 12189, 5, '', ''),
    ('Panay', 'Western Visayas (Iloilo, Capiz, Aklan, Antique)', 'Kanlurang Visayas (Iloilo, Capiz, Aklan, Antique)', 12011, 6, '', ''),
    ('Mindoro', 'MIMAROPA (Occidental and Oriental Mindoro)', 'MIMAROPA (Occidental at Oriental Mindoro)', 10572, 7, '', ''),
    ('Leyte', 'Eastern Visayas (Leyte and Southern Leyte)', 'Silangang Visayas (Leyte at Southern Leyte)', 7368, 8, 'US forces landed here in October 1944 to retake the Philippines.', 'Dito lumapag ang puwersang Amerikano noong Oktubre 1944 para bawiin ang Pilipinas.'),
    ('Cebu', 'Central Visayas', 'Gitnang Visayas', 4468, 9, '', ''),
    ('Bohol', 'Central Visayas', 'Gitnang Visayas', 3821, 10, 'It is known for the Chocolate Hills and the tarsier.', 'Kilala ito sa Chocolate Hills at sa tarsier.'),
    ('Masbate', 'Bicol Region', 'Bicol', 3268, 11, '', ''),
    ('Catanduanes', 'Bicol Region, off the Pacific coast', 'Bicol, sa baybayin ng Pasipiko', None, None, 'It is often hit by typhoons coming from the Pacific.', 'Madalas itong tamaan ng bagyong galing Pasipiko.'),
    ('Marinduque', 'MIMAROPA, south of Quezon', 'MIMAROPA, timog ng Quezon', None, None, 'It is famous for the Moriones festival at Holy Week.', 'Sikat ito sa Moriones tuwing Semana Santa.'),
    ('Basilan', 'BARMM, off the tip of the Zamboanga Peninsula', 'BARMM, malapit sa dulo ng Zamboanga Peninsula', None, None, '', ''),
    ('Jolo', 'Sulu province (Region IX since 2025)', 'lalawigan ng Sulu (Region IX mula 2025)', None, None, '', ''),
    ('Tawi-Tawi', 'Tawi-Tawi province, BARMM', 'lalawigan ng Tawi-Tawi, BARMM', None, None, 'The province is the southernmost in the country.', 'Ito ang pinakatimog na lalawigan ng bansa.'),
    ('Busuanga', 'northern Palawan (Calamian Islands)', 'hilagang Palawan (Calamian Islands)', None, None, 'It is the largest of the Calamian Islands, near Coron.', 'Ito ang pinakamalaki sa Calamian Islands, malapit sa Coron.'),
    ('Siargao', 'Surigao del Norte', 'Surigao del Norte', None, None, 'It is known for surfing, especially the Cloud 9 wave.', 'Kilala ito sa surfing, lalo na sa alon ng Cloud 9.'),
    ('Dinagat', 'Dinagat Islands province, Caraga', 'lalawigan ng Dinagat Islands, Caraga', None, None, '', ''),
    ('Camiguin', 'Camiguin province, Northern Mindanao', 'lalawigan ng Camiguin, Hilagang Mindanao', None, None, 'It is a small island with several volcanoes, including Hibok-Hibok.', 'Maliit na pulo ito na may ilang bulkan, kasama ang Hibok-Hibok.'),
    ('Siquijor', 'Siquijor province, Negros Island Region', 'lalawigan ng Siquijor, Negros Island Region', None, None, 'It is famous in folklore for healers and mystic tales.', 'Sikat ito sa kuwentong-bayan tungkol sa manggagamot at misteryo.'),
    ('Guimaras', 'Guimaras province, Western Visayas', 'lalawigan ng Guimaras, Kanlurang Visayas', None, None, 'It is known for its sweet mangoes.', 'Kilala ito sa matatamis na mangga.'),
    ('Biliran', 'Biliran province, Eastern Visayas', 'lalawigan ng Biliran, Silangang Visayas', None, None, '', ''),
    ('Tablas', 'Romblon', 'Romblon', None, None, 'It is the largest island of Romblon.', 'Ito ang pinakamalaking pulo ng Romblon.'),
    ('Sibuyan', 'Romblon', 'Romblon', None, None, 'It is rich in wildlife and home to Mount Guiting-Guiting.', 'Mayaman ito sa buhay-ilang at nandito ang Bundok Guiting-Guiting.'),
    ('Polillo', 'Quezon province, in the Pacific', 'Quezon, sa Pasipiko', None, None, '', ''),
    ('Mactan', 'Cebu', 'Cebu', None, None, 'Lapulapu defeated Ferdinand Magellan here in 1521; the Mactan-Cebu airport is here.', 'Dito tinalo ni Lapulapu si Ferdinand Magellan noong 1521; nandito ang paliparang Mactan-Cebu.'),
    ('Boracay', 'Malay, Aklan', 'Malay, Aklan', None, None, 'It is famous for its White Beach; it was closed for six months in 2018 for rehabilitation.', 'Sikat ito sa White Beach; isinara ito nang anim na buwan noong 2018 para ayusin.'),
    ('Samal', 'Davao del Norte, in the Davao Gulf', 'Davao del Norte, sa Davao Gulf', None, None, 'It is the Island Garden City of Samal, near Davao City.', 'Ito ang Island Garden City of Samal, malapit sa Davao City.'),
    ('Burias', 'Masbate', 'Masbate', None, None, '', ''),
    ('Batan', 'Batanes', 'Batanes', None, None, 'Basco, the capital of Batanes, is on it.', 'Nandito ang Basco, kabisera ng Batanes.'),
    ('Itbayat', 'Batanes', 'Batanes', None, None, 'It is the largest island of Batanes.', 'Ito ang pinakamalaking pulo ng Batanes.'),
    ('Lubang', 'Occidental Mindoro', 'Occidental Mindoro', None, None, 'Japanese soldier Hiroo Onoda hid in its jungle until 1974.', 'Dito nagtago sa gubat ang sundalong Hapones na si Hiroo Onoda hanggang 1974.'),
]
for nm, pe, pt, km2, rank, ne, nt in ISL:
    ae = f'{nm} is an island in {pe}.'
    at = f'Ang {nm} ay pulo sa {pt}.'
    if km2:
        ord_en = {2: 'second', 3: 'third', 4: 'fourth', 5: 'fifth', 6: 'sixth', 7: 'seventh', 8: 'eighth', 9: 'ninth', 10: 'tenth', 11: 'eleventh'}[rank]
        ord_tl = {2: 'ikalawa', 3: 'ikatlo', 4: 'ikaapat', 5: 'ikalima', 6: 'ikaanim', 7: 'ikapito', 8: 'ikawalo', 9: 'ikasiyam', 10: 'ikasampu', 11: 'ika-11'}[rank]
        ae += f' At about {km2:,} km², it is the {ord_en}-largest island in the Philippines.'
        at += f' Mga {km2:,} km² ang laki nito, {ord_tl} sa pinakamalaking pulo ng Pilipinas.'
    if ne:
        ae += ' ' + ne
        at += ' ' + nt
    add(f'island_{slug(nm)}', 'where', [f'Where is {nm} Island?', f'Where is {nm}?', f'How big is {nm} Island?'],
        [f'Saan ang pulo ng {nm}?', f'Gaano kalaki ang {nm}?'], ae, at, [nm, 'island', 'pulo'], ['namria'],
        as_of='2025' if nm == 'Jolo' else None)
add('largest_islands', 'what', ['What are the largest islands in the Philippines?', 'Top 10 biggest islands in the Philippines', 'What is the second largest island in the Philippines?'],
    ['Ano ang pinakamalalaking pulo sa Pilipinas?', 'Ikalawang pinakamalaking pulo sa Pilipinas?'],
    'By area: Luzon, Mindanao, Samar, Negros, Palawan, Panay, Mindoro, Leyte, Cebu and Bohol. Luzon and Mindanao together hold about two-thirds of the land.',
    'Ayon sa laki: Luzon, Mindanao, Samar, Negros, Palawan, Panay, Mindoro, Leyte, Cebu at Bohol. Halos dalawang-katlo ng lupa ang nasa Luzon at Mindanao.',
    ['largest islands', 'pulo', 'Luzon', 'Mindanao', 'Samar'], ['namria'])

# ─────────────── mga ilog ───────────────
# (pangalan, lugar EN, lugar TL, haba km o None, dagdag EN, dagdag TL)
RIV = [
    ('Rio Grande de Mindanao', 'Cotabato and Maguindanao, flowing into Illana Bay at Cotabato City', 'Cotabato at Maguindanao, papuntang Illana Bay sa Cotabato City', 373,
     'Also called the Mindanao River, it has the country\'s second-largest river basin.', 'Tinatawag ding Ilog Mindanao; ito ang may ikalawang pinakamalaking river basin sa bansa.'),
    ('Agusan River', 'Davao de Oro and the Agusan provinces, flowing north into Butuan Bay', 'Davao de Oro at mga lalawigan ng Agusan, pahilaga papuntang Butuan Bay', 350,
     'It has the third-largest river basin and feeds the Agusan Marsh.', 'Ito ang may ikatlong pinakamalaking river basin at dinadaluyan ang Agusan Marsh.'),
    ('Pampanga River', 'Nueva Ecija, Pampanga and Bulacan, flowing into Manila Bay', 'Nueva Ecija, Pampanga at Bulacan, papuntang Manila Bay', 260,
     'It waters the rice fields of Central Luzon and often floods in the rainy season.', 'Dinidilig nito ang mga palayan ng Gitnang Luzon at madalas bumaha tuwing tag-ulan.'),
    ('Agno River', 'Benguet, Tarlac and Pangasinan, flowing into the Lingayen Gulf', 'Benguet, Tarlac at Pangasinan, papuntang Lingayen Gulf', 206,
     'The San Roque, Binga and Ambuklao dams are on it.', 'Nasa ilog na ito ang San Roque, Binga at Ambuklao dam.'),
    ('Abra River', 'Benguet, Abra and Ilocos Sur, flowing into the West Philippine Sea', 'Benguet, Abra at Ilocos Sur, papuntang West Philippine Sea', 208, '', ''),
    ('Pasig River', 'Metro Manila, flowing from Laguna de Bay to Manila Bay', 'Metro Manila, mula Laguna de Bay hanggang Manila Bay', 25,
     'It runs through the heart of Manila and past Malacañang Palace.', 'Dumadaan ito sa gitna ng Maynila at sa tabi ng Palasyo ng Malacañang.'),
    ('Marikina River', 'Rizal and Metro Manila', 'Rizal at Metro Manila', None,
     'It joins the Pasig River; it overflowed badly during Typhoon Ondoy in 2009.', 'Sumasanib ito sa Ilog Pasig; malubhang umapaw ito noong Bagyong Ondoy (2009).'),
    ('Bicol River', 'Camarines Sur, flowing into San Miguel Bay', 'Camarines Sur, papuntang San Miguel Bay', None, 'It is the main river of the Bicol Region; Naga City lies on it.', 'Ito ang pangunahing ilog ng Bicol; nasa tabi nito ang Naga City.'),
    ('Abulog River', 'Apayao and Cagayan', 'Apayao at Cagayan', None, '', ''),
    ('Chico River', 'Mountain Province and Kalinga', 'Mountain Province at Kalinga', None,
     'It flows into the Cagayan River. In the 1970s, Kalinga and Bontoc communities led by Macli-ing Dulag opposed a planned dam on it.', 'Pumapasok ito sa Ilog Cagayan. Noong 1970s, tinutulan ng mga Kalinga at Bontoc sa pangunguna ni Macli-ing Dulag ang balak na dam dito.'),
    ('Magat River', 'Nueva Vizcaya, Ifugao and Isabela', 'Nueva Vizcaya, Ifugao at Isabela', None, 'The Magat Dam, for irrigation and power, is on it.', 'Nasa ilog na ito ang Magat Dam, para sa patubig at kuryente.'),
    ('Angat River', 'Bulacan', 'Bulacan', None, 'The Angat Dam on it supplies most of Metro Manila\'s water.', 'Ang Angat Dam dito ang nagsusuplay ng karamihan ng tubig ng Metro Manila.'),
    ('Agus River', 'Lanao del Sur and Lanao del Norte, from Lake Lanao to Iligan Bay', 'Lanao del Sur at Lanao del Norte, mula Lawa ng Lanao hanggang Iligan Bay', 36,
     'Its hydroelectric plants supply much of Mindanao\'s power; Maria Cristina Falls is on it.', 'Ang mga hydroelectric plant dito ang nagbibigay ng malaking bahagi ng kuryente ng Mindanao; nasa ilog na ito ang Maria Cristina Falls.'),
    ('Pulangi River', 'Bukidnon and Cotabato', 'Bukidnon at Cotabato', None, 'It is the main branch of the Rio Grande de Mindanao.', 'Ito ang pangunahing sanga ng Rio Grande de Mindanao.'),
    ('Tagum-Libuganon River', 'Davao del Norte', 'Davao del Norte', None, '', ''),
    ('Davao River', 'Bukidnon and Davao City, flowing into the Davao Gulf', 'Bukidnon at Davao City, papuntang Davao Gulf', None, '', ''),
    ('Cagayan de Oro River', 'Bukidnon and Cagayan de Oro, flowing into Macajalar Bay', 'Bukidnon at Cagayan de Oro, papuntang Macajalar Bay', None,
     'It is popular for whitewater rafting; it flooded badly during Tropical Storm Sendong in 2011.', 'Sikat ito sa whitewater rafting; malubhang bumaha ito noong Bagyong Sendong (2011).'),
    ('Tagoloan River', 'Bukidnon and Misamis Oriental', 'Bukidnon at Misamis Oriental', None, '', ''),
    ('Panay River', 'Capiz', 'Capiz', None, 'It is the main river of Capiz; Roxas City is at its mouth.', 'Ito ang pangunahing ilog ng Capiz; nasa bunganga nito ang Roxas City.'),
    ('Jalaur River', 'Iloilo', 'Iloilo', None, 'The Jalaur River Multi-Purpose Project dam is being built on it.', 'Itinatayo sa ilog na ito ang Jalaur River Multi-Purpose Project dam.'),
    ('Ilog-Hilabangan River', 'Negros Occidental', 'Negros Occidental', None, '', ''),
    ('Buayan-Malungon River', 'South Cotabato and Sarangani, flowing into Sarangani Bay', 'South Cotabato at Sarangani, papuntang Sarangani Bay', None, '', ''),
    ('Loboc River', 'Bohol', 'Bohol', None, 'It is known for river cruises with floating restaurants.', 'Kilala ito sa river cruise na may lumulutang na kainan.'),
]
for nm, pe, pt, km, ne, nt in RIV:
    b = nm.replace(' River', '')
    tln = nm if nm.startswith('Rio') else f'Ilog {b}'
    ae = f'The {nm} is in {pe}.' + (f' It is about {km} km long.' if km else '') + (' ' + ne if ne else '')
    at = f'Nasa {pt} ang {tln}.' + (f' Mga {km} km ang haba nito.' if km else '') + (' ' + nt if nt else '')
    add(f'river_{slug(b)}', 'where', [f'Where is the {nm}?', f'Where does the {nm} flow?', f'How long is the {nm}?'],
        [f'Saan ang {tln}?', f'Saan dumadaloy ang {tln}?'], ae, at, [nm, b, 'river', 'ilog'], ['nwrb'])
add('river_basins', 'what', ['What are the major river basins in the Philippines?', 'How many major river basins does the Philippines have?', 'List of river basins in the Philippines'],
    ['Ano ang malalaking ilog sa Pilipinas?', 'Ilan ang major river basin sa Pilipinas?'],
    'The government lists 18 major river basins. The largest are the Cagayan (Luzon), Rio Grande de Mindanao and Agusan; others include the Pampanga, Agno, Abra, Pasig-Laguna and Bicol.',
    'May 18 major river basin ayon sa gobyerno. Pinakamalaki ang Cagayan (Luzon), Rio Grande de Mindanao at Agusan; kasama rin ang Pampanga, Agno, Abra, Pasig-Laguna at Bicol.',
    ['river basin', 'ilog', 'Cagayan', 'Mindanao', 'Agusan'], ['nwrb'])

# ─────────────── mga lawa ───────────────
LAKES = [
    ('Lake Lanao', 'Lanao del Sur', 'Lanao del Sur', 340, 'It is the second-largest lake in the country and the largest in Mindanao; Marawi City is on its shore, and it feeds the Agus River.',
     'Ito ang ikalawang pinakamalaking lawa sa bansa at pinakamalaki sa Mindanao; nasa pampang nito ang Marawi City, at dito nagmumula ang Ilog Agus.'),
    ('Lake Mainit', 'Surigao del Norte and Agusan del Norte', 'Surigao del Norte at Agusan del Norte', 173, 'It is the fourth-largest lake in the country.', 'Ito ang ikaapat na pinakamalaking lawa sa bansa.'),
    ('Naujan Lake', 'Oriental Mindoro', 'Oriental Mindoro', 81, 'It is the fifth-largest lake and a protected national park.', 'Ito ang ikalimang pinakamalaking lawa at protektadong national park.'),
    ('Lake Buluan', 'Maguindanao del Sur and Sultan Kudarat', 'Maguindanao del Sur at Sultan Kudarat', None, '', ''),
    ('Lake Sebu', 'South Cotabato', 'South Cotabato', None, 'It is the home of the T\'boli people, known for their t\'nalak weaving.', 'Tahanan ito ng mga T\'boli, kilala sa paghahabi ng t\'nalak.'),
    ('Lake Buhi', 'Camarines Sur', 'Camarines Sur', None, 'It is home to the sinarapan, one of the smallest fish in the world.', 'Tahanan ito ng sinarapan, isa sa pinakamaliit na isda sa mundo.'),
    ('Lake Danao', 'Ormoc, Leyte', 'Ormoc, Leyte', None, 'It is a highland lake shaped like a guitar.', 'Lawa ito sa kabundukan na hugis-gitara.'),
    ('Paoay Lake', 'Ilocos Norte', 'Ilocos Norte', None, '', ''),
    ('Lake Caliraya', 'Laguna', 'Laguna', None, 'It is a man-made lake built in the 1940s for a hydroelectric plant.', 'Gawang-taong lawa ito na itinayo noong 1940s para sa hydroelectric plant.'),
    ('Sampaloc Lake', 'San Pablo City, Laguna', 'San Pablo City, Laguna', None, 'It is the largest of the Seven Lakes of San Pablo.', 'Ito ang pinakamalaki sa Pitong Lawa ng San Pablo.'),
    ('Lake Holon', 'the crater of Mount Parker, South Cotabato', 'bunganga ng Bulkang Parker, South Cotabato', None, '', ''),
]
for nm, pe, pt, km2, ne, nt in LAKES:
    b = nm.replace('Lake ', '').replace(' Lake', '')
    tln = f'Lawa ng {b}'
    ae = f'{nm} is in {pe}.' + (f' It covers about {km2} km².' if km2 else '') + (' ' + ne if ne else '')
    at = f'Nasa {pt} ang {tln}.' + (f' Mga {km2} km² ang lawak nito.' if km2 else '') + (' ' + nt if nt else '')
    add(f'lake_{slug(b)}', 'where', [f'Where is {nm}?', f'How big is {nm}?', f'What is {nm}?'], [f'Saan ang {tln}?', f'Gaano kalaki ang {tln}?'],
        ae, at, [nm, b, 'lake', 'lawa'], ['nwrb'])
add('largest_lakes', 'what', ['What are the five largest lakes in the Philippines?', 'What is the second largest lake in the Philippines?'],
    ['Ano ang pinakamalalaking lawa sa Pilipinas?', 'Ikalawang pinakamalaking lawa sa Pilipinas?'],
    'The largest lakes are Laguna de Bay, Lake Lanao, Taal Lake, Lake Mainit and Naujan Lake.',
    'Ang pinakamalalaking lawa ay Laguna de Bay, Lawa ng Lanao, Lawa ng Taal, Lawa ng Mainit at Lawa ng Naujan.', ['largest lakes', 'lawa', 'Lanao', 'Taal'], ['nwrb'])

# ─────────────── dagat, look, golpo, kipot ───────────────
# (pangalan, uri EN, uri TL, lugar EN, lugar TL, dagdag EN, dagdag TL)
SEA = [
    ('Philippine Sea', 'sea', 'dagat', 'east of the Philippines, in the Pacific', 'silangan ng Pilipinas, sa Pasipiko', 'The Philippine Trench and the Philippine Rise are in it.', 'Nandito ang Philippine Trench at ang Philippine Rise.'),
    ('Sulu Sea', 'sea', 'dagat', 'between Palawan, the Visayas and Mindanao', 'sa pagitan ng Palawan, Visayas at Mindanao', 'Tubbataha Reefs is in its middle.', 'Nasa gitna nito ang Tubbataha Reefs.'),
    ('Celebes Sea', 'sea', 'dagat', 'south of Mindanao, shared with Indonesia and Malaysia', 'timog ng Mindanao, kahati ang Indonesia at Malaysia', '', ''),
    ('Sibuyan Sea', 'sea', 'dagat', 'between Mindoro, Marinduque, Romblon, Masbate and Panay', 'sa pagitan ng Mindoro, Marinduque, Romblon, Masbate at Panay', '', ''),
    ('Visayan Sea', 'sea', 'dagat', 'between Panay, Negros, Cebu and Masbate', 'sa pagitan ng Panay, Negros, Cebu at Masbate', 'It is one of the richest fishing grounds in the country.', 'Isa ito sa pinakamayamang pangisdaan sa bansa.'),
    ('Samar Sea', 'sea', 'dagat', 'between Samar, Leyte, Biliran and Masbate', 'sa pagitan ng Samar, Leyte, Biliran at Masbate', '', ''),
    ('Camotes Sea', 'sea', 'dagat', 'between Cebu, Leyte and Bohol', 'sa pagitan ng Cebu, Leyte at Bohol', '', ''),
    ('Bohol Sea', 'sea', 'dagat', 'between Bohol and northern Mindanao', 'sa pagitan ng Bohol at hilagang Mindanao', 'It is also called the Mindanao Sea.', 'Tinatawag din itong Mindanao Sea.'),
    ('Manila Bay', 'bay', 'look', 'west of Metro Manila, bordered by Bataan, Pampanga, Bulacan and Cavite', 'kanluran ng Metro Manila, napaliligiran ng Bataan, Pampanga, Bulacan at Cavite',
     'It is one of the best natural harbors in Asia; the US defeated Spain here in May 1898. It is known for its sunsets.', 'Isa ito sa pinakamagandang likas na daungan sa Asya; dito tinalo ng US ang Espanya noong Mayo 1898. Kilala ito sa paglubog ng araw.'),
    ('Subic Bay', 'bay', 'look', 'Zambales', 'Zambales', 'It was a US naval base until 1992 and is now the Subic Bay Freeport Zone.', 'Base nabal ito ng US hanggang 1992 at ngayon ay Subic Bay Freeport Zone.'),
    ('Lingayen Gulf', 'gulf', 'golpo', 'Pangasinan and La Union', 'Pangasinan at La Union', 'Japanese forces in 1941 and US forces in 1945 landed here.', 'Dito lumapag ang puwersang Hapones noong 1941 at Amerikano noong 1945.'),
    ('Leyte Gulf', 'gulf', 'golpo', 'east of Leyte and south of Samar', 'silangan ng Leyte at timog ng Samar', 'The Battle of Leyte Gulf in October 1944 was one of the largest naval battles in history.', 'Ang Battle of Leyte Gulf noong Oktubre 1944 ay isa sa pinakamalaking labanang pandagat sa kasaysayan.'),
    ('Davao Gulf', 'gulf', 'golpo', 'southeastern Mindanao, beside Davao City', 'timog-silangang Mindanao, katabi ng Davao City', 'Samal Island is in it.', 'Nandito ang pulo ng Samal.'),
    ('Moro Gulf', 'gulf', 'golpo', 'southwestern Mindanao, part of the Celebes Sea', 'timog-kanlurang Mindanao, bahagi ng Celebes Sea', 'An earthquake and tsunami here in August 1976 killed thousands.', 'Libo ang namatay sa lindol at tsunami dito noong Agosto 1976.'),
    ('Illana Bay', 'bay', 'look', 'western Mindanao, an arm of the Moro Gulf', 'kanlurang Mindanao, bahagi ng Moro Gulf', '', ''),
    ('Iligan Bay', 'bay', 'look', 'northern Mindanao, between Misamis Occidental and Lanao del Norte', 'hilagang Mindanao, sa pagitan ng Misamis Occidental at Lanao del Norte', '', ''),
    ('Sarangani Bay', 'bay', 'look', 'southern Mindanao, beside General Santos City', 'timog Mindanao, katabi ng General Santos City', 'General Santos is called the tuna capital of the Philippines.', 'Tinatawag na tuna capital ng Pilipinas ang General Santos.'),
    ('Lamon Bay', 'bay', 'look', 'the Pacific coast of Quezon and Camarines Norte', 'baybaying Pasipiko ng Quezon at Camarines Norte', '', ''),
    ('Ragay Gulf', 'gulf', 'golpo', 'between Quezon and Camarines Sur', 'sa pagitan ng Quezon at Camarines Sur', '', ''),
    ('San Miguel Bay', 'bay', 'look', 'Camarines Norte and Camarines Sur', 'Camarines Norte at Camarines Sur', '', ''),
    ('Albay Gulf', 'gulf', 'golpo', 'Albay, beside Legazpi City', 'Albay, katabi ng Legazpi City', '', ''),
    ('Batangas Bay', 'bay', 'look', 'Batangas', 'Batangas', 'Batangas Port, one of the busiest in the country, is here.', 'Nandito ang Batangas Port, isa sa pinakaabalang daungan sa bansa.'),
    ('Honda Bay', 'bay', 'look', 'Puerto Princesa, Palawan', 'Puerto Princesa, Palawan', 'It is known for island-hopping tours.', 'Kilala ito sa island-hopping.'),
    ('Butuan Bay', 'bay', 'look', 'Agusan del Norte', 'Agusan del Norte', 'The Agusan River flows into it.', 'Dito pumapasok ang Ilog Agusan.'),
    ('San Bernardino Strait', 'strait', 'kipot', 'between the tip of Luzon (Sorsogon) and Samar', 'sa pagitan ng dulo ng Luzon (Sorsogon) at Samar', 'Ships from the Pacific use it to enter the inner seas.', 'Dito dumadaan ang mga barkong galing Pasipiko papasok sa loob na dagat.'),
    ('Surigao Strait', 'strait', 'kipot', 'between Leyte and Dinagat and Mindanao', 'sa pagitan ng Leyte at ng Dinagat at Mindanao', 'Part of the Battle of Leyte Gulf in 1944 was fought here.', 'Dito naganap ang bahagi ng Battle of Leyte Gulf noong 1944.'),
    ('San Juanico Strait', 'strait', 'kipot', 'between Samar and Leyte', 'sa pagitan ng Samar at Leyte', 'The San Juanico Bridge, opened in 1973, crosses it and is the longest bridge over sea water in the country.', 'Tinatawid ito ng San Juanico Bridge, binuksan noong 1973, ang pinakamahabang tulay sa ibabaw ng dagat sa bansa.'),
    ('Verde Island Passage', 'strait', 'kipot', 'between Batangas and Mindoro', 'sa pagitan ng Batangas at Mindoro', 'Scientists call it a "center of the center" of marine shore fish diversity in the world.', 'Tinatawag ito ng mga siyentipiko na "center of the center" ng dami ng uri ng isda sa baybayin sa mundo.'),
    ('Tañon Strait', 'strait', 'kipot', 'between Cebu and Negros', 'sa pagitan ng Cebu at Negros', 'It is a protected seascape, rich in dolphins and whales.', 'Protektadong seascape ito, maraming dolphin at balyena.'),
    ('Mindoro Strait', 'strait', 'kipot', 'between Mindoro and the Calamian Islands of Palawan', 'sa pagitan ng Mindoro at Calamian Islands ng Palawan', '', ''),
    ('Tablas Strait', 'strait', 'kipot', 'between Mindoro and Tablas Island', 'sa pagitan ng Mindoro at pulo ng Tablas', '', ''),
    ('Guimaras Strait', 'strait', 'kipot', 'between Negros and Guimaras', 'sa pagitan ng Negros at Guimaras', '', ''),
    ('Iloilo Strait', 'strait', 'kipot', 'between Iloilo City and Guimaras', 'sa pagitan ng Iloilo City at Guimaras', '', ''),
    ('Basilan Strait', 'strait', 'kipot', 'between Zamboanga City and Basilan', 'sa pagitan ng Zamboanga City at Basilan', '', ''),
    ('Luzon Strait', 'strait', 'kipot', 'between Luzon and Taiwan', 'sa pagitan ng Luzon at Taiwan', 'It includes the Bashi and Balintang channels and links the Pacific with the South China Sea.', 'Kasama rito ang Bashi at Balintang Channel, at dinudugtong nito ang Pasipiko at South China Sea.'),
    ('Bashi Channel', 'channel', 'kanal (channel)', 'between Batanes and Taiwan', 'sa pagitan ng Batanes at Taiwan', '', ''),
    ('Balintang Channel', 'channel', 'kanal (channel)', 'between the Batanes and Babuyan islands', 'sa pagitan ng Batanes at Babuyan Islands', '', ''),
    ('Babuyan Channel', 'channel', 'kanal (channel)', 'between mainland Cagayan and the Babuyan Islands', 'sa pagitan ng Cagayan at Babuyan Islands', '', ''),
]
for nm, te, tt, pe, pt, ne, nt in SEA:
    the = 'the ' + nm
    ae = f'{the[0].upper() + the[1:]} is a {te} {pe}.' + (' ' + ne if ne else '')
    at = f'Ang {nm} ay {tt} {pt}.' + (' ' + nt if nt else '')
    add(f'sea_{slug(nm)}', 'where', [f'Where is {the}?', f'What is {the}?', f'Where is {nm} located?'], [f'Saan ang {nm}?', f'Ano ang {nm}?'],
        ae, at, [nm, te, tt.split(' (')[0]], ['namria'])

# ─────────────── WPS, mga pinagtatalunan, kalaliman ───────────────
add('west_philippine_sea', 'define', ['What is the West Philippine Sea?', 'Where is the West Philippine Sea?', 'Why is it called the West Philippine Sea?'],
    ['Ano ang West Philippine Sea?', 'Saan ang West Philippine Sea?'],
    'The West Philippine Sea is the name the Philippines gives to the parts of the South China Sea within its exclusive economic zone, west of Luzon and Palawan. The name was made official in 2012.',
    'Ang West Philippine Sea ay tawag ng Pilipinas sa mga bahagi ng South China Sea na nasa loob ng exclusive economic zone nito, kanluran ng Luzon at Palawan. Ginawang opisyal ang pangalan noong 2012.',
    ['West Philippine Sea', 'WPS', 'South China Sea', 'EEZ'], ['namria'],
    more={'en': 'In 2016, an arbitral tribunal under the UN Convention on the Law of the Sea ruled for the Philippines that China\'s "nine-dash line" claim has no legal basis. China rejects the ruling and keeps its claims.',
          'tl': 'Noong 2016, pumanig sa Pilipinas ang isang arbitral tribunal sa ilalim ng UN Convention on the Law of the Sea: walang legal na batayan ang "nine-dash line" ng Tsina. Hindi tinatanggap ng Tsina ang pasya at pinananatili ang pag-angkin nito.'})
add('kalayaan_island_group', 'where', ['What is the Kalayaan Island Group?', 'Where is Pag-asa Island?', 'Which Spratly islands does the Philippines hold?'],
    ['Ano ang Kalayaan Island Group?', 'Saan ang Pag-asa Island?'],
    'The Kalayaan Island Group is the part of the Spratly Islands claimed by the Philippines, run as the town of Kalayaan, Palawan. Pag-asa Island is the largest feature it occupies.',
    'Ang Kalayaan Island Group ay bahagi ng Spratly Islands na inaangkin ng Pilipinas, pinamamahalaan bilang bayan ng Kalayaan, Palawan. Pag-asa Island ang pinakamalaking hawak nito.',
    ['Kalayaan', 'Spratly', 'Pag-asa', 'Palawan'], ['namria'],
    more={'en': 'The Spratlys are claimed in whole or part by the Philippines, China, Vietnam, Malaysia, Brunei and Taiwan, and several of them hold features there.',
          'tl': 'Inaangkin nang buo o bahagi ang Spratlys ng Pilipinas, Tsina, Vietnam, Malaysia, Brunei at Taiwan, at may hawak na mga bahura o pulo roon ang ilan sa kanila.'})
add('scarborough_shoal', 'where', ['Where is Scarborough Shoal?', 'What is Bajo de Masinloc?', 'Who controls Scarborough Shoal?'],
    ['Saan ang Bajo de Masinloc?', 'Ano ang Scarborough Shoal?'],
    'Scarborough Shoal (Bajo de Masinloc) is a ring of reefs about 220 km west of Zambales. The Philippines and China both claim it; Chinese ships have controlled access since a 2012 standoff.',
    'Ang Bajo de Masinloc (Scarborough Shoal) ay bilog na bahura mga 220 km kanluran ng Zambales. Inaangkin ito ng Pilipinas at ng Tsina; mga barko ng Tsina ang kumokontrol dito mula sa standoff noong 2012.',
    ['Scarborough Shoal', 'Bajo de Masinloc', 'Zambales', 'West Philippine Sea'], ['namria'])
add('ayungin_shoal', 'where', ['Where is Ayungin Shoal?', 'What is Second Thomas Shoal?', 'What is the BRP Sierra Madre?'],
    ['Saan ang Ayungin Shoal?', 'Ano ang BRP Sierra Madre?'],
    'Ayungin (Second Thomas) Shoal is a reef in the Spratlys, inside the Philippine EEZ west of Palawan. Since 1999, Filipino marines have stayed on the BRP Sierra Madre, an old navy ship grounded there on purpose. China also claims it.',
    'Ang Ayungin (Second Thomas) Shoal ay bahura sa Spratlys, nasa loob ng EEZ ng Pilipinas kanluran ng Palawan. Mula 1999, nakabantay ang mga marinong Pilipino sa BRP Sierra Madre, lumang barko ng Navy na sadyang isinadsad doon. Inaangkin din ito ng Tsina.',
    ['Ayungin', 'Second Thomas Shoal', 'BRP Sierra Madre', 'Spratly'], ['namria'])
add('philippine_trench', 'what', ['What is the Philippine Trench?', 'What is the deepest part of the Philippines?', 'What is the Emden Deep?'],
    ['Ano ang Philippine Trench?', 'Saan ang pinakamalalim na bahagi ng dagat sa Pilipinas?'],
    'The Philippine Trench runs about 1,300 km along the east side of the country. Its deepest point, the Emden Deep (Galathea Depth), is about 10,500 m deep, among the deepest places in the world\'s oceans.',
    'Mga 1,300 km ang Philippine Trench sa silangang bahagi ng bansa. Ang pinakamalalim nitong bahagi, ang Emden Deep (Galathea Depth), ay mga 10,500 m ang lalim, kabilang sa pinakamalalim sa mga karagatan sa mundo.',
    ['Philippine Trench', 'Emden Deep', 'Galathea', 'deep', 'malalim'], ['namria'])

# ─────────────── anyong lupa at tanawin ───────────────
LAND = [
    ('central_luzon_plain', 'Central Luzon Plain', ['What is the Central Luzon Plain?', 'What is the rice granary of the Philippines?'], ['Ano ang kapatagan ng Gitnang Luzon?', 'Ano ang rice granary ng Pilipinas?'],
     'The Central Luzon Plain is the largest plain in the country, between the Zambales Mountains and the Sierra Madre. It is called the "rice granary of the Philippines"; Nueva Ecija is its top rice province.',
     'Ang kapatagan ng Gitnang Luzon ang pinakamalaking kapatagan sa bansa, sa pagitan ng Zambales Mountains at Sierra Madre. Tinatawag itong "rice granary ng Pilipinas"; Nueva Ecija ang nangungunang lalawigan sa palay.'),
    ('cagayan_valley_landform', 'Cagayan Valley', ['What is the Cagayan Valley landform?', 'Why is the Cagayan Valley a valley?'], ['Bakit lambak ang Cagayan Valley?', 'Ano ang anyo ng Cagayan Valley?'],
     'The Cagayan Valley is a wide valley in northeastern Luzon between the Cordillera Central and the Sierra Madre. The Cagayan River, the country\'s longest, runs through it.',
     'Ang Cagayan Valley ay malawak na lambak sa hilagang-silangang Luzon, sa pagitan ng Cordillera Central at Sierra Madre. Dumadaloy rito ang Ilog Cagayan, ang pinakamahaba sa bansa.'),
    ('bicol_peninsula', 'Bicol Peninsula', ['What is the Bicol Peninsula?', 'Where is the Bicol Peninsula?'], ['Ano ang Bicol Peninsula?', 'Saan ang tangway ng Bicol?'],
     'The Bicol Peninsula is the long southeastern arm of Luzon, covering Camarines Norte, Camarines Sur, Albay and Sorsogon. Mayon Volcano is on it.',
     'Ang Bicol Peninsula ay mahabang timog-silangang bahagi ng Luzon: Camarines Norte, Camarines Sur, Albay at Sorsogon. Nandito ang Bulkang Mayon.'),
    ('zamboanga_peninsula', 'Zamboanga Peninsula', ['What is the Zamboanga Peninsula?', 'Where is the Zamboanga Peninsula?'], ['Ano ang Zamboanga Peninsula?', 'Saan ang tangway ng Zamboanga?'],
     'The Zamboanga Peninsula is the western arm of Mindanao. It is also the name of Region IX, which since 2025 includes Sulu.',
     'Ang Zamboanga Peninsula ay kanlurang bahagi ng Mindanao. Ito rin ang pangalan ng Region IX, na mula 2025 ay kasama ang Sulu.'),
    ('bataan_peninsula', 'Bataan Peninsula', ['What is the Bataan Peninsula?', 'Where is the Bataan Peninsula?'], ['Saan ang tangway ng Bataan?', 'Ano ang Bataan Peninsula?'],
     'The Bataan Peninsula separates Manila Bay from the West Philippine Sea. Filipino and American troops made their last stand there in 1942 before the Death March.',
     'Hinahati ng Bataan Peninsula ang Manila Bay at West Philippine Sea. Dito huling lumaban ang mga sundalong Pilipino at Amerikano noong 1942 bago ang Death March.'),
    ('bukidnon_plateau', 'Bukidnon Plateau', ['What is the Bukidnon Plateau?', 'Why is Bukidnon cool?'], ['Ano ang talampas ng Bukidnon?', 'Bakit malamig sa Bukidnon?'],
     'Bukidnon in northern Mindanao is a high plateau surrounded by mountains, so it is cooler than the coast. It has large pineapple plantations and cattle ranches.',
     'Mataas na talampas ang Bukidnon sa hilagang Mindanao na napaliligiran ng bundok, kaya mas malamig kaysa baybayin. Marami ritong taniman ng pinya at rantso ng baka.'),
    ('agusan_marsh', 'Agusan Marsh', ['What is the Agusan Marsh?', 'Where is the Agusan Marsh?'], ['Ano ang Agusan Marsh?', 'Saan ang Agusan Marsh?'],
     'The Agusan Marsh in Agusan del Sur is one of the country\'s most important wetlands and a protected wildlife sanctuary. Lolong, the large saltwater crocodile measured in 2011, was caught there.',
     'Ang Agusan Marsh sa Agusan del Sur ay isa sa pinakamahalagang latian sa bansa at protektadong wildlife sanctuary. Dito nahuli si Lolong, ang malaking buwayang sinukat noong 2011.'),
    ('ligawasan_marsh', 'Liguasan Marsh', ['What is the Liguasan Marsh?', 'Where is the Ligawasan Marsh?'], ['Ano ang Liguasan Marsh?', 'Saan ang Ligawasan Marsh?'],
     'The Liguasan Marsh is a large wetland in Maguindanao and Cotabato, along the Rio Grande de Mindanao basin. It floods during the rainy season.',
     'Ang Liguasan Marsh ay malaking latian sa Maguindanao at Cotabato, sa basin ng Rio Grande de Mindanao. Bumabaha ito tuwing tag-ulan.'),
    ('candaba_swamp', 'Candaba Swamp', ['What is the Candaba Swamp?', 'Where is the Candaba Swamp?'], ['Ano ang Candaba Swamp?', 'Saan ang Candaba Swamp?'],
     'The Candaba Swamp in Pampanga and Bulacan is a floodplain that fills in the rainy season. It is a stop for migratory birds.',
     'Ang Candaba Swamp sa Pampanga at Bulacan ay kapatagang binabaha tuwing tag-ulan. Dumadayo rito ang mga ibong lumilipat.'),
    ('hundred_islands', 'Hundred Islands', ['Where are the Hundred Islands?', 'How many islands are in the Hundred Islands?'], ['Saan ang Hundred Islands?', 'Ilang pulo ang nasa Hundred Islands?'],
     'The Hundred Islands National Park is in Alaminos, Pangasinan, in the Lingayen Gulf. It has 124 islands at low tide.',
     'Nasa Alaminos, Pangasinan, sa Lingayen Gulf, ang Hundred Islands National Park. May 124 na pulo ito kapag low tide.'),
    ('apo_reef', 'Apo Reef', ['What is Apo Reef?', 'Where is Apo Reef?'], ['Saan ang Apo Reef?', 'Ano ang Apo Reef?'],
     'Apo Reef off Occidental Mindoro is the largest continuous coral reef in the Philippines and a protected natural park.',
     'Ang Apo Reef sa baybayin ng Occidental Mindoro ang pinakamalaking tuloy-tuloy na coral reef sa Pilipinas at protektadong natural park.'),
    ('maria_cristina_falls', 'Maria Cristina Falls', ['Where is Maria Cristina Falls?', 'What is Maria Cristina Falls?'], ['Saan ang Maria Cristina Falls?', 'Ano ang Maria Cristina Falls?'],
     'Maria Cristina Falls is on the Agus River in Iligan City. It powers a hydroelectric plant that supplies much of Mindanao, so Iligan is called the "City of Majestic Waterfalls."',
     'Nasa Ilog Agus sa Iligan City ang Maria Cristina Falls. Pinapagana nito ang hydroelectric plant para sa malaking bahagi ng Mindanao, kaya tinawag ang Iligan na "City of Majestic Waterfalls."'),
    ('tinago_falls', 'Tinago Falls', ['Where is Tinago Falls?', 'What is Tinago Falls?'], ['Saan ang Tinago Falls?'],
     'Tinago Falls is in Iligan City, Lanao del Norte, hidden in a deep ravine reached by a long stairway. "Tinago" means "hidden."',
     'Nasa Iligan City, Lanao del Norte, ang Tinago Falls, nakatago sa malalim na bangin na inaabot sa mahabang hagdan. "Nakatago" ang ibig sabihin ng pangalan.'),
    ('pagsanjan_falls', 'Pagsanjan Falls', ['Where is Pagsanjan Falls?', 'What is Pagsanjan Falls?'], ['Saan ang Pagsanjan Falls?'],
     'Pagsanjan Falls is in Cavinti, Laguna, reached by banca up a river gorge. It is also called Cavinti Falls.',
     'Nasa Cavinti, Laguna, ang Pagsanjan Falls, inaabot sakay ng bangka paakyat sa bangin ng ilog. Tinatawag din itong Cavinti Falls.'),
    ('kawasan_falls', 'Kawasan Falls', ['Where is Kawasan Falls?', 'What is Kawasan Falls?'], ['Saan ang Kawasan Falls?'],
     'Kawasan Falls is in Badian, Cebu, known for its turquoise pools and canyoneering trips.',
     'Nasa Badian, Cebu, ang Kawasan Falls, kilala sa kulay-turkesang tubig at canyoneering.'),
    ('hinatuan_enchanted_river', 'Hinatuan Enchanted River', ['Where is the Enchanted River?', 'What is the Hinatuan Enchanted River?'], ['Saan ang Enchanted River?'],
     'The Enchanted River is in Hinatuan, Surigao del Sur. It is a short, deep river famous for its clear blue water.',
     'Nasa Hinatuan, Surigao del Sur, ang Enchanted River. Maikli at malalim na ilog ito na sikat sa malinaw at asul na tubig.'),
    ('el_nido', 'El Nido', ['Where is El Nido?', 'What is El Nido known for?'], ['Saan ang El Nido?', 'Ano ang sikat sa El Nido?'],
     'El Nido is a town in northern Palawan known for its limestone cliffs, lagoons and beaches in Bacuit Bay.',
     'Ang El Nido ay bayan sa hilagang Palawan na kilala sa matataas na batong-apog, lagoon at dalampasigan sa Bacuit Bay.'),
    ('callao_cave', 'Callao Cave', ['Where is Callao Cave?', 'What was found in Callao Cave?', 'What is Homo luzonensis?'], ['Saan ang Callao Cave?', 'Ano ang Homo luzonensis?'],
     'Callao Cave is in Peñablanca, Cagayan. Fossils found there were named a new human species, Homo luzonensis, in 2019; they are at least 50,000 years old.',
     'Nasa Peñablanca, Cagayan, ang Callao Cave. Pinangalanang bagong uri ng tao, Homo luzonensis, ang mga fossil na natagpuan dito noong 2019; hindi bababa sa 50,000 taon ang tanda.'),
    ('tabon_caves', 'Tabon Caves', ['Where are the Tabon Caves?', 'What is the Tabon Man?'], ['Saan ang Tabon Caves?', 'Ano ang Tabon Man?'],
     'The Tabon Caves are in Quezon, Palawan. Human remains found there in 1962, called the Tabon Man, are among the oldest in the Philippines, about 47,000 years old.',
     'Nasa Quezon, Palawan, ang Tabon Caves. Ang labi ng tao na natagpuan dito noong 1962, ang Tabon Man, ay kabilang sa pinakamatanda sa Pilipinas, mga 47,000 taon.'),
    ('sagada_caves', 'Sagada caves', ['What is Sagada known for?', 'Where is Sumaguing Cave?'], ['Saan ang Sumaguing Cave?', 'Ano ang sikat sa Sagada?'],
     'Sagada in Mountain Province is known for its caves, like Sumaguing, and its hanging coffins, an old Igorot burial custom.',
     'Kilala ang Sagada sa Mountain Province sa mga kuweba nito, gaya ng Sumaguing, at sa mga nakabitin na kabaong, lumang kaugalian ng paglilibing ng Igorot.'),
    ('batanes_landscape', 'Batanes', ['What is Batanes known for?', 'What are Ivatan houses?'], ['Ano ang sikat sa Batanes?', 'Ano ang bahay ng Ivatan?'],
     'Batanes, the northernmost province, is known for rolling hills, cliffs and Ivatan stone houses with thick walls and cogon roofs built to survive typhoons.',
     'Kilala ang Batanes, ang pinakahilagang lalawigan, sa mga burol, bangin at bahay na bato ng Ivatan na makapal ang pader at kogon ang bubong para makaligtas sa bagyo.'),
    ('philippine_fault', 'Philippine Fault Zone', ['What is the Philippine Fault?', 'Where is the Philippine Fault Zone?'], ['Ano ang Philippine Fault?', 'Saan ang Philippine Fault Zone?'],
     'The Philippine Fault Zone is a major fault about 1,200 km long, running from northern Luzon through Bicol, Masbate and Leyte to eastern Mindanao. It caused the 1990 Luzon earthquake.',
     'Ang Philippine Fault Zone ay malaking fault na mga 1,200 km, mula hilagang Luzon, dumadaan sa Bicol, Masbate at Leyte hanggang silangang Mindanao. Ito ang sanhi ng lindol sa Luzon noong 1990.'),
    ('west_valley_fault', 'West Valley Fault', ['What is the West Valley Fault?', 'What is "The Big One"?', 'Where does the Valley Fault pass?'],
     ['Ano ang West Valley Fault?', 'Ano ang "The Big One"?'],
     'The West Valley Fault runs about 100 km through Bulacan, Rizal, Metro Manila, Cavite and Laguna. "The Big One" is the name for a possible magnitude 7.2 quake on it, which PHIVOLCS uses in drills.',
     'Mga 100 km ang West Valley Fault na dumadaan sa Bulacan, Rizal, Metro Manila, Cavite at Laguna. "The Big One" ang tawag sa posibleng lindol na magnitude 7.2 dito, na ginagamit ng PHIVOLCS sa mga drill.'),
    ('manila_trench', 'Manila Trench', ['What is the Manila Trench?', 'Where is the Manila Trench?'], ['Ano ang Manila Trench?'],
     'The Manila Trench is an ocean trench in the West Philippine Sea, west of Luzon. A large earthquake there could cause a tsunami along Luzon\'s west coast.',
     'Ang Manila Trench ay malalim na bangin sa dagat sa West Philippine Sea, kanluran ng Luzon. Puwedeng magdulot ng tsunami sa kanlurang baybayin ng Luzon ang malakas na lindol dito.'),
]
for k, nm, qe, qt, ae, at in LAND:
    add(k, 'what', qe, qt, ae, at, [nm] + nm.split()[:1], ['namria'], as_of='2025' if 'Sulu' in ae else ('2026' if k == 'hundred_islands' else None))

# ─────────────── PAGASA: klima, bagyo, ulan, init ───────────────
add('climate_types', 'what', ['What are the climate types in the Philippines?', 'What is the Corona climate classification?'],
    ['Ano ang mga uri ng klima sa Pilipinas?', 'Ano ang Corona climate classification?'],
    'PAGASA uses the Modified Coronas system with four types, based on when rain falls: Type I (clear dry and wet seasons), Type II (no dry season), Type III (short dry season) and Type IV (rain fairly even all year).',
    'Gumagamit ang PAGASA ng Modified Coronas na may apat na uri ayon sa pagdating ng ulan: Type I (malinaw na tag-araw at tag-ulan), Type II (walang tag-araw), Type III (maikling tag-araw) at Type IV (halos pantay ang ulan buong taon).',
    ['climate type', 'klima', 'Corona', 'PAGASA'], ['pagasa'])
CLIM = [
    ('I', 'two clear seasons: dry from November to April and wet the rest of the year', 'dalawang malinaw na panahon: tag-araw mula Nobyembre hanggang Abril at tag-ulan sa natitirang buwan',
     'the western parts of Luzon, Mindoro, Negros and Palawan, including Metro Manila', 'kanlurang bahagi ng Luzon, Mindoro, Negros at Palawan, kasama ang Metro Manila'),
    ('II', 'no dry season and a very wet period from November to January', 'walang tag-araw at napakaulang panahon mula Nobyembre hanggang Enero',
     'the eastern coasts facing the Pacific, like Catanduanes, Sorsogon, eastern Samar and Surigao', 'silangang baybaying nakaharap sa Pasipiko, gaya ng Catanduanes, Sorsogon, silangang Samar at Surigao'),
    ('III', 'a short dry season of one to three months, usually from November to April', 'maikling tag-araw na isa hanggang tatlong buwan, karaniwan mula Nobyembre hanggang Abril',
     'parts of the Cagayan Valley, eastern Mountain Province, Panay, Cebu and northern Mindanao', 'bahagi ng Cagayan Valley, silangang Mountain Province, Panay, Cebu at hilagang Mindanao'),
    ('IV', 'rain spread fairly evenly through the year', 'halos pantay na ulan buong taon',
     'Batanes, northeastern Luzon, western Camarines Norte, Bohol and much of central and southern Mindanao', 'Batanes, hilagang-silangang Luzon, kanlurang Camarines Norte, Bohol at malaking bahagi ng gitna at timog Mindanao'),
]
for t, de, dt, we, wt in CLIM:
    add(f'climate_type_{t.lower()}', 'what', [f'What is Type {t} climate?', f'Which places have Type {t} climate?', f'What does climate Type {t} mean?'],
        [f'Ano ang Type {t} na klima?', f'Saan ang Type {t} na klima?'],
        f'Type {t} climate has {de}. It is found in {we}.', f'Ang Type {t} na klima ay may {dt}. Makikita ito sa {wt}.',
        [f'Type {t}', 'climate', 'klima', 'PAGASA'], ['pagasa'])
TCWS = [
    (1, '39–61 km/h', 'strong winds', 'malakas na hangin', '36 hours', '36 oras', 'minimal to minor damage', 'kaunti hanggang bahagyang pinsala'),
    (2, '62–88 km/h', 'gale-force winds', 'gale-force na hangin', '24 hours', '24 oras', 'minor to moderate damage', 'bahagya hanggang katamtamang pinsala'),
    (3, '89–117 km/h', 'storm-force winds', 'storm-force na hangin', '18 hours', '18 oras', 'moderate to significant damage', 'katamtaman hanggang malaking pinsala'),
    (4, '118–184 km/h', 'typhoon-force winds', 'typhoon-force na hangin', '12 hours', '12 oras', 'significant to severe damage', 'malaki hanggang malubhang pinsala'),
    (5, '185 km/h or more', 'typhoon-force winds', 'typhoon-force na hangin', '12 hours', '12 oras', 'severe to catastrophic damage', 'malubha hanggang napakatinding pinsala'),
]
for n, sp, we, wt, hr, ht, de, dt in TCWS:
    add(f'signal_no_{n}', 'what', [f'What is Signal No. {n}?', f'What does Typhoon Signal Number {n} mean?', f'How strong is the wind in Signal No. {n}?'],
        [f'Ano ang Signal No. {n}?', f'Gaano kalakas ang hangin sa Signal No. {n}?'],
        f'Under PAGASA\'s Tropical Cyclone Wind Signal No. {n}, {we} of {sp} are expected within {hr}, with possible {de}.',
        f'Sa Tropical Cyclone Wind Signal No. {n} ng PAGASA, inaasahan ang {wt} na {sp.replace("or more", "o higit pa")} sa loob ng {ht}, na may posibleng {dt}.',
        [f'Signal No. {n}', 'TCWS', 'typhoon signal', 'bagyo', 'PAGASA'], ['pagasa'])
add('tc_categories', 'what', ['What are the categories of tropical cyclones in the Philippines?', 'What is a super typhoon?', 'What is the difference between a tropical storm and a typhoon?'],
    ['Ano ang mga kategorya ng bagyo?', 'Ano ang super typhoon?'],
    'PAGASA has five categories by top sustained wind: tropical depression (up to 61 km/h), tropical storm (62–88), severe tropical storm (89–117), typhoon (118–184) and super typhoon (185 km/h or more).',
    'Lima ang kategorya ng PAGASA ayon sa pinakamalakas na tuloy-tuloy na hangin: tropical depression (hanggang 61 km/h), tropical storm (62–88), severe tropical storm (89–117), typhoon (118–184) at super typhoon (185 km/h pataas).',
    ['super typhoon', 'tropical storm', 'tropical depression', 'bagyo', 'PAGASA'], ['pagasa'])
add('rainfall_warning', 'what', ['What do yellow, orange and red rainfall warnings mean?', 'What is a red rainfall warning?', 'What is an orange rainfall warning?'],
    ['Ano ang yellow, orange at red rainfall warning?', 'Ano ang ibig sabihin ng red warning sa ulan?'],
    'PAGASA\'s heavy rainfall warnings: yellow means about 7.5–15 mm of rain an hour (flooding possible), orange 15–30 mm (flooding threatening), and red more than 30 mm (serious flooding expected; evacuate if told).',
    'Mga babala ng PAGASA sa malakas na ulan: dilaw, mga 7.5–15 mm bawat oras (posibleng bumaha); orange, 15–30 mm (banta ng baha); pula, lampas 30 mm (malubhang baha; lumikas kapag sinabihan).',
    ['rainfall warning', 'yellow', 'orange', 'red', 'ulan', 'baha', 'PAGASA'], ['pagasa'])
add('heat_index', 'what', ['What is the heat index?', 'What heat index is dangerous?', 'What are the heat index levels?'],
    ['Ano ang heat index?', 'Gaano kainit ang delikadong heat index?'],
    'The heat index is how hot it feels when humidity is added to the temperature. PAGASA levels: caution 27–32 °C, extreme caution 33–41 °C, danger 42–51 °C and extreme danger 52 °C or higher.',
    'Ang heat index ay kung gaano kainit ang pakiramdam kapag isinama ang alinsangan sa temperatura. Antas ng PAGASA: caution 27–32 °C, extreme caution 33–41 °C, danger 42–51 °C at extreme danger 52 °C pataas.',
    ['heat index', 'init', 'PAGASA', 'danger'], ['pagasa'])
add('typhoon_names', 'what', ['How does PAGASA name typhoons?', 'Why do typhoons have two names?', 'Why are some typhoon names retired?'],
    ['Paano pinapangalanan ng PAGASA ang bagyo?', 'Bakit dalawa ang pangalan ng bagyo?'],
    'PAGASA gives local names to storms in the Philippine Area of Responsibility from four yearly lists, while the international name comes from a regional list. Names of very deadly storms, like Yolanda and Ondoy, are retired.',
    'Nagbibigay ang PAGASA ng lokal na pangalan sa bagyong pumapasok sa PAR mula sa apat na listahang paikot taon-taon, habang galing sa listahan ng rehiyon ang pangalang pandaigdig. Inaalis na ang pangalan ng napakamapanganib na bagyo, gaya ng Yolanda at Ondoy.',
    ['typhoon names', 'pangalan ng bagyo', 'PAGASA', 'Yolanda', 'retired'], ['pagasa'])
add('yolanda', 'what', ['What was Typhoon Yolanda?', 'What was Typhoon Haiyan?', 'When did Yolanda hit the Philippines?'],
    ['Ano ang Bagyong Yolanda?', 'Kailan tumama ang Yolanda?'],
    'Super Typhoon Yolanda (Haiyan) hit the Visayas on November 8, 2013, one of the strongest storms ever to make landfall. Its storm surge devastated Tacloban; over 6,300 people died.',
    'Tumama sa Visayas ang Super Typhoon Yolanda (Haiyan) noong Nobyembre 8, 2013, isa sa pinakamalakas na bagyong lumapag kailanman. Winasak ng storm surge nito ang Tacloban; lampas 6,300 ang namatay.',
    ['Yolanda', 'Haiyan', '2013', 'Tacloban', 'storm surge', 'bagyo'], ['pagasa'])
add('ondoy', 'what', ['What was Typhoon Ondoy?', 'What was Tropical Storm Ketsana?'], ['Ano ang Bagyong Ondoy?', 'Kailan ang Ondoy?'],
    'Tropical Storm Ondoy (Ketsana) dropped a month\'s worth of rain on Metro Manila in about a day on September 26, 2009, causing massive floods, especially along the Marikina River.',
    'Ibinuhos ng Tropical Storm Ondoy (Ketsana) ang halos isang buwang ulan sa Metro Manila sa loob ng mga isang araw noong Setyembre 26, 2009, kaya bumaha nang husto, lalo na sa tabi ng Ilog Marikina.',
    ['Ondoy', 'Ketsana', '2009', 'baha', 'Marikina'], ['pagasa'])
add('storm_surge', 'define', ['What is a storm surge?', 'Why is a storm surge dangerous?'], ['Ano ang storm surge?', 'Ano ang daluyong?'],
    'A storm surge (daluyong) is a rise of seawater pushed onshore by a strong storm\'s winds. It can flood coastal areas within minutes and was the main killer during Typhoon Yolanda.',
    'Ang storm surge (daluyong) ay pagtaas ng tubig-dagat na itinutulak sa lupa ng hangin ng malakas na bagyo. Puwede nitong lunurin ang baybayin sa loob ng ilang minuto at ito ang pangunahing pumatay noong Yolanda.',
    ['storm surge', 'daluyong', 'baha', 'Yolanda'], ['pagasa'])
add('temperature_records', 'what', ['What is the hottest temperature recorded in the Philippines?', 'What is the coldest temperature recorded in the Philippines?'],
    ['Ano ang pinakamainit na naitala sa Pilipinas?', 'Ano ang pinakamalamig na naitala sa Pilipinas?'],
    'PAGASA\'s records: the highest is 42.2 °C in Tuguegarao, Cagayan (May 11, 1969), and the lowest is 6.3 °C in Baguio (January 18, 1961).',
    'Ayon sa rekord ng PAGASA: pinakamataas ang 42.2 °C sa Tuguegarao, Cagayan (Mayo 11, 1969), at pinakamababa ang 6.3 °C sa Baguio (Enero 18, 1961).',
    ['temperature record', 'Tuguegarao', 'Baguio', 'init', 'lamig'], ['pagasa'])
add('el_nino_ph', 'what', ['What does El Niño do to the Philippines?', 'What does La Niña do to the Philippines?'],
    ['Ano ang epekto ng El Niño sa Pilipinas?', 'Ano ang epekto ng La Niña sa Pilipinas?'],
    'El Niño usually brings less rain and drought to the Philippines, hurting crops and dams. La Niña usually brings more rain and more storms, raising flood risk.',
    'Karaniwang nagdadala ang El Niño ng mas kaunting ulan at tagtuyot sa Pilipinas, kaya apektado ang pananim at dam. Karaniwang nagdadala ang La Niña ng mas maraming ulan at bagyo, kaya tumataas ang panganib ng baha.',
    ['El Niño', 'La Niña', 'drought', 'tagtuyot', 'ulan'], ['pagasa'])

# ─────────────── PHIVOLCS: lindol, bulkan ───────────────
add('volcano_alert_levels', 'what', ['What are the volcano alert levels?', 'What does Alert Level 3 mean for a volcano?', 'What is the PHIVOLCS alert level?'],
    ['Ano ang alert level ng bulkan?', 'Ano ang ibig sabihin ng Alert Level 3 sa bulkan?'],
    'PHIVOLCS uses Alert Levels 0 to 5: 0 normal, 1 low unrest, 2 increasing unrest, 3 magmatic unrest (eruption possible within weeks), 4 hazardous eruption likely within days, and 5 hazardous eruption under way.',
    'Gumagamit ang PHIVOLCS ng Alert Level 0 hanggang 5: 0 normal, 1 mababang aktibidad, 2 tumataas na aktibidad, 3 magmatic unrest (posibleng pumutok sa loob ng ilang linggo), 4 malamang pumutok nang mapanganib sa ilang araw, at 5 nagaganap na ang mapanganib na pagputok.',
    ['alert level', 'bulkan', 'PHIVOLCS', 'volcano'], ['phivolcs'])
add('permanent_danger_zone', 'define', ['What is a permanent danger zone?', 'What is the PDZ of a volcano?'], ['Ano ang permanent danger zone?', 'Ano ang PDZ ng bulkan?'],
    'A permanent danger zone (PDZ) is the area around an active volcano where people should not live or stay, even when it is quiet. For example, Mayon\'s PDZ has a 6 km radius.',
    'Ang permanent danger zone (PDZ) ay lugar sa paligid ng aktibong bulkan na hindi dapat tirahan o puntahan, kahit tahimik ito. Halimbawa, 6 km ang radius ng PDZ ng Mayon.',
    ['permanent danger zone', 'PDZ', 'bulkan', 'Mayon'], ['phivolcs'])
add('luzon_1990_quake', 'what', ['What was the 1990 Luzon earthquake?', 'When was the Baguio earthquake?'], ['Ano ang lindol noong 1990?', 'Kailan ang lindol sa Baguio?'],
    'On July 16, 1990, a magnitude 7.8 earthquake on the Philippine Fault struck central and northern Luzon. Baguio and Cabanatuan were badly hit, and about 1,600 people died.',
    'Noong Hulyo 16, 1990, tumama sa gitna at hilagang Luzon ang lindol na magnitude 7.8 sa Philippine Fault. Matinding tinamaan ang Baguio at Cabanatuan, at mga 1,600 ang namatay.',
    ['1990 earthquake', 'Baguio', 'Cabanatuan'], ['phivolcs'])
add('bohol_2013_quake', 'what', ['What was the 2013 Bohol earthquake?', 'When was the Bohol earthquake?'], ['Ano ang lindol sa Bohol noong 2013?', 'Kailan lumindol sa Bohol?'],
    'On October 15, 2013, a magnitude 7.2 earthquake struck Bohol, damaging old churches and killing over 200 people. It raised a new fault scarp, the North Bohol Fault.',
    'Noong Oktubre 15, 2013, tumama sa Bohol ang lindol na magnitude 7.2, sinira ang mga lumang simbahan at mahigit 200 ang namatay. Lumitaw dito ang bagong fault, ang North Bohol Fault.',
    ['Bohol earthquake', '2013', 'Bohol'], ['phivolcs'])
add('tsunami_ph', 'define', ['What is a tsunami?', 'What should you do if there is a tsunami warning?'], ['Ano ang tsunami?', 'Ano ang gagawin kapag may tsunami?'],
    'A tsunami is a series of huge sea waves, usually caused by an undersea earthquake. Signs include strong shaking near the coast or the sea suddenly pulling back; move to high ground right away and wait for official all-clear.',
    'Ang tsunami ay sunud-sunod na napakalaking alon, karaniwang dulot ng lindol sa ilalim ng dagat. Senyales ang malakas na yanig malapit sa baybayin o biglang pag-urong ng dagat; umakyat agad sa mataas na lugar at hintayin ang opisyal na abiso.',
    ['tsunami', 'lindol', 'alon', 'PHIVOLCS'], ['phivolcs'])

# ─────────────── mga sukdulan ng PH ───────────────
add('easternmost_point', 'where', ['What is the easternmost point of the Philippines?', 'Where does the sun rise first in the Philippines?'],
    ['Saan ang pinakasilangang bahagi ng Pilipinas?', 'Saan unang sumisikat ang araw sa Pilipinas?'],
    'Pusan Point in Caraga, Davao Oriental, is the easternmost point of the Philippines, so it is where the sun rises first in the country.',
    'Ang Pusan Point sa Caraga, Davao Oriental, ang pinakasilangang bahagi ng Pilipinas, kaya dito unang sumisikat ang araw sa bansa.',
    ['easternmost', 'Pusan Point', 'Davao Oriental', 'sunrise'], ['namria'])
add('coastline_ph', 'what', ['How long is the coastline of the Philippines?', 'Does the Philippines have a long coastline?'],
    ['Gaano kahaba ang baybayin ng Pilipinas?'],
    'The Philippines has one of the longest coastlines in the world, about 36,000 km, because it has so many islands.',
    'Isa ang Pilipinas sa may pinakamahabang baybayin sa mundo, mga 36,000 km, dahil sa dami ng pulo nito.',
    ['coastline', 'baybayin', 'Philippines'], ['namria'])
add('coral_triangle', 'what', ['What is the Coral Triangle?', 'Is the Philippines part of the Coral Triangle?'], ['Ano ang Coral Triangle?'],
    'The Coral Triangle is the ocean area of the Philippines, Indonesia, Malaysia, Papua New Guinea, Timor-Leste and the Solomon Islands. It has the most coral and reef fish species on Earth.',
    'Ang Coral Triangle ay bahagi ng dagat ng Pilipinas, Indonesia, Malaysia, Papua New Guinea, Timor-Leste at Solomon Islands. Dito ang pinakamaraming uri ng coral at isdang-bahura sa mundo.',
    ['Coral Triangle', 'coral', 'bahura', 'biodiversity'], ['namria'])
add('pacific_side_ph', 'why', ['Why is the east side of the Philippines hit harder by storms?', 'Why does eastern Philippines get more rain?'],
    ['Bakit mas malakas ang tama ng bagyo sa silangang baybayin?'],
    'Most typhoons form over the warm Pacific to the east and move west, so eastern provinces like Samar, Catanduanes and Isabela are often hit first and hardest. Mountains like the Sierra Madre weaken storms before they reach the west.',
    'Karamihan ng bagyo ay nabubuo sa mainit na Pasipiko sa silangan at kumikilos pakanluran, kaya madalas unang at pinakamatinding tamaan ang Samar, Catanduanes at Isabela. Pinahihina ng mga bundok gaya ng Sierra Madre ang bagyo bago umabot sa kanluran.',
    ['eastern coast', 'silangang baybayin', 'Sierra Madre', 'Samar'], ['pagasa'])


def main():
    entries = [e for e in OUT if e]
    W.write('ge5_ph_physical', entries, 'H6d-3 — generated by tool/knowledge/gen_ph_physical.py. Hand-written from PHIVOLCS, PAGASA, '
                                       'NAMRIA and NWRB facts, in own words, Dec 2026.')
    if W.SKIPPED:
        print(f'  laktaw: {len(W.SKIPPED)} — {", ".join(W.SKIPPED[:15])}')


if __name__ == '__main__':
    main()