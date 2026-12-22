"""Zoe Knowledge H6d-2b — hand-checked na datos para sa gen_people.py (GE8).

LEADERS: kinuha sa "List of current heads of state and government" (Wikipedia, tiningnan 2026-12-21)
at sinuri sa balita ang malalaking pagbabago noong 2026 (UK, Norway, Peru, Iran, Venezuela, Haiti…).
Format: ISO: (titulo ng pinuno ng estado, pangalan, titulo ng pinuno ng gobyerno o None, pangalan o None, tala EN, tala TL)
Kapag None ang gobyerno → ang pinuno ng estado rin ang pinuno ng gobyerno.
'GG:' sa pangalan = kinatawan (Governor-General) ng hari.
"""

AS_OF = '2026-12'

LEADERS = {
    'AFG': ('Supreme Leader', 'Hibatullah Akhundzada', 'Prime Minister', 'Hasan Akhund',
            'The Taliban took power in August 2021; few countries formally recognize their government.',
            'Kinuha ng Taliban ang kapangyarihan noong Agosto 2021; iilang bansa lang ang pormal na kumikilala sa gobyerno nila.'),
    'ALB': ('President', 'Bajram Begaj', 'Prime Minister', 'Edi Rama', '', ''),
    'DZA': ('President', 'Abdelmadjid Tebboune', 'Prime Minister', 'Sifi Ghrieb', '', ''),
    'AND': ('Co-Princes', 'the Bishop of Urgell (Josep-Lluís Serrano Pentinat) and the President of France (Emmanuel Macron)', 'Head of Government', 'Xavier Espot Zamora',
            'Andorra has two co-princes by tradition: the Catholic bishop of Urgell in Spain and the president of France.',
            'Dalawa ang co-prince ng Andorra ayon sa tradisyon: ang obispo ng Urgell sa Espanya at ang presidente ng France.'),
    'AGO': ('President', 'João Lourenço', None, None, '', ''),
    'ATG': ('King', 'Charles III', 'Prime Minister', 'Gaston Browne', 'GG:Rodney Williams', ''),
    'ARG': ('President', 'Javier Milei', None, None, '', ''),
    'ARM': ('President', 'Vahagn Khachaturyan', 'Prime Minister', 'Nikol Pashinyan', '', ''),
    'AUS': ('King', 'Charles III', 'Prime Minister', 'Anthony Albanese', 'GG:Sam Mostyn', ''),
    'AUT': ('President', 'Alexander Van der Bellen', 'Chancellor', 'Christian Stocker', '', ''),
    'AZE': ('President', 'Ilham Aliyev', 'Prime Minister', 'Ali Asadov', '', ''),
    'BHS': ('King', 'Charles III', 'Prime Minister', 'Philip Davis', 'GG:Cynthia A. Pratt', ''),
    'BHR': ('King', 'Hamad bin Isa Al Khalifa', 'Prime Minister', 'Crown Prince Salman bin Hamad Al Khalifa', '', ''),
    'BGD': ('President', 'Mirza Fakhrul Islam Alamgir', 'Prime Minister', 'Tarique Rahman', '', ''),
    'BRB': ('President', 'Jeffrey Bostic', 'Prime Minister', 'Mia Mottley', '', ''),
    'BLR': ('President', 'Alexander Lukashenko', 'Prime Minister', 'Alexander Turchin', '', ''),
    'BEL': ('King', 'Philippe', 'Prime Minister', 'Bart De Wever', '', ''),
    'BLZ': ('King', 'Charles III', 'Prime Minister', 'Johnny Briceño', 'GG:Froyla Tzalam', ''),
    'BEN': ('President', 'Romuald Wadagni', None, None, '', ''),
    'BTN': ('King', 'Jigme Khesar Namgyel Wangchuck', 'Prime Minister', 'Tshering Tobgay', '', ''),
    'BOL': ('President', 'Rodrigo Paz', None, None, '', ''),
    'BIH': ('Presidency', 'a three-member presidency of Denis Bećirović, Željka Cvijanović and Željko Komšić', 'Chair of the Council of Ministers', 'Borjana Krišto',
            'Its head of state is a three-member presidency, one member each for the Bosniak, Serb and Croat communities, with a rotating chair.',
            'Tatlong miyembro ang pinuno ng estado nito, isa bawat isa para sa mga Bosniak, Serb at Croat, at nagpapalitan sila bilang chair.'),
    'BWA': ('President', 'Duma Boko', None, None, '', ''),
    'BRA': ('President', 'Luiz Inácio Lula da Silva', None, None, '', ''),
    'BRN': ('Sultan', 'Hassanal Bolkiah', None, None, 'The sultan is also the prime minister.', 'Ang sultan din ang punong ministro.'),
    'BGR': ('President', 'Iliana Iotova', 'Prime Minister', 'Rumen Radev', '', ''),
    'BFA': ('President', 'Ibrahim Traoré', 'Prime Minister', 'Jean Emmanuel Ouédraogo',
            'Captain Traoré took power in a military coup in September 2022 and leads a transitional government.',
            'Kinuha ni Kapitan Traoré ang kapangyarihan sa isang kudeta noong Setyembre 2022 at pinamumunuan ang isang transitional na gobyerno.'),
    'BDI': ('President', 'Évariste Ndayishimiye', 'Prime Minister', 'Nestor Ntahontuye', '', ''),
    'CPV': ('President', 'José Maria Neves', 'Prime Minister', 'Francisco Carvalho', '', ''),
    'KHM': ('King', 'Norodom Sihamoni', 'Prime Minister', 'Hun Manet', 'His father Hun Sen, prime minister for nearly four decades, leads the Senate and the ruling party.',
            'Ang ama niyang si Hun Sen, punong ministro nang halos apat na dekada, ang namumuno sa Senado at sa naghaharing partido.'),
    'CMR': ('President', 'Paul Biya', 'Prime Minister', 'Joseph Ngute', 'Biya has been president since 1982, one of the longest-serving leaders in the world.',
            'Presidente si Biya mula 1982, isa sa pinakamatagal na pinuno sa mundo.'),
    'CAN': ('King', 'Charles III', 'Prime Minister', 'Mark Carney', 'GG:Louise Arbour', ''),
    'CAF': ('President', 'Faustin-Archange Touadéra', 'Prime Minister', 'Félix Moloua', '', ''),
    'TCD': ('President', 'Mahamat Déby', 'Prime Minister', 'Allamaye Halina', '', ''),
    'CHL': ('President', 'José Antonio Kast', None, None, '', ''),
    'CHN': ('President', 'Xi Jinping', 'Premier', 'Li Qiang', 'Xi is also General Secretary of the Communist Party, the most powerful post in China.',
            'Si Xi rin ang General Secretary ng Partido Komunista, ang pinakamakapangyarihang puwesto sa Tsina.'),
    'COL': ('President', 'Abelardo de la Espriella', None, None, '', ''),
    'COM': ('President', 'Azali Assoumani', None, None, '', ''),
    'COG': ('President', 'Denis Sassou Nguesso', 'Prime Minister', 'Anatole Collinet Makosso', '', ''),
    'COD': ('President', 'Félix Tshisekedi', 'Prime Minister', 'Judith Suminwa', '', ''),
    'CRI': ('President', 'Laura Fernández', None, None, '', ''),
    'CIV': ('President', 'Alassane Ouattara', 'Prime Minister', 'Robert Beugré Mambé', '', ''),
    'HRV': ('President', 'Zoran Milanović', 'Prime Minister', 'Andrej Plenković', '', ''),
    'CUB': ('President', 'Miguel Díaz-Canel', 'Prime Minister', 'Manuel Marrero Cruz', 'Díaz-Canel is also First Secretary of the Communist Party.',
            'Si Díaz-Canel din ang First Secretary ng Partido Komunista.'),
    'CYP': ('President', 'Nikos Christodoulides', None, None, '', ''),
    'CZE': ('President', 'Petr Pavel', 'Prime Minister', 'Andrej Babiš', '', ''),
    'DNK': ('King', 'Frederik X', 'Prime Minister', 'Mette Frederiksen', '', ''),
    'DJI': ('President', 'Ismaïl Omar Guelleh', None, None, '', ''),
    'DMA': ('President', 'Sylvanie Burton', 'Prime Minister', 'Roosevelt Skerrit', '', ''),
    'DOM': ('President', 'Luis Abinader', None, None, '', ''),
    'ECU': ('President', 'Daniel Noboa', None, None, '', ''),
    'EGY': ('President', 'Abdel Fattah el-Sisi', 'Prime Minister', 'Mostafa Madbouly', '', ''),
    'SLV': ('President', 'Nayib Bukele', None, None, '', ''),
    'GNQ': ('President', 'Teodoro Obiang Nguema Mbasogo', 'Prime Minister', 'Manuel Osa Nsue Nsua', 'Obiang has ruled since 1979, the longest of any living president.',
            'Namumuno si Obiang mula 1979, pinakamatagal sa lahat ng nabubuhay na presidente.'),
    'ERI': ('President', 'Isaias Afwerki', None, None, '', ''),
    'EST': ('President', 'Alar Karis', 'Prime Minister', 'Kristen Michal', 'Ülle Madise was elected in 2026 to succeed Karis as president.',
            'Nahalal si Ülle Madise noong 2026 para humalili kay Karis bilang presidente.'),
    'SWZ': ('King', 'Mswati III', 'Prime Minister', 'Russell Dlamini', 'Eswatini is one of the last absolute monarchies in the world.',
            'Isa ang Eswatini sa huling absolute monarchy sa mundo.'),
    'ETH': ('President', 'Taye Atske Selassie', 'Prime Minister', 'Abiy Ahmed', '', ''),
    'FJI': ('President', 'Naiqama Lalabalavu', 'Prime Minister', 'Sitiveni Rabuka', '', ''),
    'FIN': ('President', 'Alexander Stubb', 'Prime Minister', 'Petteri Orpo', '', ''),
    'FRA': ('President', 'Emmanuel Macron', 'Prime Minister', 'Sébastien Lecornu', '', ''),
    'GAB': ('President', 'Brice Oligui Nguema', None, None, 'He led the 2023 coup and was then elected president in April 2025.',
            'Pinamunuan niya ang kudeta noong 2023 at nahalal na presidente noong Abril 2025.'),
    'GMB': ('President', 'Adama Barrow', None, None, '', ''),
    'GEO': ('President', 'Mikheil Kavelashvili', 'Prime Minister', 'Irakli Kobakhidze', '', ''),
    'DEU': ('President', 'Frank-Walter Steinmeier', 'Chancellor', 'Friedrich Merz', '', ''),
    'GHA': ('President', 'John Mahama', None, None, '', ''),
    'GRC': ('President', 'Konstantinos Tasoulas', 'Prime Minister', 'Kyriakos Mitsotakis', '', ''),
    'GRD': ('King', 'Charles III', 'Prime Minister', 'Dickon Mitchell', 'GG:Cécile La Grenade', ''),
    'GTM': ('President', 'Bernardo Arévalo', None, None, '', ''),
    'GIN': ('President', 'Mamady Doumbouya', 'Prime Minister', 'Bah Oury', 'Doumbouya took power in a 2021 coup and won a presidential election in December 2025.',
            'Kinuha ni Doumbouya ang kapangyarihan sa kudeta noong 2021 at nanalo sa halalan noong Disyembre 2025.'),
    'GNB': ('Transitional President', 'Horta Inta-A Na Man', 'Prime Minister', 'Ilídio Vieira Té',
            'General Horta Inta-A took power after the military seized control in November 2025.',
            'Naupo si Heneral Horta Inta-A matapos kontrolin ng militar ang gobyerno noong Nobyembre 2025.'),
    'GUY': ('President', 'Irfaan Ali', None, None, '', ''),
    'HTI': ('Prime Minister (acting head)', 'Alix Didier Fils-Aimé', None, None,
            'Haiti has no president. He has led alone since the transitional presidential council ended in February 2026.',
            'Walang presidente ang Haiti. Mag-isa siyang namumuno mula nang matapos ang transitional presidential council noong Pebrero 2026.'),
    'HND': ('President', 'Nasry Asfura', None, None, '', ''),
    'HUN': ('President', 'András Baka', 'Prime Minister', 'Péter Magyar', '', ''),
    'ISL': ('President', 'Halla Tómasdóttir', 'Prime Minister', 'Kristrún Frostadóttir', '', ''),
    'IND': ('President', 'Droupadi Murmu', 'Prime Minister', 'Narendra Modi', '', ''),
    'IDN': ('President', 'Prabowo Subianto', None, None, '', ''),
    'IRN': ('Supreme Leader', 'Mojtaba Khamenei', 'President', 'Masoud Pezeshkian',
            'Mojtaba Khamenei was chosen in March 2026 after his father, Ali Khamenei, was killed in US–Israeli strikes. The supreme leader holds the highest power; the president runs the government.',
            'Pinili si Mojtaba Khamenei noong Marso 2026 matapos mapatay ang ama niyang si Ali Khamenei sa mga atake ng US at Israel. Ang supreme leader ang may pinakamataas na kapangyarihan; ang presidente ang nagpapatakbo ng gobyerno.'),
    'IRQ': ('President', 'Nizar Amidi', 'Prime Minister', 'Ali al-Zaidi', '', ''),
    'IRL': ('President', 'Catherine Connolly', 'Taoiseach (Prime Minister)', 'Micheál Martin', '', ''),
    'ISR': ('President', 'Isaac Herzog', 'Prime Minister', 'Benjamin Netanyahu', '', ''),
    'ITA': ('President', 'Sergio Mattarella', 'Prime Minister', 'Giorgia Meloni', '', ''),
    'JAM': ('King', 'Charles III', 'Prime Minister', 'Andrew Holness', 'GG:Patrick Allen', ''),
    'JPN': ('Emperor', 'Naruhito', 'Prime Minister', 'Sanae Takaichi', 'Takaichi, who took office in October 2025, is Japan\'s first woman prime minister.',
            'Si Takaichi, na nanungkulan noong Oktubre 2025, ang unang babaeng punong ministro ng Hapon.'),
    'JOR': ('King', 'Abdullah II', 'Prime Minister', 'Jafar Hassan', '', ''),
    'KAZ': ('President', 'Kassym-Jomart Tokayev', 'Prime Minister', 'Oljas Bektenov', '', ''),
    'KEN': ('President', 'William Ruto', None, None, '', ''),
    'KIR': ('President', 'Taneti Maamau', None, None, '', ''),
    'KWT': ('Emir', 'Mishal Al-Ahmad Al-Jaber Al-Sabah', 'Prime Minister', 'Ahmad Al-Abdullah Al-Sabah', '', ''),
    'KGZ': ('President', 'Sadyr Japarov', None, None, '', ''),
    'LAO': ('President', 'Thongloun Sisoulith', 'Prime Minister', 'Sonexay Siphandone', 'Thongloun is also General Secretary of the ruling party.',
            'Si Thongloun din ang General Secretary ng naghaharing partido.'),
    'LVA': ('President', 'Edgars Rinkēvičs', 'Prime Minister', 'Andris Kulbergs', '', ''),
    'LBN': ('President', 'Joseph Aoun', 'Prime Minister', 'Nawaf Salam', '', ''),
    'LSO': ('King', 'Letsie III', 'Prime Minister', 'Sam Matekane', '', ''),
    'LBR': ('President', 'Joseph Boakai', None, None, '', ''),
    'LBY': ('Chair of the Presidential Council', 'Mohamed al-Menfi', 'Prime Minister', 'Abdul Hamid Dbeibeh',
            'This is the UN-recognized government in Tripoli; a rival administration controls the east.',
            'Ito ang gobyernong kinikilala ng UN sa Tripoli; may karibal na administrasyon na kumokontrol sa silangan.'),
    'LIE': ('Prince', 'Hans-Adam II', 'Prime Minister', 'Brigitte Haas', 'His son, Hereditary Prince Alois, has handled day-to-day duties as regent since 2004.',
            'Ang anak niyang si Hereditary Prince Alois ang humahawak sa araw-araw na tungkulin bilang regent mula 2004.'),
    'LTU': ('President', 'Gitanas Nausėda', 'Prime Minister', 'Mindaugas Sinkevičius', '', ''),
    'LUX': ('Grand Duke', 'Guillaume V', 'Prime Minister', 'Luc Frieden', 'Guillaume became grand duke in October 2025 when his father Henri stepped down.',
            'Naging grand duke si Guillaume noong Oktubre 2025 nang bumaba sa puwesto ang ama niyang si Henri.'),
    'MDG': ('President', 'Michael Randrianirina', 'Prime Minister', 'Mamitiana Rajaonarison',
            'Colonel Randrianirina took power in October 2025 after mass protests and a military takeover.',
            'Kinuha ni Koronel Randrianirina ang kapangyarihan noong Oktubre 2025 matapos ang malawakang protesta at pag-agaw ng militar.'),
    'MWI': ('President', 'Peter Mutharika', None, None, '', ''),
    'MYS': ('King', 'Sultan Ibrahim Iskandar', 'Prime Minister', 'Anwar Ibrahim',
            'Malaysia\'s king is chosen every five years from among the rulers of nine Malay states.',
            'Pinipili ang hari ng Malaysia tuwing limang taon mula sa mga pinuno ng siyam na estadong Malay.'),
    'MDV': ('President', 'Mohamed Muizzu', None, None, '', ''),
    'MLI': ('President', 'Assimi Goïta', None, None, 'General Goïta came to power through coups in 2020 and 2021.',
            'Naupo si Heneral Goïta sa pamamagitan ng mga kudeta noong 2020 at 2021.'),
    'MLT': ('President', 'Myriam Spiteri Debono', 'Prime Minister', 'Robert Abela', '', ''),
    'MHL': ('President', 'Hilda Heine', None, None, '', ''),
    'MRT': ('President', 'Mohamed Ould Ghazouani', 'Prime Minister', 'Mokhtar Ould Djay', '', ''),
    'MUS': ('President', 'Dharam Gokhool', 'Prime Minister', 'Navin Ramgoolam', '', ''),
    'MEX': ('President', 'Claudia Sheinbaum', None, None, 'She is Mexico\'s first woman president.', 'Siya ang unang babaeng presidente ng Mexico.'),
    'FSM': ('President', 'Wesley Simina', None, None, '', ''),
    'MDA': ('President', 'Maia Sandu', 'Prime Minister', 'Vasile Tofan', '', ''),
    'MCO': ('Prince', 'Albert II', 'Minister of State', 'Christophe Mirmand', '', ''),
    'MNG': ('President', 'Ukhnaagiin Khürelsükh', 'Prime Minister', 'Nyam-Osoryn Uchral', '', ''),
    'MNE': ('President', 'Jakov Milatović', 'Prime Minister', 'Milojko Spajić', '', ''),
    'MAR': ('King', 'Mohammed VI', 'Prime Minister', 'Aziz Akhannouch', '', ''),
    'MOZ': ('President', 'Daniel Chapo', None, None, '', ''),
    'MMR': ('President', 'Min Aung Hlaing', None, None,
            'The military chief who led the February 2021 coup became president after military-run elections; many countries do not accept those elections.',
            'Ang pinuno ng militar na nanguna sa kudeta noong Pebrero 2021 ay naging presidente matapos ang halalang pinatakbo ng militar; hindi ito tinatanggap ng maraming bansa.'),
    'NAM': ('President', 'Netumbo Nandi-Ndaitwah', None, None, 'She is Namibia\'s first woman president.', 'Siya ang unang babaeng presidente ng Namibia.'),
    'NRU': ('President', 'David Adeang', None, None, '', ''),
    'NPL': ('President', 'Ram Chandra Paudel', 'Prime Minister', 'Balen Shah', '', ''),
    'NLD': ('King', 'Willem-Alexander', 'Prime Minister', 'Rob Jetten', '', ''),
    'NZL': ('King', 'Charles III', 'Prime Minister', 'Christopher Luxon', 'GG:Cindy Kiro', ''),
    'NIC': ('Co-Presidents', 'Daniel Ortega and Rosario Murillo', None, None, 'The husband and wife have shared the presidency as co-presidents since a 2025 constitutional change.',
            'Magkasamang presidente ang mag-asawa mula nang baguhin ang konstitusyon noong 2025.'),
    'NER': ('President', 'Abdourahamane Tiani', 'Prime Minister', 'Ali Lamine Zeine', 'General Tiani took power in a July 2023 coup and leads a transitional government.',
            'Kinuha ni Heneral Tiani ang kapangyarihan sa kudeta noong Hulyo 2023 at pinamumunuan ang transitional na gobyerno.'),
    'NGA': ('President', 'Bola Tinubu', None, None, '', ''),
    'PRK': ('President of the State Affairs Commission', 'Kim Jong Un', 'Premier', 'Pak Thae-song', 'Kim is also General Secretary of the ruling Workers\' Party; he has led since 2011.',
            'Si Kim din ang General Secretary ng naghaharing Workers\' Party; namumuno siya mula 2011.'),
    'MKD': ('President', 'Gordana Siljanovska-Davkova', 'Prime Minister', 'Hristijan Mickoski', '', ''),
    'NOR': ('King', 'Haakon VIII', 'Prime Minister', 'Jonas Gahr Støre', 'Haakon became king on August 28, 2026, when his father, King Harald V, died.',
            'Naging hari si Haakon noong Agosto 28, 2026, nang mamatay ang ama niyang si Haring Harald V.'),
    'OMN': ('Sultan', 'Haitham bin Tariq', None, None, 'The sultan is also the prime minister.', 'Ang sultan din ang punong ministro.'),
    'PAK': ('President', 'Asif Ali Zardari', 'Prime Minister', 'Shehbaz Sharif', '', ''),
    'PLW': ('President', 'Surangel Whipps Jr.', None, None, '', ''),
    'PSE': ('President', 'Mahmoud Abbas', 'Prime Minister', 'Mohammad Mustafa', 'They lead the Palestinian Authority, based in Ramallah in the West Bank.',
            'Sila ang namumuno sa Palestinian Authority, na nakabase sa Ramallah sa West Bank.'),
    'PAN': ('President', 'José Raúl Mulino', None, None, '', ''),
    'PNG': ('King', 'Charles III', 'Prime Minister', 'James Marape', 'GG:Bob Dadae', ''),
    'PRY': ('President', 'Santiago Peña', None, None, '', ''),
    'PER': ('President', 'Keiko Fujimori', None, None, 'She took office on July 28, 2026, as Peru\'s first elected woman president.',
            'Nanungkulan siya noong Hulyo 28, 2026, bilang unang inihalal na babaeng presidente ng Peru.'),
    'PHL': ('President', 'Ferdinand "Bongbong" Marcos Jr.', None, None, 'He took office in June 2022 for a single six-year term.',
            'Nanungkulan siya noong Hunyo 2022 para sa iisang anim-na-taong termino.'),
    'POL': ('President', 'Karol Nawrocki', 'Prime Minister', 'Donald Tusk', '', ''),
    'PRT': ('President', 'António José Seguro', 'Prime Minister', 'Luís Montenegro', '', ''),
    'QAT': ('Emir', 'Tamim bin Hamad Al Thani', 'Prime Minister', 'Mohammed bin Abdulrahman Al Thani', '', ''),
    'ROU': ('President', 'Nicușor Dan', 'Prime Minister (caretaker)', 'Ilie Bolojan', '', ''),
    'RUS': ('President', 'Vladimir Putin', 'Prime Minister', 'Mikhail Mishustin', '', ''),
    'RWA': ('President', 'Paul Kagame', 'Prime Minister', 'Justin Nsengiyumva', '', ''),
    'KNA': ('King', 'Charles III', 'Prime Minister', 'Terrance Drew', 'GG:Marcella Liburd', ''),
    'LCA': ('King', 'Charles III', 'Prime Minister', 'Philip J. Pierre', '', ''),
    'VCT': ('King', 'Charles III', 'Prime Minister', 'Godwin Friday', 'GG:Stanley John', ''),
    'WSM': ("O le Ao o le Malo (head of state)", 'Tuimalealiʻifano Vaʻaletoʻa Sualauvi II', 'Prime Minister', 'Laʻauli Leuatea Schmidt', '', ''),
    'SMR': ('Captains Regent', 'Alice Mina and Vladimiro Selva', None, None,
            'San Marino has two Captains Regent as joint heads of state, elected every six months.',
            'May dalawang Captain Regent ang San Marino bilang magkasamang pinuno ng estado, inihahalal tuwing anim na buwan.'),
    'STP': ('President', 'Carlos Vila Nova', 'Prime Minister', 'Américo Ramos', '', ''),
    'SAU': ('King', 'Salman bin Abdulaziz', 'Prime Minister', 'Crown Prince Mohammed bin Salman', 'The crown prince runs the government day to day.',
            'Ang crown prince ang nagpapatakbo ng gobyerno araw-araw.'),
    'SEN': ('President', 'Bassirou Diomaye Faye', 'Prime Minister', 'Ahmadou Al Aminou Lo', '', ''),
    'SRB': ('President', 'Aleksandar Vučić', 'Prime Minister', 'Đuro Macut', '', ''),
    'SYC': ('President', 'Patrick Herminie', None, None, '', ''),
    'SLE': ('President', 'Julius Maada Bio', None, None, '', ''),
    'SGP': ('President', 'Tharman Shanmugaratnam', 'Prime Minister', 'Lawrence Wong', '', ''),
    'SVK': ('President', 'Peter Pellegrini', 'Prime Minister', 'Robert Fico', '', ''),
    'SVN': ('President', 'Nataša Pirc Musar', 'Prime Minister', 'Janez Janša', '', ''),
    'SLB': ('King', 'Charles III', 'Prime Minister', 'Matthew Wale', 'GG:David Tiva Kapu', ''),
    'SOM': ('President', 'Hassan Sheikh Mohamud', 'Prime Minister', 'Hamza Abdi Barre', '', ''),
    'ZAF': ('President', 'Cyril Ramaphosa', None, None, '', ''),
    'KOR': ('President', 'Lee Jae Myung', None, None, 'He took office in June 2025 after an early election.', 'Nanungkulan siya noong Hunyo 2025 matapos ang maagang halalan.'),
    'SSD': ('President', 'Salva Kiir', None, None, '', ''),
    'ESP': ('King', 'Felipe VI', 'Prime Minister', 'Pedro Sánchez', '', ''),
    'LKA': ('President', 'Anura Kumara Dissanayake', None, None, '', ''),
    'SDN': ('Chair of the Transitional Sovereignty Council', 'Abdel Fattah al-Burhan', 'Prime Minister', 'Kamil Idris',
            'General al-Burhan heads the army, which has been at war with the Rapid Support Forces since April 2023.',
            'Pinamumunuan ni Heneral al-Burhan ang hukbo, na nakikipagdigma sa Rapid Support Forces mula Abril 2023.'),
    'SUR': ('President', 'Jennifer Geerlings-Simons', None, None, 'She is Suriname\'s first woman president.', 'Siya ang unang babaeng presidente ng Suriname.'),
    'SWE': ('King', 'Carl XVI Gustaf', 'Prime Minister', 'Ulf Kristersson', '', ''),
    'CHE': ('Federal Council', 'the seven-member Federal Council; Guy Parmelin is its president for 2026', None, None,
            'It has no single leader: the council leads together, and its presidency rotates every year.',
            'Walang iisang pinuno: sama-samang namumuno ang council, at taon-taon nagpapalit ang presidente nito.'),
    'SYR': ('President', 'Ahmed al-Sharaa', None, None, 'He leads the transitional government formed after Bashar al-Assad fell in December 2024.',
            'Pinamumunuan niya ang transitional na gobyerno na nabuo matapos bumagsak si Bashar al-Assad noong Disyembre 2024.'),
    'TJK': ('President', 'Emomali Rahmon', 'Prime Minister', 'Qohir Rasulzoda', '', ''),
    'TZA': ('President', 'Samia Suluhu Hassan', None, None, '', ''),
    'THA': ('King', 'Maha Vajiralongkorn (Rama X)', 'Prime Minister', 'Anutin Charnvirakul', '', ''),
    'TLS': ('President', 'José Ramos-Horta', 'Prime Minister', 'Xanana Gusmão', '', ''),
    'TGO': ('President', 'Jean-Lucien Savi de Tové', 'President of the Council of Ministers', 'Faure Gnassingbé',
            'Under the 2024 constitution, the President of the Council of Ministers holds the real executive power; the president\'s role is ceremonial.',
            'Sa konstitusyon ng 2024, ang President of the Council of Ministers ang may tunay na kapangyarihan; seremonyal ang papel ng presidente.'),
    'TON': ('King', 'Tupou VI', 'Prime Minister', 'Fatafehi Fakafānua', '', ''),
    'TTO': ('President', 'Christine Kangaloo', 'Prime Minister', 'Kamla Persad-Bissessar', '', ''),
    'TUN': ('President', 'Kais Saied', 'Prime Minister', 'Sara Zaafarani', '', ''),
    'TUR': ('President', 'Recep Tayyip Erdoğan', None, None, '', ''),
    'TKM': ('President', 'Serdar Berdimuhamedow', None, None, 'His father, former president Gurbanguly Berdimuhamedow, chairs the People\'s Council.',
            'Ang ama niyang si Gurbanguly Berdimuhamedow, dating presidente, ang chairman ng People\'s Council.'),
    'TUV': ('King', 'Charles III', 'Prime Minister', 'Feleti Teo', 'GG:Tofiga Vaevalu Falani', ''),
    'UGA': ('President', 'Yoweri Museveni', None, None, '', ''),
    'UKR': ('President', 'Volodymyr Zelenskyy', 'Prime Minister', 'Serhii Koretskyi', '', ''),
    'ARE': ('President', 'Mohamed bin Zayed Al Nahyan', 'Prime Minister', 'Mohammed bin Rashid Al Maktoum', 'The prime minister is also the ruler of Dubai.',
            'Ang punong ministro rin ang pinuno ng Dubai.'),
    'GBR': ('King', 'Charles III', 'Prime Minister', 'Andy Burnham', 'Burnham became prime minister on July 20, 2026, after Keir Starmer resigned.',
            'Naging punong ministro si Burnham noong Hulyo 20, 2026, matapos magbitiw si Keir Starmer.'),
    'USA': ('President', 'Donald Trump', None, None, 'He began his second term in January 2025; his first term was 2017–2021.',
            'Sinimulan niya ang ikalawang termino noong Enero 2025; ang una ay 2017–2021.'),
    'URY': ('President', 'Yamandú Orsi', None, None, '', ''),
    'UZB': ('President', 'Shavkat Mirziyoyev', 'Prime Minister', 'Abdulla Aripov', '', ''),
    'VUT': ('President', 'Nikenike Vurobaravu', 'Prime Minister', 'Jotham Napat', '', ''),
    'VAT': ('Pope', 'Leo XIV', 'President of the Governorate', 'Sister Raffaella Petrini',
            'Pope Leo XIV, born Robert Prevost in Chicago, was elected in May 2025, the first pope from the United States.',
            'Si Pope Leo XIV, ipinanganak na Robert Prevost sa Chicago, ay nahalal noong Mayo 2025, ang unang papa mula sa Estados Unidos.'),
    'VEN': ('Acting President', 'Delcy Rodríguez', None, None,
            'She took over in January 2026 after US forces captured Nicolás Maduro and took him to the United States to face trial; her government still calls Maduro the president.',
            'Pumalit siya noong Enero 2026 matapos hulihin ng puwersa ng US si Nicolás Maduro at dalhin sa Estados Unidos para litisin; tinatawag pa ring presidente ng gobyerno niya si Maduro.'),
    'VNM': ('President', 'Tô Lâm', 'Prime Minister', 'Lê Minh Hưng', 'Tô Lâm is also General Secretary of the Communist Party, the top post.',
            'Si Tô Lâm din ang General Secretary ng Partido Komunista, ang pinakamataas na puwesto.'),
    'YEM': ('Chair of the Presidential Leadership Council', 'Rashad al-Alimi', 'Prime Minister', 'Shaya al-Zindani',
            'This is the internationally recognized government, based in Aden; the Houthi movement controls Sanaa and much of the north.',
            'Ito ang gobyernong kinikilala ng mundo, nakabase sa Aden; kontrolado ng mga Houthi ang Sanaa at malaking bahagi ng hilaga.'),
    'ZMB': ('President', 'Hakainde Hichilema', None, None, '', ''),
    'ZWE': ('President', 'Emmerson Mnangagwa', None, None, '', ''),
}

TITLE_TL = {
    'President': 'Pangulo', 'Prime Minister': 'Punong Ministro', 'King': 'Hari', 'Queen': 'Reyna', 'Emperor': 'Emperador',
    'Emir': 'Emir', 'Sultan': 'Sultan', 'Grand Duke': 'Grand Duke', 'Prince': 'Prinsipe', 'Pope': 'Santo Papa',
    'Chancellor': 'Chancellor (Punong Ministro)', 'Premier': 'Premier (Punong Ministro)', 'Supreme Leader': 'Kataas-taasang Pinuno (Supreme Leader)',
    'Co-Princes': 'mga Co-Prince', 'Co-Presidents': 'magkasamang Pangulo', 'Captains Regent': 'mga Captain Regent',
    'Acting President': 'Gumaganap na Pangulo (Acting President)', 'Transitional President': 'Transitional na Pangulo',
    'Head of Government': 'Pinuno ng Gobyerno', 'Minister of State': 'Minister of State (pinuno ng gobyerno)',
    'Taoiseach (Prime Minister)': 'Taoiseach (Punong Ministro)', 'Prime Minister (caretaker)': 'Caretaker na Punong Ministro',
    'Prime Minister (acting head)': 'Punong Ministro (gumaganap na pinuno)', 'Presidency': 'Pampanguluhang Konseho (Presidency)',
    'Federal Council': 'Federal Council', 'President of the Governorate': 'Pangulo ng Governorate',
    'President of the State Affairs Commission': 'Pangulo ng State Affairs Commission',
    'Chair of the Presidential Council': 'Tagapangulo ng Presidential Council', 'Chair of the Council of Ministers': 'Tagapangulo ng Council of Ministers',
    'Chair of the Transitional Sovereignty Council': 'Tagapangulo ng Transitional Sovereignty Council',
    'Chair of the Presidential Leadership Council': 'Tagapangulo ng Presidential Leadership Council',
    "O le Ao o le Malo (head of state)": "O le Ao o le Malo (pinuno ng estado)",
    'President of the Council of Ministers': 'Pangulo ng Council of Ministers',
}

# ───────────── Kilalang tao (ISO|pangalan|isinilang|namatay|papel EN|papel TL|kilala sa EN|kilala sa TL) ─────────────
# Mga namatay muna; buhay lang kung may pampublikong papel. Taon BC = negatibo.
PEOPLE_TXT = r"""
AFG|Ahmad Shah Durrani|1722|1772|ruler|pinuno|founding the Durrani Empire, the basis of modern Afghanistan|pagtatag ng Durrani Empire, ang pinagmulan ng makabagong Afghanistan
AFG|Rumi|1207|1273|poet and mystic|makata at mistiko|Persian poetry on love and faith; he was born in Balkh|tulang Persian tungkol sa pag-ibig at pananampalataya; ipinanganak siya sa Balkh
ALB|Skanderbeg|1405|1468|military leader|pinuno ng militar|leading Albanian resistance against the Ottoman Empire; he is Albania's national hero|pamumuno sa paglaban ng Albania sa Imperyong Ottoman; siya ang pambansang bayani ng Albania
ALB|Mother Teresa|1910|1997|Catholic nun and missionary|madreng Katoliko at misyonera|caring for the poor in Kolkata, India; she won the 1979 Nobel Peace Prize and was born to an Albanian family|pagkalinga sa mahihirap sa Kolkata, India; nanalo siya ng Nobel Peace Prize noong 1979 at mula sa pamilyang Albanian
ALB|Ismail Kadare|1936|2024|novelist|nobelista|novels like "The General of the Dead Army"|mga nobelang gaya ng "The General of the Dead Army"
DZA|Emir Abdelkader|1808|1883|resistance leader and scholar|pinuno ng paglaban at iskolar|leading resistance against French conquest; he is a national hero|pamumuno sa paglaban sa pananakop ng France; pambansang bayani siya
DZA|Albert Camus|1913|1960|writer and philosopher|manunulat at pilosopo|"The Stranger"; born in French Algeria, he won the 1957 Nobel Prize in Literature|"The Stranger"; ipinanganak sa Algeria noong panahon ng France at nanalo ng Nobel sa Literatura noong 1957
DZA|Ahmed Ben Bella|1916|2012|first president|unang presidente|leading Algeria after independence from France in 1962|pamumuno sa Algeria pagkatapos ng kalayaan mula France noong 1962
AND|Antoni Martí|1963||politician|pulitiko|serving as head of government of Andorra from 2011 to 2019|pagiging pinuno ng gobyerno ng Andorra mula 2011 hanggang 2019
AGO|Agostinho Neto|1922|1979|poet and first president|makata at unang presidente|leading Angola to independence from Portugal in 1975|pamumuno sa kalayaan ng Angola mula Portugal noong 1975
AGO|Queen Nzinga|c1583|1663|queen|reyna|resisting Portuguese colonization in Ndongo and Matamba|paglaban sa kolonyalismong Portuges sa Ndongo at Matamba
ATG|Viv Richards|1952||cricketer|manlalaro ng cricket|being one of the greatest batsmen for the West Indies|pagiging isa sa pinakamahusay na batsman ng West Indies
ATG|Vere Bird|1910|1999|first prime minister|unang punong ministro|leading Antigua and Barbuda to independence in 1981|pamumuno sa kalayaan ng Antigua and Barbuda noong 1981
ARG|José de San Martín|1778|1850|general|heneral|leading the independence of Argentina, Chile and Peru from Spain|pamumuno sa kalayaan ng Argentina, Chile at Peru mula Espanya
ARG|Eva Perón|1919|1952|first lady and activist|first lady at aktibista|championing workers and women's right to vote; known as "Evita"|pagtatanggol sa manggagawa at karapatan ng babae na bumoto; kilala bilang "Evita"
ARG|Diego Maradona|1960|2020|football player|manlalaro ng football|leading Argentina to the 1986 World Cup title|pamumuno sa Argentina sa pagkapanalo sa 1986 World Cup
ARG|Lionel Messi|1987||football player|manlalaro ng football|winning the 2022 World Cup and a record eight Ballon d'Or awards|pagkapanalo sa 2022 World Cup at rekord na walong Ballon d'Or
ARG|Pope Francis|1936|2025|pope|Santo Papa|being the first pope from the Americas, from 2013 until his death in 2025|pagiging unang papa mula sa Americas, mula 2013 hanggang mamatay noong 2025
ARM|Komitas|1869|1935|composer and priest|kompositor at pari|collecting and preserving Armenian folk music|pangongolekta at pag-iingat ng katutubong musika ng Armenia
ARM|Aram Khachaturian|1903|1978|composer|kompositor|the "Sabre Dance" from the ballet "Gayane"|ang "Sabre Dance" mula sa balete na "Gayane"
ARM|Mesrop Mashtots|c362|440|monk and scholar|monghe at iskolar|creating the Armenian alphabet around the year 405|paglikha ng alpabetong Armenian mga taong 405
AUS|Donald Bradman|1908|2001|cricketer|manlalaro ng cricket|the highest Test batting average in history, 99.94|pinakamataas na Test batting average sa kasaysayan, 99.94
AUS|Howard Florey|1898|1968|pharmacologist|pharmacologist|turning penicillin into a usable medicine; he shared the 1945 Nobel Prize|paggawang gamot ng penicillin; kahati siya sa Nobel Prize noong 1945
AUS|Cathy Freeman|1973||sprinter|mananakbo|winning the 400 m gold at the 2000 Sydney Olympics as an Aboriginal athlete|pagkapanalo ng ginto sa 400 m sa 2000 Sydney Olympics bilang atletang Aboriginal
AUS|Steve Irwin|1962|2006|wildlife expert and TV host|eksperto sa hayop at TV host|the show "The Crocodile Hunter"|ang palabas na "The Crocodile Hunter"
AUT|Wolfgang Amadeus Mozart|1756|1791|composer|kompositor|over 600 works, including "The Magic Flute" and "Eine kleine Nachtmusik"|lampas 600 akda, kasama ang "The Magic Flute" at "Eine kleine Nachtmusik"
AUT|Sigmund Freud|1856|1939|neurologist|neurologist|founding psychoanalysis|pagtatag ng psychoanalysis
AUT|Gregor Mendel|1822|1884|scientist and monk|siyentipiko at monghe|discovering the basic laws of heredity with pea plants|pagtuklas ng batayang batas ng pagmamana gamit ang halamang gisantes
AUT|Maria Theresa|1717|1780|empress|emperatris|ruling the Habsburg lands for 40 years and reforming schools and the army|pamumuno sa lupain ng Habsburg nang 40 taon at pagbabago sa paaralan at hukbo
AZE|Nizami Ganjavi|1141|1209|poet|makata|Persian romantic epics like "Layla and Majnun"|mga romantikong epikong Persian gaya ng "Layla and Majnun"
AZE|Lotfi Zadeh|1921|2017|mathematician|matematiko|inventing fuzzy logic; he was born in Baku|pag-imbento ng fuzzy logic; ipinanganak siya sa Baku
AZE|Garry Kasparov|1963||chess player|manlalaro ng chess|being world chess champion from 1985 to 2000; he was born in Baku|pagiging world chess champion mula 1985 hanggang 2000; ipinanganak siya sa Baku
BHS|Sidney Poitier|1927|2022|actor|aktor|being the first Black man to win the Academy Award for Best Actor, in 1964; he grew up in the Bahamas|pagiging unang Itim na lalaking nanalo ng Oscar bilang Best Actor noong 1964; lumaki siya sa Bahamas
BHS|Lynden Pindling|1930|2000|first prime minister|unang punong ministro|leading the Bahamas to independence in 1973|pamumuno sa kalayaan ng Bahamas noong 1973
BHS|Shaunae Miller-Uibo|1994||sprinter|mananakbo|winning Olympic gold in the 400 m in 2016 and 2020|pagkapanalo ng ginto sa 400 m sa Olympics noong 2016 at 2020
BHR|Isa bin Salman Al Khalifa|1933|1999|emir|emir|ruling Bahrain from 1961 and at its independence in 1971|pamumuno sa Bahrain mula 1961 at sa kalayaan nito noong 1971
BGD|Kazi Nazrul Islam|1899|1976|poet|makata|rebellious poems and songs; he is the national poet of Bangladesh|mapanghimagsik na tula at awit; siya ang pambansang makata ng Bangladesh
BGD|Muhammad Yunus|1940||economist|ekonomista|microcredit and the Grameen Bank, which won the 2006 Nobel Peace Prize; he led the interim government from 2024 to 2026|microcredit at Grameen Bank, nanalo ng Nobel Peace Prize noong 2006; pinamunuan niya ang interim na gobyerno mula 2024 hanggang 2026
BGD|Sheikh Mujibur Rahman|1920|1975|first president|unang presidente|leading Bangladesh's independence movement in 1971|pamumuno sa kilusan para sa kalayaan ng Bangladesh noong 1971
BRB|Rihanna|1988||singer and businesswoman|mang-aawit at negosyante|hit songs like "Umbrella" and the Fenty brand; she is a national hero of Barbados|mga hit na awit gaya ng "Umbrella" at brand na Fenty; pambansang bayani siya ng Barbados
BRB|Garfield Sobers|1936||cricketer|manlalaro ng cricket|being one of the greatest all-rounders in cricket history|pagiging isa sa pinakamahusay na all-rounder sa kasaysayan ng cricket
BRB|Errol Barrow|1920|1987|first prime minister|unang punong ministro|leading Barbados to independence in 1966|pamumuno sa kalayaan ng Barbados noong 1966
BLR|Marc Chagall|1887|1985|painter|pintor|dreamlike paintings of village life; he was born in Vitebsk|parang-panaginip na pinta ng buhay sa nayon; ipinanganak siya sa Vitebsk
BLR|Svetlana Alexievich|1948||writer|manunulat|oral histories of war and disaster; she won the 2015 Nobel Prize in Literature|kasaysayang galing sa salaysay ng tao tungkol sa digmaan at sakuna; nanalo siya ng Nobel sa Literatura noong 2015
BLR|Francysk Skaryna|1490|1551|printer and scholar|tagalimbag at iskolar|printing the first Bible in an Eastern Slavic language in 1517|paglimbag ng unang Bibliya sa wikang Silangang Slavic noong 1517
BEL|Adolphe Sax|1814|1894|instrument maker|gumagawa ng instrumento|inventing the saxophone|pag-imbento ng saxophone
BEL|Hergé|1907|1983|cartoonist|cartoonist|creating the comic "The Adventures of Tintin"|paglikha ng komiks na "The Adventures of Tintin"
BEL|Audrey Hepburn|1929|1993|actress and humanitarian|aktres at humanitarian|"Roman Holiday" and "Breakfast at Tiffany's"; she was born in Brussels|"Roman Holiday" at "Breakfast at Tiffany's"; ipinanganak siya sa Brussels
BEL|Georges Lemaître|1894|1966|priest and physicist|pari at physicist|proposing the idea that became the Big Bang theory|pagmungkahi ng ideyang naging Big Bang theory
BLZ|George Price|1919|2011|first prime minister|unang punong ministro|leading Belize to independence in 1981; called the "Father of the Nation"|pamumuno sa kalayaan ng Belize noong 1981; tinatawag na "Ama ng Bansa"
BLZ|Andy Palacio|1960|2008|musician|musikero|reviving Garifuna music|pagbuhay muli sa musikang Garifuna
BEN|Béhanzin|1845|1906|king of Dahomey|hari ng Dahomey|resisting French conquest in the 1890s|paglaban sa pananakop ng France noong 1890s
BEN|Angélique Kidjo|1960||singer|mang-aawit|world music mixing African and global styles; she has won several Grammy Awards|world music na pinagsasama ang Aprikano at pandaigdigang istilo; ilang Grammy na ang napanalunan niya
BTN|Zhabdrung Ngawang Namgyal|1594|1651|lama and ruler|lama at pinuno|unifying Bhutan as a state in the 17th century|pagbubuklod sa Bhutan bilang estado noong ika-17 siglo
BTN|Jigme Singye Wangchuck|1955||fourth king|ikaapat na hari|introducing the idea of Gross National Happiness; he gave up the throne in 2006|pagpapakilala ng Gross National Happiness; bumaba siya sa trono noong 2006
BOL|Simón Bolívar|1783|1830|liberator|tagapagpalaya|leading independence in South America; Bolivia is named after him|pamumuno sa kalayaan sa South America; ipinangalan sa kanya ang Bolivia
BOL|Evo Morales|1959||politician|pulitiko|being Bolivia's first Indigenous president, from 2006 to 2019|pagiging unang katutubong presidente ng Bolivia, mula 2006 hanggang 2019
BOL|Juana Azurduy|1780|1862|guerrilla leader|pinuno ng gerilya|fighting for independence from Spain|pakikipaglaban para sa kalayaan mula Espanya
BIH|Ivo Andrić|1892|1975|novelist|nobelista|"The Bridge on the Drina"; he won the 1961 Nobel Prize in Literature|"The Bridge on the Drina"; nanalo siya ng Nobel sa Literatura noong 1961
BIH|Edin Džeko|1986||football player|manlalaro ng football|being Bosnia and Herzegovina's all-time top scorer|pagiging pinakamaraming gol sa kasaysayan ng Bosnia and Herzegovina
BWA|Seretse Khama|1921|1980|first president|unang presidente|leading Botswana to independence in 1966 and building a stable democracy|pamumuno sa kalayaan ng Botswana noong 1966 at pagbuo ng matatag na demokrasya
BWA|Letsile Tebogo|2003||sprinter|mananakbo|winning the 200 m gold at the 2024 Olympics, Africa's first in that event|pagkapanalo ng ginto sa 200 m sa 2024 Olympics, una para sa Africa
BRA|Pelé|1940|2022|football player|manlalaro ng football|winning three World Cups (1958, 1962, 1970)|pagkapanalo sa tatlong World Cup (1958, 1962, 1970)
BRA|Alberto Santos-Dumont|1873|1932|aviation pioneer|pioneer ng aviation|early powered flights in Paris in 1906|maagang paglipad ng eroplano sa Paris noong 1906
BRA|Machado de Assis|1839|1908|writer|manunulat|novels like "Dom Casmurro"|mga nobelang gaya ng "Dom Casmurro"
BRA|Oscar Niemeyer|1907|2012|architect|arkitekto|designing the buildings of Brasília|pagdisenyo ng mga gusali ng Brasília
BRA|Ayrton Senna|1960|1994|racing driver|race car driver|winning three Formula One world titles|pagkapanalo sa tatlong world title sa Formula One
BRN|Omar Ali Saifuddien III|1914|1986|sultan|sultan|modernizing Brunei and writing its 1959 constitution; called the architect of modern Brunei|pagpapaunlad ng Brunei at pagsulat ng konstitusyon nito noong 1959; tinawag na arkitekto ng makabagong Brunei
BRN|Hassanal Bolkiah|1946||sultan|sultan|ruling Brunei since 1967, one of the longest-reigning monarchs|pamumuno sa Brunei mula 1967, isa sa pinakamatagal na monarka
BGR|Vasil Levski|1837|1873|revolutionary|rebolusyonaryo|organizing the struggle to free Bulgaria from Ottoman rule; he is the national hero|pag-oorganisa ng pakikibaka para palayain ang Bulgaria mula sa Ottoman; siya ang pambansang bayani
BGR|Ivan Vazov|1850|1921|writer|manunulat|the novel "Under the Yoke"; he is called the patriarch of Bulgarian literature|ang nobelang "Under the Yoke"; tinatawag siyang patriyarka ng panitikang Bulgarian
BGR|Hristo Stoichkov|1966||football player|manlalaro ng football|leading Bulgaria to fourth place at the 1994 World Cup|pamumuno sa Bulgaria sa ikaapat na puwesto sa 1994 World Cup
BFA|Thomas Sankara|1949|1987|revolutionary president|rebolusyonaryong presidente|renaming the country Burkina Faso in 1984 and pushing for self-reliance|pagpapalit ng pangalan ng bansa sa Burkina Faso noong 1984 at pagtataguyod ng pag-asa sa sarili
BFA|Francis Kéré|1965||architect|arkitekto|building schools with local materials; he won the 2022 Pritzker Prize, the first African to do so|pagtatayo ng paaralan gamit ang lokal na materyales; nanalo siya ng Pritzker Prize noong 2022, unang Aprikano
BDI|Louis Rwagasore|1932|1961|prince and independence leader|prinsipe at pinuno ng kalayaan|leading Burundi toward independence; he is a national hero|pamumuno sa Burundi patungo sa kalayaan; pambansang bayani siya
BDI|Melchior Ndadaye|1953|1993|president|presidente|being Burundi's first democratically elected Hutu president; he was killed months later|pagiging unang Hutu na presidenteng nahalal sa demokratikong paraan; pinatay siya makalipas ang ilang buwan
CPV|Amílcar Cabral|1924|1973|independence leader|pinuno ng kalayaan|leading the fight for the independence of Guinea-Bissau and Cape Verde|pamumuno sa laban para sa kalayaan ng Guinea-Bissau at Cape Verde
CPV|Cesária Évora|1941|2011|singer|mang-aawit|morna music; she was called the "Barefoot Diva"|musikang morna; tinawag siyang "Barefoot Diva"
KHM|Jayavarman VII|c1122|1218|king|hari|building Angkor Thom and the Bayon temple in the Khmer Empire|pagtatayo ng Angkor Thom at templo ng Bayon sa Imperyong Khmer
KHM|Norodom Sihanouk|1922|2012|king and statesman|hari at estadista|winning Cambodia's independence from France in 1953|pagkamit ng kalayaan ng Cambodia mula France noong 1953
KHM|Pol Pot|1925|1998|Khmer Rouge leader|pinuno ng Khmer Rouge|leading the regime (1975–1979) under which about 1.5 to 2 million people died|pamumuno sa rehimen (1975–1979) kung saan mga 1.5 hanggang 2 milyon ang namatay
CMR|Samuel Eto'o|1981||football player|manlalaro ng football|being one of Africa's greatest strikers and a four-time African Player of the Year|pagiging isa sa pinakamahusay na striker ng Africa at apat na beses na African Player of the Year
CMR|Roger Milla|1952||football player|manlalaro ng football|scoring at the 1990 World Cup at age 38 and dancing by the corner flag|pag-iskor sa 1990 World Cup sa edad na 38 at pagsayaw sa tabi ng corner flag
CMR|Manu Dibango|1933|2020|saxophonist|saxophonist|the 1972 hit "Soul Makossa"|ang hit noong 1972 na "Soul Makossa"
CAN|Frederick Banting|1891|1941|physician|doktor|co-discovering insulin; he shared the 1923 Nobel Prize|pagtuklas ng insulin; kahati siya sa Nobel Prize noong 1923
CAN|Wayne Gretzky|1961||ice hockey player|manlalaro ng ice hockey|holding many NHL scoring records; nicknamed "The Great One"|paghawak ng maraming rekord sa NHL; tinawag na "The Great One"
CAN|Terry Fox|1958|1981|runner and activist|mananakbo at aktibista|running across Canada on an artificial leg to raise money for cancer research|pagtakbo sa Canada gamit ang artipisyal na binti para makalikom para sa pananaliksik sa kanser
CAN|Lucy Maud Montgomery|1874|1942|novelist|nobelista|"Anne of Green Gables"|"Anne of Green Gables"
CAF|Barthélemy Boganda|1910|1959|independence leader|pinuno ng kalayaan|leading the movement for independence; he is the founding father of the Central African Republic|pamumuno sa kilusan para sa kalayaan; siya ang founding father ng Central African Republic
TCD|François Tombalbaye|1918|1975|first president|unang presidente|leading Chad at independence in 1960|pamumuno sa Chad sa kalayaan noong 1960
CHL|Pablo Neruda|1904|1973|poet|makata|love poems and "Canto General"; he won the 1971 Nobel Prize in Literature|mga tula ng pag-ibig at "Canto General"; nanalo siya ng Nobel sa Literatura noong 1971
CHL|Gabriela Mistral|1889|1957|poet|makata|being the first Latin American to win the Nobel Prize in Literature, in 1945|pagiging unang Latin Americano na nanalo ng Nobel sa Literatura, noong 1945
CHL|Bernardo O'Higgins|1778|1842|independence leader|pinuno ng kalayaan|leading Chile to independence from Spain|pamumuno sa kalayaan ng Chile mula Espanya
CHL|Salvador Allende|1908|1973|president|presidente|being elected in 1970 as a socialist; he died during the 1973 military coup|pagkahalal noong 1970 bilang sosyalista; namatay siya sa kudeta ng militar noong 1973
CHN|Confucius|c-551|-479|philosopher|pilosopo|teachings on family, respect and good government that shaped East Asia|mga aral tungkol sa pamilya, paggalang at mabuting pamamahala na humubog sa Silangang Asya
CHN|Qin Shi Huang|-259|-210|first emperor|unang emperador|uniting China in 221 BC; the Terracotta Army guards his tomb|pagbubuklod sa Tsina noong 221 BC; binabantayan ng Terracotta Army ang libingan niya
CHN|Sun Yat-sen|1866|1925|revolutionary|rebolusyonaryo|leading the 1911 revolution that ended imperial rule|pamumuno sa rebolusyon ng 1911 na nagwakas sa pamumuno ng mga emperador
CHN|Mao Zedong|1893|1976|Communist leader|pinunong komunista|founding the People's Republic of China in 1949|pagtatag ng People's Republic of China noong 1949
CHN|Tu Youyou|1930||pharmacologist|pharmacologist|discovering artemisinin, a malaria drug; she won the 2015 Nobel Prize|pagtuklas ng artemisinin, gamot sa malaria; nanalo siya ng Nobel noong 2015
COL|Gabriel García Márquez|1927|2014|novelist|nobelista|"One Hundred Years of Solitude"; he won the 1982 Nobel Prize in Literature|"One Hundred Years of Solitude"; nanalo siya ng Nobel sa Literatura noong 1982
COL|Shakira|1977||singer|mang-aawit|global hits like "Hips Don't Lie" and "Waka Waka"|pandaigdigang hit gaya ng "Hips Don't Lie" at "Waka Waka"
COL|Fernando Botero|1932|2023|artist|alagad ng sining|paintings and sculptures of round, plump figures|mga pinta at eskultura ng bilugan at matabang pigura
COM|Ahmed Abdallah|1919|1989|first president|unang presidente|declaring the independence of the Comoros in 1975|pagdeklara ng kalayaan ng Comoros noong 1975
COG|Marien Ngouabi|1938|1977|president|presidente|founding the People's Republic of the Congo in 1969|pagtatag ng People's Republic of the Congo noong 1969
COG|Pierre Savorgnan de Brazza|1852|1905|explorer|manggagalugad|exploring the region for France; Brazzaville is named after him|paggalugad sa rehiyon para sa France; ipinangalan sa kanya ang Brazzaville
COD|Patrice Lumumba|1925|1961|first prime minister|unang punong ministro|leading Congo to independence in 1960; he was killed in 1961 and is a national hero|pamumuno sa kalayaan ng Congo noong 1960; pinatay siya noong 1961 at pambansang bayani
COD|Denis Mukwege|1955||gynecologist|gynecologist|treating survivors of sexual violence; he shared the 2018 Nobel Peace Prize|paggamot sa mga nakaligtas sa sekswal na karahasan; kahati siya sa Nobel Peace Prize noong 2018
COD|Papa Wemba|1949|2016|singer|mang-aawit|Congolese rumba and soukous music|musikang rumba at soukous ng Congo
CRI|Óscar Arias|1940||president|presidente|helping end Central America's civil wars; he won the 1987 Nobel Peace Prize|pagtulong na tapusin ang mga digmaang sibil sa Central America; nanalo siya ng Nobel Peace Prize noong 1987
CRI|José Figueres Ferrer|1906|1990|president|presidente|abolishing Costa Rica's army in 1948|pag-aalis ng hukbo ng Costa Rica noong 1948
CRI|Franklin Chang-Díaz|1950||astronaut|astronaut|flying seven Space Shuttle missions, tying the record|paglipad sa pitong misyon ng Space Shuttle, kapantay ng rekord
CIV|Félix Houphouët-Boigny|1905|1993|first president|unang presidente|leading Côte d'Ivoire for 33 years after independence|pamumuno sa Côte d'Ivoire nang 33 taon pagkatapos ng kalayaan
CIV|Didier Drogba|1978||football player|manlalaro ng football|being Côte d'Ivoire's top scorer and helping push for peace in its civil war|pagiging pinakamaraming gol para sa Côte d'Ivoire at pagtulong sa kapayapaan sa digmaang sibil
HRV|Nikola Tesla|1856|1943|inventor|imbentor|alternating current (AC) power; he was born in what is now Croatia|alternating current (AC) na kuryente; ipinanganak siya sa lugar na Croatia na ngayon
HRV|Luka Modrić|1985||football player|manlalaro ng football|winning the 2018 Ballon d'Or and leading Croatia to the 2018 World Cup final|pagkapanalo ng 2018 Ballon d'Or at pamumuno sa Croatia sa final ng 2018 World Cup
CUB|José Martí|1853|1895|poet and independence leader|makata at pinuno ng kalayaan|leading Cuba's fight for independence from Spain; he is the national hero|pamumuno sa laban ng Cuba para sa kalayaan mula Espanya; siya ang pambansang bayani
CUB|Fidel Castro|1926|2016|revolutionary leader|rebolusyonaryong pinuno|leading the 1959 Cuban Revolution and ruling Cuba until 2008|pamumuno sa Rebolusyong Cuban noong 1959 at sa Cuba hanggang 2008
CUB|Celia Cruz|1925|2003|singer|mang-aawit|being called the "Queen of Salsa"|pagiging tinaguriang "Reyna ng Salsa"
CYP|Makarios III|1913|1977|archbishop and first president|arsobispo at unang presidente|leading Cyprus at independence in 1960|pamumuno sa Cyprus sa kalayaan noong 1960
CYP|Zeno of Citium|c-334|-262|philosopher|pilosopo|founding Stoicism|pagtatag ng Stoicism
CZE|Václav Havel|1936|2011|playwright and president|manunulat ng dula at presidente|leading the 1989 Velvet Revolution and serving as president|pamumuno sa Velvet Revolution noong 1989 at pagiging presidente
CZE|Franz Kafka|1883|1924|writer|manunulat|"The Metamorphosis" and "The Trial"; he lived in Prague|"The Metamorphosis" at "The Trial"; nanirahan siya sa Prague
CZE|Antonín Dvořák|1841|1904|composer|kompositor|the "New World" Symphony|ang "New World" Symphony
CZE|Emil Zátopek|1922|2000|long-distance runner|mananakbo|winning 5,000 m, 10,000 m and marathon gold at the 1952 Olympics|pagkapanalo ng ginto sa 5,000 m, 10,000 m at marathon sa 1952 Olympics
DNK|Hans Christian Andersen|1805|1875|writer|manunulat|fairy tales like "The Little Mermaid" and "The Ugly Duckling"|mga kuwentong pambata gaya ng "The Little Mermaid" at "The Ugly Duckling"
DNK|Niels Bohr|1885|1962|physicist|physicist|his model of the atom; he won the 1922 Nobel Prize in Physics|modelo niya ng atom; nanalo siya ng Nobel sa Physics noong 1922
DNK|Søren Kierkegaard|1813|1855|philosopher|pilosopo|being called the father of existentialism|pagiging tinaguriang ama ng existentialism
DNK|Ole Kirk Christiansen|1891|1958|toymaker|gumagawa ng laruan|founding LEGO|pagtatag ng LEGO
DJI|Hassan Gouled Aptidon|1916|2006|first president|unang presidente|leading Djibouti from independence in 1977 to 1999|pamumuno sa Djibouti mula kalayaan noong 1977 hanggang 1999
DMA|Jean Rhys|1890|1979|novelist|nobelista|"Wide Sargasso Sea"; she was born in Dominica|"Wide Sargasso Sea"; ipinanganak siya sa Dominica
DMA|Eugenia Charles|1919|2005|prime minister|punong ministro|being the first woman prime minister in the Caribbean, from 1980 to 1995|pagiging unang babaeng punong ministro sa Caribbean, mula 1980 hanggang 1995
DOM|Juan Pablo Duarte|1813|1876|independence leader|pinuno ng kalayaan|founding the Dominican Republic in 1844; he is a founding father|pagtatag ng Dominican Republic noong 1844; isa siya sa founding father
DOM|Mirabal sisters|||—|—|—|—
DOM|David Ortiz|1975||baseball player|manlalaro ng baseball|winning three World Series with the Boston Red Sox|pagkapanalo ng tatlong World Series kasama ang Boston Red Sox
ECU|Eugenio Espejo|1747|1795|doctor and writer|doktor at manunulat|early ideas of independence and public health in Quito|maagang ideya ng kalayaan at kalusugang pampubliko sa Quito
ECU|Oswaldo Guayasamín|1919|1999|painter|pintor|paintings of Indigenous and human suffering|mga pinta ng pagdurusa ng katutubo at ng tao
ECU|Richard Carapaz|1993||cyclist|siklista|winning the 2019 Giro d'Italia and Olympic gold in 2021|pagkapanalo sa 2019 Giro d'Italia at ginto sa Olympics noong 2021
EGY|Cleopatra VII|-69|-30|queen|reyna|being the last active ruler of Ptolemaic Egypt|pagiging huling aktibong pinuno ng Ptolemaic Egypt
EGY|Ramesses II|c-1303|-1213|pharaoh|paraon|building temples like Abu Simbel during a long reign|pagtatayo ng mga templo gaya ng Abu Simbel sa mahabang paghahari
EGY|Naguib Mahfouz|1911|2006|novelist|nobelista|"The Cairo Trilogy"; he won the 1988 Nobel Prize in Literature|"The Cairo Trilogy"; nanalo siya ng Nobel sa Literatura noong 1988
EGY|Gamal Abdel Nasser|1918|1970|president|presidente|nationalizing the Suez Canal in 1956|pagsasabansa ng Suez Canal noong 1956
EGY|Mohamed Salah|1992||football player|manlalaro ng football|scoring records with Liverpool|mga rekord sa pag-iskor kasama ang Liverpool
SLV|Óscar Romero|1917|1980|archbishop|arsobispo|speaking for the poor; he was killed in 1980 and named a saint in 2018|pagtatanggol sa mahihirap; pinatay siya noong 1980 at ginawang santo noong 2018
SLV|Farabundo Martí|1893|1932|revolutionary|rebolusyonaryo|leading the 1932 peasant uprising|pamumuno sa pag-aalsa ng mga magsasaka noong 1932
GNQ|Francisco Macías Nguema|1924|1979|first president|unang presidente|ruling harshly after independence in 1968 until his overthrow in 1979|malupit na pamumuno mula kalayaan noong 1968 hanggang mapatalsik noong 1979
ERI|Zersenay Tadese|1982||long-distance runner|mananakbo|winning Eritrea's first Olympic medal, a bronze in 2004, and setting a half-marathon world record in 2010|pagkapanalo ng unang medalya ng Eritrea sa Olympics, tanso noong 2004, at pagtatakda ng world record sa half marathon noong 2010
EST|Arvo Pärt|1935||composer|kompositor|minimalist sacred music like "Spiegel im Spiegel"|minimalistang banal na musika gaya ng "Spiegel im Spiegel"
EST|Lennart Meri|1929|2006|writer and president|manunulat at presidente|being Estonia's first president after independence was restored in 1991|pagiging unang presidente ng Estonia matapos maibalik ang kalayaan noong 1991
SWZ|Sobhuza II|1899|1982|king|hari|reigning for 82 years, one of the longest recorded reigns|paghahari nang 82 taon, isa sa pinakamahabang naitala
ETH|Menelik II|1844|1913|emperor|emperador|defeating Italy at the Battle of Adwa in 1896|pagtalo sa Italya sa Battle of Adwa noong 1896
ETH|Haile Selassie|1892|1975|emperor|emperador|ruling Ethiopia from 1930 to 1974 and helping found the African Union's forerunner|pamumuno sa Ethiopia mula 1930 hanggang 1974 at pagtulong sa pagtatag ng pinagmulan ng African Union
ETH|Abebe Bikila|1932|1973|marathon runner|mananakbo ng marathon|winning the 1960 Olympic marathon barefoot|pagkapanalo sa marathon ng 1960 Olympics nang nakayapak
FJI|Ratu Sir Kamisese Mara|1920|2004|first prime minister|unang punong ministro|leading Fiji to independence in 1970|pamumuno sa kalayaan ng Fiji noong 1970
FJI|Vijay Singh|1963||golfer|golfer|winning three major golf titles and reaching world number one|pagkapanalo ng tatlong major sa golf at pag-abot sa world number one
FIN|Jean Sibelius|1865|1957|composer|kompositor|"Finlandia" and seven symphonies|"Finlandia" at pitong symphony
FIN|Linus Torvalds|1969||software engineer|software engineer|creating the Linux kernel|paglikha ng Linux kernel
FIN|Paavo Nurmi|1897|1973|runner|mananakbo|winning nine Olympic gold medals in the 1920s|pagkapanalo ng siyam na gintong medalya sa Olympics noong 1920s
FIN|Tove Jansson|1914|2001|writer and artist|manunulat at pintor|creating the Moomins|paglikha ng Moomins
FRA|Napoleon Bonaparte|1769|1821|emperor|emperador|conquering much of Europe and the Napoleonic Code of laws|pananakop sa malaking bahagi ng Europa at Napoleonic Code ng batas
FRA|Marie Curie|1867|1934|scientist|siyentipiko|research on radioactivity; she won Nobel Prizes in both physics and chemistry|pananaliksik sa radioactivity; nanalo siya ng Nobel sa physics at chemistry
FRA|Joan of Arc|1412|1431|military leader and saint|pinuno ng militar at santa|leading French troops during the Hundred Years' War|pamumuno sa hukbong Pranses sa Hundred Years' War
FRA|Victor Hugo|1802|1885|writer|manunulat|"Les Misérables" and "The Hunchback of Notre-Dame"|"Les Misérables" at "The Hunchback of Notre-Dame"
FRA|Louis Pasteur|1822|1895|scientist|siyentipiko|pasteurization and early vaccines, including rabies|pasteurization at maagang bakuna, kasama ang sa rabies
GAB|Léon M'ba|1902|1967|first president|unang presidente|leading Gabon to independence in 1960|pamumuno sa kalayaan ng Gabon noong 1960
GAB|Pierre-Emerick Aubameyang|1989||football player|manlalaro ng football|being Gabon's all-time top scorer|pagiging pinakamaraming gol sa kasaysayan ng Gabon
GMB|Dawda Jawara|1924|2019|first president|unang presidente|leading the Gambia to independence in 1965|pamumuno sa kalayaan ng Gambia noong 1965
GEO|Queen Tamar|c1160|1213|queen|reyna|leading Georgia's golden age|pamumuno sa ginintuang panahon ng Georgia
GEO|Shota Rustaveli|c1160|1220|poet|makata|the epic poem "The Knight in the Panther's Skin"|epikong tula na "The Knight in the Panther's Skin"
GEO|Joseph Stalin|1878|1953|Soviet leader|pinuno ng Soviet|ruling the Soviet Union from the 1920s to 1953; he was born in Gori, Georgia|pamumuno sa Soviet Union mula 1920s hanggang 1953; ipinanganak siya sa Gori, Georgia
DEU|Albert Einstein|1879|1955|physicist|physicist|the theory of relativity and E = mc²|teorya ng relativity at E = mc²
DEU|Johann Sebastian Bach|1685|1750|composer|kompositor|Baroque masterpieces like the "Brandenburg Concertos"|obra maestra ng Baroque gaya ng "Brandenburg Concertos"
DEU|Ludwig van Beethoven|1770|1827|composer|kompositor|nine symphonies, written even as he went deaf|siyam na symphony, isinulat kahit unti-unti siyang nabingi
DEU|Johannes Gutenberg|c1400|1468|inventor|imbentor|the movable-type printing press in Europe|printing press na may movable type sa Europa
DEU|Angela Merkel|1954||politician|pulitiko|serving as Germany's first woman chancellor, from 2005 to 2021|pagiging unang babaeng chancellor ng Germany, mula 2005 hanggang 2021
GHA|Kwame Nkrumah|1909|1972|first president|unang presidente|leading Ghana to independence in 1957, the first in sub-Saharan Africa|pamumuno sa kalayaan ng Ghana noong 1957, una sa sub-Saharan Africa
GHA|Kofi Annan|1938|2018|diplomat|diplomat|serving as UN Secretary-General; he won the 2001 Nobel Peace Prize|pagiging UN Secretary-General; nanalo siya ng Nobel Peace Prize noong 2001
GHA|Yaa Asantewaa|c1840|1921|queen mother and war leader|queen mother at pinuno sa digmaan|leading the 1900 Ashanti uprising against British rule|pamumuno sa pag-aalsa ng Ashanti laban sa British noong 1900
GRC|Socrates|c-470|-399|philosopher|pilosopo|questioning method of teaching in ancient Athens|paraan ng pagtuturo sa pamamagitan ng pagtatanong sa sinaunang Athens
GRC|Aristotle|-384|-322|philosopher|pilosopo|writings on logic, science and ethics|mga akda sa lohika, agham at etika
GRC|Alexander the Great|-356|-323|king of Macedon|hari ng Macedon|building an empire from Greece to India|pagbuo ng imperyo mula Greece hanggang India
GRC|Giannis Antetokounmpo|1994||basketball player|manlalaro ng basketball|winning NBA MVP awards and the 2021 NBA title|pagkapanalo ng NBA MVP at ng 2021 NBA title
GRD|Maurice Bishop|1944|1983|prime minister|punong ministro|leading Grenada's 1979 revolution|pamumuno sa rebolusyon ng Grenada noong 1979
GRD|Kirani James|1992||sprinter|mananakbo|winning Grenada's first Olympic gold, in the 400 m in 2012|pagkapanalo ng unang ginto ng Grenada sa Olympics, sa 400 m noong 2012
GTM|Rigoberta Menchú|1959||Indigenous rights activist|aktibista para sa katutubo|defending Maya rights; she won the 1992 Nobel Peace Prize|pagtatanggol sa karapatan ng Maya; nanalo siya ng Nobel Peace Prize noong 1992
GTM|Miguel Ángel Asturias|1899|1974|writer|manunulat|"Mr. President"; he won the 1967 Nobel Prize in Literature|"Mr. President"; nanalo siya ng Nobel sa Literatura noong 1967
GIN|Ahmed Sékou Touré|1922|1984|first president|unang presidente|leading Guinea to independence from France in 1958|pamumuno sa kalayaan ng Guinea mula France noong 1958
GIN|Mory Kanté|1950|2020|singer and kora player|mang-aawit at manunugtog ng kora|the 1987 hit "Yé ké yé ké"|ang hit noong 1987 na "Yé ké yé ké"
GNB|Amílcar Cabral|||—|—|—|—
GUY|Walter Rodney|1942|1980|historian|historyador|"How Europe Underdeveloped Africa"|"How Europe Underdeveloped Africa"
GUY|Clive Lloyd|1944||cricketer|manlalaro ng cricket|captaining the West Indies to win the first two Cricket World Cups|pamumuno sa West Indies sa pagkapanalo sa unang dalawang Cricket World Cup
HTI|Toussaint Louverture|1743|1803|revolutionary leader|rebolusyonaryong pinuno|leading the Haitian Revolution against slavery and French rule|pamumuno sa Rebolusyong Haitian laban sa pang-aalipin at pamumuno ng France
HTI|Jean-Jacques Dessalines|1758|1806|founder|tagapagtatag|declaring Haiti's independence in 1804, the first free Black republic|pagdeklara ng kalayaan ng Haiti noong 1804, ang unang malayang republika ng mga Itim
HND|Francisco Morazán|1792|1842|statesman|estadista|leading the Federal Republic of Central America|pamumuno sa Federal Republic of Central America
HND|Lempira|c1497|1537|Lenca chief|pinunong Lenca|resisting the Spanish conquest; the currency is named after him|paglaban sa pananakop ng Espanya; ipinangalan sa kanya ang pera
HUN|Franz Liszt|1811|1886|composer and pianist|kompositor at pianista|the "Hungarian Rhapsodies"|ang "Hungarian Rhapsodies"
HUN|Ernő Rubik|1944||inventor|imbentor|inventing the Rubik's Cube in 1974|pag-imbento ng Rubik's Cube noong 1974
HUN|Ferenc Puskás|1927|2006|football player|manlalaro ng football|leading Hungary's "Golden Team" of the 1950s|pamumuno sa "Golden Team" ng Hungary noong 1950s
ISL|Björk|1965||singer|mang-aawit|experimental pop music|eksperimental na pop music
ISL|Halldór Laxness|1902|1998|novelist|nobelista|"Independent People"; he won the 1955 Nobel Prize in Literature|"Independent People"; nanalo siya ng Nobel sa Literatura noong 1955
ISL|Vigdís Finnbogadóttir|1930||president|presidente|being the world's first democratically elected woman president, in 1980|pagiging unang babaeng presidenteng nahalal sa demokratikong paraan sa mundo, noong 1980
IND|Mahatma Gandhi|1869|1948|independence leader|pinuno ng kalayaan|leading India's nonviolent struggle for independence|pamumuno sa mapayapang pakikibaka ng India para sa kalayaan
IND|Rabindranath Tagore|1861|1941|poet|makata|"Gitanjali"; he won the 1913 Nobel Prize in Literature, the first non-European to do so|"Gitanjali"; nanalo siya ng Nobel sa Literatura noong 1913, unang hindi Europeo
IND|Jawaharlal Nehru|1889|1964|first prime minister|unang punong ministro|leading India from independence in 1947 to 1964|pamumuno sa India mula kalayaan noong 1947 hanggang 1964
IND|A. P. J. Abdul Kalam|1931|2015|scientist and president|siyentipiko at presidente|India's missile program; called the "Missile Man"|programa ng missile ng India; tinawag na "Missile Man"
IND|Sachin Tendulkar|1973||cricketer|manlalaro ng cricket|scoring the most runs in international cricket|pinakamaraming run sa internasyonal na cricket
IDN|Sukarno|1901|1970|first president|unang presidente|proclaiming Indonesia's independence in 1945|pagpapahayag ng kalayaan ng Indonesia noong 1945
IDN|R. A. Kartini|1879|1904|writer and women's rights pioneer|manunulat at pioneer ng karapatan ng babae|letters calling for girls' education; she is a national hero|mga liham na nananawagan ng edukasyon para sa babae; pambansang bayani siya
IDN|Pramoedya Ananta Toer|1925|2006|novelist|nobelista|the "Buru Quartet," written while in prison|ang "Buru Quartet," isinulat habang nakakulong
IDN|B. J. Habibie|1936|2019|engineer and president|inhinyero at presidente|aircraft engineering and leading Indonesia's move to democracy in 1998|aircraft engineering at pamumuno sa paglipat ng Indonesia sa demokrasya noong 1998
IRN|Cyrus the Great|c-600|-530|king|hari|founding the Achaemenid Persian Empire|pagtatag ng Imperyong Achaemenid ng Persia
IRN|Avicenna|980|1037|physician and philosopher|doktor at pilosopo|"The Canon of Medicine," used for centuries|"The Canon of Medicine," ginamit nang ilang siglo
IRN|Omar Khayyam|1048|1131|poet and mathematician|makata at matematiko|the "Rubaiyat" poems and work on algebra|mga tulang "Rubaiyat" at trabaho sa algebra
IRN|Maryam Mirzakhani|1977|2017|mathematician|matematiko|being the first woman to win the Fields Medal, in 2014|pagiging unang babaeng nanalo ng Fields Medal, noong 2014
IRQ|Hammurabi|c-1810|-1750|king of Babylon|hari ng Babylon|one of the oldest written law codes|isa sa pinakamatandang nakasulat na kodigo ng batas
IRQ|Zaha Hadid|1950|2016|architect|arkitekto|curving modern buildings; she was the first woman to win the Pritzker Prize, in 2004|kurbadang makabagong gusali; siya ang unang babaeng nanalo ng Pritzker Prize, noong 2004
IRQ|Ibn al-Haytham|965|1040|scientist|siyentipiko|pioneering work on optics and the scientific method; he was born in Basra|nangungunang pag-aaral sa optics at scientific method; ipinanganak siya sa Basra
IRL|James Joyce|1882|1941|writer|manunulat|the novel "Ulysses"|ang nobelang "Ulysses"
IRL|Saint Patrick|||—|—|—|—
IRL|W. B. Yeats|1865|1939|poet|makata|winning the 1923 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 1923
IRL|Michael Collins|1890|1922|revolutionary leader|rebolusyonaryong pinuno|leading the fight for Irish independence|pamumuno sa laban para sa kalayaan ng Ireland
ISR|David Ben-Gurion|1886|1973|first prime minister|unang punong ministro|declaring Israel's independence in 1948|pagdeklara ng kalayaan ng Israel noong 1948
ISR|Golda Meir|1898|1978|prime minister|punong ministro|being Israel's first woman prime minister, from 1969 to 1974|pagiging unang babaeng punong ministro ng Israel, mula 1969 hanggang 1974
ISR|Ada Yonath|1939||chemist|chemist|mapping the ribosome; she won the 2009 Nobel Prize in Chemistry|pagmapa sa ribosome; nanalo siya ng Nobel sa Chemistry noong 2009
ITA|Leonardo da Vinci|1452|1519|painter and inventor|pintor at imbentor|the "Mona Lisa" and "The Last Supper"|ang "Mona Lisa" at "The Last Supper"
ITA|Galileo Galilei|1564|1642|astronomer|astronomo|using the telescope to study the sky and supporting the idea that the Earth moves around the sun|paggamit ng teleskopyo sa langit at pagsuporta sa ideyang umiikot ang Mundo sa araw
ITA|Michelangelo|1475|1564|artist|alagad ng sining|the Sistine Chapel ceiling and the statue of David|kisame ng Sistine Chapel at estatwa ni David
ITA|Julius Caesar|-100|-44|Roman general and statesman|heneral at estadista ng Roma|conquering Gaul and becoming dictator of Rome|pananakop sa Gaul at pagiging diktador ng Roma
ITA|Giuseppe Garibaldi|1807|1882|general|heneral|leading the fight to unify Italy|pamumuno sa laban para pag-isahin ang Italya
JAM|Bob Marley|1945|1981|reggae musician|musikero ng reggae|songs like "One Love" and "No Woman, No Cry"|mga awit gaya ng "One Love" at "No Woman, No Cry"
JAM|Usain Bolt|1986||sprinter|mananakbo|holding the 100 m and 200 m world records|paghawak ng world record sa 100 m at 200 m
JAM|Marcus Garvey|1887|1940|activist|aktibista|the Pan-African movement; he is Jamaica's first National Hero|kilusang Pan-African; siya ang unang National Hero ng Jamaica
JPN|Oda Nobunaga|1534|1582|warlord|pinunong-militar|starting the unification of Japan|pagsisimula ng pagbubuklod sa Hapon
JPN|Tokugawa Ieyasu|1543|1616|shogun|shogun|founding the Tokugawa shogunate, which ruled until 1868|pagtatag ng Tokugawa shogunate, na namuno hanggang 1868
JPN|Murasaki Shikibu|c973|1014|writer|manunulat|"The Tale of Genji," often called the first novel|"The Tale of Genji," madalas tawaging unang nobela
JPN|Hayao Miyazaki|1941||animator|animator|Studio Ghibli films like "Spirited Away"|mga pelikula ng Studio Ghibli gaya ng "Spirited Away"
JPN|Shohei Ohtani|1994||baseball player|manlalaro ng baseball|being a star pitcher and hitter in Major League Baseball|pagiging bituing pitcher at hitter sa Major League Baseball
JOR|Hussein bin Talal|1935|1999|king|hari|ruling Jordan for 46 years and signing peace with Israel in 1994|paghahari sa Jordan nang 46 taon at pakikipagkasundo sa Israel noong 1994
JOR|Queen Rania|1970||queen|reyna|campaigning for education|pagtataguyod ng edukasyon
KAZ|Abai Qunanbaiuly|1845|1904|poet|makata|founding modern Kazakh literature|pagtatag ng makabagong panitikang Kazakh
KAZ|Kanysh Satbayev|1899|1964|geologist|geologist|finding mineral deposits and founding the Kazakh Academy of Sciences|paghahanap ng deposito ng mineral at pagtatag ng Kazakh Academy of Sciences
KAZ|Gennady Golovkin|1982||boxer|boksingero|holding middleweight world titles|paghawak ng world title sa middleweight
KEN|Jomo Kenyatta|1897|1978|first president|unang presidente|leading Kenya to independence in 1963|pamumuno sa kalayaan ng Kenya noong 1963
KEN|Wangari Maathai|1940|2011|environmentalist|environmentalist|the Green Belt Movement; she was the first African woman to win the Nobel Peace Prize, in 2004|Green Belt Movement; siya ang unang babaeng Aprikanong nanalo ng Nobel Peace Prize, noong 2004
KEN|Eliud Kipchoge|1984||marathon runner|mananakbo ng marathon|two Olympic marathon golds and the first marathon run under two hours, in 2019|dalawang ginto sa marathon ng Olympics at unang marathon na wala pang dalawang oras, noong 2019
KIR|Ieremia Tabai|1950||first president|unang presidente|leading Kiribati at independence in 1979|pamumuno sa Kiribati sa kalayaan noong 1979
KWT|Abdullah Al-Salim Al-Sabah|1895|1965|emir|emir|leading Kuwait to independence in 1961 and setting up its parliament|pamumuno sa kalayaan ng Kuwait noong 1961 at pagtatatag ng parlamento nito
KGZ|Chinghiz Aitmatov|1928|2008|writer|manunulat|novels like "Jamilia"|mga nobelang gaya ng "Jamilia"
KGZ|Kurmanjan Datka|1811|1907|stateswoman|estadista|leading the Alay Kyrgyz people in the 19th century; called the "Queen of the South"|pamumuno sa mga Kyrgyz ng Alay noong ika-19 siglo; tinawag na "Reyna ng Timog"
LAO|Fa Ngum|1316|1393|king|hari|founding the Lan Xang kingdom in 1353|pagtatag ng kaharian ng Lan Xang noong 1353
LAO|Kaysone Phomvihane|1920|1992|revolutionary leader|rebolusyonaryong pinuno|founding the Lao People's Democratic Republic in 1975|pagtatag ng Lao People's Democratic Republic noong 1975
LVA|Mikhail Baryshnikov|1948||dancer|mananayaw|being one of the greatest ballet dancers; he was born in Riga|pagiging isa sa pinakamahusay na mananayaw ng balete; ipinanganak siya sa Riga
LVA|Krišjānis Barons|1835|1923|folklorist|folklorist|collecting about 200,000 Latvian folk songs (dainas)|pagkolekta ng mga 200,000 katutubong awit ng Latvia (dainas)
LBN|Khalil Gibran|1883|1931|writer and artist|manunulat at pintor|"The Prophet"|"The Prophet"
LBN|Fairuz|1934||singer|mang-aawit|being one of the most famous voices in the Arab world|pagiging isa sa pinakasikat na boses sa mundong Arabo
LSO|Moshoeshoe I|c1786|1870|king|hari|founding the Basotho nation in the 1820s|pagtatag ng bansang Basotho noong 1820s
LBR|Ellen Johnson Sirleaf|1938||president|presidente|being Africa's first elected woman president; she shared the 2011 Nobel Peace Prize|pagiging unang inihalal na babaeng presidente sa Africa; kahati siya sa Nobel Peace Prize noong 2011
LBR|George Weah|1966||football player and president|manlalaro ng football at presidente|winning the 1995 Ballon d'Or and serving as president from 2018 to 2024|pagkapanalo ng 1995 Ballon d'Or at pagiging presidente mula 2018 hanggang 2024
LBR|Leymah Gbowee|1972||peace activist|aktibista para sa kapayapaan|leading women's protests that helped end the civil war; she shared the 2011 Nobel Peace Prize|pamumuno sa protesta ng kababaihan na tumulong tapusin ang digmaang sibil; kahati siya sa Nobel Peace Prize noong 2011
LBY|Omar Mukhtar|1858|1931|resistance leader|pinuno ng paglaban|leading resistance against Italian rule; called the "Lion of the Desert"|pamumuno sa paglaban sa pamumuno ng Italya; tinawag na "Leon ng Disyerto"
LBY|Muammar Gaddafi|1942|2011|ruler|pinuno|ruling Libya from 1969 until he was overthrown and killed in 2011|pamumuno sa Libya mula 1969 hanggang mapatalsik at mapatay noong 2011
LIE|Tina Weirather|1989||alpine skier|alpine skier|winning an Olympic bronze medal in 2018|pagkapanalo ng tansong medalya sa Olympics noong 2018
LTU|Vytautas the Great|c1350|1430|grand duke|grand duke|ruling Lithuania at its largest|pamumuno sa Lithuania sa pinakamalaking lawak nito
LTU|Arvydas Sabonis|1964||basketball player|manlalaro ng basketball|winning Olympic gold in 1988 and playing in the NBA|pagkapanalo ng ginto sa Olympics noong 1988 at paglalaro sa NBA
LTU|Vytautas Landsbergis|1932||politician|pulitiko|leading Lithuania's declaration of independence from the Soviet Union in 1990|pamumuno sa pagdeklara ng kalayaan ng Lithuania mula Soviet Union noong 1990
LUX|Robert Schuman|1886|1963|statesman|estadista|the 1950 plan that began the European Union; he was born in Luxembourg|ang planong 1950 na nagsimula sa European Union; ipinanganak siya sa Luxembourg
LUX|Grand Duchess Charlotte|1896|1985|grand duchess|grand duchess|leading Luxembourg in exile during World War II|pamumuno sa Luxembourg habang nasa exile noong World War II
MDG|Ranavalona I|c1778|1861|queen|reyna|ruling Madagascar and resisting European influence|pamumuno sa Madagascar at paglaban sa impluwensiya ng Europa
MDG|Philibert Tsiranana|1912|1978|first president|unang presidente|leading Madagascar at independence in 1960|pamumuno sa Madagascar sa kalayaan noong 1960
MWI|Hastings Banda|1898|1997|first president|unang presidente|leading Malawi from independence in 1964 to 1994|pamumuno sa Malawi mula kalayaan noong 1964 hanggang 1994
MWI|Joyce Banda|1950||president|presidente|being Malawi's first woman president, from 2012 to 2014|pagiging unang babaeng presidente ng Malawi, mula 2012 hanggang 2014
MYS|Tunku Abdul Rahman|1903|1990|first prime minister|unang punong ministro|leading Malaya to independence in 1957; called the "Father of Independence"|pamumuno sa kalayaan ng Malaya noong 1957; tinawag na "Ama ng Kalayaan"
MYS|Mahathir Mohamad|1925||prime minister|punong ministro|leading Malaysia twice, from 1981 to 2003 and from 2018 to 2020|pamumuno sa Malaysia nang dalawang beses, mula 1981 hanggang 2003 at mula 2018 hanggang 2020
MYS|Michelle Yeoh|1962||actress|aktres|being the first Asian woman to win the Oscar for Best Actress, in 2023|pagiging unang babaeng Asyano na nanalo ng Oscar bilang Best Actress, noong 2023
MYS|Lee Chong Wei|1982||badminton player|manlalaro ng badminton|being world number one for 349 weeks and winning three Olympic silvers|pagiging world number one nang 349 linggo at pagkapanalo ng tatlong pilak sa Olympics
MDV|Mohamed Amin Didi|1910|1954|first president|unang presidente|becoming the first president of the Maldives in 1953|pagiging unang presidente ng Maldives noong 1953
MDV|Mohamed Nasheed|1967||president|presidente|being the first democratically elected president (2008) and campaigning on climate change|pagiging unang presidenteng nahalal sa demokratikong paraan (2008) at pagtataguyod laban sa climate change
MLI|Mansa Musa|c1280|1337|emperor|emperador|ruling the Mali Empire and his famous wealth and pilgrimage to Mecca|pamumuno sa Imperyong Mali at sikat na kayamanan at paglalakbay sa Mecca
MLI|Salif Keita|1949||singer|mang-aawit|being called the "Golden Voice of Africa"|pagiging tinaguriang "Ginintuang Boses ng Africa"
MLI|Ali Farka Touré|1939|2006|guitarist|gitarista|desert blues music|musikang desert blues
MLT|Dom Mintoff|1916|2012|prime minister|punong ministro|leading Malta to become a republic in 1974|pamumuno sa Malta sa pagiging republika noong 1974
MLT|Edward de Bono|1933|2021|thinker|palaisip|the idea of "lateral thinking"|ideyang "lateral thinking"
MHL|Amata Kabua|1928|1996|first president|unang presidente|leading the Marshall Islands from 1979 to 1996|pamumuno sa Marshall Islands mula 1979 hanggang 1996
MRT|Moktar Ould Daddah|1924|2003|first president|unang presidente|leading Mauritania at independence in 1960|pamumuno sa Mauritania sa kalayaan noong 1960
MUS|Seewoosagur Ramgoolam|1900|1985|first prime minister|unang punong ministro|leading Mauritius to independence in 1968; called the "Father of the Nation"|pamumuno sa kalayaan ng Mauritius noong 1968; tinawag na "Ama ng Bansa"
MEX|Frida Kahlo|1907|1954|painter|pintor|self-portraits and Mexican folk art|mga self-portrait at katutubong sining ng Mexico
MEX|Benito Juárez|1806|1872|president|presidente|reforms and resisting French occupation; he was Mexico's first Indigenous president|mga reporma at paglaban sa pananakop ng France; siya ang unang katutubong presidente ng Mexico
MEX|Miguel Hidalgo|1753|1811|priest and independence leader|pari at pinuno ng kalayaan|starting Mexico's war of independence in 1810|pagsisimula ng digmaan ng Mexico para sa kalayaan noong 1810
MEX|Octavio Paz|1914|1998|poet|makata|winning the 1990 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 1990
FSM|Tosiwo Nakayama|1931|2007|first president|unang presidente|leading the Federated States of Micronesia from 1979 to 1987|pamumuno sa Federated States of Micronesia mula 1979 hanggang 1987
MDA|Stephen the Great|c1433|1504|prince of Moldavia|prinsipe ng Moldavia|defending Moldavia against the Ottoman Empire|pagtatanggol sa Moldavia laban sa Imperyong Ottoman
MDA|Maria Bieșu|1935|2012|opera singer|mang-aawit ng opera|famous roles like Madama Butterfly|sikat na papel gaya ni Madama Butterfly
MCO|Grace Kelly|1929|1982|actress and princess|aktres at prinsesa|Hollywood films and becoming Princess of Monaco in 1956|mga pelikula sa Hollywood at pagiging Prinsesa ng Monaco noong 1956
MCO|Charles Leclerc|1997||racing driver|race car driver|racing for Ferrari in Formula One|pakikipagkarera para sa Ferrari sa Formula One
MNG|Genghis Khan|c1162|1227|founder of the Mongol Empire|tagapagtatag ng Imperyong Mongol|uniting the Mongols and building the largest land empire in history|pagbubuklod sa mga Mongol at pagbuo ng pinakamalaking imperyo sa lupa sa kasaysayan
MNG|Kublai Khan|1215|1294|emperor|emperador|founding the Yuan dynasty in China|pagtatag ng dinastiyang Yuan sa Tsina
MNE|Petar II Petrović-Njegoš|1813|1851|prince-bishop and poet|prinsipe-obispo at makata|the epic poem "The Mountain Wreath"|epikong tula na "The Mountain Wreath"
MAR|Ibn Battuta|1304|1369|traveler|manlalakbay|traveling about 120,000 km across Africa and Asia and writing about it|paglalakbay nang mga 120,000 km sa Africa at Asya at pagsulat tungkol dito
MAR|Fatima al-Fihri|c800|880|founder|tagapagtatag|founding al-Qarawiyyin in Fez, often called the oldest existing university|pagtatag ng al-Qarawiyyin sa Fez, madalas tawaging pinakamatandang umiiral na unibersidad
MAR|Achraf Hakimi|1998||football player|manlalaro ng football|helping Morocco reach the 2022 World Cup semifinal, a first for Africa|pagtulong sa Morocco na umabot sa semifinal ng 2022 World Cup, una para sa Africa
MOZ|Samora Machel|1933|1986|first president|unang presidente|leading Mozambique at independence in 1975|pamumuno sa Mozambique sa kalayaan noong 1975
MOZ|Eusébio|1942|2014|football player|manlalaro ng football|starring for Portugal and Benfica; he was born in Mozambique|pagiging bituin ng Portugal at Benfica; ipinanganak siya sa Mozambique
MOZ|Graça Machel|1945||politician and activist|pulitiko at aktibista|work for children's rights; she married both Samora Machel and Nelson Mandela|trabaho para sa karapatan ng bata; naging asawa siya nina Samora Machel at Nelson Mandela
MMR|Aung San|1915|1947|independence leader|pinuno ng kalayaan|leading Burma toward independence; he is the "Father of the Nation"|pamumuno sa Burma patungo sa kalayaan; siya ang "Ama ng Bansa"
MMR|Aung San Suu Kyi|1945||politician|pulitiko|leading the democracy movement; she won the 1991 Nobel Peace Prize and was detained after the 2021 coup|pamumuno sa kilusan para sa demokrasya; nanalo siya ng Nobel Peace Prize noong 1991 at ikinulong matapos ang kudeta noong 2021
MMR|U Thant|1909|1974|diplomat|diplomat|serving as UN Secretary-General from 1961 to 1971|pagiging UN Secretary-General mula 1961 hanggang 1971
NAM|Sam Nujoma|1929|2025|first president|unang presidente|leading Namibia to independence in 1990; he is called the "Founding Father"|pamumuno sa kalayaan ng Namibia noong 1990; tinawag siyang "Founding Father"
NAM|Frankie Fredericks|1967||sprinter|mananakbo|winning four Olympic silver medals|pagkapanalo ng apat na pilak sa Olympics
NRU|Hammer DeRoburt|1922|1992|first president|unang presidente|leading Nauru to independence in 1968|pamumuno sa kalayaan ng Nauru noong 1968
NPL|Tenzing Norgay|1914|1986|mountaineer|mountaineer|being one of the first two people to reach the top of Everest, in 1953|pagiging isa sa unang dalawang taong nakarating sa tuktok ng Everest, noong 1953
NPL|Prithvi Narayan Shah|1723|1775|king|hari|unifying Nepal in the 18th century|pagbubuklod sa Nepal noong ika-18 siglo
NPL|Gautama Buddha|c-563|-483|founder of Buddhism|tagapagtatag ng Budismo|teachings on ending suffering; he was born in Lumbini, now in Nepal|mga aral tungkol sa pagwawakas ng pagdurusa; ipinanganak siya sa Lumbini, na nasa Nepal ngayon
NLD|Rembrandt|1606|1669|painter|pintor|"The Night Watch" and his self-portraits|"The Night Watch" at mga self-portrait niya
NLD|Vincent van Gogh|1853|1890|painter|pintor|"The Starry Night" and "Sunflowers"|"The Starry Night" at "Sunflowers"
NLD|Anne Frank|1929|1945|diarist|manunulat ng talaarawan|her diary written while hiding from the Nazis in Amsterdam|talaarawang isinulat habang nagtatago mula sa Nazi sa Amsterdam
NLD|Johan Cruyff|1947|2016|football player and coach|manlalaro at coach ng football|"Total Football"|"Total Football"
NZL|Edmund Hillary|1919|2008|mountaineer|mountaineer|reaching the top of Everest with Tenzing Norgay in 1953|pag-abot sa tuktok ng Everest kasama si Tenzing Norgay noong 1953
NZL|Ernest Rutherford|1871|1937|physicist|physicist|discovering the atomic nucleus; he won the 1908 Nobel Prize in Chemistry|pagtuklas ng nucleus ng atom; nanalo siya ng Nobel sa Chemistry noong 1908
NZL|Kate Sheppard|1847|1934|suffragist|suffragist|leading the campaign that made New Zealand the first country to let women vote, in 1893|pamumuno sa kampanya na ginawang unang bansa ang New Zealand na nagpaboto sa babae, noong 1893
NIC|Rubén Darío|1867|1916|poet|makata|founding the modernismo movement in Spanish poetry|pagtatag ng kilusang modernismo sa tulang Espanyol
NIC|Augusto César Sandino|1895|1934|rebel leader|pinuno ng rebelde|fighting the US occupation of Nicaragua in the 1920s and 1930s|paglaban sa pananakop ng US sa Nicaragua noong 1920s at 1930s
NER|Hamani Diori|1916|1989|first president|unang presidente|leading Niger at independence in 1960|pamumuno sa Niger sa kalayaan noong 1960
NGA|Chinua Achebe|1930|2013|novelist|nobelista|"Things Fall Apart"|"Things Fall Apart"
NGA|Wole Soyinka|1934||playwright|manunulat ng dula|being the first African to win the Nobel Prize in Literature, in 1986|pagiging unang Aprikanong nanalo ng Nobel sa Literatura, noong 1986
NGA|Fela Kuti|1938|1997|musician|musikero|creating Afrobeat music|paglikha ng musikang Afrobeat
NGA|Nnamdi Azikiwe|1904|1996|first president|unang presidente|leading Nigeria's independence movement|pamumuno sa kilusan para sa kalayaan ng Nigeria
NGA|Chimamanda Ngozi Adichie|1977||novelist|nobelista|"Half of a Yellow Sun" and the talk "We Should All Be Feminists"|"Half of a Yellow Sun" at ang talk na "We Should All Be Feminists"
PRK|Kim Il Sung|1912|1994|founding leader|tagapagtatag na pinuno|founding North Korea in 1948 and ruling until 1994|pagtatag ng Hilagang Korea noong 1948 at pamumuno hanggang 1994
MKD|Goce Delčev|1872|1903|revolutionary|rebolusyonaryo|leading the fight against Ottoman rule in Macedonia|pamumuno sa laban sa pamumuno ng Ottoman sa Macedonia
NOR|Roald Amundsen|1872|1928|explorer|manggagalugad|leading the first expedition to reach the South Pole, in 1911|pamumuno sa unang ekspedisyong nakarating sa South Pole, noong 1911
NOR|Edvard Munch|1863|1944|painter|pintor|"The Scream"|"The Scream"
NOR|Henrik Ibsen|1828|1906|playwright|manunulat ng dula|"A Doll's House"|"A Doll's House"
NOR|Fridtjof Nansen|1861|1930|explorer and humanitarian|manggagalugad at humanitarian|Arctic exploration and helping refugees; he won the 1922 Nobel Peace Prize|paggalugad sa Arctic at pagtulong sa mga refugee; nanalo siya ng Nobel Peace Prize noong 1922
OMN|Qaboos bin Said|1940|2020|sultan|sultan|modernizing Oman during his reign from 1970 to 2020|pagpapaunlad sa Oman sa paghahari niya mula 1970 hanggang 2020
OMN|Ahmad ibn Majid|c1432|1500|navigator|nabigador|Arab navigation guides for the Indian Ocean|mga gabay sa paglalayag ng Arabo sa Indian Ocean
PAK|Muhammad Ali Jinnah|1876|1948|founder|tagapagtatag|leading the creation of Pakistan in 1947; called "Quaid-e-Azam" (Great Leader)|pamumuno sa paglikha ng Pakistan noong 1947; tinawag na "Quaid-e-Azam" (Dakilang Pinuno)
PAK|Allama Iqbal|1877|1938|poet and philosopher|makata at pilosopo|poems in Urdu and Persian and the idea of a Muslim homeland|mga tula sa Urdu at Persian at ideya ng tahanan para sa mga Muslim
PAK|Malala Yousafzai|1997||education activist|aktibista para sa edukasyon|campaigning for girls' education; she became the youngest Nobel Peace Prize winner in 2014|pagtataguyod ng edukasyon ng batang babae; siya ang pinakabatang nanalo ng Nobel Peace Prize noong 2014
PAK|Abdul Sattar Edhi|1928|2016|humanitarian|humanitarian|founding the Edhi Foundation, a huge charity network|pagtatag ng Edhi Foundation, malaking network ng kawanggawa
PLW|Haruo Remeliik|1933|1985|first president|unang presidente|becoming Palau's first president in 1981|pagiging unang presidente ng Palau noong 1981
PSE|Yasser Arafat|1929|2004|Palestinian leader|pinunong Palestino|leading the Palestine Liberation Organization; he shared the 1994 Nobel Peace Prize|pamumuno sa Palestine Liberation Organization; kahati siya sa Nobel Peace Prize noong 1994
PSE|Mahmoud Darwish|1941|2008|poet|makata|being called the national poet of Palestine|pagiging tinaguriang pambansang makata ng Palestine
PSE|Edward Said|1935|2003|scholar|iskolar|the book "Orientalism"; he was born in Jerusalem|ang aklat na "Orientalism"; ipinanganak siya sa Jerusalem
PAN|Omar Torrijos|1929|1981|leader|pinuno|the 1977 treaties that returned the Panama Canal to Panama|ang mga kasunduan noong 1977 na nagbalik sa Panama Canal sa Panama
PAN|Rubén Blades|1948||singer and actor|mang-aawit at aktor|salsa music with social themes|musikang salsa na may temang panlipunan
PNG|Michael Somare|1936|2021|first prime minister|unang punong ministro|leading Papua New Guinea to independence in 1975; called the "Father of the Nation"|pamumuno sa kalayaan ng Papua New Guinea noong 1975; tinawag na "Ama ng Bansa"
PRY|Augusto Roa Bastos|1917|2005|novelist|nobelista|"I, the Supreme"|"I, the Supreme"
PRY|José Gaspar Rodríguez de Francia|1766|1840|ruler|pinuno|leading Paraguay after independence in 1811|pamumuno sa Paraguay pagkatapos ng kalayaan noong 1811
PER|Túpac Amaru II|1738|1781|rebel leader|pinuno ng rebelde|leading a great Indigenous uprising against Spanish rule in 1780|pamumuno sa malaking pag-aalsa ng katutubo laban sa Espanya noong 1780
PER|Mario Vargas Llosa|1936|2025|novelist|nobelista|winning the 2010 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 2010
PER|Pachacuti|1418|1471|Inca emperor|emperador ng Inca|expanding the Inca Empire; Machu Picchu is thought to have been built for him|pagpapalawak ng Imperyong Inca; pinaniniwalaang ipinatayo para sa kanya ang Machu Picchu
PHL|José Rizal|1861|1896|writer and reformist|manunulat at repormista|the novels "Noli Me Tángere" and "El Filibusterismo"|mga nobelang "Noli Me Tángere" at "El Filibusterismo"
PHL|Andrés Bonifacio|1863|1897|revolutionary|rebolusyonaryo|founding the Katipunan and starting the 1896 revolution against Spain|pagtatag ng Katipunan at pagsisimula ng rebolusyon laban sa Espanya noong 1896
PHL|Manny Pacquiao|1978||boxer and politician|boksingero at pulitiko|being the only boxer to win world titles in eight weight divisions; he was a senator from 2016 to 2022|pagiging tanging boksingerong nanalo ng world title sa walong timbang; naging senador siya mula 2016 hanggang 2022
PHL|Hidilyn Diaz|1991||weightlifter|weightlifter|winning the Philippines' first Olympic gold medal, in Tokyo in 2021|pagkapanalo ng unang gintong medalya ng Pilipinas sa Olympics, sa Tokyo noong 2021
PHL|Carlos Yulo|2000||gymnast|gymnast|winning two Olympic gold medals in Paris in 2024|pagkapanalo ng dalawang gintong medalya sa Olympics sa Paris noong 2024
POL|Nicolaus Copernicus|1473|1543|astronomer|astronomo|the idea that the Earth moves around the sun|ideyang umiikot ang Mundo sa araw
POL|Frédéric Chopin|1810|1849|composer and pianist|kompositor at pianista|piano music like nocturnes and polonaises|musikang piano gaya ng nocturne at polonaise
POL|Pope John Paul II|1920|2005|pope|Santo Papa|being the first non-Italian pope in 455 years (1978–2005); he is now a saint|pagiging unang hindi Italyanong papa sa loob ng 455 taon (1978–2005); santo na siya ngayon
POL|Lech Wałęsa|1943||labor leader and president|pinuno ng manggagawa at presidente|leading the Solidarity movement; he won the 1983 Nobel Peace Prize|pamumuno sa kilusang Solidarity; nanalo siya ng Nobel Peace Prize noong 1983
PRT|Vasco da Gama|1469|1524|explorer|manggagalugad|sailing from Europe to India around Africa in 1498|paglalayag mula Europa papuntang India paikot sa Africa noong 1498
PRT|Ferdinand Magellan|1480|1521|explorer|manggagalugad|leading the first voyage around the world; he was killed in Mactan in 1521|pamumuno sa unang paglalayag paikot sa mundo; napatay siya sa Mactan noong 1521
PRT|Cristiano Ronaldo|1985||football player|manlalaro ng football|being the top scorer in men's international football history|pagiging pinakamaraming gol sa kasaysayan ng internasyonal na football ng kalalakihan
PRT|Luís de Camões|1524|1580|poet|makata|the epic "The Lusiads"|ang epikong "The Lusiads"
QAT|Jassim bin Mohammed Al Thani|c1825|1913|founder|tagapagtatag|founding the modern state of Qatar|pagtatag ng makabagong estado ng Qatar
QAT|Mutaz Essa Barshim|1991||high jumper|high jumper|sharing the 2020 Olympic high jump gold|pagkakahati sa ginto ng high jump sa 2020 Olympics
ROU|Nadia Comăneci|1961||gymnast|gymnast|scoring the first perfect 10 in Olympic gymnastics, in 1976|pagkuha ng unang perpektong 10 sa gymnastics sa Olympics, noong 1976
ROU|Constantin Brâncuși|1876|1957|sculptor|eskultor|modern sculptures like "Bird in Space"|makabagong eskultura gaya ng "Bird in Space"
ROU|Vlad the Impaler|c1428|1477|prince of Wallachia|prinsipe ng Wallachia|fighting the Ottomans; he inspired the name of Dracula|pakikipaglaban sa Ottoman; siya ang pinagmulan ng pangalan ni Dracula
RUS|Peter the Great|1672|1725|tsar|tsar|modernizing Russia and founding Saint Petersburg|pagpapaunlad sa Russia at pagtatag ng Saint Petersburg
RUS|Leo Tolstoy|1828|1910|novelist|nobelista|"War and Peace" and "Anna Karenina"|"War and Peace" at "Anna Karenina"
RUS|Yuri Gagarin|1934|1968|cosmonaut|cosmonaut|becoming the first human in space, in 1961|pagiging unang tao sa kalawakan, noong 1961
RUS|Dmitri Mendeleev|1834|1907|chemist|chemist|creating the periodic table of elements|paglikha ng periodic table ng mga elemento
RUS|Pyotr Ilyich Tchaikovsky|1840|1893|composer|kompositor|"Swan Lake" and "The Nutcracker"|"Swan Lake" at "The Nutcracker"
RWA|Paul Rusesabagina|1954||hotel manager|hotel manager|sheltering over 1,200 people during the 1994 genocide, as told in the film "Hotel Rwanda"|pagkupkop sa lampas 1,200 tao sa genocide noong 1994, ikinuwento sa pelikulang "Hotel Rwanda"
RWA|Agathe Uwilingiyimana|1953|1994|prime minister|punong ministro|being Rwanda's first woman prime minister; she was killed at the start of the 1994 genocide|pagiging unang babaeng punong ministro ng Rwanda; pinatay siya sa simula ng genocide noong 1994
KNA|Robert Bradshaw|1916|1978|labor leader|pinuno ng manggagawa|leading the islands toward independence; he is the first National Hero|pamumuno sa mga pulo patungo sa kalayaan; siya ang unang National Hero
KNA|Kim Collins|1976||sprinter|mananakbo|winning the 100 m world title in 2003|pagkapanalo ng world title sa 100 m noong 2003
LCA|Derek Walcott|1930|2017|poet|makata|winning the 1992 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 1992
LCA|Arthur Lewis|1915|1991|economist|ekonomista|winning the 1979 Nobel Prize in Economics|pagkapanalo ng Nobel sa Economics noong 1979
LCA|Julien Alfred|2001||sprinter|mananakbo|winning Saint Lucia's first Olympic gold, in the 100 m in 2024|pagkapanalo ng unang ginto ng Saint Lucia sa Olympics, sa 100 m noong 2024
VCT|Joseph Chatoyer||1795|Garifuna chief|pinunong Garifuna|resisting British rule; he is the national hero|paglaban sa pamumuno ng British; siya ang pambansang bayani
WSM|Fiamē Naomi Mataʻafa|1957||prime minister|punong ministro|being Samoa's first woman prime minister, from 2021 to 2025|pagiging unang babaeng punong ministro ng Samoa, mula 2021 hanggang 2025
SMR|Saint Marinus|||—|—|—|—
STP|Manuel Pinto da Costa|1937||first president|unang presidente|leading São Tomé and Príncipe at independence in 1975|pamumuno sa São Tomé and Príncipe sa kalayaan noong 1975
SAU|Abdulaziz Ibn Saud|1875|1953|founder|tagapagtatag|founding Saudi Arabia in 1932|pagtatag ng Saudi Arabia noong 1932
SAU|Prophet Muhammad|c570|632|founder of Islam|tagapagtatag ng Islam|receiving the Quran according to Islamic belief; he was born in Mecca|pagtanggap ng Quran ayon sa paniniwalang Islam; ipinanganak siya sa Mecca
SEN|Léopold Sédar Senghor|1906|2001|poet and first president|makata at unang presidente|the Négritude movement and leading Senegal from 1960 to 1980|kilusang Négritude at pamumuno sa Senegal mula 1960 hanggang 1980
SEN|Youssou N'Dour|1959||singer|mang-aawit|mbalax music and the song "7 Seconds"|musikang mbalax at ang awit na "7 Seconds"
SEN|Sadio Mané|1992||football player|manlalaro ng football|leading Senegal to the 2021 Africa Cup of Nations title|pamumuno sa Senegal sa pagkapanalo sa 2021 Africa Cup of Nations
SRB|Novak Djokovic|1987||tennis player|manlalaro ng tennis|winning a record number of Grand Slam men's singles titles|pagkapanalo ng rekord na bilang ng Grand Slam sa men's singles
SRB|Nikola Jokić|1995||basketball player|manlalaro ng basketball|winning several NBA MVP awards and the 2023 NBA title|pagkapanalo ng ilang NBA MVP at ng 2023 NBA title
SRB|Mihajlo Pupin|1858|1935|physicist and inventor|physicist at imbentor|improving long-distance telephone lines|pagpapahusay ng mahahabang linya ng telepono
SYC|France-Albert René|1935|2019|president|presidente|leading Seychelles from 1977 to 2004|pamumuno sa Seychelles mula 1977 hanggang 2004
SLE|Sengbe Pieh|c1814|1879|leader of a slave-ship revolt|pinuno ng pag-aalsa sa barko ng alipin|leading the 1839 revolt on the ship La Amistad|pamumuno sa pag-aalsa sa barkong La Amistad noong 1839
SLE|Milton Margai|1895|1964|first prime minister|unang punong ministro|leading Sierra Leone to independence in 1961|pamumuno sa kalayaan ng Sierra Leone noong 1961
SGP|Lee Kuan Yew|1923|2015|first prime minister|unang punong ministro|leading Singapore from 1959 to 1990 and building its economy|pamumuno sa Singapore mula 1959 hanggang 1990 at pagpapaunlad ng ekonomiya nito
SGP|Joseph Schooling|1995||swimmer|manlalangoy|winning Singapore's first Olympic gold, in 2016|pagkapanalo ng unang ginto ng Singapore sa Olympics, noong 2016
SVK|Milan Rastislav Štefánik|1880|1919|astronomer and general|astronomo at heneral|co-founding Czechoslovakia in 1918|pagtulong sa pagtatag ng Czechoslovakia noong 1918
SVK|Peter Sagan|1990||cyclist|siklista|winning three road world championships in a row|pagkapanalo ng tatlong sunod na road world championship
SVN|Jože Plečnik|1872|1957|architect|arkitekto|shaping the look of Ljubljana|paghubog sa itsura ng Ljubljana
SVN|Luka Dončić|1999||basketball player|manlalaro ng basketball|being an NBA star|pagiging bituin sa NBA
SVN|Melania Trump|1970||first lady|first lady|being the first lady of the United States; she was born in Slovenia|pagiging first lady ng Estados Unidos; ipinanganak siya sa Slovenia
SLB|Peter Kenilorea|1943|2016|first prime minister|unang punong ministro|leading the Solomon Islands at independence in 1978|pamumuno sa Solomon Islands sa kalayaan noong 1978
SOM|Mohammed Abdullah Hassan|1856|1920|religious and military leader|pinunong panrelihiyon at militar|resisting British, Italian and Ethiopian forces for 20 years|paglaban sa puwersang British, Italyano at Ethiopian nang 20 taon
SOM|Mo Farah|1983||long-distance runner|mananakbo|winning four Olympic golds for Britain; he was born in Somalia|pagkapanalo ng apat na ginto sa Olympics para sa Britain; ipinanganak siya sa Somalia
ZAF|Nelson Mandela|1918|2013|first democratically elected president|unang presidenteng nahalal sa demokratikong paraan|fighting apartheid, 27 years in prison and the 1993 Nobel Peace Prize|paglaban sa apartheid, 27 taon sa kulungan at Nobel Peace Prize noong 1993
ZAF|Desmond Tutu|1931|2021|archbishop|arsobispo|opposing apartheid; he won the 1984 Nobel Peace Prize|pagtutol sa apartheid; nanalo siya ng Nobel Peace Prize noong 1984
ZAF|Shaka Zulu|c1787|1828|king|hari|building the Zulu kingdom|pagbuo ng kaharian ng Zulu
ZAF|Elon Musk|1971||businessman|negosyante|Tesla and SpaceX; he was born in Pretoria|Tesla at SpaceX; ipinanganak siya sa Pretoria
KOR|King Sejong the Great|1397|1450|king|hari|creating Hangul, the Korean alphabet, in 1443|paglikha ng Hangul, ang alpabeto ng Korea, noong 1443
KOR|Yi Sun-sin|1545|1598|admiral|admiral|defeating Japanese fleets with "turtle ships" in the 1590s|pagtalo sa mga plota ng Hapon gamit ang "turtle ship" noong 1590s
KOR|Ban Ki-moon|1944||diplomat|diplomat|serving as UN Secretary-General from 2007 to 2016|pagiging UN Secretary-General mula 2007 hanggang 2016
KOR|Han Kang|1970||novelist|nobelista|"The Vegetarian"; she won the 2024 Nobel Prize in Literature|"The Vegetarian"; nanalo siya ng Nobel sa Literatura noong 2024
SSD|John Garang|1945|2005|rebel leader|pinuno ng rebelde|leading the movement that led to South Sudan's independence|pamumuno sa kilusang humantong sa kalayaan ng South Sudan
SSD|Manute Bol|1962|2010|basketball player|manlalaro ng basketball|being one of the tallest NBA players, about 2.31 m|pagiging isa sa pinakamatangkad sa NBA, mga 2.31 m
ESP|Miguel de Cervantes|1547|1616|writer|manunulat|"Don Quixote"|"Don Quixote"
ESP|Pablo Picasso|1881|1973|painter|pintor|founding Cubism and painting "Guernica"|pagtatag ng Cubism at pagpinta ng "Guernica"
ESP|Antoni Gaudí|1852|1926|architect|arkitekto|the Sagrada Família in Barcelona|ang Sagrada Família sa Barcelona
ESP|Rafael Nadal|1986||tennis player|manlalaro ng tennis|winning 22 Grand Slam titles, including 14 French Opens|pagkapanalo ng 22 Grand Slam, kasama ang 14 French Open
LKA|Sirimavo Bandaranaike|1916|2000|prime minister|punong ministro|becoming the world's first woman prime minister, in 1960|pagiging unang babaeng punong ministro sa mundo, noong 1960
LKA|Muttiah Muralitharan|1972||cricketer|manlalaro ng cricket|taking the most wickets in Test cricket history|pinakamaraming wicket sa kasaysayan ng Test cricket
LKA|Kumar Sangakkara|1977||cricketer|manlalaro ng cricket|being one of the highest run-scorers in Test cricket and captaining Sri Lanka|pagiging isa sa may pinakamaraming run sa Test cricket at pamumuno sa koponan ng Sri Lanka
SDN|Tayeb Salih|1929|2009|novelist|nobelista|"Season of Migration to the North"|"Season of Migration to the North"
SDN|Mo Ibrahim|1946||businessman|negosyante|founding the mobile company Celtel and a foundation for good governance in Africa|pagtatag ng mobile company na Celtel at foundation para sa mabuting pamamahala sa Africa
SUR|Anton de Kom|1898|1945|writer and activist|manunulat at aktibista|writing against colonialism; he is a national hero|pagsulat laban sa kolonyalismo; pambansang bayani siya
SWE|Alfred Nobel|1833|1896|chemist|chemist|inventing dynamite and founding the Nobel Prizes|pag-imbento ng dynamite at pagtatag ng Nobel Prize
SWE|Carl Linnaeus|1707|1778|botanist|botanist|the system of naming living things with two Latin names|sistema ng pagpapangalan sa may buhay gamit ang dalawang Latin na pangalan
SWE|Astrid Lindgren|1907|2002|writer|manunulat|"Pippi Longstocking"|"Pippi Longstocking"
SWE|Greta Thunberg|2003||climate activist|aktibista sa klima|starting the "school strike for climate" in 2018|pagsisimula ng "school strike for climate" noong 2018
CHE|Henri Dunant|1828|1910|humanitarian|humanitarian|founding the Red Cross; he shared the first Nobel Peace Prize, in 1901|pagtatag ng Red Cross; kahati siya sa unang Nobel Peace Prize, noong 1901
CHE|Roger Federer|1981||tennis player|manlalaro ng tennis|winning 20 Grand Slam titles, including a record eight Wimbledons|pagkapanalo ng 20 Grand Slam, kasama ang rekord na walong Wimbledon
CHE|Jean-Jacques Rousseau|1712|1778|philosopher|pilosopo|"The Social Contract"; he was born in Geneva|"The Social Contract"; ipinanganak siya sa Geneva
CHE|Carl Jung|1875|1961|psychiatrist|psychiatrist|founding analytical psychology|pagtatag ng analytical psychology
SYR|Saladin|1137|1193|sultan|sultan|retaking Jerusalem in 1187; he ruled from Damascus|pagbawi sa Jerusalem noong 1187; namuno siya mula Damascus
SYR|Queen Zenobia|c240|274|queen of Palmyra|reyna ng Palmyra|leading a revolt against Rome|pamumuno sa pag-aalsa laban sa Roma
SYR|Nizar Qabbani|1923|1998|poet|makata|Arabic love poetry|tulang Arabo tungkol sa pag-ibig
TJK|Rudaki|c858|941|poet|makata|being called the father of Persian poetry|pagiging tinaguriang ama ng tulang Persian
TJK|Ismoil Somoni|849|907|emir|emir|ruling the Samanid Empire; the national currency is named after him|pamumuno sa Imperyong Samanid; ipinangalan sa kanya ang pera ng bansa
TZA|Julius Nyerere|1922|1999|first president|unang presidente|leading Tanganyika to independence and uniting it with Zanzibar in 1964; called "Mwalimu" (Teacher)|pamumuno sa kalayaan ng Tanganyika at pagsanib nito sa Zanzibar noong 1964; tinawag na "Mwalimu" (Guro)
TZA|Freddie Mercury|1946|1991|singer|mang-aawit|leading the band Queen; he was born in Zanzibar|pamumuno sa bandang Queen; ipinanganak siya sa Zanzibar
TZA|Abdulrazak Gurnah|1948||novelist|nobelista|winning the 2021 Nobel Prize in Literature; he was born in Zanzibar|pagkapanalo ng Nobel sa Literatura noong 2021; ipinanganak siya sa Zanzibar
THA|King Ramkhamhaeng|c1237|1298|king of Sukhothai|hari ng Sukhothai|being credited with creating the Thai alphabet|pagkilala sa kanya bilang lumikha ng alpabetong Thai
THA|King Chulalongkorn (Rama V)|1853|1910|king|hari|modernizing Siam and abolishing slavery|pagpapaunlad ng Siam at pag-aalis ng pang-aalipin
THA|Bhumibol Adulyadej (Rama IX)|1927|2016|king|hari|reigning for 70 years, from 1946 to 2016|paghahari nang 70 taon, mula 1946 hanggang 2016
TLS|Xanana Gusmão|1946||resistance leader and politician|pinuno ng paglaban at pulitiko|leading the fight for independence from Indonesia and becoming the first president in 2002|pamumuno sa laban para sa kalayaan mula Indonesia at pagiging unang presidente noong 2002
TLS|José Ramos-Horta|1949||diplomat and president|diplomat at presidente|sharing the 1996 Nobel Peace Prize for seeking peace for East Timor|pagkakahati sa Nobel Peace Prize noong 1996 dahil sa paghahanap ng kapayapaan para sa East Timor
TGO|Sylvanus Olympio|1902|1963|first president|unang presidente|leading Togo to independence in 1960|pamumuno sa kalayaan ng Togo noong 1960
TGO|Emmanuel Adebayor|1984||football player|manlalaro ng football|being Togo's all-time top scorer|pagiging pinakamaraming gol sa kasaysayan ng Togo
TON|Queen Sālote Tupou III|1900|1965|queen|reyna|ruling Tonga for 47 years|paghahari sa Tonga nang 47 taon
TON|Pita Taufatofua|1983||athlete|atleta|being Tonga's flag bearer at both Summer and Winter Olympics|pagiging tagadala ng bandila ng Tonga sa Summer at Winter Olympics
TTO|Eric Williams|1911|1981|first prime minister|unang punong ministro|leading Trinidad and Tobago to independence in 1962; called the "Father of the Nation"|pamumuno sa kalayaan ng Trinidad and Tobago noong 1962; tinawag na "Ama ng Bansa"
TTO|V. S. Naipaul|1932|2018|writer|manunulat|winning the 2001 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 2001
TTO|Brian Lara|1969||cricketer|manlalaro ng cricket|scoring 400 not out, the highest Test innings|pag-iskor ng 400 not out, pinakamataas na Test innings
TUN|Habib Bourguiba|1903|2000|first president|unang presidente|leading Tunisia to independence in 1956 and expanding women's rights|pamumuno sa kalayaan ng Tunisia noong 1956 at pagpapalawak ng karapatan ng babae
TUN|Ibn Khaldun|1332|1406|historian|historyador|the "Muqaddimah," an early work of history and sociology|ang "Muqaddimah," maagang akda sa kasaysayan at sosyolohiya
TUN|Ons Jabeur|1994||tennis player|manlalaro ng tennis|being the first Arab and African woman to reach a Grand Slam final|pagiging unang babaeng Arabo at Aprikanong umabot sa final ng Grand Slam
TUR|Mustafa Kemal Atatürk|1881|1938|founder and first president|tagapagtatag at unang presidente|founding the Republic of Turkey in 1923|pagtatag ng Republika ng Turkey noong 1923
TUR|Suleiman the Magnificent|1494|1566|sultan|sultan|leading the Ottoman Empire at its height|pamumuno sa Imperyong Ottoman sa rurok nito
TUR|Orhan Pamuk|1952||novelist|nobelista|winning the 2006 Nobel Prize in Literature|pagkapanalo ng Nobel sa Literatura noong 2006
TUR|Aziz Sancar|1946||biochemist|biochemist|research on DNA repair; he shared the 2015 Nobel Prize in Chemistry|pananaliksik sa pag-aayos ng DNA; kahati siya sa Nobel sa Chemistry noong 2015
TKM|Magtymguly Pyragy|1724|1807|poet|makata|being the national poet of Turkmenistan|pagiging pambansang makata ng Turkmenistan
TUV|Toaripi Lauti|1928|2014|first prime minister|unang punong ministro|leading Tuvalu at independence in 1978|pamumuno sa Tuvalu sa kalayaan noong 1978
UGA|Idi Amin|c1925|2003|military ruler|diktador-militar|a brutal rule from 1971 to 1979|malupit na pamumuno mula 1971 hanggang 1979
UGA|Joshua Cheptegei|1996||long-distance runner|mananakbo|winning Olympic gold in the 10,000 m in 2024 and holding world records|pagkapanalo ng ginto sa 10,000 m sa Olympics noong 2024 at paghawak ng world record
UGA|Milton Obote|1925|2005|first prime minister|unang punong ministro|leading Uganda at independence in 1962|pamumuno sa Uganda sa kalayaan noong 1962
UKR|Taras Shevchenko|1814|1861|poet and painter|makata at pintor|being the national poet of Ukraine|pagiging pambansang makata ng Ukraine
UKR|Igor Sikorsky|1889|1972|aviation engineer|aviation engineer|building the first practical helicopter; he was born in Kyiv|paggawa ng unang praktikal na helicopter; ipinanganak siya sa Kyiv
UKR|Andriy Shevchenko|1976||football player|manlalaro ng football|winning the 2004 Ballon d'Or|pagkapanalo ng 2004 Ballon d'Or
ARE|Sheikh Zayed bin Sultan Al Nahyan|1918|2004|founding president|tagapagtatag na presidente|founding the United Arab Emirates in 1971; called the "Father of the Nation"|pagtatag ng United Arab Emirates noong 1971; tinawag na "Ama ng Bansa"
GBR|William Shakespeare|1564|1616|playwright|manunulat ng dula|"Romeo and Juliet" and "Hamlet"|"Romeo and Juliet" at "Hamlet"
GBR|Isaac Newton|1643|1727|physicist and mathematician|physicist at matematiko|the laws of motion and gravity|mga batas ng galaw at gravity
GBR|Charles Darwin|1809|1882|naturalist|naturalista|the theory of evolution by natural selection|teorya ng ebolusyon sa natural selection
GBR|Queen Elizabeth II|1926|2022|queen|reyna|reigning for 70 years, the longest of any British monarch|paghahari nang 70 taon, pinakamatagal sa mga monarkang British
GBR|Winston Churchill|1874|1965|prime minister|punong ministro|leading Britain during World War II|pamumuno sa Britain noong World War II
GBR|The Beatles|||—|—|—|—
USA|George Washington|1732|1799|first president|unang presidente|leading the American Revolution and serving as the first president|pamumuno sa Rebolusyong Amerikano at pagiging unang presidente
USA|Abraham Lincoln|1809|1865|president|presidente|leading the Union in the Civil War and ending slavery|pamumuno sa Union sa Civil War at pagwawakas ng pang-aalipin
USA|Martin Luther King Jr.|1929|1968|civil rights leader|pinuno ng civil rights|the "I Have a Dream" speech and nonviolent protest for equal rights|talumpating "I Have a Dream" at mapayapang protesta para sa pantay na karapatan
USA|Thomas Edison|1847|1931|inventor|imbentor|the practical light bulb and the phonograph|praktikal na bumbilya at phonograph
USA|Neil Armstrong|1930|2012|astronaut|astronaut|becoming the first person to walk on the Moon, in 1969|pagiging unang taong lumakad sa Buwan, noong 1969
URY|José Artigas|1764|1850|independence leader|pinuno ng kalayaan|being the national hero and "father of Uruguayan nationhood"|pagiging pambansang bayani at "ama ng pagkabansa ng Uruguay"
URY|José Mujica|1935|2025|president|presidente|living simply as president (2010–2015) and being called the "world's poorest president"|simpleng pamumuhay bilang presidente (2010–2015) at pagtawag sa kanya na "pinakamahirap na presidente sa mundo"
URY|Luis Suárez|1987||football player|manlalaro ng football|being Uruguay's all-time top scorer|pagiging pinakamaraming gol sa kasaysayan ng Uruguay
UZB|Amir Timur|1336|1405|conqueror|mananakop|founding the Timurid Empire with its capital at Samarkand; he is a national hero|pagtatag ng Imperyong Timurid na ang kabisera ay Samarkand; pambansang bayani siya
UZB|Al-Khwarizmi|c780|850|mathematician|matematiko|founding algebra; the word "algorithm" comes from his name|pagtatag ng algebra; galing sa pangalan niya ang salitang "algorithm"
UZB|Ulugh Beg|1394|1449|astronomer and ruler|astronomo at pinuno|building a great observatory in Samarkand|pagtatayo ng malaking obserbatoryo sa Samarkand
VUT|Walter Lini|1942|1999|first prime minister|unang punong ministro|leading Vanuatu to independence in 1980; called the "Father of the Nation"|pamumuno sa kalayaan ng Vanuatu noong 1980; tinawag na "Ama ng Bansa"
VAT|Saint Peter|||—|—|—|—
VAT|Pope Francis|||—|—|—|—
VEN|Simón Bolívar|||—|—|—|—
VEN|Andrés Bello|1781|1865|scholar and poet|iskolar at makata|a famous grammar of Spanish and Chile's civil code|isang tanyag na gramatika ng Espanyol at civil code ng Chile
VEN|Gustavo Dudamel|1981||conductor|konduktor|leading top orchestras; he came from Venezuela's El Sistema youth music program|pamumuno sa nangungunang orkestra; galing siya sa El Sistema, programang pangmusika ng kabataan sa Venezuela
VEN|Hugo Chávez|1954|2013|president|presidente|leading Venezuela from 1999 to 2013 and his "Bolivarian Revolution"|pamumuno sa Venezuela mula 1999 hanggang 2013 at sa "Bolivarian Revolution" niya
VNM|Ho Chi Minh|1890|1969|revolutionary leader|rebolusyonaryong pinuno|declaring Vietnam's independence in 1945; Saigon was renamed after him|pagdeklara ng kalayaan ng Vietnam noong 1945; ipinangalan sa kanya ang Saigon
VNM|Trưng Sisters|||—|—|—|—
VNM|Võ Nguyên Giáp|1911|2013|general|heneral|winning the Battle of Dien Bien Phu in 1954|pagkapanalo sa Battle of Dien Bien Phu noong 1954
VNM|Nguyễn Du|1766|1820|poet|makata|"The Tale of Kieu," Vietnam's best-known poem|"The Tale of Kieu," ang pinakakilalang tula ng Vietnam
YEM|Queen Arwa|1048|1138|queen|reyna|ruling Yemen for decades in the Sulayhid dynasty|paghahari sa Yemen nang ilang dekada sa dinastiyang Sulayhid
YEM|Tawakkol Karman|1979||activist and journalist|aktibista at mamamahayag|sharing the 2011 Nobel Peace Prize, the first Arab woman to win it|pagkakahati sa Nobel Peace Prize noong 2011, unang babaeng Arabo na nanalo nito
ZMB|Kenneth Kaunda|1924|2021|first president|unang presidente|leading Zambia from independence in 1964 to 1991|pamumuno sa Zambia mula kalayaan noong 1964 hanggang 1991
ZWE|Robert Mugabe|1924|2019|leader|pinuno|ruling Zimbabwe from independence in 1980 until 2017|pamumuno sa Zimbabwe mula kalayaan noong 1980 hanggang 2017
ZWE|Kirsty Coventry|1983||swimmer and sports leader|manlalangoy at pinuno sa isports|winning seven Olympic medals; in 2025 she became the first woman president of the International Olympic Committee|pagkapanalo ng pitong medalya sa Olympics; noong 2025 siya ang naging unang babaeng presidente ng International Olympic Committee
"""

# Grupo o may espesyal na sagot: (ISO, id, pangalan, q_en, q_tl, a_en, a_tl)
GROUPS = [
    ('DOM', 'mirabal_sisters', 'Mirabal sisters', ['Who were the Mirabal sisters?', 'Why is November 25 linked to the Mirabal sisters?'], ['Sino ang magkakapatid na Mirabal?'],
     'Patria, Minerva and María Teresa Mirabal opposed the Trujillo dictatorship in the Dominican Republic and were killed on November 25, 1960. The UN made that date the International Day for the Elimination of Violence against Women.',
     'Tinutulan nina Patria, Minerva at María Teresa Mirabal ang diktadurya ni Trujillo sa Dominican Republic at pinatay sila noong Nobyembre 25, 1960. Ginawa ng UN ang petsang iyon na International Day for the Elimination of Violence against Women.'),
    ('VNM', 'trung_sisters', 'Trưng Sisters', ['Who were the Trưng Sisters?', 'Who were the Trung sisters of Vietnam?'], ['Sino ang magkapatid na Trưng?'],
     'Trưng Trắc and Trưng Nhị led a Vietnamese uprising against Chinese Han rule in the year 40 and ruled for about three years. They are national heroines of Vietnam.',
     'Pinamunuan nina Trưng Trắc at Trưng Nhị ang pag-aalsa ng Vietnam laban sa pamumuno ng Han ng Tsina noong taong 40 at namuno nang mga tatlong taon. Pambansang bayani sila ng Vietnam.'),
    ('GBR', 'the_beatles', 'The Beatles', ['Who were the Beatles?', 'Who were the members of the Beatles?'], ['Sino ang Beatles?', 'Sino-sino ang miyembro ng Beatles?'],
     'The Beatles were a rock band from Liverpool, England (1960–1970): John Lennon, Paul McCartney, George Harrison and Ringo Starr. They are the best-selling music act in history.',
     'Ang Beatles ay rock band mula Liverpool, England (1960–1970): John Lennon, Paul McCartney, George Harrison at Ringo Starr. Sila ang pinakamabentang music act sa kasaysayan.'),
    ('SMR', 'saint_marinus', 'Saint Marinus', ['Who was Saint Marinus?', 'Who founded San Marino?'], ['Sino si Saint Marinus?', 'Sino ang nagtatag ng San Marino?'],
     'By tradition, Saint Marinus, a stonemason from the island of Rab, founded a community on Mount Titano in 301. San Marino is named after him and calls itself the oldest surviving republic.',
     'Ayon sa tradisyon, itinatag ni Saint Marinus, isang kantero mula sa pulo ng Rab, ang isang komunidad sa Bundok Titano noong 301. Ipinangalan sa kanya ang San Marino, na tinatawag ang sarili na pinakamatandang republikang umiiral pa.'),
    ('IRL', 'saint_patrick', 'Saint Patrick', ['Who was Saint Patrick?', 'Why is Saint Patrick\'s Day celebrated?'], ['Sino si Saint Patrick?', 'Bakit ipinagdiriwang ang Saint Patrick\'s Day?'],
     'Saint Patrick was a 5th-century Christian missionary in Ireland and is its patron saint. Saint Patrick\'s Day, March 17, is said to mark his death.',
     'Si Saint Patrick ay misyonerong Kristiyano sa Ireland noong ika-5 siglo at siya ang patron nito. Ang Saint Patrick\'s Day, Marso 17, ay sinasabing araw ng kamatayan niya.'),
    ('VAT', 'saint_peter', 'Saint Peter', ['Who was Saint Peter?', 'Who was the first pope?'], ['Sino si San Pedro?', 'Sino ang unang papa?'],
     'Saint Peter was one of the twelve apostles of Jesus. The Catholic Church counts him as the first pope; St. Peter\'s Basilica in Vatican City is built over his traditional tomb.',
     'Si San Pedro ay isa sa labindalawang apostol ni Hesus. Itinuturing siya ng Simbahang Katoliko na unang papa; nakatayo ang St. Peter\'s Basilica sa Vatican City sa itinuturing na libingan niya.'),
]

# Pambansang bayani / "ama ng bansa" — kung saan malawak na kinikilala (ISO, pangalan, EN, TL)
HEROES = [
    ('USA', 'George Washington', 'George Washington is often called the "Father of His Country" for leading the Revolution and serving as the first president.',
     'Madalas tawaging "Ama ng Kanyang Bansa" si George Washington dahil pinamunuan niya ang Rebolusyon at siya ang unang presidente.'),
    ('IND', 'Mahatma Gandhi', 'Mahatma Gandhi is widely called the "Father of the Nation" in India.', 'Malawak na tinatawag na "Ama ng Bansa" sa India si Mahatma Gandhi.'),
    ('TUR', 'Mustafa Kemal Atatürk', 'Mustafa Kemal Atatürk is the founder of modern Türkiye; his surname means "Father of the Turks."',
     'Si Mustafa Kemal Atatürk ang nagtatag ng makabagong Türkiye; "Ama ng mga Turko" ang ibig sabihin ng apelyido niya.'),
    ('VNM', 'Ho Chi Minh', 'Ho Chi Minh is honored in Vietnam as the founding leader of the modern state and is called "Uncle Ho."',
     'Pinararangalan sa Vietnam si Ho Chi Minh bilang tagapagtatag na pinuno ng makabagong estado at tinatawag na "Tiyo Ho."'),
    ('IDN', 'Sukarno', 'Sukarno, who proclaimed independence in 1945, is honored as Indonesia\'s founding father ("Proclamator").',
     'Pinararangalan si Sukarno, na nagpahayag ng kalayaan noong 1945, bilang founding father ng Indonesia ("Proclamator").'),
    ('SGP', 'Lee Kuan Yew', 'Lee Kuan Yew, Singapore\'s first prime minister, is regarded as its founding father.', 'Itinuturing na founding father ng Singapore si Lee Kuan Yew, ang unang punong ministro nito.'),
    ('MYS', 'Tunku Abdul Rahman', 'Tunku Abdul Rahman is called "Bapa Kemerdekaan" (Father of Independence) in Malaysia.', 'Tinatawag na "Bapa Kemerdekaan" (Ama ng Kalayaan) sa Malaysia si Tunku Abdul Rahman.'),
    ('PAK', 'Muhammad Ali Jinnah', 'Muhammad Ali Jinnah is Pakistan\'s founder, called "Quaid-e-Azam" (Great Leader) and "Father of the Nation."',
     'Si Muhammad Ali Jinnah ang nagtatag ng Pakistan, tinatawag na "Quaid-e-Azam" (Dakilang Pinuno) at "Ama ng Bansa."'),
    ('ZAF', 'Nelson Mandela', 'Nelson Mandela, known as "Madiba," is widely seen as the father of democratic South Africa.',
     'Si Nelson Mandela, kilala bilang "Madiba," ay malawak na itinuturing na ama ng demokratikong South Africa.'),
    ('KEN', 'Jomo Kenyatta', 'Jomo Kenyatta, the first president, is regarded as Kenya\'s founding father.', 'Itinuturing na founding father ng Kenya si Jomo Kenyatta, ang unang presidente.'),
    ('GHA', 'Kwame Nkrumah', 'Kwame Nkrumah, who led Ghana to independence in 1957, is honored as its founder.', 'Pinararangalan bilang tagapagtatag ng Ghana si Kwame Nkrumah, na namuno sa kalayaan nito noong 1957.'),
    ('TZA', 'Julius Nyerere', 'Julius Nyerere is called "Baba wa Taifa" (Father of the Nation) in Tanzania.', 'Tinatawag na "Baba wa Taifa" (Ama ng Bansa) sa Tanzania si Julius Nyerere.'),
    ('VEN', 'Simón Bolívar', 'Simón Bolívar, "El Libertador," is Venezuela\'s national hero; the country\'s official name honors him.',
     'Si Simón Bolívar, "El Libertador," ang pambansang bayani ng Venezuela; nakapangalan sa kanya ang opisyal na pangalan ng bansa.'),
    ('ARG', 'José de San Martín', 'José de San Martín is honored as "Padre de la Patria" (Father of the Nation) in Argentina.', 'Pinararangalan si José de San Martín bilang "Padre de la Patria" (Ama ng Bansa) sa Argentina.'),
    ('CHL', "Bernardo O'Higgins", "Bernardo O'Higgins is honored as a founding father of Chile.", "Pinararangalan si Bernardo O'Higgins bilang founding father ng Chile."),
    ('MEX', 'Miguel Hidalgo', 'Miguel Hidalgo is called the "Father of the Nation" in Mexico for starting the independence war in 1810.',
     'Tinatawag na "Ama ng Bansa" sa Mexico si Miguel Hidalgo dahil sinimulan niya ang digmaan para sa kalayaan noong 1810.'),
    ('CUB', 'José Martí', 'José Martí is Cuba\'s national hero, called the "Apostle of Cuban Independence."', 'Si José Martí ang pambansang bayani ng Cuba, tinatawag na "Apostol ng Kalayaan ng Cuba."'),
    ('HTI', 'Jean-Jacques Dessalines', 'Jean-Jacques Dessalines, who declared independence in 1804, is honored as Haiti\'s founding father.', 'Pinararangalan si Jean-Jacques Dessalines, na nagdeklara ng kalayaan noong 1804, bilang founding father ng Haiti.'),
    ('ITA', 'Giuseppe Garibaldi', 'Giuseppe Garibaldi is honored as a hero of Italian unification, one of the "Fathers of the Fatherland."', 'Pinararangalan si Giuseppe Garibaldi bilang bayani ng pagbubuklod ng Italya, isa sa "Mga Ama ng Bayan."'),
    ('ALB', 'Skanderbeg', 'Skanderbeg is Albania\'s national hero.', 'Si Skanderbeg ang pambansang bayani ng Albania.'),
    ('MMR', 'Aung San', 'General Aung San is honored as the "Father of the Nation" in Myanmar.', 'Pinararangalan si Heneral Aung San bilang "Ama ng Bansa" sa Myanmar.'),
    ('MNG', 'Genghis Khan', 'Genghis Khan is Mongolia\'s national hero and the founder of the Mongol Empire.', 'Si Genghis Khan ang pambansang bayani ng Mongolia at nagtatag ng Imperyong Mongol.'),
    ('UZB', 'Amir Timur', 'Amir Timur is honored as Uzbekistan\'s national hero.', 'Pinararangalan si Amir Timur bilang pambansang bayani ng Uzbekistan.'),
    ('NPL', 'Prithvi Narayan Shah', 'King Prithvi Narayan Shah is honored as the unifier and "father of the nation" of Nepal.', 'Pinararangalan si Haring Prithvi Narayan Shah bilang tagapagbuklod at "ama ng bansa" ng Nepal.'),
    ('BTN', 'Zhabdrung Ngawang Namgyal', 'Zhabdrung Ngawang Namgyal is honored as the unifier of Bhutan.', 'Pinararangalan si Zhabdrung Ngawang Namgyal bilang tagapagbuklod ng Bhutan.'),
    ('PNG', 'Michael Somare', 'Michael Somare is called the "Father of the Nation" in Papua New Guinea.', 'Tinatawag na "Ama ng Bansa" sa Papua New Guinea si Michael Somare.'),
    ('VUT', 'Walter Lini', 'Walter Lini is called the "Father of the Nation" in Vanuatu.', 'Tinatawag na "Ama ng Bansa" sa Vanuatu si Walter Lini.'),
    ('NAM', 'Sam Nujoma', 'Sam Nujoma is officially honored as Namibia\'s "Founding Father."', 'Opisyal na pinararangalan si Sam Nujoma bilang "Founding Father" ng Namibia.'),
    ('ARE', 'Sheikh Zayed bin Sultan Al Nahyan', 'Sheikh Zayed is honored as the "Father of the Nation" of the UAE.', 'Pinararangalan si Sheikh Zayed bilang "Ama ng Bansa" ng UAE.'),
    ('SAU', 'Abdulaziz Ibn Saud', 'King Abdulaziz Ibn Saud is honored as the founder of Saudi Arabia.', 'Pinararangalan si Haring Abdulaziz Ibn Saud bilang nagtatag ng Saudi Arabia.'),
    ('JAM', 'Marcus Garvey', 'Marcus Garvey was the first of Jamaica\'s seven official National Heroes.', 'Si Marcus Garvey ang una sa pitong opisyal na National Hero ng Jamaica.'),
    ('BRB', 'Errol Barrow', 'Errol Barrow is called the "Father of Independence" in Barbados.', 'Tinatawag na "Ama ng Kalayaan" sa Barbados si Errol Barrow.'),
    ('TTO', 'Eric Williams', 'Eric Williams is called the "Father of the Nation" of Trinidad and Tobago.', 'Tinatawag na "Ama ng Bansa" ng Trinidad and Tobago si Eric Williams.'),
    ('URY', 'José Artigas', 'José Artigas is Uruguay\'s national hero.', 'Si José Artigas ang pambansang bayani ng Uruguay.'),
    ('COD', 'Patrice Lumumba', 'Patrice Lumumba is honored as a national hero of the DR Congo.', 'Pinararangalan si Patrice Lumumba bilang pambansang bayani ng DR Congo.'),
    ('BWA', 'Seretse Khama', 'Seretse Khama, the first president, is honored as Botswana\'s founding father.', 'Pinararangalan si Seretse Khama, ang unang presidente, bilang founding father ng Botswana.'),
    ('ZMB', 'Kenneth Kaunda', 'Kenneth Kaunda is honored as Zambia\'s founding father.', 'Pinararangalan si Kenneth Kaunda bilang founding father ng Zambia.'),
    ('CZE', 'Václav Havel', 'Václav Havel is widely honored as the leader of the Velvet Revolution; Tomáš Masaryk is honored as the founder of Czechoslovakia in 1918.',
     'Malawak na pinararangalan si Václav Havel bilang pinuno ng Velvet Revolution; si Tomáš Masaryk naman ang itinuturing na nagtatag ng Czechoslovakia noong 1918.'),
    ('KOR', 'King Sejong the Great', 'King Sejong the Great and Admiral Yi Sun-sin are among the most honored national figures in South Korea.',
     'Kabilang sina Haring Sejong the Great at Admiral Yi Sun-sin sa pinakapinararangalang pambansang pigura sa South Korea.'),
    ('PHL', 'José Rizal', 'No law officially names a national hero of the Philippines, but José Rizal is widely treated as the national hero, with Andrés Bonifacio also highly honored.',
     'Walang batas na opisyal na nagtatakda ng pambansang bayani ng Pilipinas, pero malawak na itinuturing na pambansang bayani si José Rizal, at mataas ding pinararangalan si Andrés Bonifacio.'),
]