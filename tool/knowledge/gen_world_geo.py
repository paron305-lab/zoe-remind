#!/usr/bin/env python3
"""Zoe Knowledge H6d-2a — gumagawa ng GE1 (195 bansa) pack.

Takbuhin (mula sa project root):
    python tool/knowledge/gen_world_geo.py
    python tool/knowledge/check_knowledge.py

Binabasa:
    assets_src/knowledge/raw/wikidata_2026-12-20.json   (kabisera, area, bundok, mga pangalan EN/TL)
    assets_src/knowledge/raw/world_extra_*.json          (Natural Earth land borders + subregion,
                                                          World Bank populasyon 2025, petsa ng UN)
Sinusulat:
    assets_src/knowledge/geography/ge1_countries.json

Wika at pera: hand-checked (LANG / CUR sa ibaba) — magulo ang Wikidata dito (hal. "Taglish",
10 pera ng Zimbabwe). Lahat ng sagot ay template sa sariling salita. Huwag i-edit ang output
JSON nang direkta — baguhin dito at takbuhin ulit.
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
CUTOFF = '2026-12'
POP_YEAR = '2025'

# ISO3 → Wikidata item (pareho ng pull_wikidata.COUNTRY_QIDS). DNK = "Kingdom of Denmark" sa raw.
STATES = ('AFG ALB DZA AND AGO ATG ARG ARM AUS AUT AZE BHS BHR BGD BRB BLR BEL BLZ BEN BTN BOL BIH BWA BRA '
          'BRN BGR BFA BDI CPV KHM CMR CAN CAF TCD CHL CHN COL COM COG COD CRI CIV HRV CUB CYP CZE DNK DJI '
          'DMA DOM ECU EGY SLV GNQ ERI EST SWZ ETH FJI FIN FRA GAB GMB GEO DEU GHA GRC GRD GTM GIN GNB GUY '
          'HTI HND HUN ISL IND IDN IRN IRQ IRL ISR ITA JAM JPN JOR KAZ KEN KIR KWT KGZ LAO LVA LBN LSO LBR '
          'LBY LIE LTU LUX MDG MWI MYS MDV MLI MLT MHL MRT MUS MEX FSM MDA MCO MNG MNE MAR MOZ MMR NAM NRU '
          'NPL NLD NZL NIC NER NGA PRK MKD NOR OMN PAK PLW PSE PAN PNG PRY PER PHL POL PRT QAT ROU RUS RWA '
          'KNA LCA VCT WSM SMR STP SAU SEN SRB SYC SLE SGP SVK SVN SLB SOM ZAF KOR SSD ESP LKA SDN SUR SWE '
          'CHE SYR TJK TZA THA TLS TGO TON TTO TUN TUR TKM TUV UGA UKR ARE GBR USA URY UZB VUT VAT VEN VNM '
          'YEM ZMB ZWE').split()

# ─────────────────────────── pangalan ───────────────────────────
# EN display (kung iba sa Wikidata) · "the" sa EN · TL na karaniwang gamit sa Pilipinas
EN_NAME = {
    'CHN': 'China', 'IRL': 'Ireland', 'NLD': 'the Netherlands', 'DNK': 'Denmark', 'FSM': 'Micronesia',
    'BHS': 'the Bahamas', 'GMB': 'the Gambia', 'CIV': "Côte d'Ivoire", 'CPV': 'Cabo Verde', 'PHL': 'the Philippines',
    'USA': 'the United States', 'GBR': 'the United Kingdom', 'MDV': 'the Maldives', 'MHL': 'the Marshall Islands',
    'SLB': 'the Solomon Islands', 'CZE': 'the Czech Republic', 'DOM': 'the Dominican Republic',
    'CAF': 'the Central African Republic', 'COD': 'the Democratic Republic of the Congo',
    'COG': 'the Republic of the Congo', 'ARE': 'the United Arab Emirates', 'COM': 'the Comoros',
    'SYC': 'Seychelles', 'TUR': 'Türkiye', 'STP': 'São Tomé and Príncipe', 'VAT': 'Vatican City',
}
ALIASES = {   # ibang tawag (EN) — para sa tanong/keywords
    'CHN': ['China', "People's Republic of China"], 'USA': ['USA', 'America', 'United States of America', 'US'],
    'GBR': ['UK', 'Britain', 'Great Britain', 'England'], 'NLD': ['Netherlands', 'Holland'],
    'CIV': ['Ivory Coast'], 'CPV': ['Cape Verde'], 'CZE': ['Czechia'], 'TLS': ['East Timor'],
    'SWZ': ['Swaziland'], 'MMR': ['Burma'], 'MKD': ['Macedonia'], 'TUR': ['Turkey'], 'KOR': ['Korea'],
    'PRK': ['DPRK'], 'COD': ['DR Congo', 'DRC', 'Congo-Kinshasa'], 'COG': ['Congo-Brazzaville'],
    'ARE': ['UAE', 'Emirates'], 'VAT': ['Vatican', 'Holy See'], 'PSE': ['State of Palestine'],
    'FSM': ['Federated States of Micronesia'], 'IRL': ['Republic of Ireland'], 'LAO': ['Lao PDR'],
    'BHS': ['Bahamas'], 'GMB': ['Gambia'], 'PHL': ['Philippines'], 'MDV': ['Maldives'],
    'BIH': ['Bosnia'], 'DOM': ['DR'], 'TTO': ['Trinidad'], 'STP': ['Sao Tome'], 'KNA': ['St Kitts'],
    'VCT': ['St Vincent'], 'LCA': ['St Lucia'], 'BRN': ['Brunei Darussalam'], 'RUS': ['Russian Federation'],
}
TL_NAME = {
    'CHN': 'Tsina', 'USA': 'Estados Unidos', 'GBR': 'United Kingdom', 'JPN': 'Hapon', 'ESP': 'Espanya',
    'FRA': 'Pransiya', 'DEU': 'Alemanya', 'ITA': 'Italya', 'RUS': 'Rusya', 'KOR': 'Timog Korea',
    'PRK': 'Hilagang Korea', 'EGY': 'Ehipto', 'GRC': 'Gresya', 'MEX': 'Mehiko', 'NLD': 'Netherlands',
    'CHE': 'Suwisa', 'SWE': 'Suwesya', 'NOR': 'Noruwega', 'POL': 'Polonya', 'TUR': 'Türkiye',
    'ARE': 'United Arab Emirates', 'HND': 'Honduras', 'LAO': 'Laos', 'LKA': 'Sri Lanka',
    'CIV': "Côte d'Ivoire", 'CAF': 'Central African Republic', 'CZE': 'Czech Republic', 'DNK': 'Denmark',
    'PHL': 'Pilipinas', 'IRL': 'Ireland', 'FSM': 'Micronesia', 'BHS': 'Bahamas', 'GMB': 'Gambia',
    'COD': 'Democratic Republic of the Congo', 'COG': 'Republic of the Congo', 'DOM': 'Dominican Republic',
    'GNQ': 'Equatorial Guinea', 'KNA': 'Saint Kitts at Nevis', 'VCT': 'Saint Vincent at ang Grenadines',
    'LCA': 'Saint Lucia', 'TLS': 'Timor-Leste', 'VAT': 'Vatican', 'MHL': 'Marshall Islands',
    'SLB': 'Solomon Islands', 'CPV': 'Cabo Verde', 'STP': 'São Tomé at Príncipe', 'ESW': 'Eswatini',
    'SWZ': 'Eswatini', 'TCD': 'Chad', 'NER': 'Niger', 'MAR': 'Morocco', 'BEL': 'Belgium', 'UKR': 'Ukraine',
    'MDV': 'Maldives', 'SAU': 'Saudi Arabia', 'IND': 'India', 'ISL': 'Iceland', 'PRT': 'Portugal',
    'BRA': 'Brazil', 'ARG': 'Argentina', 'AUS': 'Australia', 'CAN': 'Canada', 'KHM': 'Cambodia',
}
TL_ALIASES = {'USA': ['Amerika', 'Estados Unidos ng Amerika'], 'GBR': ['Inglatera', 'Britanya'],
              'CHN': ['China'], 'JPN': ['Japan'], 'ESP': ['Spain'], 'FRA': ['France', 'Pransya'],
              'DEU': ['Germany'], 'NLD': ['Olanda', 'Holland'], 'KOR': ['South Korea', 'Korea'],
              'RUS': ['Russia'], 'MEX': ['Mexico'], 'EGY': ['Egypt'], 'GRC': ['Greece'], 'ITA': ['Italy'],
              'CHE': ['Switzerland'], 'TUR': ['Turkey'], 'PHL': ['Philippines']}

# ─────────────────────────── kabisera (hand-checked) ───────────────────────────
CAPITAL = {   # ISO: (EN, TL) — kapag may espesyal na sitwasyon
    'BEN': ('The official capital of Benin is Porto-Novo, but the government mostly sits in Cotonou, the largest city.',
            'Ang opisyal na kabisera ng Benin ay Porto-Novo, pero nasa Cotonou, ang pinakamalaking lungsod, ang karamihan ng gobyerno.'),
    'BOL': ('Bolivia has two capitals: Sucre is the constitutional capital, and La Paz is the seat of government.',
            'Dalawa ang kabisera ng Bolivia: Sucre ang kabisera ayon sa konstitusyon, at La Paz ang upuan ng gobyerno.'),
    'MYS': ('The capital of Malaysia is Kuala Lumpur. Many government offices moved to Putrajaya, the administrative center.',
            'Ang kabisera ng Malaysia ay Kuala Lumpur. Lumipat sa Putrajaya, ang sentrong pang-administrasyon, ang maraming opisina ng gobyerno.'),
    'ZAF': ('South Africa has three capitals: Pretoria (executive), Cape Town (parliament) and Bloemfontein (judiciary).',
            'Tatlo ang kabisera ng South Africa: Pretoria (ehekutibo), Cape Town (parlamento) at Bloemfontein (hudikatura).'),
    'LKA': ('The official capital of Sri Lanka is Sri Jayawardenepura Kotte, where parliament sits. Colombo, next to it, is the largest city and business center.',
            'Ang opisyal na kabisera ng Sri Lanka ay Sri Jayawardenepura Kotte, kung nasaan ang parlamento. Ang katabi nitong Colombo ang pinakamalaking lungsod at sentro ng negosyo.'),
    'SWZ': ('Eswatini has two capitals: Mbabane (administrative) and Lobamba (royal and legislative).',
            'Dalawa ang kabisera ng Eswatini: Mbabane (pang-administrasyon) at Lobamba (maharlika at lehislatibo).'),
    'NLD': ('The capital of the Netherlands is Amsterdam, but the government and parliament sit in The Hague.',
            'Ang kabisera ng Netherlands ay Amsterdam, pero nasa The Hague ang gobyerno at parlamento.'),
    'CIV': ("The official capital of Côte d'Ivoire is Yamoussoukro. Abidjan is the largest city and economic center.",
            "Ang opisyal na kabisera ng Côte d'Ivoire ay Yamoussoukro. Ang Abidjan ang pinakamalaking lungsod at sentro ng ekonomiya."),
    'TZA': ('The official capital of Tanzania is Dodoma. Dar es Salaam is the largest city and main port.',
            'Ang opisyal na kabisera ng Tanzania ay Dodoma. Ang Dar es Salaam ang pinakamalaking lungsod at pangunahing daungan.'),
    'BDI': ('The political capital of Burundi is Gitega (since 2019). Bujumbura is the economic capital.',
            'Ang kabisera ng Burundi sa pulitika ay Gitega (mula 2019). Ang Bujumbura ang kabisera sa ekonomiya.'),
    'ISR': ('Israel names Jerusalem as its capital, and its government sits there. The status of Jerusalem is disputed, and many countries keep their embassies in Tel Aviv.',
            'Itinuturing ng Israel na kabisera nito ang Jerusalem, at doon nakaupo ang gobyerno. Pinagtatalunan ang katayuan ng Jerusalem, at maraming bansa ang may embahada sa Tel Aviv.'),
    'PSE': ('Palestine names East Jerusalem as its capital. In practice, the Palestinian Authority works from Ramallah in the West Bank.',
            'Itinuturing ng Palestine na kabisera nito ang East Jerusalem. Sa praktika, nasa Ramallah sa West Bank ang Palestinian Authority.'),
    'YEM': ('The constitutional capital of Yemen is Sanaa. During the civil war, the internationally recognized government has worked from Aden.',
            'Ang kabisera ng Yemen ayon sa konstitusyon ay Sanaa. Sa gitna ng digmaang sibil, nasa Aden ang gobyernong kinikilala ng ibang bansa.'),
    'GNQ': ('By a presidential decree in January 2026, Equatorial Guinea moved its capital from Malabo, on Bioko island, to Ciudad de la Paz, a planned city on the mainland that is still being built.',
            'Sa isang dekreto ng presidente noong Enero 2026, inilipat ng Equatorial Guinea ang kabisera nito mula Malabo, sa pulo ng Bioko, patungong Ciudad de la Paz, isang planadong lungsod sa mainland na itinatayo pa.'),
    'NRU': ('Nauru has no official capital. The government offices are in the Yaren District.',
            'Walang opisyal na kabisera ang Nauru. Nasa Yaren District ang mga opisina ng gobyerno.'),
    'VAT': ('Vatican City is a city-state, so the whole country is its own capital.',
            'Ang Vatican City ay isang city-state, kaya ang buong bansa mismo ang kabisera nito.'),
    'MCO': ('Monaco is a city-state; its capital is Monaco itself.', 'Ang Monaco ay isang city-state; ang Monaco mismo ang kabisera nito.'),
    'SGP': ('Singapore is a city-state; its capital is Singapore itself.', 'Ang Singapore ay isang city-state; ang Singapore mismo ang kabisera nito.'),
    'KIR': ('The capital of Kiribati is South Tarawa.', 'Ang kabisera ng Kiribati ay South Tarawa.'),
}
CAPITAL_KW = {'BEN': ['Porto-Novo', 'Cotonou'], 'BOL': ['Sucre', 'La Paz'], 'MYS': ['Kuala Lumpur', 'Putrajaya'],
              'ZAF': ['Pretoria', 'Cape Town', 'Bloemfontein'], 'LKA': ['Sri Jayawardenepura Kotte', 'Colombo'],
              'SWZ': ['Mbabane', 'Lobamba'], 'NLD': ['Amsterdam', 'The Hague'], 'CIV': ['Yamoussoukro', 'Abidjan'],
              'TZA': ['Dodoma', 'Dar es Salaam'], 'BDI': ['Gitega', 'Bujumbura'], 'ISR': ['Jerusalem'],
              'PSE': ['East Jerusalem', 'Ramallah'], 'YEM': ['Sanaa', 'Aden'], 'GNQ': ['Ciudad de la Paz', 'Malabo'],
              'NRU': ['Yaren'], 'DNK': ['Copenhagen']}
CAPITAL_FIX = {'DNK': 'Copenhagen', 'GRC': 'Athens'}   # kapag kulang ang raw

# ─────────────────────────── wika at pera (hand-checked, Dis 2026) ───────────────────────────
# LANG: ISO → (EN sentence part, TL sentence part) o lista ng wika (opisyal).  'main:' = walang opisyal ayon sa batas.
LANG = {
    'AFG': ['Pashto', 'Dari'], 'ALB': ['Albanian'], 'DZA': ['Arabic', 'Tamazight (Berber)'], 'AND': ['Catalan'],
    'AGO': ['Portuguese'], 'ATG': ['English'], 'ARG': 'main:Spanish', 'ARM': ['Armenian'], 'AUS': 'main:English',
    'AUT': ['German'], 'AZE': ['Azerbaijani'], 'BHS': ['English'], 'BHR': ['Arabic'], 'BGD': ['Bengali (Bangla)'],
    'BRB': ['English'], 'BLR': ['Belarusian', 'Russian'], 'BEL': ['Dutch', 'French', 'German'], 'BLZ': ['English'],
    'BEN': ['French'], 'BTN': ['Dzongkha'],
    'BOL': ('Spanish and 36 Indigenous languages, such as Quechua, Aymara and Guarani',
            'Espanyol at 36 katutubong wika, gaya ng Quechua, Aymara at Guarani'),
    'BIH': ['Bosnian', 'Croatian', 'Serbian'],
    'BWA': ('English (official) and Setswana (national language)', 'Ingles (opisyal) at Setswana (pambansang wika)'),
    'BRA': ['Portuguese'], 'BRN': ['Malay'], 'BGR': ['Bulgarian'],
    'BFA': ('Mooré, Dioula, Fulfulde and other national languages (official since 2023); French stays a working language',
            'Mooré, Dioula, Fulfulde at iba pang pambansang wika (opisyal mula 2023); nananatiling working language ang Pranses'),
    'BDI': ['Kirundi', 'French', 'English'], 'CPV': ['Portuguese'], 'KHM': ['Khmer'], 'CMR': ['French', 'English'],
    'CAN': ['English', 'French'], 'CAF': ['French', 'Sango'], 'TCD': ['French', 'Arabic'], 'CHL': 'main:Spanish',
    'CHN': ['Standard Chinese (Mandarin)'], 'COL': ['Spanish'], 'COM': ['Comorian', 'Arabic', 'French'],
    'COG': ['French'], 'COD': ['French'], 'CRI': ['Spanish'], 'CIV': ['French'], 'HRV': ['Croatian'],
    'CUB': ['Spanish'], 'CYP': ['Greek', 'Turkish'], 'CZE': ['Czech'], 'DNK': ['Danish'], 'DJI': ['French', 'Arabic'],
    'DMA': ['English'], 'DOM': ['Spanish'], 'ECU': ['Spanish'], 'EGY': ['Arabic'], 'SLV': ['Spanish'],
    'GNQ': ['Spanish', 'French', 'Portuguese'],
    'ERI': ('no official language; Tigrinya, Arabic and English are the main working languages',
            'walang opisyal na wika; Tigrinya, Arabe at Ingles ang pangunahing gamit sa gobyerno'),
    'EST': ['Estonian'], 'SWZ': ['Swazi (siSwati)', 'English'],
    'ETH': ('Amharic, Afaan Oromo, Somali, Tigrinya and Afar as federal working languages',
            'Amharic, Afaan Oromo, Somali, Tigrinya at Afar bilang mga working language ng pederal na gobyerno'),
    'FJI': ['English', 'Fijian', 'Fiji Hindi'], 'FIN': ['Finnish', 'Swedish'], 'FRA': ['French'], 'GAB': ['French'],
    'GMB': ['English'], 'GEO': ['Georgian'], 'DEU': ['German'], 'GHA': ['English'], 'GRC': ['Greek'],
    'GRD': ['English'], 'GTM': ['Spanish'], 'GIN': ['French'], 'GNB': ['Portuguese'], 'GUY': ['English'],
    'HTI': ['Haitian Creole', 'French'], 'HND': ['Spanish'], 'HUN': ['Hungarian'], 'ISL': ['Icelandic'],
    'IND': ('Hindi and English at the national level, plus 22 languages listed in the constitution',
            'Hindi at Ingles sa pambansang antas, at 22 wikang nakalista sa konstitusyon'),
    'IDN': ['Indonesian'], 'IRN': ['Persian (Farsi)'], 'IRQ': ['Arabic', 'Kurdish'], 'IRL': ['Irish', 'English'],
    'ISR': ('=Hebrew (Arabic has a special status)', '=Hebreo (may espesyal na katayuan ang Arabe)'),
    'ITA': ['Italian'], 'JAM': ['English'], 'JPN': 'main:Japanese', 'JOR': ['Arabic'], 'KAZ': ['Kazakh', 'Russian'],
    'KEN': ['Swahili', 'English'], 'KIR': ['English', 'Gilbertese'], 'KWT': ['Arabic'], 'KGZ': ['Kyrgyz', 'Russian'],
    'LAO': ['Lao'], 'LVA': ['Latvian'], 'LBN': ['Arabic'], 'LSO': ['Sesotho', 'English'], 'LBR': ['English'],
    'LBY': ['Arabic'], 'LIE': ['German'], 'LTU': ['Lithuanian'], 'LUX': ['Luxembourgish', 'French', 'German'],
    'MDG': ['Malagasy', 'French'], 'MWI': ['English'], 'MYS': ['Malay'], 'MDV': ['Dhivehi'],
    'MLI': ('13 national languages such as Bambara (official since 2023); French is a working language',
            '13 pambansang wika gaya ng Bambara (opisyal mula 2023); working language ang Pranses'),
    'MLT': ['Maltese', 'English'], 'MHL': ['Marshallese', 'English'], 'MRT': ['Arabic'],
    'MUS': ('no official language; English and French are used in government, and Mauritian Creole is the most spoken',
            'walang opisyal na wika; Ingles at Pranses ang gamit sa gobyerno, at Mauritian Creole ang pinakaginagamit'),
    'MEX': 'main:Spanish', 'FSM': ['English'], 'MDA': ['Romanian'], 'MCO': ['French'], 'MNG': ['Mongolian'],
    'MNE': ['Montenegrin'], 'MAR': ['Arabic', 'Tamazight (Berber)'], 'MOZ': ['Portuguese'], 'MMR': ['Burmese'],
    'NAM': ['English'], 'NRU': ['Nauruan', 'English'], 'NPL': ['Nepali'], 'NLD': ['Dutch'],
    'NZL': ['English', 'Māori', 'New Zealand Sign Language'], 'NIC': ['Spanish'],
    'NER': ('Hausa as the national language (since 2025), with French and English as working languages',
            'Hausa bilang pambansang wika (mula 2025), at Pranses at Ingles bilang working language'),
    'NGA': ['English'], 'PRK': ['Korean'], 'MKD': ['Macedonian', 'Albanian'], 'NOR': ['Norwegian', 'Sámi'],
    'OMN': ['Arabic'], 'PAK': ['Urdu', 'English'], 'PLW': ['Palauan', 'English'], 'PSE': ['Arabic'],
    'PAN': ['Spanish'], 'PNG': ['English', 'Tok Pisin', 'Hiri Motu', 'PNG Sign Language'],
    'PRY': ['Spanish', 'Guarani'], 'PER': ['Spanish', 'Quechua', 'Aymara'], 'PHL': ['Filipino', 'English'],
    'POL': ['Polish'], 'PRT': ['Portuguese'], 'QAT': ['Arabic'], 'ROU': ['Romanian'], 'RUS': ['Russian'],
    'RWA': ['Kinyarwanda', 'French', 'English', 'Swahili'], 'KNA': ['English'], 'LCA': ['English'],
    'VCT': ['English'], 'WSM': ['Samoan', 'English'], 'SMR': ['Italian'], 'STP': ['Portuguese'], 'SAU': ['Arabic'],
    'SEN': ['French'], 'SRB': ['Serbian'], 'SYC': ['Seychellois Creole', 'English', 'French'], 'SLE': ['English'],
    'SGP': ['English', 'Malay', 'Mandarin Chinese', 'Tamil'], 'SVK': ['Slovak'], 'SVN': ['Slovene'],
    'SLB': ['English'], 'SOM': ['Somali', 'Arabic'],
    'ZAF': ('12 official languages, including Zulu, Xhosa, Afrikaans, English and South African Sign Language',
            '12 opisyal na wika, kasama ang Zulu, Xhosa, Afrikaans, Ingles at South African Sign Language'),
    'KOR': ['Korean'], 'SSD': ['English'],
    'ESP': ('Spanish, with Catalan, Basque and Galician also official in their regions',
            'Espanyol, at opisyal din ang Catalan, Basque at Galician sa kani-kanilang rehiyon'),
    'LKA': ['Sinhala', 'Tamil'], 'SDN': ['Arabic', 'English'], 'SUR': ['Dutch'], 'SWE': ['Swedish'],
    'CHE': ['German', 'French', 'Italian', 'Romansh'], 'SYR': ['Arabic'], 'TJK': ['Tajik'],
    'TZA': ['Swahili', 'English'], 'THA': ['Thai'], 'TLS': ['Tetum', 'Portuguese'], 'TGO': ['French'],
    'TON': ['Tongan', 'English'], 'TTO': ['English'], 'TUN': ['Arabic'], 'TUR': ['Turkish'], 'TKM': ['Turkmen'],
    'TUV': ['Tuvaluan', 'English'], 'UGA': ['English', 'Swahili'], 'UKR': ['Ukrainian'], 'ARE': ['Arabic'],
    'GBR': 'main:English',
    'USA': ('=English (made official by an executive order in 2025)', '=Ingles (ginawang opisyal ng isang executive order noong 2025)'),
    'URY': 'main:Spanish', 'UZB': ['Uzbek'], 'VUT': ['Bislama', 'English', 'French'],
    'VAT': ('=Italian (Latin is used for official Church documents)', '=Italyano (Latin ang gamit sa mga opisyal na dokumento ng Simbahan)'),
    'VEN': ['Spanish'], 'VNM': ['Vietnamese'], 'YEM': ['Arabic'], 'ZMB': ['English'],
    'ZWE': ('16 official languages, including English, Shona and Ndebele',
            '16 opisyal na wika, kasama ang Ingles, Shona at Ndebele'),
}
LANG_TL = {'English': 'Ingles', 'Spanish': 'Espanyol', 'French': 'Pranses', 'Arabic': 'Arabe',
           'Portuguese': 'Portuges', 'German': 'Aleman', 'Russian': 'Ruso', 'Italian': 'Italyano',
           'Japanese': 'Hapones', 'Korean': 'Koreano', 'Dutch': 'Olandes', 'Greek': 'Griyego', 'Turkish': 'Turko',
           'Mandarin Chinese': 'Mandarin', 'Standard Chinese (Mandarin)': 'Mandarin (Standard Chinese)',
           'Malay': 'Malay', 'Indonesian': 'Indonesian (Bahasa Indonesia)', 'Persian (Farsi)': 'Persian (Farsi)'}
CUR = {
    'AFG': 'Afghan afghani', 'ALB': 'Albanian lek', 'DZA': 'Algerian dinar', 'AND': 'euro', 'AGO': 'Angolan kwanza',
    'ATG': 'Eastern Caribbean dollar', 'ARG': 'Argentine peso', 'ARM': 'Armenian dram', 'AUS': 'Australian dollar',
    'AUT': 'euro', 'AZE': 'Azerbaijani manat', 'BHS': 'Bahamian dollar', 'BHR': 'Bahraini dinar',
    'BGD': 'Bangladeshi taka', 'BRB': 'Barbadian dollar', 'BLR': 'Belarusian ruble', 'BEL': 'euro',
    'BLZ': 'Belize dollar', 'BEN': 'West African CFA franc', 'BTN': 'Bhutanese ngultrum', 'BOL': 'boliviano',
    'BIH': 'convertible mark', 'BWA': 'Botswana pula', 'BRA': 'Brazilian real', 'BRN': 'Brunei dollar',
    'BGR': 'euro', 'BFA': 'West African CFA franc', 'BDI': 'Burundian franc', 'CPV': 'Cape Verdean escudo',
    'KHM': 'Cambodian riel', 'CMR': 'Central African CFA franc', 'CAN': 'Canadian dollar',
    'CAF': 'Central African CFA franc', 'TCD': 'Central African CFA franc', 'CHL': 'Chilean peso',
    'CHN': 'renminbi (yuan)', 'COL': 'Colombian peso', 'COM': 'Comorian franc', 'COG': 'Central African CFA franc',
    'COD': 'Congolese franc', 'CRI': 'Costa Rican colón', 'CIV': 'West African CFA franc', 'HRV': 'euro',
    'CUB': 'Cuban peso', 'CYP': 'euro', 'CZE': 'Czech koruna', 'DNK': 'Danish krone', 'DJI': 'Djiboutian franc',
    'DMA': 'Eastern Caribbean dollar', 'DOM': 'Dominican peso', 'ECU': 'US dollar', 'EGY': 'Egyptian pound',
    'SLV': 'US dollar', 'GNQ': 'Central African CFA franc', 'ERI': 'Eritrean nakfa', 'EST': 'euro',
    'SWZ': 'Swazi lilangeni', 'ETH': 'Ethiopian birr', 'FJI': 'Fijian dollar', 'FIN': 'euro', 'FRA': 'euro',
    'GAB': 'Central African CFA franc', 'GMB': 'Gambian dalasi', 'GEO': 'Georgian lari', 'DEU': 'euro',
    'GHA': 'Ghanaian cedi', 'GRC': 'euro', 'GRD': 'Eastern Caribbean dollar', 'GTM': 'Guatemalan quetzal',
    'GIN': 'Guinean franc', 'GNB': 'West African CFA franc', 'GUY': 'Guyanese dollar', 'HTI': 'Haitian gourde',
    'HND': 'Honduran lempira', 'HUN': 'Hungarian forint', 'ISL': 'Icelandic króna', 'IND': 'Indian rupee',
    'IDN': 'Indonesian rupiah', 'IRN': 'Iranian rial', 'IRQ': 'Iraqi dinar', 'IRL': 'euro',
    'ISR': 'Israeli new shekel', 'ITA': 'euro', 'JAM': 'Jamaican dollar', 'JPN': 'Japanese yen',
    'JOR': 'Jordanian dinar', 'KAZ': 'Kazakhstani tenge', 'KEN': 'Kenyan shilling', 'KIR': 'Australian dollar',
    'KWT': 'Kuwaiti dinar', 'KGZ': 'Kyrgyzstani som', 'LAO': 'Lao kip', 'LVA': 'euro', 'LBN': 'Lebanese pound',
    'LSO': 'Lesotho loti', 'LBR': 'Liberian dollar', 'LBY': 'Libyan dinar', 'LIE': 'Swiss franc', 'LTU': 'euro',
    'LUX': 'euro', 'MDG': 'Malagasy ariary', 'MWI': 'Malawian kwacha', 'MYS': 'Malaysian ringgit',
    'MDV': 'Maldivian rufiyaa', 'MLI': 'West African CFA franc', 'MLT': 'euro', 'MHL': 'US dollar',
    'MRT': 'Mauritanian ouguiya', 'MUS': 'Mauritian rupee', 'MEX': 'Mexican peso', 'FSM': 'US dollar',
    'MDA': 'Moldovan leu', 'MCO': 'euro', 'MNG': 'Mongolian tögrög', 'MNE': 'euro', 'MAR': 'Moroccan dirham',
    'MOZ': 'Mozambican metical', 'MMR': 'Myanmar kyat', 'NAM': 'Namibian dollar', 'NRU': 'Australian dollar',
    'NPL': 'Nepalese rupee', 'NLD': 'euro', 'NZL': 'New Zealand dollar', 'NIC': 'Nicaraguan córdoba',
    'NER': 'West African CFA franc', 'NGA': 'Nigerian naira', 'PRK': 'North Korean won', 'MKD': 'Macedonian denar',
    'NOR': 'Norwegian krone', 'OMN': 'Omani rial', 'PAK': 'Pakistani rupee', 'PLW': 'US dollar',
    'PSE': 'Israeli new shekel (the Jordanian dinar is also used)', 'PAN': 'Panamanian balboa and the US dollar',
    'PNG': 'Papua New Guinean kina', 'PRY': 'Paraguayan guaraní', 'PER': 'Peruvian sol', 'PHL': 'Philippine peso',
    'POL': 'Polish złoty', 'PRT': 'euro', 'QAT': 'Qatari riyal', 'ROU': 'Romanian leu', 'RUS': 'Russian ruble',
    'RWA': 'Rwandan franc', 'KNA': 'Eastern Caribbean dollar', 'LCA': 'Eastern Caribbean dollar',
    'VCT': 'Eastern Caribbean dollar', 'WSM': 'Samoan tālā', 'SMR': 'euro', 'STP': 'São Tomé and Príncipe dobra',
    'SAU': 'Saudi riyal', 'SEN': 'West African CFA franc', 'SRB': 'Serbian dinar', 'SYC': 'Seychellois rupee',
    'SLE': 'Sierra Leonean leone', 'SGP': 'Singapore dollar', 'SVK': 'euro', 'SVN': 'euro',
    'SLB': 'Solomon Islands dollar', 'SOM': 'Somali shilling', 'ZAF': 'South African rand',
    'KOR': 'South Korean won', 'SSD': 'South Sudanese pound', 'ESP': 'euro', 'LKA': 'Sri Lankan rupee',
    'SDN': 'Sudanese pound', 'SUR': 'Surinamese dollar', 'SWE': 'Swedish krona', 'CHE': 'Swiss franc',
    'SYR': 'Syrian pound', 'TJK': 'Tajikistani somoni', 'TZA': 'Tanzanian shilling', 'THA': 'Thai baht',
    'TLS': 'US dollar', 'TGO': 'West African CFA franc', 'TON': 'Tongan paʻanga', 'TTO': 'Trinidad and Tobago dollar',
    'TUN': 'Tunisian dinar', 'TUR': 'Turkish lira', 'TKM': 'Turkmenistani manat', 'TUV': 'Australian dollar',
    'UGA': 'Ugandan shilling', 'UKR': 'Ukrainian hryvnia', 'ARE': 'UAE dirham', 'GBR': 'pound sterling',
    'USA': 'US dollar', 'URY': 'Uruguayan peso', 'UZB': 'Uzbekistani som', 'VUT': 'Vanuatu vatu', 'VAT': 'euro',
    'VEN': 'Venezuelan bolívar', 'VNM': 'Vietnamese đồng', 'YEM': 'Yemeni rial', 'ZMB': 'Zambian kwacha',
    'ZWE': 'Zimbabwe Gold (ZiG); the US dollar is also widely used',
}
CUR_TL = {'PSE': 'Israeli new shekel (ginagamit din ang Jordanian dinar)', 'PAN': 'Panamanian balboa at US dollar',
          'ZWE': 'Zimbabwe Gold (ZiG); malawak ding ginagamit ang US dollar', 'CHN': 'renminbi (yuan)'}
CUR_NOTE = {'BGR': ('Bulgaria switched from the lev to the euro on January 1, 2026.',
                    'Lumipat ang Bulgaria mula lev patungong euro noong Enero 1, 2026.'),
            'HRV': ('Croatia switched from the kuna to the euro in 2023.', 'Lumipat ang Croatia mula kuna patungong euro noong 2023.'),
            'ECU': ('Ecuador replaced its own sucre with the US dollar in 2000.', 'Pinalitan ng Ecuador ang sarili nitong sucre ng US dollar noong 2000.'),
            'SLV': ('El Salvador has used the US dollar since 2001.', 'Gumagamit ang El Salvador ng US dollar mula 2001.')}

# ─────────────────────────── pinakamataas na lugar (ayos sa Wikidata) ───────────────────────────
HIGHEST = {   # ISO: (pangalan, metro o None, EN note, TL note)
    'IND': ('Kangchenjunga', 8586, 'This is the highest peak in territory India administers. India also claims K2 (8,611 m), which is in Pakistan-administered Kashmir.',
            'Ito ang pinakamataas sa teritoryong hawak ng India. Inaangkin din ng India ang K2 (8,611 m), na nasa Kashmir na hawak ng Pakistan.'),
    'CHN': ('Mount Everest', 8849, 'It sits on the border with Nepal.', 'Nasa hangganan ito ng Nepal.'),
    'NPL': ('Mount Everest', 8849, "It sits on the border with China and is the world's highest mountain.", 'Nasa hangganan ito ng Tsina at ito ang pinakamataas na bundok sa mundo.'),
    'PAK': ('K2', 8611, 'It is the second-highest mountain in the world.', 'Ito ang ikalawang pinakamataas na bundok sa mundo.'),
    'JPN': ('Mount Fuji', 3776, None, None),
    'TZA': ('Mount Kilimanjaro (Kibo peak)', 5895, "It is Africa's highest mountain.", 'Ito ang pinakamataas na bundok sa Aprika.'),
    'FRA': ('Mont Blanc', 4806, 'It sits on the border with Italy.', 'Nasa hangganan ito ng Italya.'),
    'ITA': ('Mont Blanc', 4806, 'It sits on the border with France.', 'Nasa hangganan ito ng Pransiya.'),
    'DNK': ('Møllehøj', 171, "Greenland, part of the Kingdom of Denmark, has much higher peaks (Gunnbjørn Fjeld, about 3,694 m).",
            'Mas matataas ang bundok sa Greenland, bahagi ng Kaharian ng Denmark (Gunnbjørn Fjeld, mga 3,694 m).'),
    'NLD': ('Vaalserberg', 322, 'In the Caribbean Netherlands, Mount Scenery on Saba is higher (about 887 m).',
            'Sa Caribbean Netherlands, mas mataas ang Mount Scenery sa Saba (mga 887 m).'),
    'MDV': ('a point on Vilingili island, Addu Atoll', 2, 'The Maldives is the lowest-lying country in the world.', 'Ang Maldives ang pinakamababang bansa sa mundo.'),
    'MHL': ('a point on Likiep Atoll', 10, None, None),
    'GMB': ('an unnamed point in the east', 53, None, None),
    'BHR': ('Jabal ad Dukhan (Mountain of Smoke)', 134, None, None),
    'SAU': ('Jabal Sawda', 3000, None, None),
    'KIR': ('a point on Banaba Island', 81, None, None),
    'TUV': ('a point on Niulakita', 5, None, None),
    'VAT': ('Vatican Hill', 75, None, None),
    'MCO': ('a point on Chemin des Révoires', 162, None, None),
    'PHL': None,          # may hand-written na (ge5.mount_apo)
    'AUS': ('Mawson Peak', 2745, "It is on Heard Island, an Australian external territory. On the mainland, the highest is Mount Kosciuszko (about 2,228 m).",
            'Nasa Heard Island ito, isang external territory ng Australia. Sa mainland, ang pinakamataas ay Mount Kosciuszko (mga 2,228 m).'),
    'KWT': ('an unnamed point in the west', 306, None, None),
}

# ─────────────────────────── mamamayan ───────────────────────────
DEMONYM = {   # ISO: (EN, TL o None)
    'PHL': ('Filipino', 'Pilipino'), 'USA': ('American', 'Amerikano'), 'JPN': ('Japanese', 'Hapones'),
    'CHN': ('Chinese', 'Tsino'), 'KOR': ('South Korean', 'Koreano'), 'PRK': ('North Korean', None),
    'ESP': ('Spanish (Spaniard)', 'Espanyol'), 'FRA': ('French', 'Pranses'), 'DEU': ('German', 'Aleman'),
    'ITA': ('Italian', 'Italyano'), 'GBR': ('British', 'British (Briton)'), 'RUS': ('Russian', 'Ruso'),
    'AUS': ('Australian', 'Australyano'), 'CAN': ('Canadian', 'Kanadyano'), 'MEX': ('Mexican', 'Mehikano'),
    'NLD': ('Dutch', 'Olandes'), 'DNK': ('Danish (Dane)', None), 'GRC': ('Greek', 'Griyego'),
    'TUR': ('Turkish', 'Turko'), 'ARE': ('Emirati', None), 'NZL': ('New Zealander (Kiwi)', None),
    'ATG': ('Antiguan and Barbudan', None), 'BWA': ('Motswana (plural: Batswana)', None),
    'LSO': ('Mosotho (plural: Basotho)', None), 'SLB': ('Solomon Islander', None),
    'KNA': ('Kittitian and Nevisian', None), 'BIH': ('Bosnian and Herzegovinian', None),
    'SWZ': ('Swazi (Liswati)', None), 'JAM': ('Jamaican', None), 'FIN': ('Finnish (Finn)', None),
    'ISL': ('Icelandic (Icelander)', None), 'KIR': ('I-Kiribati', None), 'GNB': ('Bissau-Guinean', None),
    'CPV': ('Cape Verdean', None), 'SYC': ('Seychellois', None), 'BRN': ('Bruneian', None),
    'GMB': ('Gambian', None), 'MCO': ('Monégasque', None), 'LIE': ('Liechtensteiner', None),
    'SMR': ('Sammarinese', None), 'PSE': ('Palestinian', None), 'MDA': ('Moldovan', None),
    'AZE': ('Azerbaijani', None), 'KAZ': ('Kazakhstani', None), 'KGZ': ('Kyrgyzstani', None),
    'UZB': ('Uzbek', None), 'TJK': ('Tajik', None), 'TKM': ('Turkmen', None), 'MNG': ('Mongolian', None),
    'MMR': ('Burmese', None), 'LAO': ('Lao (Laotian)', None), 'SOM': ('Somali', None),
    'BLR': ('Belarusian', None), 'IRL': ('Irish', None), 'NOR': ('Norwegian', None), 'SWE': ('Swedish (Swede)', None),
    'POL': ('Polish (Pole)', None), 'CZE': ('Czech', None), 'SVK': ('Slovak', None), 'SVN': ('Slovene (Slovenian)', None),
    'CHE': ('Swiss', None), 'BEL': ('Belgian', None), 'LUX': ('Luxembourger', None), 'BRA': ('Brazilian', None),
    'ARG': ('Argentine (Argentinian)', None), 'MLT': ('Maltese', None), 'CYP': ('Cypriot', None),
    'PRT': ('Portuguese', 'Portuges'), 'IND': ('Indian', None), 'IDN': ('Indonesian', None), 'VAT': None,
    'ZAF': ('South African', None), 'SSD': ('South Sudanese', None), 'CIV': ('Ivorian', None),
    'FSM': ('Micronesian', None), 'MHL': ('Marshallese', None), 'TLS': ('Timorese', None),
    'COD': ('Congolese', None), 'COG': ('Congolese', None), 'CAF': ('Central African', None),
    'DOM': ('Dominican', None), 'DMA': ('Dominican', None), 'RWA': ('Rwandan', None), 'NER': ('Nigerien', None),
    'NGA': ('Nigerian', None), 'VCT': ('Vincentian', None), 'LCA': ('Saint Lucian', None),
    'STP': ('São Toméan', None), 'UKR': ('Ukrainian', None), 'GEO': ('Georgian', None),
}

UN_NOTE = {
    'CHN': ('Since 1971, the People\'s Republic of China holds China\'s seat; before that, the Republic of China held it.',
            'Mula 1971, hawak ng People\'s Republic of China ang upuan ng China; dati, ang Republic of China ang may hawak nito.'),
    'RUS': ('Russia took over the Soviet Union\'s seat in December 1991; the USSR was a founding member.',
            'Minana ng Russia ang upuan ng Soviet Union noong Disyembre 1991; isa sa mga nagtatag ang USSR.'),
    'MYS': ('It joined as the Federation of Malaya; the name became Malaysia in 1963.', 'Sumali ito bilang Federation of Malaya; naging Malaysia ang pangalan noong 1963.'),
    'TZA': ('It joined as Tanganyika; after the union with Zanzibar in 1964, it became Tanzania.', 'Sumali ito bilang Tanganyika; matapos makiisa ang Zanzibar noong 1964, naging Tanzania ito.'),
    'YEM': ('North Yemen joined in 1947; after unification with South Yemen in 1990, the united Yemen kept the seat.',
            'Sumali ang North Yemen noong 1947; matapos makiisa sa South Yemen noong 1990, ang pinag-isang Yemen ang may upuan.'),
    'DEU': ('Both West and East Germany joined in 1973; after reunification in 1990, Germany kept one seat.',
            'Sabay sumali ang West at East Germany noong 1973; matapos ang muling pag-iisa noong 1990, iisang upuan na lang ang Germany.'),
    'IDN': ('Indonesia left the UN in 1965 and returned in 1966.', 'Umalis ang Indonesia sa UN noong 1965 at bumalik noong 1966.'),
    'BLR': ('It joined as the Byelorussian SSR, part of the Soviet Union.', 'Sumali ito bilang Byelorussian SSR, bahagi ng Soviet Union.'),
    'UKR': ('It joined as the Ukrainian SSR, part of the Soviet Union.', 'Sumali ito bilang Ukrainian SSR, bahagi ng Soviet Union.'),
    'SRB': ('Serbia joined in 2000 as the Federal Republic of Yugoslavia.', 'Sumali ang Serbia noong 2000 bilang Federal Republic of Yugoslavia.'),
    'EGY': ('From 1958 to 1971, Egypt and Syria shared one seat as the United Arab Republic.', 'Mula 1958 hanggang 1971, iisa ang upuan ng Egypt at Syria bilang United Arab Republic.'),
}
SUBREGION = {  # Natural Earth / UN subregion → (EN, TL)
    'South-Eastern Asia': ('Southeast Asia', 'Timog-silangang Asya'), 'Eastern Asia': ('East Asia', 'Silangang Asya'),
    'Southern Asia': ('South Asia', 'Timog Asya'), 'Central Asia': ('Central Asia', 'Gitnang Asya'),
    'Western Asia': ('Western Asia (the Middle East)', 'Kanlurang Asya (Gitnang Silangan)'),
    'Northern Africa': ('North Africa', 'Hilagang Aprika'), 'Western Africa': ('West Africa', 'Kanlurang Aprika'),
    'Eastern Africa': ('East Africa', 'Silangang Aprika'), 'Middle Africa': ('Central Africa', 'Gitnang Aprika'),
    'Southern Africa': ('Southern Africa', 'katimugang Aprika'), 'Northern Europe': ('Northern Europe', 'Hilagang Europa'),
    'Western Europe': ('Western Europe', 'Kanlurang Europa'), 'Southern Europe': ('Southern Europe', 'Timog Europa'),
    'Eastern Europe': ('Eastern Europe', 'Silangang Europa'), 'Northern America': ('North America', 'Hilagang Amerika'),
    'Central America': ('Central America', 'Gitnang Amerika'), 'Caribbean': ('the Caribbean', 'Caribbean'),
    'South America': ('South America', 'Timog Amerika'), 'Australia and New Zealand': ('Oceania', 'Oceania'),
    'Melanesia': ('Melanesia, in the Pacific', 'Melanesia, sa Pasipiko'),
    'Micronesia': ('Micronesia, in the Pacific', 'Micronesia, sa Pasipiko'),
    'Polynesia': ('Polynesia, in the Pacific', 'Polynesia, sa Pasipiko'),
}
SUBREGION_FIX = {'TUR': 'Western Asia', 'RUS': 'Eastern Europe', 'CYP': 'Western Asia', 'MDV': 'Southern Asia',
                 'SYC': 'Eastern Africa', 'MUS': 'Eastern Africa', 'COM': 'Eastern Africa', 'CPV': 'Western Africa',
                 'STP': 'Middle Africa', 'PSE': 'Western Asia', 'MLT': 'Southern Europe'}
TRANSCONT = {
    'RUS': ('Russia spans Eastern Europe and North Asia; it is the largest country in the world.',
            'Sakop ng Russia ang Silangang Europa at Hilagang Asya; ito ang pinakamalaking bansa sa mundo.'),
    'TUR': ('Most of Türkiye is in Western Asia (Anatolia), and a small part is in Southeast Europe.',
            'Nasa Kanlurang Asya (Anatolia) ang karamihan ng Türkiye, at maliit na bahagi ang nasa Timog-silangang Europa.'),
    'KAZ': ('Kazakhstan is mostly in Central Asia, with a small part west of the Ural River in Europe.',
            'Nasa Gitnang Asya ang karamihan ng Kazakhstan, at may maliit na bahagi sa Europa.'),
    'EGY': ('Egypt is in North Africa, but its Sinai Peninsula is in Asia.', 'Nasa Hilagang Aprika ang Egypt, pero nasa Asya ang Sinai Peninsula nito.'),
    'IDN': ('It is the largest archipelago country in the world.', 'Ito ang pinakamalaking kapuluang bansa sa mundo.'),
}
# Natural Earth "admin-0" → ISO natin (o espesyal na tawag)
NE_TO_ISO = {'PSX': 'PSE', 'SDS': 'SSD', 'SOL': 'SOM', 'CYN': 'CYP', 'KAB': 'KAZ'}
NE_SPECIAL = {'SAH': ('Western Sahara (a disputed territory)', 'Western Sahara (pinagtatalunang teritoryo)'),
              'KOS': ('Kosovo (its independence is disputed)', 'Kosovo (pinagtatalunan ang kalayaan nito)'),
              'GIB': ('the United Kingdom (at Gibraltar)', 'United Kingdom (sa Gibraltar)')}
NE_SKIP = {'KAS', 'ESB', 'WSB', 'CNM', 'USG', 'BRI', 'SPI', 'BRT', 'ALD', 'HKG', 'MAC', 'SCR', 'PGA'}
FRA_OVERSEAS = {'BRA', 'SUR'}   # sa pamamagitan ng French Guiana

# ─────────────────────────── helpers ───────────────────────────
def slug(s: str) -> str:
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9]+', '_', s).strip('_')


def join_en(xs):
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' and ' + xs[-1]


def join_tl(xs):
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' at ' + xs[-1]


def qnorm(q):
    q = re.sub(r'[^\w\s]', ' ', q.lower())
    return re.sub(r'\s+', ' ', q).strip()


def dedup(xs):
    seen, out = set(), []
    for x in xs:
        if x and x.lower() not in seen:
            seen.add(x.lower())
            out.append(x)
    return out


def cap1(s):
    return s[:1].upper() + s[1:]


def approx(n: float) -> tuple[str, str]:
    """Bilugang numero, EN at TL."""
    if n >= 1e9:
        v = f'{n / 1e9:.2f}'.rstrip('0').rstrip('.')
        return f'{v} billion', f'{v} bilyon'
    if n >= 1e6:
        v = f'{n / 1e6:.1f}'.rstrip('0').rstrip('.') if n < 1e8 else f'{n / 1e6:.0f}'
        return f'{v} million', f'{v} milyon'
    if n >= 1e4:
        v = f'{round(n, -3):,.0f}'
        return v, v
    v = f'{round(n, -1) if n >= 1000 else round(n):,.0f}'
    return v, v


def area_txt(km2: float) -> str:
    if km2 < 10:
        return f'{km2:.1f}'.rstrip('0').rstrip('.')
    if km2 < 1000:
        return f'{round(km2):,}'
    sig = 3 if km2 < 1e6 else 3
    r = round(km2, -(len(str(int(km2))) - sig))
    return f'{int(r):,}'


TAKEN: set[str] = set()
GENERATED = {'ge1_countries'}


def load_taken():
    for f in (ROOT / 'assets_src' / 'knowledge').glob('*/*.json'):
        if f.parent.name == 'raw' or f.stem in GENERATED:
            continue
        for e in json.loads(f.read_text(encoding='utf-8')).get('entries', []):
            for q in e.get('q', {}).get('en', []) + e.get('q', {}).get('tl', []):
                TAKEN.add(qnorm(q))


SKIPPED: list[str] = []
SEEN_Q: set[str] = set()


def entry(eid, topic, typ, q_en, q_tl, a_en, a_tl, keywords, src, as_of=None, more=None):
    q_en = [q for q in dedup(q_en) if qnorm(q) not in TAKEN and qnorm(q) not in SEEN_Q][:5]
    q_tl = [q for q in dedup(q_tl) if qnorm(q) not in TAKEN and qnorm(q) not in SEEN_Q][:4]
    if not q_en or not q_tl or len(q_en) + len(q_tl) < 3:
        SKIPPED.append(eid)
        return None
    for q in q_en + q_tl:
        SEEN_Q.add(qnorm(q))
    for lang, a in (('en', a_en), ('tl', a_tl)):
        if len(a) > 300:
            sys.exit(f'{eid}: sagot ({lang}) {len(a)} > 300: {a}')
    e = {'id': eid, 'topic': topic, 'type': typ, 'q': {'en': q_en, 'tl': q_tl}, 'a': {'en': a_en, 'tl': a_tl}}
    if more:
        e['more'] = more
    e['keywords'] = dedup(keywords)
    e['src'] = src
    if not as_of:   # bagong fact (2020+) → may as_of din
        yrs = [int(y) for y in re.findall(r'\b(20[2-9]\d)\b', a_en + ' ' + (more or {}).get('en', ''))]
        if yrs:
            as_of = str(max(yrs))
    if as_of:
        e['as_of'] = as_of
    return e


# ─────────────────────────── load ───────────────────────────
def load():
    wd = json.loads(sorted(RAW.glob('wikidata_2026-12-20.json'))[-1].read_text(encoding='utf-8'))
    extra = json.loads(sorted(RAW.glob('world_extra_*.json'))[-1].read_text(encoding='utf-8'))
    by_iso = {}
    for c in wd['countries']:
        iso = (c.get('iso3') or {}).get('value')
        if c['label'].get('en') == 'Kingdom of Denmark':
            iso = 'DNK'
        if iso in STATES:
            by_iso[iso] = c
    missing = [i for i in STATES if i not in by_iso]
    if missing:
        sys.exit(f'walang raw para sa: {missing}')
    return by_iso, extra


def names(iso, c):
    en = EN_NAME.get(iso) or c['label']['en']
    bare = en[4:] if en.startswith('the ') else en
    tl = TL_NAME.get(iso)
    if not tl:
        t = c['label'].get('tl') or bare
        tl = t if ((len(t.split()) <= 2 or ' at ' in t) and len(t.split()) <= 5
                   and not t.startswith(('Republika', 'Mga ', 'Kaharian'))) else bare
    return en, bare, tl


# ─────────────────────────── GE1 ───────────────────────────
def country_entries(by_iso, extra):
    ne_adj, ne_names = extra['ne_land_borders'], extra['ne_names']
    sub, wbpop, un = extra['ne_subregion'], extra['wb_population_2025'], extra['un_admission']
    disp = {}
    for iso in STATES:
        en, bare, tl = names(iso, by_iso[iso])
        disp[iso] = (en, bare, tl)
    out = []
    for iso in STATES:
        c = by_iso[iso]
        en, bare, tl = disp[iso]
        En = cap1(en)
        s = slug(bare)
        aka = ALIASES.get(iso, [])
        qn = dedup([en if en.startswith('the ') else bare] + [a for a in aka if len(a) > 3][:1])   # sa tanong (EN)
        qtl = dedup([tl, bare] + TL_ALIASES.get(iso, [])[:1])     # sa tanong (TL)
        kw_base = dedup([bare] + aka + ([tl] if tl != bare else []))
        # 1) kabisera — laktaw kung may hand-written na (ge7.capital_*)
        has_cap = any(qnorm(f'What is the capital of {n}?') in TAKEN for n in [bare] + aka)
        if has_cap:
            SKIPPED.append(f'ge1.{s}.capital')
        elif iso in CAPITAL:
            a_en, a_tl = CAPITAL[iso]
            ckw = CAPITAL_KW.get(iso, [])
        else:
            caps = [x['en'] for x in (c.get('capital') or [])] or [CAPITAL_FIX[iso]]
            if len(caps) != 1 and iso not in CAPITAL_FIX:
                sys.exit(f'{iso}: {len(caps)} kabisera sa raw, kailangan ng CAPITAL entry: {caps}')
            cap = CAPITAL_FIX.get(iso, caps[0])
            cap = cap.rstrip('.') if not cap.endswith('D.C.') else cap
            a_en = f'The capital of {en} is {cap}' + ('' if cap.endswith('.') else '.')
            a_tl = f'Ang kabisera ng {tl} ay {cap}' + ('' if cap.endswith('.') else '.')
            ckw = [cap]
        e = None if has_cap else entry(f'ge1.{s}.capital', f'{s}_capital', 'what',
                  [f'What is the capital of {n}?' for n in qn] + [f'{bare} capital city', f'Capital of {bare}'],
                  [f'Ano ang kabisera ng {n}?' for n in qtl] + [f'Anong capital ng {bare}?'],
                  a_en, a_tl, ckw + kw_base + ['capital', 'kabisera'], ['wikidata'])
        out.append(e)
        # 2) nasaan + kapitbahay
        ne_code = iso if iso in ne_adj else {'PSE': 'PSX', 'SSD': 'SDS'}.get(iso, iso)
        nb_en, nb_tl, overseas = [], [], []
        for n in ne_adj.get(ne_code, []):
            n2 = NE_TO_ISO.get(n, n)
            if n in NE_SKIP or n2 == iso:
                continue
            if n in NE_SPECIAL:
                nb_en.append(NE_SPECIAL[n][0]); nb_tl.append(NE_SPECIAL[n][1]); continue
            if n2 not in disp:
                continue
            if iso == 'FRA' and n2 in FRA_OVERSEAS:
                overseas.append(n2); continue
            nb_en.append(disp[n2][1] if not disp[n2][0].startswith('the ') else disp[n2][0])
            nb_tl.append(disp[n2][2])
        if iso == 'FRA':
            nb_en.append('Brazil and Suriname (through French Guiana)'); nb_tl.append('Brazil at Suriname (sa French Guiana)')
        nb_en, nb_tl = dedup(nb_en), dedup(nb_tl)
        sr = SUBREGION_FIX.get(iso) or sub.get(ne_code)
        r_en, r_tl = SUBREGION[sr]
        if nb_en:
            b_en = f' It shares land borders with {join_en(nb_en)}.'
            b_tl = f' Kahangganan nito sa lupa ang {join_tl(nb_tl)}.'
        else:
            b_en, b_tl = ' It has no land borders with other countries.', ' Wala itong kahangganang bansa sa lupa.'
        a_en, a_tl = f'{En} is a country in {r_en}.{b_en}', f'Ang {tl} ay bansa sa {r_tl}.{b_tl}'
        more = None
        if len(a_en) > 300 or len(a_tl) > 300:
            a_en, a_tl = f'{En} is a country in {r_en}.', f'Ang {tl} ay bansa sa {r_tl}.'
            more = {'en': b_en.strip(), 'tl': b_tl.strip()}
        if iso in TRANSCONT:
            t_en, t_tl = TRANSCONT[iso]
            if more:
                more = {'en': t_en + ' ' + more['en'], 'tl': t_tl + ' ' + more['tl']}
            else:
                more = {'en': t_en, 'tl': t_tl}
        out.append(entry(f'ge1.{s}.where', s, 'where',
                         [f'Where is {n}?' for n in qn] + [f'What countries border {bare}?', f'What continent is {bare} in?'],
                         [f'Saan ang {n}?' for n in qtl] + [f'Anong mga bansa ang katabi ng {tl}?'],
                         a_en, a_tl, kw_base + [r_en.split(',')[0], 'border', 'katabi'] + nb_en[:6], ['natural_earth'], more=more))
        # 3) populasyon (World Bank 2025)
        pop = wbpop.get(iso)
        if iso == 'VAT':
            a_en = 'Vatican City is the smallest country in the world, and fewer than 1,000 people live there.'
            a_tl = 'Ang Vatican City ang pinakamaliit na bansa sa mundo, at wala pang 1,000 tao ang nakatira roon.'
            src, as_of = ['wikidata'], '2024'
        else:
            pe, pt = approx(pop)
            a_en = f'In {POP_YEAR}, {en} had about {pe} people, according to World Bank estimates.'
            a_tl = f'Noong {POP_YEAR}, may mga {pt} na tao sa {tl}, ayon sa tantiya ng World Bank.'
            if iso == 'PHL':
                a_en += ' The 2024 census (PSA) counted 112,729,484.'
                a_tl += ' Sa census noong 2024 (PSA), 112,729,484 ang nabilang.'
            src, as_of = ['world_bank'] + (['psa'] if iso == 'PHL' else []), POP_YEAR
        out.append(entry(f'ge1.{s}_population.what', f'{s}_population', 'what',
                         [f'What is the population of {n}?' for n in qn] + [f'How many people live in {bare}?'],
                         [f'Ilan ang tao sa {n}?' for n in qtl] + [f'Ano ang populasyon ng {tl}?'],
                         a_en, a_tl, kw_base + ['population', 'populasyon'], src, as_of=as_of))
        # 4) laki
        area = {'DNK': 42900.0, 'NLD': 41900.0}.get(iso, c.get('area_km2'))
        if iso == 'FRA':
            area = 551500.0
        if area:
            at = area_txt(area)
            extra_en = {'DNK': ' (not counting Greenland and the Faroe Islands)', 'NLD': ' (the European part)',
                        'FRA': ' in Europe; with its overseas regions, about 644,000'}.get(iso, '')
            extra_tl = {'DNK': ' (hindi kasama ang Greenland at Faroe Islands)', 'NLD': ' (ang bahagi sa Europa)',
                        'FRA': ' sa Europa; kasama ang mga overseas region, mga 644,000'}.get(iso, '')
            a_en = f'{En} covers about {at} square kilometers{extra_en}.'
            a_tl = f'Mga {at} kilometro kuwadrado ang laki ng {tl}{extra_tl}.'
            out.append(entry(f'ge1.{s}_area.what', f'{s}_area', 'what',
                             [f'How big is {n}?' for n in qn] + [f'What is the land area of {bare}?'],
                             [f'Gaano kalaki ang {n}?' for n in qtl] + [f'Ano ang sukat ng {tl}?'],
                             a_en, a_tl, kw_base + ['area', 'square kilometers', 'laki'], ['wikidata']))
        # 5) wika
        L = LANG[iso]
        if isinstance(L, tuple):
            l_en, l_tl = L
            if l_en.startswith('='):
                a_en = f'The official language of {en} is {l_en[1:]}.'
                a_tl = f'Ang opisyal na wika ng {tl} ay {l_tl[1:]}.'
            else:
                a_en, a_tl = f'Languages of {en}: {l_en}.', f'Mga wika ng {tl}: {l_tl}.'
            if l_en.startswith('no official'):
                a_en, a_tl = f'{En} has {l_en}.', f'Sa {tl}, {l_tl}.'
            lkw = []
        elif isinstance(L, str):          # main:
            lang = L[5:]
            a_en = f'{En} has no official language by law, but {lang} is the main language.'
            a_tl = f'Walang opisyal na wika ang {tl} ayon sa batas, pero {LANG_TL.get(lang, lang)} ang pangunahing wika.'
            lkw = [lang]
        else:
            l_tl = [LANG_TL.get(x, x) for x in L]
            if len(L) == 1:
                a_en = f'The official language of {en} is {L[0]}.'
                a_tl = f'Ang opisyal na wika ng {tl} ay {l_tl[0]}.'
            else:
                a_en = f'The official languages of {en} are {join_en(L)}.'
                a_tl = f'Ang mga opisyal na wika ng {tl} ay {join_tl(l_tl)}.'
            lkw = L
        out.append(entry(f'ge1.{s}_language.what', f'{s}_language', 'what',
                         [f'What language is spoken in {n}?' for n in qn] + [f'What is the official language of {bare}?'],
                         [f'Anong wika ang gamit sa {n}?' for n in qtl] + [f'Ano ang salita sa {tl}?'],
                         a_en, a_tl, kw_base + ['language', 'wika'] + lkw, ['wikidata']))
        # 6) pera
        cur = CUR[iso]
        cur_tl = CUR_TL.get(iso, cur)
        a_en, a_tl = f'The currency of {en} is the {cur}.', f'Ang pera ng {tl} ay {cur_tl}.'
        if cur.startswith(('US dollar', 'euro')) or cur == 'euro':
            a_en = f'{En} uses the {cur}.'
            a_tl = f'Gumagamit ang {tl} ng {cur_tl}.'
        more = {'en': CUR_NOTE[iso][0], 'tl': CUR_NOTE[iso][1]} if iso in CUR_NOTE else None
        if iso == 'BGR':
            a_en += ' It switched from the lev on January 1, 2026.'
            a_tl += ' Lumipat ito mula lev noong Enero 1, 2026.'
            more = None
        out.append(entry(f'ge1.{s}_currency.what', f'{s}_currency', 'what',
                         [f'What is the currency of {n}?' for n in qn] + [f'What money is used in {bare}?'],
                         [f'Ano ang pera sa {n}?' for n in qtl] + [f'Anong currency ng {tl}?'],
                         a_en, a_tl, kw_base + ['currency', 'pera', cur.split(' (')[0].split(';')[0]], ['wikidata'],
                         as_of='2026' if iso == 'BGR' else None, more=more))
        # 7) pinakamataas na lugar
        if iso in HIGHEST and HIGHEST[iso] is None:
            pass
        else:
            if iso in HIGHEST:
                hn, hm, n_en, n_tl = HIGHEST[iso]
            else:
                hp = c.get('highest_point') or {}
                hn, hm, n_en, n_tl = hp.get('en'), hp.get('elevation_m'), None, None
            if hn and hm:
                hm_txt = f'{hm:,}'
                a_en = f'The highest point in {en} is {hn}, about {hm_txt} meters above sea level.'
                a_tl = f'Ang pinakamataas na lugar sa {tl} ay {hn}, mga {hm_txt} metro mula sa dagat.'
                if n_en and len(a_en) + len(n_en) < 299 and len(a_tl) + len(n_tl) < 299:
                    a_en, a_tl, more = a_en + ' ' + n_en, a_tl + ' ' + n_tl, None
                else:
                    more = {'en': n_en, 'tl': n_tl} if n_en else None
                out.append(entry(f'ge1.{s}_highest.what', f'{s}_highest', 'what',
                                 [f'What is the highest mountain in {n}?' for n in qn] + [f'Highest point of {bare}'],
                                 [f'Ano ang pinakamataas na bundok sa {n}?' for n in qtl] + [f'Pinakamataas na lugar sa {tl}'],
                                 a_en, a_tl, kw_base + [hn, 'highest', 'mountain', 'bundok'], ['wikidata'], more=more))
        # 8) UN
        if iso in ('VAT', 'PSE'):
            obs = 'the Holy See' if iso == 'VAT' else 'the State of Palestine'
            a_en = (f'{En} is not a UN member state. It takes part as a non-member observer state ({obs}), '
                    f'one of only two in the UN.')
            a_tl = (f'Hindi miyembro ng UN ang {tl}. Kalahok ito bilang non-member observer state ({obs}), '
                    f'isa sa dalawa lamang sa UN.')
            more = None
        else:
            dt_ = un[iso]
            y, m, d = dt_.split('-')
            mon_en = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September',
                      'October', 'November', 'December'][int(m) - 1]
            mon_tl = ['Enero', 'Pebrero', 'Marso', 'Abril', 'Mayo', 'Hunyo', 'Hulyo', 'Agosto', 'Setyembre',
                      'Oktubre', 'Nobyembre', 'Disyembre'][int(m) - 1]
            founding = dt_ <= '1945-12-31'
            a_en = f'{En} joined the United Nations on {mon_en} {int(d)}, {y}.' + (' It is one of the 51 founding members.' if founding else '')
            a_tl = f'Sumali ang {tl} sa United Nations noong {mon_tl} {int(d)}, {y}.' + (' Isa ito sa 51 nagtatag na miyembro.' if founding else '')
            more = {'en': UN_NOTE[iso][0], 'tl': UN_NOTE[iso][1]} if iso in UN_NOTE else None
        out.append(entry(f'ge1.{s}_un.when', f'{s}_un', 'when',
                         [f'When did {n} join the United Nations?' for n in qn] + [f'Is {bare} a UN member?'],
                         [f'Kailan sumali ang {n} sa UN?' for n in qtl] + [f'Miyembro ba ng UN ang {tl}?'],
                         a_en, a_tl, kw_base + ['United Nations', 'UN'], ['un_members'], more=more))
        # 9) mamamayan
        dm = DEMONYM.get(iso, 'wd')
        if dm == 'wd':
            cands = [x['value'] for x in (c.get('demonym') or []) if x.get('lang') in (None, 'en')]
            cands = [x for x in cands if not x.endswith('s') or x.endswith('ese')] or cands
            dm = (cands[0], None) if cands else None
            if dm and dm[0] == bare:
                dm = None
        if dm:
            d_en, d_tl = dm
            a_en = f'People from {en} are called {d_en}.'
            a_tl = (f'Ang mga taga-{tl} ay tinatawag na {d_tl}' + (f' ({d_en.split(" (")[0]}).' if d_en.split(' (')[0] not in d_tl else '.')
                    if d_tl else f'Ang mga taga-{tl} ay tinatawag na {d_en} sa Ingles.')
            out.append(entry(f'ge1.{s}_people.what', f'{s}_people', 'what',
                             [f'What are people from {n} called?' for n in qn] + [f'What is the demonym for {bare}?'],
                             [f'Ano ang tawag sa taga-{tl}?', f'Ano ang tawag sa mga tao sa {bare}?'],
                             a_en, a_tl, kw_base + [d_en.split(' (')[0], 'demonym', 'nationality'], ['wikidata']))
    return [e for e in out if e], disp


def world_entries(disp, extra):
    sub = extra['ne_subregion']
    out = []
    groups: dict[str, list[str]] = {}
    for iso in STATES:
        ne_code = {'PSE': 'PSX', 'SSD': 'SDS'}.get(iso, iso)
        sr = SUBREGION_FIX.get(iso) or sub.get(ne_code)
        groups.setdefault(sr, []).append(iso)
    for sr, isos in sorted(groups.items()):
        r_en, r_tl = SUBREGION[sr]
        r_en0 = r_en.split(',')[0].replace(' (the Middle East)', '')
        r_tl0 = r_tl.split(',')[0].replace(' (Gitnang Silangan)', '')
        names_en = sorted(disp[i][1] for i in isos)
        names_tl = sorted(disp[i][2] for i in isos)
        a_en = f'{len(isos)} countries are in {r_en}: {join_en(names_en)}.'
        a_tl = f'{len(isos)} bansa ang nasa {r_tl}: {join_tl(names_tl)}.'
        more = None
        if len(a_en) > 300 or len(a_tl) > 300:
            a_en = f'{len(isos)} countries are in {r_en}, including {join_en(names_en[:8])}.'
            a_tl = f'{len(isos)} bansa ang nasa {r_tl}, kasama ang {join_tl(names_tl[:8])}.'
            more = {'en': 'All of them: ' + ', '.join(names_en) + '.', 'tl': 'Lahat: ' + ', '.join(names_tl) + '.'}
        s = slug(r_en0)
        out.append(entry(f'ge1.region_{s}.what', f'region_{s}', 'what',
                         [f'What countries are in {r_en0}?', f'How many countries are in {r_en0}?', f'List of countries in {r_en0}'],
                         [f'Anong mga bansa ang nasa {r_tl0}?', f'Ilan ang bansa sa {r_tl0}?'],
                         a_en, a_tl, [r_en0, r_tl0, 'countries', 'bansa'], ['natural_earth', 'un_members'], more=more))
    out.append(entry('ge1.country_count.what', 'country_count', 'what',
                     ['How many countries are there in the world?', 'How many countries are in the UN?', 'How many UN member states are there?'],
                     ['Ilan ang bansa sa mundo?', 'Ilang bansa ang miyembro ng UN?'],
                     'The United Nations has 193 member states. Adding its two observer states, the Holy See (Vatican) and Palestine, makes 195, the number most lists use.',
                     'May 193 na miyembrong bansa ang United Nations. Kapag isinama ang dalawang observer state, ang Holy See (Vatican) at Palestine, 195 ang bilang na karaniwang ginagamit.',
                     ['193', '195', 'United Nations', 'UN', 'countries', 'bansa'], ['un_members'], as_of='2026'))
    out.append(entry('ge1.newest_country.what', 'newest_country', 'what',
                     ['What is the newest country in the world?', 'Which country joined the UN last?', 'What is the youngest country?'],
                     ['Ano ang pinakabagong bansa sa mundo?', 'Anong bansa ang huling sumali sa UN?'],
                     'South Sudan is the newest widely recognized country. It became independent from Sudan on July 9, 2011, and joined the UN on July 14, 2011.',
                     'Ang South Sudan ang pinakabagong bansang kinikilala ng karamihan. Naging malaya ito mula Sudan noong Hulyo 9, 2011, at sumali sa UN noong Hulyo 14, 2011.',
                     ['South Sudan', '2011', 'newest', 'pinakabago'], ['un_members'], as_of='2026'))
    out.append(entry('ge1.observer_states.what', 'observer_states', 'what',
                     ['What are the UN observer states?', 'Is the Vatican a member of the UN?', 'Is Palestine a member of the UN?'],
                     ['Ano ang mga observer state sa UN?', 'Miyembro ba ng UN ang Vatican?'],
                     'The UN has two non-member observer states: the Holy See (Vatican City) and the State of Palestine. They can join debates but cannot vote in the General Assembly.',
                     'Dalawa ang non-member observer state sa UN: ang Holy See (Vatican City) at ang State of Palestine. Puwede silang makilahok sa debate pero hindi bumoto sa General Assembly.',
                     ['observer', 'Holy See', 'Vatican', 'Palestine', 'UN'], ['un_members'], as_of='2026'))
    out.append(entry('ge1.founding_members.what', 'founding_members', 'what',
                     ['When was the United Nations founded?', 'How many founding members did the UN have?', 'Was the Philippines a founding member of the UN?'],
                     ['Kailan itinatag ang United Nations?', 'Isa ba ang Pilipinas sa nagtatag ng UN?'],
                     'The UN was founded on October 24, 1945, with 51 founding members. The Philippines was one of them, even before its full independence in 1946.',
                     'Itinatag ang UN noong Oktubre 24, 1945, na may 51 nagtatag na miyembro. Isa rito ang Pilipinas, kahit hindi pa ito ganap na malaya hanggang 1946.',
                     ['United Nations', '1945', 'founding', '51', 'Philippines'], ['un_members']))
    return [e for e in out if e]


def main():
    load_taken()
    by_iso, extra = load()
    ge1, disp = country_entries(by_iso, extra)
    ge1 += world_entries(disp, extra)
    note = ('H6d-2a — generated by tool/knowledge/gen_world_geo.py from Wikidata (Dec 2026 pull), Natural Earth land '
            'borders, World Bank 2025 population and the UN member list; languages and currencies hand-checked. '
            'Templates in own words, Dec 2026.')
    data = {'pack': 'ge1_countries', 'subject': 'geography', 'cutoff': CUTOFF, 'note': note, 'entries': ge1}
    f = OUT / 'ge1_countries.json'
    f.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'✓ {f.relative_to(ROOT).as_posix()}: {len(ge1)} entries')
    if SKIPPED:
        print(f'  laktaw (nasa ibang pack na ang tanong): {len(SKIPPED)} — {", ".join(SKIPPED[:12])}…')


if __name__ == '__main__':
    main()