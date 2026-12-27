"""H6+4 — Kalusugan, pandaigdig (hi1–hi4). Walang lokal (PH). Walang dosis, walang diagnosis. Binabasa ng gen_intl.py.

ILLNESS: pangalan|EN|TL|senyales EN|senyales TL     (hi1)
GLOSS: hi2 (katawan, pagkain, salita)               TESTS: hi3 pangalan|EN|TL
EMERGENCY: bansa EN|bansa TL|pulis|ambulansiya|bumbero   (hi4; "=" = pareho sa pulis)
"""

ILLNESS = """
the common cold|a mild viral infection of the nose and throat|banayad na viral infection ng ilong at lalamunan|runny nose, sneezing, sore throat and mild cough|sipon, bahing, masakit na lalamunan at banayad na ubo
COVID-19|an illness caused by the virus SARS-CoV-2, first found in late 2019|sakit mula sa virus na SARS-CoV-2, unang nakita noong huling 2019|fever, cough, tiredness and sometimes loss of smell or taste|lagnat, ubo, pagod at minsan pagkawala ng amoy o panlasa
bronchitis|swelling of the airways in the lungs|pamamaga ng daanan ng hangin sa baga|cough with mucus and chest discomfort|ubong may plema at bigat sa dibdib
sinusitis|swelling of the air spaces around the nose|pamamaga ng mga puwang sa paligid ng ilong|blocked nose, thick mucus and pain in the face|baradong ilong, malapot na sipon at sakit sa mukha
tonsillitis|infection of the tonsils at the back of the throat|impeksiyon ng tonsil sa likod ng lalamunan|sore throat, pain when swallowing and fever|masakit na lalamunan, hirap lumunok at lagnat
strep throat|a bacterial throat infection that a test can confirm|bacterial na impeksiyon sa lalamunan na nakukumpirma sa test|sudden sore throat and fever, often without a cough|biglang sakit ng lalamunan at lagnat, madalas walang ubo
chronic obstructive pulmonary disease|lasting lung damage that makes breathing hard, most often from smoking|pangmatagalang pinsala sa baga na nagpapahirap huminga, madalas dahil sa paninigarilyo|breathlessness, long-term cough and mucus|hingal, matagal na ubo at plema
whooping cough|a contagious bacterial infection, dangerous for babies|nakakahawang bacterial na impeksiyon, delikado sa sanggol|long coughing fits that may end with a whoop|mahahabang ubo na puwedeng magtapos sa tunog na whoop
measles|a very contagious viral disease|napakahawang sakit mula sa virus|high fever, cough, red eyes and a rash that spreads downward|mataas na lagnat, ubo, mapulang mata at pantal na kumakalat pababa
rubella|a viral infection that is mild in children but dangerous to an unborn baby|viral infection na banayad sa bata pero delikado sa ipinagbubuntis|low fever and a pink rash|mababang lagnat at pinkish na pantal
mumps|a viral infection of the glands that make saliva|viral infection ng glandula ng laway|swollen cheeks, fever and pain when chewing|namamagang pisngi, lagnat at sakit sa pagnguya
chickenpox|an itchy viral disease that spreads easily|makating sakit mula sa virus na madaling kumalat|fever and itchy blisters across the body|lagnat at makating paltos sa katawan
shingles|a painful rash when the chickenpox virus wakes up years later|masakit na pantal kapag muling nagising ang virus ng bulutong-tubig|burning pain, then blisters on one side of the body|mahapding sakit, saka paltos sa isang panig ng katawan
hand, foot and mouth disease|a viral illness common in young children|sakit mula sa virus na karaniwan sa maliliit na bata|fever, mouth sores and spots on hands and feet|lagnat, singaw at batik sa kamay at paa
hepatitis A|a liver infection spread by unsafe food and water|impeksiyon sa atay mula sa maruming pagkain at tubig|tiredness, nausea, dark urine and yellow skin|pagod, pagduduwal, maitim na ihi at paninilaw
hepatitis B|a liver infection spread through blood and body fluids|impeksiyon sa atay na naipapasa sa dugo at likido ng katawan|often none at first; later tiredness and yellow skin|madalas wala sa simula; kalaunan ay pagod at paninilaw
hepatitis C|a liver infection spread mainly through blood, now curable in most people|impeksiyon sa atay na naipapasa lalo sa dugo, nagagamot na sa karamihan|usually none for years|karaniwang wala nang maraming taon
malaria|a disease caused by parasites carried by some mosquitoes|sakit mula sa parasite na dala ng ilang lamok|fever, chills and sweating, often in cycles|lagnat, panginginig at pagpapawis, madalas paulit-ulit
Zika|a virus spread mostly by Aedes mosquitoes, dangerous in pregnancy|virus na karaniwang dala ng lamok na Aedes, delikado sa buntis|mild fever, rash and red eyes, or nothing at all|banayad na lagnat, pantal at mapulang mata, o wala
chikungunya|a virus spread by Aedes mosquitoes|virus na dala ng lamok na Aedes|sudden fever and strong joint pain|biglang lagnat at matinding sakit ng kasukasuan
yellow fever|a mosquito-borne virus in parts of Africa and South America|virus na dala ng lamok sa bahagi ng Africa at South America|fever, headache, and in severe cases yellow skin|lagnat, sakit ng ulo, at paninilaw sa malalang kaso
Ebola|a severe viral disease spread by contact with body fluids|malalang sakit mula sa virus na naipapasa sa likido ng katawan|fever, vomiting, diarrhea and sometimes bleeding|lagnat, pagsusuka, pagtatae at minsan pagdurugo
mpox|a viral disease related to smallpox, spread by close contact|sakit mula sa virus na kamag-anak ng smallpox, naipapasa sa malapit na contact|fever, swollen glands and a rash with sores|lagnat, namamagang kulani at pantal na may sugat
smallpox|a deadly viral disease declared wiped out in 1980|nakamamatay na sakit mula sa virus na idineklarang ubos na noong 1980|high fever and pus-filled bumps|mataas na lagnat at butlig na may nana
polio|a viral disease that can paralyze, now rare thanks to vaccines|sakit mula sa virus na puwedeng makaparalisa, bihira na dahil sa bakuna|usually none; in a few, sudden weakness of the limbs|karaniwang wala; sa iilan, biglang panghihina ng braso o binti
tetanus|a serious disease from bacteria that enter wounds|malubhang sakit mula sa bacteria na pumapasok sa sugat|stiff jaw and painful muscle spasms|paninigas ng panga at masakit na pulikat
diphtheria|a bacterial infection that can block the throat|bacterial na impeksiyong puwedeng bumara sa lalamunan|sore throat, fever and a gray layer in the throat|masakit na lalamunan, lagnat at kulay-abong patong sa lalamunan
cholera|a gut infection from contaminated water or food|impeksiyon sa bituka mula sa maruming tubig o pagkain|sudden heavy watery diarrhea that quickly dries the body|biglaang matinding pagtatae na mabilis magpatuyo ng katawan
typhoid fever|a bacterial disease spread by contaminated food and water|bacterial na sakit mula sa maruming pagkain at tubig|long-lasting fever, headache and stomach pain|matagal na lagnat, sakit ng ulo at tiyan
leptospirosis|a bacterial disease from water touched by animal urine, common after floods|bacterial na sakit mula sa tubig na may ihi ng hayop, karaniwan pagkatapos ng baha|fever, muscle pain, red eyes and sometimes yellow skin|lagnat, sakit ng kalamnan, mapulang mata at minsan paninilaw
food poisoning|illness from food or drink with germs or toxins|sakit mula sa pagkain o inuming may mikrobyo o lason|vomiting, diarrhea and stomach cramps|pagsusuka, pagtatae at pulikat ng tiyan
HIV|a virus that attacks the immune system; treatment lets people live long lives|virus na umaatake sa immune system; mahaba ang buhay kapag nagamot|often none for years, or a short flu-like illness early on|madalas wala nang ilang taon, o maikling parang trangkaso sa simula
AIDS|the late stage of untreated HIV|huling yugto ng HIV na hindi nagamot|weight loss, frequent infections and fever|pagpayat, madalas na impeksiyon at lagnat
meningitis|swelling of the layers around the brain and spinal cord; it is an emergency|pamamaga ng balot ng utak at spinal cord; emergency ito|fever, bad headache, stiff neck and confusion|lagnat, matinding sakit ng ulo, matigas na leeg at pagkalito
sepsis|the body's extreme reaction to an infection; it is an emergency|sobrang reaksiyon ng katawan sa impeksiyon; emergency ito|fever or chills, fast breathing, confusion and extreme illness|lagnat o ginaw, mabilis na hinga, pagkalito at sobrang sama ng pakiramdam
appendicitis|swelling of the appendix that usually needs urgent surgery|pamamaga ng appendix na madalas kailangang operahan agad|pain that moves to the lower right belly, nausea and fever|sakit na lumilipat sa kanang ibaba ng tiyan, pagduduwal at lagnat
gastroenteritis|infection of the stomach and gut, often called stomach flu|impeksiyon ng tiyan at bituka, madalas tawaging stomach flu|diarrhea, vomiting and cramps|pagtatae, pagsusuka at pulikat ng tiyan
a peptic ulcer|an open sore in the stomach or upper gut|sugat sa tiyan o itaas ng bituka|burning stomach pain, sometimes dark stools|mahapding sakit ng tiyan, minsan maitim na dumi
irritable bowel syndrome|a common long-term gut problem without visible damage|karaniwan at matagalang problema sa bituka na walang nakikitang pinsala|cramps, bloating, and diarrhea or constipation|pulikat, kabag, at pagtatae o pagtitibi
celiac disease|an immune reaction to gluten that harms the small intestine|reaksiyon ng immune system sa gluten na sumisira sa small intestine|bloating, diarrhea, tiredness and weight loss|kabag, pagtatae, pagod at pagpayat
lactose intolerance|trouble digesting the sugar in milk|hirap tunawin ang asukal sa gatas|gas, bloating and diarrhea after dairy|hangin, kabag at pagtatae pagkatapos ng gatas
constipation|having hard or infrequent bowel movements|matigas o madalang na pagdumi|straining, hard stools and a full feeling|pag-ire, matigas na dumi at pakiramdam na puno
hemorrhoids|swollen veins in or around the anus|namamagang ugat sa puwit|itching, pain or bright red blood with stools|kati, sakit o matingkad na dugo sa dumi
gallstones|hard lumps that form in the gallbladder|matitigas na bato sa apdo|often none, or sudden pain in the upper right belly|madalas wala, o biglang sakit sa kanang itaas ng tiyan
fatty liver disease|too much fat stored in the liver|sobrang taba sa atay|usually none early on|karaniwang wala sa simula
cirrhosis|lasting scarring of the liver|permanenteng peklat ng atay|tiredness, swelling and yellow skin in later stages|pagod, pamamaga at paninilaw sa huling yugto
chronic kidney disease|slow loss of kidney function over months or years|unti-unting paghina ng bato sa loob ng buwan o taon|often none early; later swelling and tiredness|madalas wala sa simula; kalaunan ay pamamaga at pagod
coronary artery disease|narrowed arteries that feed the heart|kumipot na ugat na nagsusuplay sa puso|chest pain or breathlessness with effort|sakit ng dibdib o hingal kapag kumikilos
heart failure|when the heart cannot pump as well as the body needs|kapag hindi sapat ang bomba ng puso|breathlessness, swollen legs and tiredness|hingal, namamagang binti at pagod
an arrhythmia|a heartbeat that is too fast, too slow or uneven|tibok ng puso na masyadong mabilis, mabagal o hindi pantay|fluttering, dizziness or no signs at all|parang may kumakabog, hilo o wala
varicose veins|swollen, twisted veins, usually in the legs|namamaga at paikot-ikot na ugat, karaniwang sa binti|visible veins, aching and heavy legs|kitang ugat, sakit at bigat ng binti
deep vein thrombosis|a blood clot in a deep vein, which needs prompt care|namuong dugo sa malalim na ugat na kailangang ipatingin agad|swelling, pain and warmth in one leg|pamamaga, sakit at init sa isang binti
migraine|a brain condition that brings strong repeated headaches|kondisyon ng utak na may matindi at paulit-ulit na sakit ng ulo|throbbing head pain, nausea and dislike of light or sound|pumipintig na sakit ng ulo, pagduduwal at ayaw sa liwanag o ingay
epilepsy|a condition that causes repeated seizures|kondisyong may paulit-ulit na seizure|shaking, blank staring or loss of awareness|panginginig, pagkatulala o pagkawala ng malay
Alzheimer's disease|the most common cause of dementia, which slowly harms memory and thinking|pinakakaraniwang sanhi ng dementia na unti-unting sumisira sa alaala at pag-iisip|forgetting recent events, confusion and trouble with daily tasks|paglimot sa bagong pangyayari, pagkalito at hirap sa araw-araw
dementia|a group of conditions that weaken memory and thinking enough to affect daily life|mga kondisyong nagpapahina ng alaala at isip hanggang maapektuhan ang araw-araw|memory loss, getting lost and changes in behavior|pagkalimot, pagkaligaw at pagbabago ng ugali
Parkinson's disease|a brain disorder that slowly affects movement|sakit sa utak na unti-unting umaapekto sa galaw|shaking at rest, stiffness and slow movement|panginginig habang pahinga, paninigas at mabagal na galaw
multiple sclerosis|a disease where the immune system harms the covering of nerves|sakit na sinisira ng immune system ang balot ng nerve|numbness, vision problems and tiredness that come and go|pamamanhid, labo ng mata at pagod na pabalik-balik
Bell's palsy|sudden weakness of one side of the face, often temporary; rule out stroke first|biglang panghihina ng isang panig ng mukha, madalas pansamantala; tiyakin munang hindi stroke|drooping on one side and trouble closing an eye|nakalaylay ang isang panig at hirap ipikit ang mata
vertigo|a feeling that you or the room is spinning|pakiramdam na umiikot ka o ang paligid|spinning, loss of balance and nausea|pag-ikot, kawalan ng balanse at pagduduwal
carpal tunnel syndrome|pressure on a nerve at the wrist|naiipit na nerve sa pulso|tingling, numbness and weak grip|pangingilig, pamamanhid at mahinang hawak
sciatica|pain along the nerve that runs from the lower back to the leg|sakit sa nerve mula ibabang likod hanggang binti|shooting pain down one leg|gumuguhit na sakit sa isang binti
osteoporosis|bones that have become thin and break easily|butong numipis at madaling mabali|none until a bone breaks|wala hanggang may mabaling buto
osteoarthritis|wear of the cushion in joints|pagkaupod ng cushion sa kasukasuan|joint pain and stiffness that worsen with use|sakit at paninigas ng kasukasuan na lumalala sa paggamit
rheumatoid arthritis|an immune disease that attacks the joints|sakit ng immune system na umaatake sa kasukasuan|swollen, painful joints on both sides and morning stiffness|namamaga at masakit na kasukasuan sa magkabilang panig at paninigas sa umaga
scoliosis|a sideways curve of the spine|pagkurba ng gulugod pagilid|uneven shoulders or hips|hindi pantay na balikat o balakang
a slipped disc|a cushion between spine bones that bulges and may press a nerve|cushion sa pagitan ng buto sa gulugod na umumbok at puwedeng umipit ng nerve|back or neck pain, numbness or weakness|sakit ng likod o leeg, pamamanhid o panghihina
lupus|a disease where the immune system attacks healthy tissue|sakit na inaatake ng immune system ang malusog na bahagi|joint pain, tiredness and a rash on the face|sakit ng kasukasuan, pagod at pantal sa mukha
eczema|a condition that makes skin dry, itchy and inflamed|kondisyong nagpapatuyo, nagpapakati at nagpapamaga ng balat|itchy, dry or cracked patches|makati, tuyo o bitak na bahagi
psoriasis|an immune condition that makes skin cells grow too fast|kondisyon ng immune system na nagpapabilis ng tubo ng balat|thick, scaly patches|makapal at nangangaliskis na bahagi
acne|blocked and inflamed skin pores|barado at namamagang pore|pimples, blackheads and whiteheads|tigyawat, blackhead at whitehead
ringworm|a fungal skin infection, not a worm|fungal na impeksiyon sa balat, hindi bulate|a ring-shaped itchy rash|makating pantal na hugis singsing
athlete's foot|a fungal infection between the toes|fungal na impeksiyon sa pagitan ng daliri ng paa|itching, peeling and cracked skin|kati, pagbabalat at bitak na balat
scabies|an itchy skin condition caused by tiny mites|makating kondisyon sa balat mula sa maliliit na mite|strong itching at night and small bumps|matinding kati sa gabi at maliliit na butlig
vitiligo|loss of skin color in patches; it is not contagious|pagkawala ng kulay ng balat sa ilang bahagi; hindi nakakahawa|smooth white patches|makinis na puting bahagi
hives|raised itchy welts, often from an allergy|umbok na makating pantal, madalas mula sa allergy|itchy bumps that come and go within a day|makating umbok na nawawala at bumabalik sa isang araw
anaphylaxis|a sudden, life-threatening allergic reaction; call emergency services at once|biglaan at nakamamatay na allergic reaction; tumawag agad sa emergency|trouble breathing, swelling, hives and faintness|hirap huminga, pamamaga, pantal at pagkahilo
pink eye|swelling of the thin covering of the eye|pamamaga ng manipis na balot ng mata|redness, tears and sticky discharge|pamumula, luha at malagkit na muta
a stye|a small painful lump on the eyelid|maliit at masakit na bukol sa talukap|a red, tender bump at the lash line|mapula at masakit na bukol sa pilikmata
cataracts|clouding of the lens of the eye|paglabo ng lente ng mata|blurry vision, glare and faded colors|malabong paningin, silaw at kupas na kulay
glaucoma|eye diseases that harm the optic nerve, often with high eye pressure|mga sakit sa mata na sumisira sa optic nerve, madalas may mataas na presyon|often none until side vision is lost|madalas wala hanggang mawala ang paningin sa gilid
nearsightedness|seeing near things clearly but far things blurred|malinaw ang malapit pero malabo ang malayo|squinting and trouble reading distant signs|pagsingkit at hirap basahin ang malayong karatula
farsightedness|seeing far things better than near things|mas malinaw ang malayo kaysa malapit|eye strain and blurred reading|pagod ng mata at malabong basahin
astigmatism|blur caused by an uneven curve of the eye|labo dahil sa hindi pantay na kurba ng mata|blurred or stretched images|malabo o nahahatak na larawan
color blindness|trouble telling certain colors apart, usually inherited|hirap makilala ang ilang kulay, karaniwang namamana|mixing up red and green|napagkakamalan ang pula at berde
tinnitus|hearing a sound that has no outside source|pagdinig ng tunog na walang pinanggagalingan sa labas|ringing, buzzing or hissing|kuliling, ugong o sagitsit
an ear infection|infection behind the eardrum, common in children|impeksiyon sa likod ng eardrum, karaniwan sa bata|ear pain, fever and reduced hearing|sakit ng tainga, lagnat at humihinang pandinig
gingivitis|early gum disease|maagang sakit sa gilagid|red gums that bleed when brushing|mapulang gilagid na dumudugo sa pagsesepilyo
tooth decay|damage to teeth from acids made by mouth bacteria|sira ng ngipin mula sa asido ng bacteria sa bibig|sensitivity, pain and visible holes|pangingilo, sakit at butas
a canker sore|a small painful sore inside the mouth; it is not contagious|maliit at masakit na singaw sa bibig; hindi nakakahawa|a white or yellow spot with a red edge|puti o dilaw na tuldok na may pulang gilid
cold sores|small blisters near the lips from the herpes simplex virus|maliliit na paltos sa labi mula sa herpes simplex virus|tingling, then blisters that crust|pangingilig, saka paltos na nagiging langib
type 1 diabetes|diabetes in which the body stops making insulin|diabetes na hindi na gumagawa ng insulin ang katawan|great thirst, frequent urination and weight loss|matinding uhaw, madalas na pag-ihi at pagpayat
type 2 diabetes|diabetes in which the body does not use insulin well|diabetes na hindi mahusay gumamit ng insulin ang katawan|often none early; later thirst, tiredness and slow healing|madalas wala sa simula; kalaunan ay uhaw, pagod at mabagal na paghilom
gestational diabetes|high blood sugar that starts in pregnancy|mataas na blood sugar na nagsisimula sa pagbubuntis|usually none, so it is found by testing|karaniwang wala, kaya nakikita sa test
hypoglycemia|blood sugar that is too low|sobrang babang blood sugar|shaking, sweating, hunger and confusion|panginginig, pawis, gutom at pagkalito
hypothyroidism|a thyroid that makes too little hormone|kulang ang hormone ng thyroid|tiredness, weight gain and feeling cold|pagod, pagbigat ng timbang at ginawin
hyperthyroidism|a thyroid that makes too much hormone|sobra ang hormone ng thyroid|weight loss, fast heartbeat and nervousness|pagpayat, mabilis na tibok at nerbiyos
goiter|an enlarged thyroid gland|lumaking thyroid gland|swelling at the front of the neck|pamamaga sa harap ng leeg
polycystic ovary syndrome|a hormone condition that affects the ovaries|kondisyon sa hormone na umaapekto sa obaryo|irregular periods, acne and extra hair|hindi regular na regla, acne at dagdag na buhok
endometriosis|tissue like the womb's lining growing outside it|tisyung gaya ng sapin ng matris na tumutubo sa labas nito|very painful periods and pelvic pain|sobrang sakit na regla at sakit sa puson
menopause|the natural end of monthly periods, usually between 45 and 55|likas na pagtatapos ng regla, karaniwang edad 45 hanggang 55|hot flashes, sleep trouble and mood changes|biglang init, hirap matulog at pabago-bagong mood
sleep apnea|breathing that stops and starts during sleep|paghingang tumitigil-tigil habang tulog|loud snoring, gasping and daytime sleepiness|malakas na hilik, paghabol ng hininga at antok sa araw
insomnia|trouble falling or staying asleep|hirap makatulog o manatiling tulog|lying awake, waking early and tiredness|gising sa gabi, maagang paggising at pagod
jet lag|a body clock out of step after crossing time zones|naliligaw na body clock pagkatapos tumawid ng time zone|sleep trouble, tiredness and poor focus|hirap matulog, pagod at mahinang focus
motion sickness|nausea caused by movement the eyes and ears read differently|pagduduwal dahil magkaiba ang nadarama ng mata at tainga sa galaw|dizziness, cold sweat and nausea|hilo, malamig na pawis at pagduduwal
altitude sickness|illness from going up high too fast|sakit mula sa mabilis na pag-akyat sa mataas na lugar|headache, nausea and breathlessness|sakit ng ulo, pagduduwal at hingal
hypothermia|a dangerously low body temperature|mapanganib na babang temperatura ng katawan|strong shivering, slurred speech and confusion|matinding panginginig, bulol at pagkalito
frostbite|frozen skin and tissue from extreme cold|pagyeyelo ng balat dahil sa sobrang lamig|numb, pale and hard skin|manhid, maputla at matigas na balat
heat exhaustion|overheating with loss of water and salt; it can turn into heat stroke|sobrang init at pagkawala ng tubig at asin; puwedeng maging heat stroke|heavy sweating, weakness and dizziness|matinding pawis, panghihina at hilo
sunburn|skin damage from too much ultraviolet light|pinsala sa balat mula sa sobrang ultraviolet|red, hot and painful skin|mapula, mainit at masakit na balat
a concussion|a mild brain injury from a blow or jolt|banayad na pinsala sa utak mula sa pagkakauntog o alog|headache, confusion, vomiting or memory gaps|sakit ng ulo, pagkalito, pagsusuka o pagkalimot
a hernia|an organ or tissue pushing through a weak spot in muscle|organ o tisyung lumulusot sa mahinang bahagi ng kalamnan|a bulge that grows when lifting or coughing|umbok na lumalaki kapag nagbubuhat o umuubo
leukemia|cancer of the blood-forming tissues|cancer ng tisyung gumagawa ng dugo|tiredness, frequent infections and easy bruising|pagod, madalas na impeksiyon at madaling magpasa
lymphoma|cancer of the lymph system|cancer ng lymph system|painless swollen glands, night sweats and weight loss|namamagang kulani na hindi masakit, pawis sa gabi at pagpayat
skin cancer|abnormal growth of skin cells, often linked to sun exposure|hindi normal na tubo ng balat, madalas kaugnay ng araw|a new or changing mole or a sore that will not heal|bago o nagbabagong nunal, o sugat na hindi gumagaling
breast cancer|cancer that starts in breast tissue; men can get it too|cancer na nagsisimula sa suso; puwede rin sa lalaki|a lump, or a change in skin, shape or nipple|bukol, o pagbabago sa balat, hugis o utong
lung cancer|cancer that starts in the lungs, most often linked to smoking|cancer na nagsisimula sa baga, madalas kaugnay ng paninigarilyo|a lasting cough, coughing blood and weight loss|matagal na ubo, ubong may dugo at pagpayat
colorectal cancer|cancer of the colon or rectum, which screening can catch early|cancer ng colon o rectum na maagang nakikita sa screening|blood in stools, bowel changes and weight loss|dugo sa dumi, pagbabago sa pagdumi at pagpayat
Down syndrome|a condition from an extra copy of chromosome 21|kondisyon mula sa dagdag na kopya ng chromosome 21|distinct facial features and slower learning, varying by person|natatanging hugis ng mukha at mas mabagal na pagkatuto, iba-iba sa bawat tao
cystic fibrosis|an inherited disease that makes mucus thick and sticky|namamanang sakit na nagpapalapot ng plema|frequent lung infections and poor weight gain|madalas na impeksiyon sa baga at hirap tumaba
sickle cell disease|an inherited disease in which red blood cells become curved and stiff|namamanang sakit na nagiging kurba at matigas ang red blood cell|pain episodes, anemia and swelling|biglang sakit, anemia at pamamaga
hemophilia|an inherited problem with blood clotting|namamanang problema sa pamumuo ng dugo|long bleeding and easy bruising|matagal na pagdurugo at madaling magpasa
scurvy|an illness from a long lack of vitamin C|sakit mula sa matagal na kakulangan ng vitamin C|bleeding gums, bruises and tiredness|dumudugong gilagid, pasa at pagod
rickets|soft bones in children, usually from lack of vitamin D|malambot na buto ng bata, karaniwang kulang sa vitamin D|bowed legs and bone pain|sakang na binti at sakit ng buto
"""

GLOSS = """
~type 1 and type 2 diabetes|two kinds of diabetes: in type 1 the body stops making insulin, in type 2 it does not use insulin well|dalawang uri ng diabetes: hindi na gumagawa ng insulin ang katawan sa type 1, hindi ito nagagamit nang mahusay sa type 2
health literacy|being able to find, understand and use health information|kakayahang maghanap, umunawa at gumamit ng impormasyong pangkalusugan
a symptom|something a patient feels, such as pain or tiredness|nararamdaman ng pasyente, gaya ng sakit o pagod
~a symptom and a sign in medicine|two clues: a symptom is felt by the patient, a sign can be seen or measured by others|dalawang palatandaan: nararamdaman ng pasyente ang symptom, nakikita o nasusukat ng iba ang sign
a diagnosis|the name a health professional gives to what is causing a problem|pangalan na ibinibigay ng health professional sa sanhi ng problema
a prognosis|the expected course of an illness|inaasahang takbo ng sakit
~acute and chronic illness|two time scales: acute starts suddenly and is short, chronic lasts for months or years|dalawang tagal: biglaan at maikli ang acute, buwan o taon ang chronic
an infection|germs entering the body and multiplying|pagpasok at pagdami ng mikrobyo sa katawan
inflammation|the body's response to injury or germs, with redness, heat, swelling and pain|tugon ng katawan sa pinsala o mikrobyo: pula, init, maga at sakit
an autoimmune disease|a disease where the immune system attacks the body itself|sakit na inaatake ng immune system ang sariling katawan
the immune system|the cells and organs that defend the body against germs|mga cell at organ na nagtatanggol sa katawan laban sa mikrobyo
a fungus infection|an infection from fungi, such as athlete's foot|impeksiyon mula sa fungus, gaya ng alipunga
a parasite|a living thing that lives on or in another and harms it|buhay na nakikitira sa iba at nakakapinsala
an incubation period|the time between catching germs and feeling sick|panahon mula mahawa hanggang makaramdam ng sakit
a contagious disease|a disease that passes from one person to another|sakit na naipapasa ng tao sa tao
a side effect|an unwanted effect of a medicine or treatment|hindi gustong epekto ng gamot o paggamot
a drug interaction|when a medicine changes how another medicine, food or drink acts|kapag binabago ng gamot ang epekto ng ibang gamot, pagkain o inumin
~over-the-counter and prescription medicines|two groups: the first can be bought directly, the second needs a prescriber's order|dalawang grupo: nabibili nang direkta ang una, kailangan ng reseta ang ikalawa
a placebo|a treatment with no active ingredient, used for comparison in studies|paggamot na walang aktibong sangkap, gamit sa paghahambing sa pag-aaral
the placebo effect|feeling better because of expecting to, not because of an active drug|pagbuti ng pakiramdam dahil inaasahan, hindi dahil sa gamot
a clinical trial|a study that tests a treatment in volunteers|pag-aaral na sumusubok ng paggamot sa mga boluntaryo
informed consent|agreeing to treatment after its benefits, risks and choices are explained|pagpayag sa paggamot pagkatapos ipaliwanag ang benepisyo, panganib at pagpipilian
a second opinion|asking another doctor to review a diagnosis or plan|pagtatanong sa ibang doktor tungkol sa diagnosis o plano
triage|sorting patients so the most urgent are treated first|pag-uuri ng pasyente para maunang gamutin ang pinakaapurahan
palliative care|care that eases pain and stress of serious illness, at any stage|pag-aalagang nagpapagaan ng sakit at stress ng malubhang karamdaman, sa anumang yugto
hospice care|comfort care near the end of life|pag-aalaga para sa ginhawa malapit sa wakas ng buhay
physical therapy|exercises and treatments that restore movement|ehersisyo at paggamot na nagbabalik ng galaw
occupational therapy|help with doing daily tasks after illness or injury|tulong sa araw-araw na gawain pagkatapos ng sakit o pinsala
speech therapy|help with speaking, language or swallowing|tulong sa pagsasalita, wika o paglunok
telemedicine|seeing a health worker by video or phone|konsulta sa health worker sa video o telepono
a primary care doctor|the doctor you see first for most health needs|doktor na unang nilalapitan sa karamihan ng kailangan
a paramedic|a trained person who gives emergency care before and on the way to a hospital|sinanay na taong nagbibigay ng emergency care bago at habang papunta sa ospital
a surgeon|a doctor who operates|doktor na nag-oopera
an anesthesiologist|a doctor who keeps patients pain-free and watched during surgery|doktor na nag-aalis ng sakit at nagbabantay habang inooperahan
a pharmacist|a professional who prepares medicines and explains their safe use|propesyonal na naghahanda ng gamot at nagpapaliwanag ng ligtas na paggamit
a radiologist|a doctor who reads X-rays and scans|doktor na bumabasa ng X-ray at scan
a pathologist|a doctor who studies tissue and fluid samples|doktor na sumusuri ng sample ng tisyu at likido
an oncologist|a doctor who treats cancer|doktor na gumagamot ng cancer
an endocrinologist|a doctor for hormone problems such as diabetes and thyroid disease|doktor sa problema ng hormone gaya ng diabetes at thyroid
a gastroenterologist|a doctor for the stomach, gut and liver|doktor sa tiyan, bituka at atay
a pulmonologist|a doctor for the lungs|doktor sa baga
a rheumatologist|a doctor for joint and autoimmune diseases|doktor sa kasukasuan at autoimmune na sakit
an orthopedic surgeon|a doctor who treats bones, joints and muscles|doktor na gumagamot ng buto, kasukasuan at kalamnan
a geriatrician|a doctor for older adults|doktor para sa matatanda
an optometrist|a professional who checks eyesight and prescribes glasses|propesyonal na sumusuri ng paningin at nagrereseta ng salamin
a dietitian|a trained professional who plans food for health needs|sinanay na propesyonal na nagpaplano ng pagkain ayon sa kalusugan
an epidemiologist|a scientist who studies how disease spreads|siyentipikong nag-aaral kung paano kumakalat ang sakit
public health|protecting the health of whole communities|pangangalaga sa kalusugan ng buong komunidad
~an epidemic and a pandemic|two sizes of outbreak: an epidemic rises in one region, a pandemic spreads across the world|dalawang laki ng pagkalat: sa isang rehiyon ang epidemic, sa buong mundo ang pandemic
an endemic disease|a disease always present in an area|sakit na laging naroon sa isang lugar
quarantine|keeping apart people who may have been exposed|paghihiwalay sa taong posibleng nahawa
~quarantine and isolation|two separations: quarantine is for the possibly exposed, isolation for those who are sick|dalawang paghihiwalay: sa posibleng nahawa ang quarantine, sa may sakit ang isolation
contact tracing|finding people who were near a sick person|paghanap ng mga nakasalamuha ng may sakit
herd immunity|protection for all when enough people are immune to stop spread|proteksiyon ng lahat kapag sapat na ang may immunity para pigilan ang pagkalat
life expectancy|the average number of years people are expected to live|average na bilang ng taon na inaasahang mabuhay ang tao
infant mortality|the number of babies per thousand who die before age one|bilang ng sanggol bawat libo na namamatay bago mag-isang taon
a risk factor|something that raises the chance of a disease|bagay na nagpapataas ng tsansa ng sakit
~correlation and causation in health news|two ideas: things that happen together, and one that truly causes the other|dalawang ideya: bagay na magkasabay, at bagay na talagang sanhi ng isa
universal health coverage|everyone getting needed care without financial hardship|lahat ay nakakakuha ng kailangang pangangalaga nang hindi naghihirap sa pera
the brain|the organ that controls thought, memory, movement and the senses|organ na kumokontrol sa isip, alaala, galaw at pandama
the heart|the muscle that pumps blood through the body|kalamnang nagbobomba ng dugo sa katawan
the lungs|two organs that bring in oxygen and remove carbon dioxide|dalawang organ na nagpapasok ng oxygen at nag-aalis ng carbon dioxide
the liver|the organ that cleans blood, stores energy and makes bile|organ na naglilinis ng dugo, nag-iimbak ng enerhiya at gumagawa ng bile
the kidneys as organs|two organs that filter blood and make urine|dalawang organ na nagsasala ng dugo at gumagawa ng ihi
the stomach|the organ that mixes food with acid to start digestion|organ na naghahalo ng pagkain sa asido para simulan ang pagtunaw
the small intestine|the long tube where most nutrients are absorbed|mahabang tubo kung saan nasisipsip ang karamihan ng sustansiya
the large intestine|the last part of the gut, which takes back water and forms stool|huling bahagi ng bituka na sumisipsip ng tubig at bumubuo ng dumi
the bladder|the organ that stores urine|organ na nag-iimbak ng ihi
the skin as an organ|the largest organ, which protects the body and controls heat|pinakamalaking organ na nagpoprotekta sa katawan at kumokontrol ng init
the diaphragm|the muscle under the lungs that drives breathing|kalamnan sa ilalim ng baga na nagpapagalaw ng paghinga
lymph nodes|small glands that trap germs and swell during infection|maliliit na glandula na humuhuli ng mikrobyo at namamaga kapag may impeksiyon
tonsils|pads of tissue at the back of the throat that help fight germs|tisyu sa likod ng lalamunan na tumutulong laban sa mikrobyo
bone marrow|soft tissue inside bones where blood cells are made|malambot na tisyu sa loob ng buto kung saan ginagawa ang blood cell
cartilage|firm, smooth tissue that cushions joints|matibay at makinis na tisyu na cushion ng kasukasuan
~ligaments and tendons|two kinds of cord: ligaments join bone to bone, tendons join muscle to bone|dalawang uri ng litid: buto sa buto ang ligament, kalamnan sa buto ang tendon
red blood cells|cells that carry oxygen using hemoglobin|cell na nagdadala ng oxygen gamit ang hemoglobin
white blood cells|cells that fight infection|cell na lumalaban sa impeksiyon
platelets|tiny blood parts that help form clots|maliliit na bahagi ng dugo na tumutulong mamuo
blood plasma|the yellowish liquid part of blood|madilaw-dilaw na likidong bahagi ng dugo
hemoglobin|the iron-rich protein that carries oxygen in red blood cells|protinang may iron na nagdadala ng oxygen sa red blood cell
~the ABO blood types|the four main groups A, B, AB and O, each Rh positive or negative|apat na pangunahing grupo na A, B, AB at O, bawat isa ay Rh positive o negative
a universal donor|a person with O negative blood, whose red cells can be given to most people|taong may O negative na dugo, na ang red cell ay puwede sa karamihan
insulin|a hormone from the pancreas that moves sugar from blood into cells|hormone mula sa pancreas na naglilipat ng asukal mula dugo papunta sa cell
adrenaline|a hormone that readies the body for action|hormone na naghahanda sa katawan para kumilos
cortisol|a hormone released in stress that also follows a daily rhythm|hormone na inilalabas sa stress at may araw-araw na ritmo
melatonin|a hormone that tells the body it is night|hormone na nagsasabi sa katawan na gabi na
serotonin|a chemical messenger linked to mood, sleep and digestion|kemikal na mensahero na kaugnay ng mood, tulog at pagtunaw
dopamine|a chemical messenger linked to motivation, reward and movement|kemikal na mensahero na kaugnay ng motibasyon, gantimpala at galaw
endorphins|natural chemicals that ease pain and lift mood, for example during exercise|likas na kemikal na nagpapagaan ng sakit at nagpapasaya, gaya sa ehersisyo
the body clock|the roughly 24-hour rhythm that guides sleep and energy|mga 24 na oras na ritmo na gumagabay sa tulog at sigla
REM sleep|the stage of sleep with quick eye movements and vivid dreams|yugto ng tulog na mabilis ang galaw ng mata at malinaw ang panaginip
a balanced diet|a mix of vegetables, fruit, whole grains, protein and healthy fats|halo ng gulay, prutas, whole grain, protina at mabuting taba
carbohydrates|sugars, starches and fiber; the body's main quick fuel|asukal, starch at fiber; pangunahing mabilis na enerhiya ng katawan
protein in food|the nutrient that builds and repairs tissue, found in fish, eggs, beans and meat|sustansiyang bumubuo at nag-aayos ng tisyu, nasa isda, itlog, beans at karne
dietary fat|a nutrient that stores energy and helps absorb some vitamins|sustansiyang nag-iimbak ng enerhiya at tumutulong sumipsip ng ilang bitamina
~saturated and unsaturated fats|two kinds: saturated is mostly solid, as in butter; unsaturated is mostly liquid, as in olive oil, and kinder to the heart|dalawang uri: madalas solid ang saturated gaya ng butter; likido ang unsaturated gaya ng olive oil at mas mabuti sa puso
omega-3 fatty acids|healthy fats found in oily fish, flaxseed and walnuts|mabuting taba sa matatabang isda, flaxseed at walnut
added sugar|sugar put into food during making, unlike sugar naturally in fruit|asukal na idinadagdag sa paggawa ng pagkain, hindi gaya ng likas sa prutas
ultra-processed food|factory-made food with many additives, such as chips and soda|pagkaing gawa sa pabrika na maraming additive, gaya ng chips at softdrink
gluten|a protein in wheat, barley and rye|protina sa wheat, barley at rye
~whole grains and refined grains|two forms: whole keeps the bran and germ, refined has them removed|dalawang anyo: buo pa ang bran at germ sa whole, inalis sa refined
probiotics|live bacteria in foods such as yogurt that may help the gut|buhay na bacteria sa pagkaing gaya ng yogurt na maaaring makatulong sa bituka
antioxidants|substances that limit damage from unstable molecules in cells|sangkap na naglilimita ng pinsala mula sa hindi matatag na molecule sa cell
electrolytes|minerals such as sodium and potassium that carry charge and balance fluids|mineral gaya ng sodium at potassium na nagbabalanse ng likido
oral rehydration solution|a measured mix of clean water, sugar and salts for fluid lost to diarrhea; use the packet directions|sukat na halo ng malinis na tubig, asukal at asin para sa nawalang likido sa pagtatae; sundin ang nakasulat sa pakete
vitamin A|a vitamin for sight and immunity, in liver, carrots and leafy greens|bitamina sa paningin at immunity, nasa atay, carrot at berdeng gulay
vitamin B12|a vitamin for nerves and blood found mostly in animal foods|bitamina sa nerve at dugo na karaniwang nasa pagkaing galing sa hayop
vitamin C|a vitamin for healing and iron absorption, in citrus, guava and peppers|bitamina sa paghilom at pagsipsip ng iron, nasa citrus, bayabas at bell pepper
vitamin D|a vitamin for bones that skin makes in sunlight|bitamina sa buto na ginagawa ng balat sa araw
vitamin E|an antioxidant vitamin in nuts, seeds and oils|antioxidant na bitamina sa mani, buto at mantika
vitamin K|a vitamin for blood clotting, found in leafy greens|bitamina sa pamumuo ng dugo, nasa berdeng gulay
folate|a B vitamin for making cells, important before and in early pregnancy|B vitamin sa paggawa ng cell, mahalaga bago at sa simula ng pagbubuntis
calcium|a mineral for bones and muscles, in dairy, tofu and small fish with bones|mineral sa buto at kalamnan, nasa gatas, tofu at maliliit na isdang may tinik
iron in food|a mineral for blood, in red meat, beans and dark greens|mineral sa dugo, nasa pulang karne, beans at maitim na berdeng gulay
potassium|a mineral for the heart and muscles, in bananas, potatoes and beans|mineral sa puso at kalamnan, nasa saging, patatas at beans
iodine|a mineral the thyroid needs, added to salt in many countries|mineral na kailangan ng thyroid, idinadagdag sa asin sa maraming bansa
zinc|a mineral for immunity and healing, in meat, seafood and seeds|mineral sa immunity at paghilom, nasa karne, seafood at buto
magnesium|a mineral for muscles and nerves, in nuts, beans and whole grains|mineral sa kalamnan at nerve, nasa mani, beans at whole grain
~vegetarian and vegan diets|two diets: vegetarians skip meat and fish, vegans skip all animal products|dalawang diyeta: walang karne at isda ang vegetarian, walang anumang galing sa hayop ang vegan
the Mediterranean diet|an eating pattern rich in vegetables, beans, fish and olive oil, linked to heart health|paraan ng pagkaing sagana sa gulay, beans, isda at olive oil, kaugnay ng malusog na puso
aerobic exercise|steady activity that raises heart rate, such as brisk walking|tuloy-tuloy na galaw na nagpapabilis ng tibok, gaya ng mabilis na lakad
strength training|exercise that works muscles against resistance|ehersisyong nagpapalakas ng kalamnan laban sa bigat
resting heart rate|the number of heartbeats per minute at rest, usually 60 to 100 in adults|bilang ng tibok bawat minuto habang nagpapahinga, karaniwang 60 hanggang 100 sa matanda
blood oxygen level|the share of hemoglobin carrying oxygen, read by a pulse oximeter|bahagi ng hemoglobin na may dalang oxygen, nababasa ng pulse oximeter
personal protective equipment|masks, gloves and gowns that shield health workers|mask, gloves at gown na proteksiyon ng health worker
an automated external defibrillator|a machine that checks a heart rhythm and can shock it during cardiac arrest, with voice guidance|makinang sumusuri ng tibok at puwedeng mag-shock sa cardiac arrest, may gabay na boses
~cardiac arrest and heart attack|two emergencies: in cardiac arrest the heart stops pumping, in a heart attack blood flow to heart muscle is blocked|dalawang emergency: humihinto ang puso sa cardiac arrest, barado ang dugo sa kalamnan ng puso sa heart attack
the recovery position|lying a breathing but unconscious person on the side so the airway stays open|paghiga nang patagilid ng taong walang malay pero humihinga para bukas ang daanan ng hangin
a first aid kit|a box with bandages, gauze, tape, gloves and other basic supplies|kahon na may bandage, gauze, tape, gloves at iba pang pangunahing gamit
secondhand smoke|smoke breathed in by people near a smoker|usok na nalalanghap ng mga katabi ng naninigarilyo
nicotine|the addictive substance in tobacco and most vapes|nakaka-addict na sangkap ng tabako at karamihan ng vape
a hangover|the headache, thirst and tiredness after drinking too much alcohol|sakit ng ulo, uhaw at pagod pagkatapos ng sobrang alak
caffeine|a stimulant in coffee, tea and some soft drinks that can disturb sleep|pampagising sa kape, tsaa at ilang softdrink na puwedeng makagulo sa tulog
ergonomics|fitting work and tools to the body to prevent strain|pag-aangkop ng trabaho at gamit sa katawan para iwas sa pananakit
sleep hygiene|habits that help sleep, such as a fixed bedtime and a dark room|gawi na tumutulong sa tulog, gaya ng takdang oras at madilim na kuwarto
grief|the natural response to loss; it has no fixed timetable|likas na tugon sa pagkawala; walang takdang tagal
resilience|the ability to adapt and recover after hard times|kakayahang umangkop at bumangon pagkatapos ng hirap
mindfulness|paying attention to the present moment without judging it|pagtutok sa kasalukuyang sandali nang walang paghusga
the spinal cord|the bundle of nerves that carries messages between brain and body|bigkis ng nerve na nagdadala ng mensahe sa pagitan ng utak at katawan
a neuron|a nerve cell that passes signals|nerve cell na nagpapasa ng signal
the retina|the layer at the back of the eye that senses light|patong sa likod ng mata na nakararamdam ng liwanag
the cornea|the clear front window of the eye|malinaw na harap ng mata
the eardrum|a thin membrane that vibrates with sound|manipis na lamad na yumayanig sa tunog
the esophagus|the tube that carries food from throat to stomach|tubong nagdadala ng pagkain mula lalamunan papunta sa tiyan
the trachea|the windpipe that carries air to the lungs|daanan ng hangin papunta sa baga
the larynx|the voice box, which holds the vocal cords|voice box na kinalalagyan ng vocal cord
~arteries and veins|two kinds of vessels: arteries carry blood away from the heart, veins bring it back|dalawang uri ng ugat: palayo sa puso ang artery, pabalik ang vein
a capillary|the tiniest blood vessel, where oxygen and food pass to cells|pinakamaliit na ugat kung saan naipapasa ang oxygen at sustansiya sa cell
the aorta|the largest artery, which leaves the heart|pinakamalaking artery na palabas ng puso
the pelvis|the ring of bones that supports the trunk and holds the legs|singsing ng buto na sumusuporta sa katawan at kinakabitan ng binti
the femur|the thigh bone, the longest bone in the body|buto ng hita, pinakamahaba sa katawan
the skull|the bones that protect the brain and shape the face|mga butong nagpoprotekta sa utak at humuhubog sa mukha
the rib cage|the bones that protect the heart and lungs|mga butong nagpoprotekta sa puso at baga
a joint in the body|a place where two bones meet|lugar kung saan nagtatagpo ang dalawang buto
collagen|the main protein in skin, bones and tendons|pangunahing protina sa balat, buto at litid
keratin|the tough protein in hair and nails|matigas na protina ng buhok at kuko
melanin|the pigment that colors skin, hair and eyes|pigment na nagbibigay-kulay sa balat, buhok at mata
estrogen|a hormone important in the female reproductive system, found in all people|hormone na mahalaga sa sistemang pambabae, mayroon ang lahat ng tao
testosterone|a hormone important in the male reproductive system, found in all people|hormone na mahalaga sa sistemang panlalaki, mayroon ang lahat ng tao
growth hormone|a hormone from the pituitary gland that drives growth|hormone mula sa pituitary gland na nagpapalaki
the pituitary gland|a pea-sized gland that directs other glands|glandulang singlaki ng gisantes na nag-uutos sa ibang glandula
~systolic and diastolic pressure|the two blood pressure numbers: the top is when the heart beats, the bottom when it rests|dalawang numero ng blood pressure: tumitibok ang puso sa itaas, nagpapahinga sa ibaba
~LDL and HDL cholesterol|two kinds: high LDL can clog arteries, HDL helps carry cholesterol away|dalawang uri: puwedeng bumara ang mataas na LDL, tumutulong mag-alis ang HDL
triglycerides|a type of fat in blood that rises with extra calories, sugar and alcohol|uri ng taba sa dugo na tumataas sa sobrang calorie, asukal at alak
a benign tumor|a growth that is not cancer|tubong hindi cancer
~benign and malignant tumors|two kinds of growth: benign does not spread, malignant is cancer and can|dalawang uri ng tubo: hindi kumakalat ang benign, cancer at puwedeng kumalat ang malignant
metastasis|cancer spreading from where it began to other parts|pagkalat ng cancer mula sa pinagsimulan papunta sa ibang bahagi
remission|a time when signs of a disease shrink or disappear|panahong lumiliit o nawawala ang palatandaan ng sakit
a relapse|the return of an illness after getting better|pagbabalik ng sakit pagkatapos gumaling
a comorbidity|having another health condition at the same time|pagkakaroon ng iba pang sakit nang sabay
a syndrome|a group of signs that often appear together|grupo ng senyales na madalas magkasama
~congenital and hereditary conditions|two ideas: congenital means present at birth, hereditary means passed through genes|dalawang ideya: naroon na sa pagsilang ang congenital, namana sa gene ang hereditary
a screening test|a check for disease before signs appear|pagsusuri bago pa lumabas ang senyales
a booster shot|an extra vaccine dose that refreshes protection|dagdag na bakuna na nagpapalakas muli ng proteksiyon
how an mRNA vaccine is defined|a vaccine that gives cells instructions to make a harmless piece of a germ|bakunang nagbibigay ng utos sa cell na gumawa ng hindi nakapipinsalang bahagi ng mikrobyo
an antiseptic|a substance that stops germs on skin|sangkap na pumipigil ng mikrobyo sa balat
~antiseptics and disinfectants|two germ killers: antiseptics are for skin, disinfectants for surfaces|dalawang pamatay-mikrobyo: sa balat ang antiseptic, sa ibabaw ng bagay ang disinfectant
an analgesic|a medicine that relieves pain|gamot sa sakit
an antihistamine|a medicine that eases allergy signs; some kinds cause sleepiness|gamot na nagpapagaan ng allergy; nakakaantok ang ilan
an antacid|a medicine that neutralizes stomach acid|gamot na nagpapahina ng asido sa tiyan
a laxative|a medicine that helps bowel movement|gamot na tumutulong dumumi
a diuretic|a medicine that makes the body pass more water and salt|gamot na nagpapalabas ng tubig at asin sa ihi
an anticoagulant|a medicine that slows blood clotting; people taking one need regular checks|gamot na nagpapabagal ng pamumuo ng dugo; kailangan ng regular na suri
a vasectomy|a small operation that blocks sperm, meant to be permanent|maliit na operasyong humaharang sa semilya, layong permanente
an IUD|a small device placed in the womb by a trained provider to prevent pregnancy|maliit na device na inilalagay sa matris ng sinanay na provider para maiwasan ang pagbubuntis
prenatal care|health care during pregnancy|pangangalaga habang buntis
a midwife|a professional who cares for women in pregnancy and birth|propesyonal na nag-aalaga sa buntis at nanganganak
breastfeeding|feeding a baby breast milk; WHO advises only breast milk for the first six months|pagpapasuso; payo ng WHO na gatas ng ina lang sa unang anim na buwan
colostrum|the thick first milk, rich in antibodies|malapot na unang gatas na sagana sa antibody
a balanced plate|half vegetables and fruit, a quarter whole grains, a quarter protein|kalahating gulay at prutas, sangkapat na whole grain, sangkapat na protina
the glycemic index|a scale of how fast a food raises blood sugar|sukatan kung gaano kabilis pinatataas ng pagkain ang blood sugar
monosodium glutamate|a savory seasoning, MSG, considered safe in normal amounts by food agencies|pampalasang MSG, itinuturing na ligtas ng mga food agency sa karaniwang dami
"""

TESTS = """
a blood test|checking a blood sample for signs of health or disease|pagsusuri ng sample ng dugo para sa palatandaan ng kalusugan o sakit
an X-ray|a picture made with a small dose of radiation, best for bones and lungs|larawang gawa sa kaunting radiation, mahusay sa buto at baga
an MRI|a detailed scan that uses magnets and radio waves, with no X-rays|detalyadong scan gamit ang magnet at radio wave, walang X-ray
a CT scan|many X-ray slices joined by a computer|maraming hiwa ng X-ray na pinagsama ng computer
an endoscopy|looking inside the body with a thin tube and camera|pagtingin sa loob ng katawan gamit ang manipis na tubong may camera
a colonoscopy|a camera check of the large intestine that can find and remove growths|pagsusuri ng large intestine gamit ang camera na nakakakita at nakakaalis ng tubo
a mammogram|a breast X-ray used to look for cancer early|X-ray ng suso para maagang makita ang cancer
a Pap smear|a test of cervix cells for early changes|test ng cell ng cervix para sa maagang pagbabago
a biopsy|taking a small piece of tissue to study|pagkuha ng maliit na piraso ng tisyu para suriin
an echocardiogram|an ultrasound of the moving heart|ultrasound ng gumagalaw na puso
an EEG|a test that records the brain's electrical activity|test na nagtatala ng kuryente ng utak
an A1C test|a blood test showing average blood sugar over about three months|test sa dugo na nagpapakita ng average na blood sugar sa mga tatlong buwan
a lipid panel|a blood test for cholesterol and triglycerides|test sa dugo para sa cholesterol at triglyceride
a PCR test|a lab test that copies genetic material to find germs|lab test na kumokopya ng genetic material para mahanap ang mikrobyo
a rapid antigen test|a quick test for proteins of a germ, less sensitive than PCR|mabilis na test sa protina ng mikrobyo, mas mababa ang sensitivity kaysa PCR
a bone density scan|a low-dose X-ray that measures bone strength|mahinang X-ray na sumusukat sa tibay ng buto
an allergy test|a skin or blood check for reactions to certain things|pagsusuri sa balat o dugo ng reaksiyon sa ilang bagay
a stool test|a check of feces for blood, germs or parasites|pagsusuri ng dumi para sa dugo, mikrobyo o parasite
a hearing test|a check of the softest sounds a person can hear|pagsusuri ng pinakamahinang tunog na naririnig ng tao
genetic testing|looking at DNA for changes linked to health conditions|pagtingin sa DNA para sa pagbabagong kaugnay ng kalusugan
dialysis|a machine or belly fluid doing the filtering work of failed kidneys|makina o likido sa tiyan na nagsasala kapalit ng bumagsak na bato
chemotherapy|medicines that kill fast-growing cells such as cancer|gamot na pumapatay ng mabilis lumaking cell gaya ng cancer
radiation therapy|focused rays that damage cancer cells|nakatutok na sinag na sumisira sa cancer cell
an organ transplant|replacing a failed organ with a healthy donated one|pagpalit ng bumagsak na organ ng malusog mula sa donor
a blood transfusion|giving donated blood through a vein|pagbibigay ng donasyong dugo sa ugat
anesthesia|medicine that prevents pain in surgery, for one area or the whole body|gamot na pumipigil ng sakit sa operasyon, sa isang bahagi o buong katawan
an IV drip|fluid or medicine given slowly into a vein|likido o gamot na dahan-dahang ipinapasok sa ugat
a pacemaker|a small implanted device that keeps the heartbeat steady|maliit na nakatanim na device na nagpapanatili ng tibok
a stent|a tiny tube that holds a narrowed blood vessel open|maliit na tubong nagbubukas ng kumipot na ugat
a cesarean section|birth through a cut in the belly and womb|panganganak sa hiwa sa tiyan at matris
laparoscopic surgery|surgery through small cuts using a camera|operasyon sa maliliit na hiwa gamit ang camera
LASIK|laser surgery that reshapes the front of the eye to correct sight|laser na operasyon na humuhubog sa harap ng mata para itama ang paningin
an inhaler|a handheld device that sends medicine into the lungs|hawak na device na naghahatid ng gamot sa baga
a prosthesis|an artificial body part, such as a leg|artipisyal na bahagi ng katawan, gaya ng binti
a hearing aid|a small device that makes sounds louder|maliit na device na nagpapalakas ng tunog
a stethoscope|the tool for listening to the heart and lungs|gamit sa pakikinig sa puso at baga
a pulse oximeter|a finger clip that estimates blood oxygen|inilalagay sa daliri para tantiyahin ang oxygen sa dugo
a glucose meter|a device that reads blood sugar from a drop of blood|device na bumabasa ng blood sugar mula sa patak ng dugo
acupuncture|a traditional Chinese practice of placing thin needles; evidence is best for some kinds of pain|tradisyong Chinese ng paglalagay ng manipis na karayom; mas may ebidensiya sa ilang uri ng sakit
stem cell therapy|using cells that can become other cells; proven for some blood diseases, unproven for many claims|paggamit ng cell na nagiging ibang cell; napatunayan sa ilang sakit sa dugo, hindi sa maraming sinasabi
"""

EMERGENCY = """
the United States|United States|911|=|=
Canada|Canada|911|=|=
Mexico|Mexico|911|=|=
the United Kingdom|United Kingdom|999 or 112|=|=
Ireland|Ireland|112 or 999|=|=
Australia|Australia|000|=|=
New Zealand|New Zealand|111|=|=
Japan|Japan|110|119|119
South Korea|South Korea|112|119|119
China|China|110|120|119
Hong Kong|Hong Kong|999|=|=
Macau|Macau|999|=|=
Taiwan|Taiwan|110|119|119
Singapore|Singapore|999|995|995
Malaysia|Malaysia|999|=|=
Thailand|Thailand|191|1669|199
Vietnam|Vietnam|113|115|114
Indonesia|Indonesia|112|=|=
Brunei|Brunei|993|991|995
Cambodia|Cambodia|117|119|118
Laos|Laos|191|195|190
India|India|112|=|=
Bangladesh|Bangladesh|999|=|=
Nepal|Nepal|100|102|101
the United Arab Emirates|United Arab Emirates|999|998|997
Saudi Arabia|Saudi Arabia|911|997|998
Qatar|Qatar|999|=|=
Kuwait|Kuwait|112|=|=
Bahrain|Bahrain|999|=|=
Oman|Oman|9999|=|=
Jordan|Jordan|911|=|=
Israel|Israel|100|101|102
Germany|Germany|110|112|112
France|France|17|15 or 112|18 or 112
Italy|Italy|112|=|=
Spain|Spain|112|=|=
Portugal|Portugal|112|=|=
the Netherlands|Netherlands|112|=|=
Belgium|Belgium|101 or 112|112|112
Switzerland|Switzerland|117|144|118
Austria|Austria|133 or 112|144|122
Greece|Greece|100 or 112|166 or 112|199 or 112
Poland|Poland|997 or 112|999 or 112|998 or 112
Czechia|Czechia|158 or 112|155 or 112|150 or 112
Hungary|Hungary|107 or 112|104 or 112|105 or 112
Romania|Romania|112|=|=
Sweden|Sweden|112|=|=
Norway|Norway|112|113|110
Denmark|Denmark|112|=|=
Finland|Finland|112|=|=
Iceland|Iceland|112|=|=
Russia|Russia|102 or 112|103 or 112|101 or 112
Brazil|Brazil|190|192|193
Argentina|Argentina|911|=|=
Chile|Chile|133|131|132
Papua New Guinea|Papua New Guinea|112|111|110
"""

DAYS = """
World Health Day|April 7|Abril 7|the founding of the World Health Organization in 1948|pagkakatatag ng World Health Organization noong 1948
World Cancer Day|February 4|Pebrero 4|cancer awareness, prevention and care|kamalayan, pag-iwas at pangangalaga sa cancer
World TB Day|March 24|Marso 24|the day in 1882 when Robert Koch announced the cause of tuberculosis|araw noong 1882 nang ianunsiyo ni Robert Koch ang sanhi ng tuberculosis
World Autism Awareness Day|April 2|Abril 2|understanding and inclusion of autistic people|pag-unawa at pagsasama sa mga taong may autism
World Malaria Day|April 25|Abril 25|the fight against malaria|laban sa malaria
World No Tobacco Day|May 31|Mayo 31|the harm of tobacco|pinsala ng tabako
World Blood Donor Day|June 14|Hunyo 14|voluntary blood donors, on Karl Landsteiner's birthday|mga boluntaryong nagbibigay ng dugo, kaarawan ni Karl Landsteiner
World Hepatitis Day|July 28|Hulyo 28|viral hepatitis, on Baruch Blumberg's birthday|viral hepatitis, kaarawan ni Baruch Blumberg
World Heart Day|September 29|Setyembre 29|heart disease and stroke|sakit sa puso at stroke
World Mental Health Day|October 10|Oktubre 10|mental health and support for it|kalusugang pangkaisipan at suporta rito
World Diabetes Day|November 14|Nobyembre 14|diabetes, on Frederick Banting's birthday|diabetes, kaarawan ni Frederick Banting
World AIDS Day|December 1|Disyembre 1|people affected by HIV|mga naaapektuhan ng HIV
Global Handwashing Day|October 15|Oktubre 15|washing hands with soap|paghuhugas ng kamay gamit ang sabon
International Nurses Day|May 12|Mayo 12|nurses, on Florence Nightingale's birthday|mga nars, kaarawan ni Florence Nightingale
"""

PEOPLE = """
hippocrates|Hippocrates|c. 460 – c. 370 BC|was a Greek physician called the father of medicine, whose name is on the oath of doctors|Griyegong manggagamot na tinawag na ama ng medisina at pinagmulan ng pangalan ng panunumpa ng doktor|Hippocratic Oath
galen|Galen|129 – c. 216|was a Greek physician in the Roman Empire whose ideas ruled medicine for over a thousand years|Griyegong manggagamot sa Roman Empire na sinunod ang ideya nang mahigit isang libong taon|anatomy
william_harvey|William Harvey|1578–1657|was an English doctor who showed in 1628 that the heart pumps blood in a circle|Ingles na doktor na nagpakita noong 1628 na umiikot ang dugo sa bomba ng puso|circulation
edward_jenner|Edward Jenner|1749–1823|was an English doctor who made the first vaccine, against smallpox, in 1796|Ingles na doktor na gumawa ng unang bakuna, laban sa smallpox, noong 1796|smallpox
ignaz_semmelweis|Ignaz Semmelweis|1818–1865|was a Hungarian doctor who showed that handwashing saves mothers from fever after birth|Hungarian na doktor na nagpakitang nakaliligtas sa ina ang paghuhugas ng kamay|handwashing
joseph_lister|Joseph Lister|1827–1912|was a British surgeon who made operations safer by killing germs|British na siruhano na nagpaligtas ng operasyon sa pagpatay ng mikrobyo|antiseptic
florence_nightingale|Florence Nightingale|1820–1910|was a British nurse who founded modern nursing and used statistics to improve hospitals|British na nars na nagtatag ng modernong nursing at gumamit ng statistics para sa ospital|nursing
john_snow_doctor|John Snow|1813–1858|was an English doctor who traced an 1854 cholera outbreak in London to a water pump|Ingles na doktor na natunton ang cholera sa London noong 1854 sa isang poso|cholera;epidemiology
robert_koch|Robert Koch|1843–1910|was a German doctor who found the bacteria behind tuberculosis, cholera and anthrax|German na doktor na nakahanap ng bacteria ng tuberculosis, cholera at anthrax|bacteriology
frederick_banting|Frederick Banting|1891–1941|was a Canadian doctor who helped discover insulin in 1921 and won the 1923 Nobel Prize|doktor na taga-Canada na katuwang sa pagtuklas ng insulin noong 1921 at nanalo ng Nobel noong 1923|insulin
jonas_salk|Jonas Salk|1914–1995|was an American scientist who made the first widely used polio vaccine and did not patent it|Amerikanong siyentipiko na gumawa ng unang malawak na bakuna sa polio at hindi ito pina-patent|polio vaccine
karl_landsteiner|Karl Landsteiner|1868–1943|was an Austrian-American scientist who discovered the A, B and O blood groups|Austrian-American na siyentipiko na nakatuklas ng blood group na A, B at O|blood types
christiaan_barnard|Christiaan Barnard|1922–2001|was a South African surgeon who did the first human heart transplant in December 1967|siruhano na taga-South Africa na gumawa ng unang heart transplant sa tao noong Disyembre 1967|heart transplant
elizabeth_blackwell|Elizabeth Blackwell|1821–1910|was the first woman to earn a medical degree in the United States, in 1849|unang babaeng nakakuha ng medical degree sa United States, noong 1849|women in medicine
tu_youyou|Tu Youyou|born 1930|is a Chinese scientist whose discovery of artemisinin against malaria won a share of the 2015 Nobel Prize|siyentipikong taga-China na kabahagi sa Nobel noong 2015 dahil sa artemisinin laban sa malaria|malaria
henry_dunant|Henry Dunant|1828–1910|was a Swiss businessman who inspired the Red Cross and shared the first Nobel Peace Prize in 1901|Swiss na negosyante na pinagmulan ng Red Cross at kabahagi sa unang Nobel Peace Prize noong 1901|Red Cross
"""

FACTS = """
who_organization|what|What is the World Health Organization? ; What does the WHO do?|Ano ang World Health Organization? ; Ano ang ginagawa ng WHO?|The WHO is the United Nations agency for health, founded on April 7, 1948 and based in Geneva. It sets guidelines, tracks outbreaks and supports countries.|WHO ang ahensiya ng United Nations sa kalusugan, itinatag noong Abril 7, 1948 at nasa Geneva. Nagbibigay ito ng gabay, nagbabantay ng outbreak at tumutulong sa bansa.|WHO;Geneva
red_cross|what|What is the Red Cross? ; What does the Red Cross do?|Ano ang Red Cross? ; Ano ang ginagawa ng Red Cross?|A worldwide humanitarian movement begun in Geneva in 1863. It helps people in war and disaster, teaches first aid and collects blood in many countries. The Red Crescent is part of it.|Pandaigdig na makataong kilusan na nagsimula sa Geneva noong 1863. Tumutulong sa digmaan at sakuna, nagtuturo ng first aid at nangongolekta ng dugo. Kasama nito ang Red Crescent.|Red Crescent
msf|what|What is Doctors Without Borders?|Ano ang Doctors Without Borders?|An independent medical charity founded in France in 1971, also called Médecins Sans Frontières. It treats people in conflicts and outbreaks and won the 1999 Nobel Peace Prize.|Malayang medikal na kawanggawa na itinatag sa France noong 1971, tinatawag ding Médecins Sans Frontières. Gumagamot sa digmaan at outbreak at nanalo ng Nobel Peace Prize noong 1999.|MSF
unicef|what|What is UNICEF?|Ano ang UNICEF?|The United Nations agency for children, created in 1946. It works on health, nutrition, clean water, education and protection.|Ahensiya ng United Nations para sa bata, itinatag noong 1946. Kalusugan, nutrisyon, malinis na tubig, edukasyon at proteksiyon ang gawain nito.|children
us_cdc|what|What is the CDC?|Ano ang CDC?|The Centers for Disease Control and Prevention, the US public health agency based in Atlanta. Many countries have a similar body.|Centers for Disease Control and Prevention, ahensiya ng US sa pampublikong kalusugan na nasa Atlanta. May katulad nito sa maraming bansa.|Atlanta
eu_112|what|What is the emergency number in Europe? ; What number do I call for emergency in the EU?|Ano ang emergency number sa Europe? ; Anong numero ang tatawagan sa emergency sa EU?|112 works in every European Union country, free from any phone. Some countries also keep separate numbers.|112 ang gumagana sa lahat ng bansa sa European Union, libre sa anumang phone. May hiwalay ding numero ang ilang bansa.|112|as_of=2026-12
no_signal_emergency|what|Can I call emergency numbers without load or signal? ; Emergency call with no SIM signal|Puwede bang tumawag sa emergency kahit walang load o signal?|Most phones can place emergency calls without credit, and through another network if yours has no signal. If no network at all is in reach, the call cannot go through.|Karaniwang nakakatawag sa emergency kahit walang load, at sa ibang network kung wala ang sa iyo. Hindi makakatawag kapag walang kahit anong network.|SOS
call_emergency_tips|how|What should I say when I call an ambulance?|Ano ang sasabihin kapag tumatawag ng ambulansiya?|Say where you are first, then what happened, how many are hurt and whether they are awake and breathing. Stay on the line and follow instructions.|Sabihin muna kung nasaan ka, saka kung ano ang nangyari, ilan ang nasaktan at kung gising at humihinga. Huwag ibaba at sundin ang utos.|ambulance call
how_much_water|how|How much water should I drink a day? ; Do I need eight glasses of water?|Gaano karaming tubig ang dapat inumin sa isang araw? ; Kailangan ba ang walong baso ng tubig?|There is no single number for everyone. Need rises with heat, exercise and illness, and food gives water too. Pale yellow urine and little thirst are good signs. Some heart or kidney conditions need limits from a doctor.|Walang iisang bilang para sa lahat. Tumataas ang kailangan sa init, ehersisyo at sakit, at may tubig din sa pagkain. Mabuting senyales ang maputlang dilaw na ihi. May kondisyon sa puso o bato na may limit mula sa doktor.|hydration
how_much_sleep|how|How many hours of sleep do people need?|Ilang oras ng tulog ang kailangan ng tao?|Most adults do best with at least 7 hours. Teens need about 8 to 10, school children 9 to 12, and younger children more with naps.|Mainam sa karamihan ng matanda ang hindi bababa sa 7 oras. Mga 8 hanggang 10 sa teenager, 9 hanggang 12 sa batang nag-aaral, at mas marami sa mas bata.|sleep hours
exercise_weekly|how|How much exercise do adults need each week?|Gaano karaming ehersisyo ang kailangan ng matanda bawat linggo?|WHO suggests 150 to 300 minutes of moderate activity a week, plus muscle work on two or more days. Any movement is better than none.|Mungkahi ng WHO ang 150 hanggang 300 minuto ng katamtamang galaw bawat linggo, at pagpapalakas ng kalamnan sa dalawa o higit pang araw. Mas mabuti ang kahit kaunting galaw.|WHO guideline
why_fever|why|Why do we get a fever?|Bakit tayo nilalagnat?|The brain raises the body's set temperature to help fight germs. It is a sign of illness, not an illness itself. Babies under three months with fever, or fever with a stiff neck or confusion, need care at once.|Itinataas ng utak ang temperatura para labanan ang mikrobyo. Senyales ito ng sakit, hindi mismong sakit. Ipatingin agad ang sanggol na wala pang tatlong buwan, o lagnat na may matigas na leeg o pagkalito.|fever
why_yawn|why|Why do we yawn?|Bakit tayo humihikab?|Scientists are not sure. Ideas include cooling the brain and staying alert. Yawning is also contagious, especially among people who are close.|Hindi pa tiyak ng siyentipiko. Kabilang sa ideya ang pagpapalamig ng utak at pananatiling alerto. Nakakahawa rin ang hikab, lalo sa malapit sa isa't isa.|yawning
why_hiccups|why|Why do we get hiccups?|Bakit tayo sinisinok?|The diaphragm tightens suddenly and the vocal cords snap shut. Eating fast, fizzy drinks and excitement can set them off. See a doctor if they last over two days.|Biglang humihigpit ang diaphragm at sumasara ang vocal cord. Puwedeng dahil sa mabilis na kain, softdrink at tuwa. Magpatingin kung lampas dalawang araw.|sinok
why_sneeze|why|Why do we sneeze?|Bakit tayo bumabahing?|Sneezing blasts dust, germs or irritants out of the nose. Bright light also triggers it in some people.|Inilalabas ng bahing ang alikabok, mikrobyo o nakakairita sa ilong. May ilang nababahing din sa maliwanag na ilaw.|bahing
why_goosebumps|why|Why do we get goosebumps?|Bakit tayo kinikilabutan?|Tiny muscles pull hairs upright when we are cold or moved. In furry ancestors this trapped heat and made them look larger.|Hinihila ng maliliit na kalamnan ang balahibo kapag nilalamig o naaantig. Sa mabalahibong ninuno, nagpapainit ito at nagpapalaki ng itsura.|kilabot
why_feet_tingle|why|Why does my foot fall asleep?|Bakit namamanhid ang paa kapag nakaupo?|Pressure on nerves blocks their signals; tingling comes as they recover. See a doctor if numbness happens often or without pressure.|Naiipit ang nerve kaya nahaharang ang signal; may pangingilig habang bumabalik. Magpatingin kung madalas o walang dahilan.|pins and needles
why_sweat|why|Why do we sweat?|Bakit tayo pinapawisan?|Sweat cools the skin as it dries. Stress can also cause it. Sweat itself has little smell; skin bacteria make the odor.|Pinapalamig ng pawis ang balat habang natutuyo. Puwede ring dahil sa stress. Halos walang amoy ang pawis; bacteria sa balat ang gumagawa ng amoy.|pawis
cold_or_flu|compare|What is the difference between a cold and the flu?|Ano ang pagkakaiba ng sipon at trangkaso?|A cold builds slowly and stays mostly in the nose and throat. Flu hits suddenly with fever, body aches and strong tiredness, and can be serious for older adults, babies and pregnant people.|Dahan-dahan ang sipon at nasa ilong at lalamunan. Biglaan ang trangkaso na may lagnat, sakit ng katawan at matinding pagod, at delikado sa matatanda, sanggol at buntis.|cold vs flu
cold_weather_colds|what|Does cold weather cause colds? ; Can you get sick from being wet in the rain?|Nagkakasipon ba dahil sa lamig? ; Nagkakasakit ba kapag naulanan?|Viruses cause colds, not rain or cold air by themselves. People crowd indoors in such weather and viruses spread more easily.|Virus ang sanhi ng sipon, hindi mismong ulan o lamig. Nagsisiksikan sa loob ang tao sa ganitong panahon kaya mas madaling kumalat ang virus.|cold myth
antibiotics_for_colds|what|Do antibiotics work on colds and flu? ; Should I take antibiotics for a cold?|Gumagana ba ang antibiotic sa sipon at trangkaso?|No. Colds and flu come from viruses, and antibiotics act only on bacteria. Using them without need helps resistant germs grow.|Hindi. Virus ang sanhi ng sipon at trangkaso, at bacteria lang ang tinatablan ng antibiotic. Lumalakas ang mikrobyo kapag ginamit nang hindi kailangan.|antibiotic misuse
ten_percent_brain|what|Do we use only 10 percent of our brain? ; Is the 10 percent brain myth true?|Totoo bang 10 porsiyento lang ng utak ang ginagamit natin?|No. Brain scans show activity across the whole brain, even in sleep. The claim is a myth.|Hindi. Ipinapakita ng brain scan na gumagana ang buong utak, kahit tulog. Alamat lang ito.|brain myth
cracking_knuckles|what|Does cracking knuckles cause arthritis? ; Is it bad to crack your knuckles?|Nagkaka-arthritis ba kapag nagpapalagutok ng daliri?|Studies have not found that it does. The pop comes from gas bubbles in joint fluid. Pain or swelling is a reason to have it checked.|Walang nakitang ganoon sa mga pag-aaral. Bula ng gas sa likido ng kasukasuan ang tunog. Ipatingin kung may sakit o maga.|knuckles
hair_after_shaving|what|Does shaving make hair grow back thicker? ; Shaving and hair thickness|Kumakapal ba ang buhok kapag inahit?|No. Cut hair has a blunt tip, so it feels rougher, but its thickness and color stay the same.|Hindi. Mapurol ang dulo ng ahit na buhok kaya mas magaspang, pero pareho ang kapal at kulay.|shaving myth
detox_diets|what|Do detox diets work? ; Are detox drinks effective?|Gumagana ba ang detox diet?|There is little good evidence for them. The liver and kidneys already clear waste. Very strict plans can be risky, especially for people with health conditions.|Kaunti ang matibay na ebidensiya. Naglilinis na ang atay at bato. Delikado ang sobrang higpit, lalo sa may kondisyon.|detox
check_health_info|how|How do I know if health information online is reliable?|Paano malalaman kung maaasahan ang health info online?|See who wrote it, when, and what proof it gives. Prefer health agencies, hospitals and medical groups. Be wary of miracle cures, secrets and sites selling the product they praise.|Tingnan kung sino ang sumulat, kailan, at ano ang patunay. Unahin ang health agency, ospital at samahan ng doktor. Mag-ingat sa himalang gamot at site na nagbebenta ng pinupuri nito.|health misinformation
prepare_doctor_visit|how|How do I prepare for a doctor's visit?|Paano maghanda sa pagpapatingin sa doktor?|Write your symptoms and when they began, list all medicines and allergies, bring past results, and put your top three questions first. Ask them to repeat what is unclear.|Isulat ang nararamdaman at kung kailan nagsimula, ilista ang gamot at allergy, dalhin ang lumang resulta, at unahin ang tatlong tanong. Ipaulit ang hindi malinaw.|doctor appointment
medicine_storage|how|How should medicines be stored?|Paano dapat itago ang gamot?|Keep them in the original pack, cool and dry unless the label says otherwise, and locked away from children. Check expiry dates and ask a pharmacist how to discard old ones.|Panatilihin sa orihinal na lalagyan, malamig at tuyo maliban kung iba ang nasa label, at nakakandado sa bata. Tingnan ang expiry at itanong sa pharmacist kung paano itapon ang luma.|storing medicine
travel_health|what|What health preparations should I make before traveling abroad?|Ano ang ihahanda sa kalusugan bago bumiyahe sa ibang bansa?|See a clinic four to six weeks ahead about vaccines and local risks. Carry medicines in original packs with a prescription copy, check that they are legal there, and get travel insurance.|Magpunta sa klinika apat hanggang anim na linggo bago umalis tungkol sa bakuna at panganib doon. Dalhin ang gamot sa orihinal na lalagyan na may kopya ng reseta, tiyaking legal doon, at kumuha ng travel insurance.|travel clinic
yellow_card|what|What is the yellow card for travel?|Ano ang yellow card sa biyahe?|The International Certificate of Vaccination, a WHO-approved booklet that proves vaccination, mainly against yellow fever. Some countries ask for it on entry.|International Certificate of Vaccination, booklet na aprobado ng WHO na patunay ng bakuna, lalo sa yellow fever. Hinihingi ito ng ilang bansa sa pagpasok.|ICVP
smallpox_eradicated|when|When was smallpox eradicated?|Kailan naubos ang smallpox?|The last natural case was in Somalia in 1977, and the WHO declared the world free of it in 1980. It is the only human disease ever wiped out.|Sa Somalia noong 1977 ang huling likas na kaso, at idineklara ng WHO na ubos na noong 1980. Ito ang tanging sakit ng tao na tuluyang naubos.|eradication
penicillin_history|who|Who discovered penicillin?|Sino ang nakatuklas ng penicillin?|Alexander Fleming noticed in 1928 that a mold killed bacteria. Howard Florey, Ernst Chain and their team later turned it into a medicine.|Napansin ni Alexander Fleming noong 1928 na pinapatay ng amag ang bacteria. Ginawa itong gamot nina Howard Florey, Ernst Chain at kasama nila.|Fleming
spanish_flu|what|What was the 1918 flu pandemic?|Ano ang flu pandemic noong 1918?|A flu that spread worldwide in 1918–1920 and killed an estimated 50 million people. It was called Spanish flu because Spain's press reported it freely, not because it began there.|Trangkasong kumalat sa mundo noong 1918–1920 at pumatay ng tinatayang 50 milyon. Spanish flu ang tawag dahil malayang nagbalita ang Spain, hindi dahil doon nagsimula.|Spanish flu
blue_zones|what|What are Blue Zones?|Ano ang Blue Zones?|Places said to have many people living past 100, such as Okinawa and Sardinia. Shared habits include plants, walking and close ties. Some researchers question the age records.|Mga lugar na sinasabing maraming umaabot sa 100, gaya ng Okinawa at Sardinia. Kabilang sa gawi ang gulay, lakad at malapit na ugnayan. May nagdududa sa talaan ng edad.|longevity
normal_vital_signs|what|What are the vital signs?|Ano ang mga vital signs?|Body temperature, heart rate, breathing rate and blood pressure. Oxygen level is often added. They give a quick picture of how the body is doing.|Temperatura, tibok ng puso, bilis ng hinga at blood pressure. Madalas idagdag ang oxygen level. Mabilis na larawan ito ng lagay ng katawan.|vital signs
human_bones_count|how|How many bones does an adult have?|Ilan ang buto ng matanda?|206. Babies have about 270 to 300 softer parts, and many join together as they grow.|206. Mga 270 hanggang 300 mas malambot na bahagi ang sa sanggol, at marami ang nagdudugtong habang lumalaki.|bones
help_choking_abroad|what|What should I do if someone faints in public?|Ano ang gagawin kapag may nahimatay sa publiko?|Check that it is safe, see if they respond and breathe, and call for help. If breathing, lay them on the side. If not breathing normally, call emergency services and start CPR, using an AED if there is one.|Tiyaking ligtas, tingnan kung sumasagot at humihinga, at humingi ng tulong. Kung humihinga, ihiga nang patagilid. Kung hindi normal ang hinga, tumawag sa emergency at mag-CPR, gamit ang AED kung mayroon.|unconscious
"""
