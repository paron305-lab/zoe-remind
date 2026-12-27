"""H6+6 — Science, mas malalim: mga talaan at dagdag na salita. Binabasa ng gen_lang_sci.py.

MASS: element|numero|atomic mass|group (0 = f-block)|period|uri EN|uri TL        (sd5)
FORMULAS: slug|pangalan EN|pangalan TL|formula|paliwanag EN|paliwanag TL           (sd6)
OLOGY: larangan|EN|TL     TOOLS: kagamitan|EN|TL     PREFIX: prefix|simbolo|EN|TL  (sd11)
YOUNG: hayop|anak|lalaki|babae|grupo     SPEED: hayop|EN|TL                          (sd3)
MORE_*: pangalan|EN|TL, dagdag sa pack na iyon
"""

MASS = """
hydrogen|1|1.008|1|1|nonmetal|nonmetal
helium|2|4.003|18|1|noble gas|noble gas
lithium|3|6.94|1|2|alkali metal|alkali metal
beryllium|4|9.012|2|2|alkaline earth metal|alkaline earth metal
boron|5|10.81|13|2|metalloid|metalloid
carbon|6|12.011|14|2|nonmetal|nonmetal
nitrogen|7|14.007|15|2|nonmetal|nonmetal
oxygen|8|15.999|16|2|nonmetal|nonmetal
fluorine|9|18.998|17|2|halogen|halogen
neon|10|20.180|18|2|noble gas|noble gas
sodium|11|22.990|1|3|alkali metal|alkali metal
magnesium|12|24.305|2|3|alkaline earth metal|alkaline earth metal
aluminum|13|26.982|13|3|metal|metal
silicon|14|28.085|14|3|metalloid|metalloid
phosphorus|15|30.974|15|3|nonmetal|nonmetal
sulfur|16|32.06|16|3|nonmetal|nonmetal
chlorine|17|35.45|17|3|halogen|halogen
argon|18|39.95|18|3|noble gas|noble gas
potassium|19|39.098|1|4|alkali metal|alkali metal
calcium|20|40.078|2|4|alkaline earth metal|alkaline earth metal
scandium|21|44.956|3|4|transition metal|transition metal
titanium|22|47.867|4|4|transition metal|transition metal
vanadium|23|50.942|5|4|transition metal|transition metal
chromium|24|51.996|6|4|transition metal|transition metal
manganese|25|54.938|7|4|transition metal|transition metal
iron|26|55.845|8|4|transition metal|transition metal
cobalt|27|58.933|9|4|transition metal|transition metal
nickel|28|58.693|10|4|transition metal|transition metal
copper|29|63.546|11|4|transition metal|transition metal
zinc|30|65.38|12|4|transition metal|transition metal
gallium|31|69.723|13|4|metal|metal
germanium|32|72.630|14|4|metalloid|metalloid
arsenic|33|74.922|15|4|metalloid|metalloid
selenium|34|78.971|16|4|nonmetal|nonmetal
bromine|35|79.904|17|4|halogen|halogen
krypton|36|83.798|18|4|noble gas|noble gas
rubidium|37|85.468|1|5|alkali metal|alkali metal
strontium|38|87.62|2|5|alkaline earth metal|alkaline earth metal
yttrium|39|88.906|3|5|transition metal|transition metal
zirconium|40|91.224|4|5|transition metal|transition metal
niobium|41|92.906|5|5|transition metal|transition metal
molybdenum|42|95.95|6|5|transition metal|transition metal
ruthenium|44|101.07|8|5|transition metal|transition metal
rhodium|45|102.91|9|5|transition metal|transition metal
palladium|46|106.42|10|5|transition metal|transition metal
silver|47|107.87|11|5|transition metal|transition metal
cadmium|48|112.41|12|5|transition metal|transition metal
indium|49|114.82|13|5|metal|metal
tin|50|118.71|14|5|metal|metal
antimony|51|121.76|15|5|metalloid|metalloid
tellurium|52|127.60|16|5|metalloid|metalloid
iodine|53|126.90|17|5|halogen|halogen
xenon|54|131.29|18|5|noble gas|noble gas
cesium|55|132.91|1|6|alkali metal|alkali metal
barium|56|137.33|2|6|alkaline earth metal|alkaline earth metal
lanthanum|57|138.91|0|6|lanthanide|lanthanide
cerium|58|140.12|0|6|lanthanide|lanthanide
praseodymium|59|140.91|0|6|lanthanide|lanthanide
neodymium|60|144.24|0|6|lanthanide|lanthanide
samarium|62|150.36|0|6|lanthanide|lanthanide
europium|63|151.96|0|6|lanthanide|lanthanide
gadolinium|64|157.25|0|6|lanthanide|lanthanide
terbium|65|158.93|0|6|lanthanide|lanthanide
dysprosium|66|162.50|0|6|lanthanide|lanthanide
holmium|67|164.93|0|6|lanthanide|lanthanide
erbium|68|167.26|0|6|lanthanide|lanthanide
thulium|69|168.93|0|6|lanthanide|lanthanide
ytterbium|70|173.05|0|6|lanthanide|lanthanide
lutetium|71|174.97|0|6|lanthanide|lanthanide
hafnium|72|178.49|4|6|transition metal|transition metal
tantalum|73|180.95|5|6|transition metal|transition metal
tungsten|74|183.84|6|6|transition metal|transition metal
rhenium|75|186.21|7|6|transition metal|transition metal
osmium|76|190.23|8|6|transition metal|transition metal
iridium|77|192.22|9|6|transition metal|transition metal
platinum|78|195.08|10|6|transition metal|transition metal
gold|79|196.97|11|6|transition metal|transition metal
mercury|80|200.59|12|6|transition metal|transition metal
thallium|81|204.38|13|6|metal|metal
lead|82|207.2|14|6|metal|metal
bismuth|83|208.98|15|6|metal|metal
thorium|90|232.04|0|7|actinide|actinide
protactinium|91|231.04|0|7|actinide|actinide
uranium|92|238.03|0|7|actinide|actinide
"""

FORMULAS = """
speed|speed|bilis|speed = distance ÷ time|Going 120 km in 2 hours is 60 km/h.|60 km/h ang 120 km sa loob ng 2 oras.
acceleration|acceleration|acceleration|a = (final velocity − initial velocity) ÷ time|From 0 to 20 m/s in 4 s is 5 m/s².|5 m/s² ang mula 0 hanggang 20 m/s sa 4 s.
force|force|force|F = m × a|Moving 10 kg at 2 m/s² takes 20 newtons.|20 newton ang kailangan sa 10 kg na bumibilis nang 2 m/s².
weight|weight|bigat|W = m × g, with g about 9.8 m/s² on Earth|A 50 kg person weighs about 490 newtons.|Mga 490 newton ang bigat ng taong 50 kg.
work|work in physics|work sa physics|W = F × d|Pushing 10 N over 3 m is 30 joules.|30 joule ang pagtulak ng 10 N sa layong 3 m.
power|power in physics|power sa physics|P = work ÷ time|Doing 300 J in 10 s is 30 watts.|30 watt ang 300 J sa loob ng 10 s.
momentum|momentum|momentum|p = m × v|A 2 kg ball at 3 m/s has 6 kg·m/s.|6 kg·m/s ang 2 kg na bola na may bilis na 3 m/s.
impulse|impulse|impulse|J = F × t|A 50 N push for 2 s gives 100 N·s.|100 N·s ang 50 N na tulak sa loob ng 2 s.
kinetic_energy|kinetic energy|kinetic energy|KE = ½ × m × v²|A 2 kg object at 4 m/s has 16 joules.|16 joule ang 2 kg na bagay na may bilis na 4 m/s.
potential_energy|gravitational potential energy|gravitational potential energy|PE = m × g × h|A 1 kg book 2 m up has about 19.6 joules.|Mga 19.6 joule ang 1 kg na aklat sa taas na 2 m.
pressure|pressure|pressure|P = F ÷ A|100 N on 2 m² is 50 pascals.|50 pascal ang 100 N sa 2 m².
fluid_pressure|pressure under water|pressure sa ilalim ng tubig|P = density × g × depth|Water adds about 98,000 pascals every 10 m.|Mga 98,000 pascal ang dagdag ng tubig sa bawat 10 m.
density|density|density|density = mass ÷ volume|50 g in 25 cm³ is 2 g/cm³.|2 g/cm³ ang 50 g sa 25 cm³.
torque|torque|torque|torque = F × lever arm|20 N on a 0.5 m wrench is 10 N·m.|10 N·m ang 20 N sa 0.5 m na liyabe.
wave_speed|wave speed|bilis ng alon|v = frequency × wavelength|A 5 Hz wave 2 m long moves at 10 m/s.|10 m/s ang alon na 5 Hz at 2 m ang haba.
frequency|frequency|frequency|f = 1 ÷ period|A period of 0.5 s is 2 hertz.|2 hertz ang period na 0.5 s.
centripetal_force|centripetal force|centripetal force|F = m × v² ÷ r|A 1 kg ball at 2 m/s on a 1 m string needs 4 N.|4 N ang kailangan ng 1 kg na bola na 2 m/s sa 1 m na tali.
gravitation|gravitational force|gravitational force|F = G × m₁ × m₂ ÷ r²|Doubling the distance cuts the force to one fourth.|Nagiging isang-kapat ang puwersa kapag dinoble ang layo.
hooke|spring force|puwersa ng spring|F = k × x|A 200 N/m spring stretched 0.1 m pulls with 20 N.|20 N ang hila ng 200 N/m na spring na nabanat nang 0.1 m.
electric_power|electric power|electric power|P = V × I|A 220 V device drawing 2 A uses 440 watts.|440 watt ang gamit na 220 V at 2 A.
ohm|voltage|voltage|V = I × R|2 A through 10 ohms needs 20 volts.|20 volt ang kailangan ng 2 A sa 10 ohm.
resistors_series|resistors in series|resistor na naka-series|R = R₁ + R₂ + …|A 5 Ω and a 10 Ω resistor give 15 Ω.|15 Ω ang 5 Ω at 10 Ω.
resistors_parallel|resistors in parallel|resistor na naka-parallel|1/R = 1/R₁ + 1/R₂ + …|Two 10 Ω resistors give 5 Ω.|5 Ω ang dalawang 10 Ω.
electric_energy|electricity use in kWh|konsumo ng kuryente sa kWh|kWh = watts × hours ÷ 1,000|A 100 W fan for 10 hours uses 1 kWh.|1 kWh ang 100 W na bentilador sa loob ng 10 oras.
heat|heat energy|heat energy|Q = m × c × ΔT|Warming 1 kg of water by 1 °C takes about 4,186 joules.|Mga 4,186 joule ang pagpapainit ng 1 kg na tubig nang 1 °C.
efficiency|efficiency|efficiency|efficiency = useful output ÷ total input × 100%|30 J useful from 100 J is 30%.|30% ang 30 J na nagamit mula sa 100 J.
celsius_kelvin|Celsius to Kelvin|Celsius papuntang Kelvin|K = °C + 273.15|25 °C is 298.15 K.|298.15 K ang 25 °C.
molarity|molarity|molarity|M = moles of solute ÷ liters of solution|2 moles in 4 liters is 0.5 M.|0.5 M ang 2 mole sa 4 litro.
moles|number of moles|bilang ng mole|moles = mass ÷ molar mass|36 g of water (18 g/mol) is 2 moles.|2 mole ang 36 g na tubig (18 g/mol).
dilution|dilution|dilution|M₁V₁ = M₂V₂|100 mL of 2 M diluted to 400 mL becomes 0.5 M.|Nagiging 0.5 M ang 100 mL na 2 M kapag ginawang 400 mL.
ph|pH|pH|pH = −log[H⁺]|A hydrogen ion level of 0.001 M gives pH 3.|pH 3 ang 0.001 M na hydrogen ion.
boyle|Boyle's law|Boyle's law|P₁V₁ = P₂V₂|Halving the volume doubles the pressure.|Dumodoble ang presyon kapag hinati ang volume.
charles|Charles's law|Charles's law|V₁ ÷ T₁ = V₂ ÷ T₂, with T in kelvin|Doubling the kelvin temperature doubles the volume.|Dumodoble ang volume kapag dinoble ang temperatura sa kelvin.
ideal_gas|the ideal gas law|ideal gas law|PV = nRT|It links pressure, volume, moles and temperature.|Pinag-uugnay nito ang presyon, volume, mole at temperatura.
mass_energy|mass and energy|mass at energy|E = m × c²|One gram of mass equals about 90 trillion joules.|Mga 90 trilyong joule ang katumbas ng isang gramo.
photon_energy|photon energy|enerhiya ng photon|E = h × f|Higher frequency light carries more energy.|Mas mataas ang enerhiya ng liwanag na mas mataas ang frequency.
lens|a thin lens|manipis na lens|1/f = 1/dₒ + 1/dᵢ|It links focal length, object distance and image distance.|Pinag-uugnay nito ang focal length, layo ng bagay at layo ng larawan.
magnification|magnification|magnification|M = image height ÷ object height|A 6 cm image of a 2 cm object is 3 times larger.|3 ulit na mas malaki ang 6 cm na larawan ng 2 cm na bagay.
free_fall|free fall distance|layo ng free fall|d = ½ × g × t²|In 2 seconds an object falls about 19.6 m.|Mga 19.6 m ang bagsak sa loob ng 2 segundo.
escape_velocity|escape velocity|escape velocity|v = √(2GM ÷ r)|For Earth it is about 11.2 km/s.|Mga 11.2 km/s ito sa Daigdig.
"""

OLOGY = """
agronomy|crops and how to grow them in soil|pananim at pagtatanim nito sa lupa
arachnology|spiders and their relatives|gagamba at mga kamag-anak nito
astrophysics|the physics of stars and space|physics ng mga bituin at kalawakan
bacteriology|bacteria|bacteria
biogeography|where species live and why|kung saan nakatira ang mga species at bakit
biomechanics|the mechanics of body movement|mechanics ng galaw ng katawan
biophysics|the physics of living things|physics ng may buhay
cardiology|the heart|puso
conchology|shells|kabibe
criminology|crime and its causes|krimen at mga sanhi nito
cryogenics|very low temperatures|napakababang temperatura
cryptozoology|animals not proven to exist; it is not a true science|hayop na di pa napatutunayang totoo; hindi ito tunay na agham
crystallography|the structure of crystals|istruktura ng mga kristal
demography|human populations|populasyon ng tao
dendrochronology|tree rings and dating with them|tree ring at pagtantiya ng panahon gamit ito
dermatology|the skin|balat
electronics|circuits and devices that control electrons|circuit at kagamitang kumokontrol ng electron
embryology|the early growth of organisms|maagang paglaki ng nilalang
endocrinology|hormones and glands|hormone at glandula
ergonomics|fitting tools and work to people|pag-aangkop ng gamit at trabaho sa tao
ethology|animal behavior|ugali ng hayop
etymology|the origin of words|pinagmulan ng mga salita
forestry|managing forests|pangangalaga ng gubat
gastroenterology|the stomach and intestines|tiyan at bituka
geochemistry|the chemistry of Earth|kemistri ng Daigdig
geodesy|the exact shape and size of Earth|eksaktong hugis at laki ng Daigdig
geomorphology|landforms and how they change|anyong-lupa at pagbabago nito
geophysics|the physics of Earth|physics ng Daigdig
gerontology|aging|pagtanda
glaciology|glaciers and ice|glacier at yelo
hematology|blood|dugo
histology|tissues seen under a microscope|tissue na tinitingnan sa microscope
horticulture|growing fruits, vegetables and flowers|pagtatanim ng prutas, gulay at bulaklak
kinematics|motion without looking at its causes|galaw nang hindi tinitingnan ang sanhi
limnology|lakes and other inland waters|lawa at iba pang tubig sa loob ng lupain
malacology|mollusks|mollusk
metallurgy|metals and how to work them|metal at pagpoproseso nito
metrology|measurement|pagsukat
mineralogy|minerals|mineral
morphology in biology|the form and structure of living things|anyo at istruktura ng may buhay
nephrology|the kidneys|bato
neurology|the nervous system|nervous system
oncology|cancer|kanser
ophthalmology|the eyes|mata
osteology|bones|buto
paleobotany|fossil plants|fossil ng halaman
parasitology|parasites|parasite
petrology|rocks and how they form|bato at pagbuo nito
phycology|algae|algae
planetary science|planets, moons and small bodies|planeta, buwan at maliliit na bagay sa kalawakan
pomology|fruits and growing them|prutas at pagtatanim nito
psychiatry|mental illness, as a branch of medicine|sakit sa isip, bilang sangay ng medisina
radiology|medical images such as X-rays|medical image gaya ng X-ray
robotics|robots|robot
selenology|the Moon|Buwan
speleology|caves|kuweba
statics|objects at rest and the forces on them|bagay na nakapirmi at mga puwersa rito
stratigraphy|rock layers|suson ng bato
thermodynamics|heat, work and energy|init, trabaho at enerhiya
topology|shapes that stay the same when stretched, a branch of math|hugis na di nagbabago kahit banatin, sangay ng math
veterinary medicine|the health of animals|kalusugan ng hayop
"""

TOOLS = """
a balance scale|measures mass by comparing two sides|sumusukat ng mass sa paghahambing ng dalawang panig
a beaker|holds and mixes liquids in a lab|lalagyan at halo-halong likido sa lab
a Bunsen burner|heats things in a lab with a gas flame|nagpapainit sa lab gamit ang apoy ng gas
a burette|releases exact drops of liquid, as in titration|naglalabas ng eksaktong patak ng likido, gaya sa titration
a caliper|measures the thickness or width of small objects|sumusukat ng kapal o lapad ng maliliit na bagay
a compass for directions|points toward magnetic north|nakaturo sa magnetic north
a crucible|holds materials at very high heat|lalagyan ng materyal sa napakataas na init
a dropper|moves small drops of liquid|naglilipat ng maliliit na patak ng likido
an Erlenmeyer flask|mixes liquids without spilling, thanks to its narrow neck|naghahalo ng likido nang di natatapon dahil makitid ang leeg
an evaporating dish|heats a solution until the liquid is gone|nagpapainit ng solusyon hanggang mawala ang likido
a funnel|guides liquid into a small opening|gumagabay ng likido sa maliit na butas
a galvanometer|detects small electric currents|nakadedetect ng maliit na kuryente
a graduated cylinder|measures the volume of liquids|sumusukat ng volume ng likido
a hot plate in a lab|heats beakers without a flame|nagpapainit ng beaker nang walang apoy
an incubator in biology|keeps cells or eggs at a steady warmth|nagpapanatili ng tamang init sa cell o itlog
a light meter|measures brightness|sumusukat ng liwanag
a manometer|measures the pressure of gases|sumusukat ng presyon ng gas
a meterstick|measures length up to one meter|sumusukat ng haba hanggang isang metro
a micrometer screw gauge|measures very small thickness|sumusukat ng napakanipis na kapal
a mortar and pestle|grinds solids into powder|dumudurog ng solid para maging pulbos
a periscope|lets you see over or around things with mirrors|nagpapakita ng nasa itaas o likod ng harang gamit ang salamin
a petri dish|grows bacteria and other cells|nagpapalaki ng bacteria at ibang cell
a pipette|moves exact small amounts of liquid|naglilipat ng eksaktong kaunting likido
a planetarium|shows a model of the night sky on a dome|nagpapakita ng modelo ng langit sa simboryo
a psychrometer|measures humidity with a wet and a dry thermometer|sumusukat ng halumigmig gamit ang basa at tuyong thermometer
a sextant|measures angles between the sky and horizon for navigation|sumusukat ng anggulo ng langit at abot-tanaw para sa nabigasyon
a sound level meter|measures loudness in decibels|sumusukat ng lakas ng tunog sa decibel
a spectrometer|splits and measures light or particles|naghihiwalay at sumusukat ng liwanag o particle
a test tube|holds small samples for mixing or heating|lalagyan ng kaunting sample para ihalo o painitin
a thermocouple|measures temperature with two joined metals|sumusukat ng temperatura gamit ang dalawang magkadikit na metal
a thermostat|keeps a room or machine at a set temperature|nagpapanatili ng takdang temperatura ng silid o makina
tongs in a lab|hold hot objects safely|ligtas na humahawak ng maiinit na bagay
a voltmeter|measures voltage|sumusukat ng voltage
a weather balloon|carries instruments high into the air|nagdadala ng panukat sa mataas na himpapawid
a weather vane|shows the wind's direction|nagpapakita ng direksiyon ng hangin
"""

PREFIX = """
tera|T|one trillion, or 10¹²|isang trilyon, o 10¹²
giga|G|one billion, or 10⁹|isang bilyon, o 10⁹
mega|M|one million, or 10⁶|isang milyon, o 10⁶
kilo|k|one thousand|isang libo
hecto|h|one hundred|isang daan
deca|da|ten|sampu
deci|d|one tenth|ikasampung bahagi
centi|c|one hundredth|ikasandaang bahagi
milli|m|one thousandth|ikasanlibong bahagi
micro|µ|one millionth|ikasangmilyong bahagi
nano|n|one billionth|ikasangbilyong bahagi
pico|p|one trillionth|ikasangtrilyong bahagi
"""

YOUNG = """
cow|calf|bull|cow|herd
horse|foal|stallion|mare|herd
pig|piglet|boar|sow|drove
sheep|lamb|ram|ewe|flock
goat|kid|buck|doe|herd
chicken|chick|rooster|hen|flock
duck|duckling|drake|duck|flock
goose|gosling|gander|goose|gaggle
dog|puppy|male dog|female dog|pack
cat|kitten|tom|queen|clowder
lion|cub|lion|lioness|pride
tiger|cub|tiger|tigress|ambush
bear|cub|boar|sow|sloth
wolf|pup|dog wolf|she-wolf|pack
fox|kit|dog fox|vixen|skulk
deer|fawn|buck|doe|herd
rabbit|kit|buck|doe|colony
elephant|calf|bull|cow|herd
giraffe|calf|bull|cow|tower
kangaroo|joey|boomer|flyer|mob
whale|calf|bull|cow|pod
dolphin|calf|bull|cow|pod
seal|pup|bull|cow|colony
swan|cygnet|cob|pen|bevy
eagle|eaglet|eagle|eagle|convocation
owl|owlet|owl|owl|parliament
frog|tadpole|frog|frog|army
fish|fry|fish|fish|school
bee|larva|drone|worker or queen|swarm
ant|larva|drone|worker or queen|colony
turtle|hatchling|turtle|turtle|bale
donkey|foal|jack|jenny|drove
hippopotamus|calf|bull|cow|bloat
rhinoceros|calf|bull|cow|crash
zebra|foal|stallion|mare|dazzle
"""

SPEED = """
cheetah|The cheetah is the fastest land animal, with short bursts of about 100 km/h.|Cheetah ang pinakamabilis sa lupa, mga 100 km/h sa maikling takbo.
peregrine falcon|The peregrine falcon is the fastest animal; its dive passes 300 km/h.|Peregrine falcon ang pinakamabilis na hayop; lampas 300 km/h ang pagsisid nito.
horse|A racehorse can gallop at about 70 km/h over a short distance.|Mga 70 km/h ang takbo ng kabayong pangkarera sa maikling layo.
lion|A lion can reach about 80 km/h, but only for a short sprint.|Umaabot sa mga 80 km/h ang leon, pero sandali lang.
ostrich|The ostrich is the fastest running bird, at about 70 km/h.|Ostrich ang pinakamabilis tumakbong ibon, mga 70 km/h.
elephant|An elephant can move at about 25 km/h or a bit more over short distances.|Mga 25 km/h o higit pa ang elepante sa maikling layo.
rabbit|Many rabbits can run about 40 to 50 km/h.|Mga 40 hanggang 50 km/h ang takbo ng maraming kuneho.
kangaroo|A large kangaroo can hop at up to about 60 to 70 km/h for a short time.|Umaabot sa mga 60 hanggang 70 km/h ang malaking kangaroo sa maikling panahon.
giraffe|A giraffe can run at up to about 60 km/h.|Umaabot sa mga 60 km/h ang takbo ng giraffe.
greyhound|The greyhound is the fastest dog breed, at about 70 km/h.|Greyhound ang pinakamabilis na lahi ng aso, mga 70 km/h.
snail|A garden snail moves only about a millimeter per second.|Mga isang millimeter bawat segundo lang ang suso.
human|The fastest measured human sprint is about 44 km/h, by Usain Bolt in 2009.|Mga 44 km/h ang pinakamabilis na nasukat na takbo ng tao, ni Usain Bolt noong 2009.
"""

LIFESPAN = """
dog|Most dogs live about 10 to 13 years; small breeds often live longer.|Karaniwang 10 hanggang 13 taon ang aso; madalas mas matagal ang maliliit na lahi.
cat|Pet cats often live 12 to 18 years.|Madalas 12 hanggang 18 taon ang alagang pusa.
horse|Horses usually live 25 to 30 years.|Karaniwang 25 hanggang 30 taon ang kabayo.
elephant|Elephants can live about 60 to 70 years.|Umaabot sa mga 60 hanggang 70 taon ang elepante.
lion|Wild lions live about 10 to 14 years; longer in zoos.|Mga 10 hanggang 14 na taon ang ligaw na leon; mas matagal sa zoo.
chicken|Chickens can live about 5 to 8 years.|Mga 5 hanggang 8 taon ang manok.
rabbit|Pet rabbits live about 8 to 12 years.|Mga 8 hanggang 12 taon ang alagang kuneho.
housefly|A housefly lives about 2 to 4 weeks as an adult.|Mga 2 hanggang 4 na linggo ang langaw kapag malaki na.
mosquito|An adult female mosquito lives a few weeks; males about a week.|Ilang linggo ang babaeng lamok; mga isang linggo ang lalaki.
goldfish|A well-kept goldfish can live 10 years or more.|Umaabot sa 10 taon o higit pa ang goldfish na naaalagaan nang tama.
hamster|Hamsters live about 2 to 3 years.|Mga 2 hanggang 3 taon ang hamster.
cow|Cattle can live about 15 to 20 years.|Umaabot sa mga 15 hanggang 20 taon ang baka.
blue whale|Blue whales can live about 80 to 90 years.|Umaabot sa mga 80 hanggang 90 taon ang blue whale.
sea turtle|Many sea turtles are thought to live 50 years or more.|Tinatayang 50 taon o higit pa ang maraming pagong-dagat.
mouse|A house mouse lives about 1 to 3 years.|Mga 1 hanggang 3 taon ang daga sa bahay.
crocodile|Large crocodiles can live about 70 years.|Umaabot sa mga 70 taon ang malalaking buwaya.
"""

MORE_BIO = """
an organelle|a tiny part of a cell with its own job, like the mitochondria|maliit na bahagi ng cell na may sariling gawain, gaya ng mitochondria
an enzyme's active site|the spot on an enzyme where the reaction happens|bahagi ng enzyme kung saan nangyayari ang reaksiyon
a coenzyme|a helper molecule, often made from a vitamin, that an enzyme needs|katulong na molecule, madalas mula sa vitamin, na kailangan ng enzyme
an autotroph|an organism that makes its own food, like plants|nilalang na gumagawa ng sariling pagkain, gaya ng halaman
a heterotroph|an organism that must eat other living things|nilalang na kailangang kumain ng ibang may buhay
a detritivore|an animal that eats dead plant and animal bits, like earthworms|hayop na kumakain ng patay na piraso ng halaman at hayop, gaya ng bulate
a pathogen|a germ that causes disease|mikrobyong nagdudulot ng sakit
a disease vector|a living thing that carries a pathogen to others, like a mosquito|nilalang na nagdadala ng pathogen sa iba, gaya ng lamok
an incubation period|the time between infection and the first signs of illness|panahon mula sa impeksiyon hanggang unang senyales ng sakit
herd immunity|protection of a group when enough members are immune|proteksiyon ng grupo kapag sapat ang immune na kasapi
passive immunity|protection from antibodies received from someone else, as babies get from mothers|proteksiyong galing sa antibody ng iba, gaya ng sanggol mula sa ina
active immunity|protection the body makes itself after infection or vaccination|proteksiyong ginagawa ng katawan pagkatapos ng impeksiyon o bakuna
an autoimmune response|when the immune system attacks the body's own cells|kapag inaatake ng immune system ang sariling cell ng katawan
the pituitary gland|a pea-sized gland under the brain that controls other glands|glandulang kasinlaki ng gisantes sa ilalim ng utak na kumokontrol sa ibang glandula
the thyroid gland|a neck gland that controls how fast the body uses energy|glandula sa leeg na kumokontrol sa bilis ng paggamit ng enerhiya
the pancreas|an organ that makes digestive juices and insulin|organ na gumagawa ng pantunaw at insulin
the spleen|an organ that filters blood and helps fight infection|organ na nagsasala ng dugo at tumutulong lumaban sa impeksiyon
the gallbladder|a small sac that stores bile|maliit na supot na nag-iimbak ng bile
the small intestine|the long tube where most nutrients are absorbed|mahabang tubo kung saan nasisipsip ang karamihan ng sustansiya
the large intestine|the last part of the gut, which absorbs water and forms stool|huling bahagi ng bituka na sumisipsip ng tubig at bumubuo ng dumi
the appendix|a small pouch at the start of the large intestine|maliit na supot sa simula ng large intestine
the spinal cord|the bundle of nerves in the backbone that links brain and body|bungkos ng nerve sa gulugod na nag-uugnay ng utak at katawan
an artery|a vessel that carries blood away from the heart|daluyang nagdadala ng dugo palayo sa puso
a vein|a vessel that carries blood back to the heart|daluyang nagbabalik ng dugo sa puso
a capillary|a tiny vessel where blood trades oxygen and nutrients with tissues|napakaliit na daluyan kung saan nagpapalitan ng oxygen at sustansiya ang dugo at tissue
the aorta|the largest artery, which leaves the left side of the heart|pinakamalaking artery na lumalabas sa kaliwang bahagi ng puso
a heart valve|a flap that keeps blood flowing one way|takip na nagpapanatiling iisang direksiyon ang daloy ng dugo
skeletal muscle|muscle that moves bones and that you control|muscle na nagpapagalaw ng buto at kontrolado mo
smooth muscle|muscle in organs that works without your control|muscle sa mga organ na gumagana nang kusa
cardiac muscle|the muscle of the heart, which beats on its own|muscle ng puso na kusang tumitibok
a joint in the body|a place where two bones meet|lugar na pinagtatagpuan ng dalawang buto
the iris of the eye|the colored ring that controls how much light enters|may kulay na singsing na kumokontrol sa pasok ng liwanag
the pupil of the eye|the dark opening that lets light in|maitim na butas na pinapasukan ng liwanag
the cornea|the clear front cover of the eye|malinaw na harapang takip ng mata
the optic nerve|the nerve that carries signals from the eye to the brain|nerve na nagdadala ng signal mula mata papuntang utak
a taste bud|a tiny sensor on the tongue for sweet, sour, salty, bitter and umami|maliit na sensor sa dila para sa tamis, asim, alat, pait at umami
umami|the savory fifth taste, found in broth, mushrooms and soy sauce|ikalimang lasa na malinamnam, gaya ng sabaw, kabute at toyo
tooth enamel|the hardest substance in the body, covering the teeth|pinakamatigas na sangkap ng katawan na bumabalot sa ngipin
a baby tooth|one of the 20 first teeth that later fall out|isa sa 20 unang ngipin na nalalaglag
puberty|the stage when a child's body becomes an adult body|yugto kung kailan nagiging pang-adulto ang katawan ng bata
"""

MORE_ECO = """
an endemic plant|a plant found naturally in only one place|halamang natural na nasa iisang lugar lang
the food pyramid in nature|a picture of how energy shrinks from plants up to top predators|larawan ng pagliit ng enerhiya mula halaman hanggang nangungunang mangangaso
primary succession|the slow start of life on bare rock, like new lava|dahan-dahang simula ng buhay sa hubad na bato, gaya ng bagong lava
secondary succession|the regrowth of life where soil remains, as after a fire|muling pagtubo ng buhay kung may natirang lupa, gaya pagkatapos ng sunog
a pioneer species|the first kind of organism to live in a bare place, like lichens|unang uri ng nilalang na tumira sa hubad na lugar, gaya ng lichen
a climax community|a stable community at the end of succession|matatag na komunidad sa dulo ng succession
an ecological footprint|the land and water needed to support a person's way of life|lupa at tubig na kailangan para sa paraan ng pamumuhay ng tao
ecotourism|travel to natural places that aims to protect them|paglalakbay sa kalikasan na layong protektahan ito
sustainable development|meeting present needs without harming future generations|pagtugon sa pangangailangan nang hindi sinisira ang para sa susunod na henerasyon
a seed bank|a store of seeds kept safe for the future|imbakan ng buto para sa hinaharap
captive breeding|raising endangered animals in zoos or centers to save them|pagpaparami ng nanganganib na hayop sa zoo o center
habitat fragmentation|the breaking of a habitat into small separated pieces|pagkakahati ng tirahan sa maliliit na hiwalay na bahagi
poaching|illegal hunting or taking of wild animals|ilegal na panghuhuli ng ligaw na hayop
the IUCN Red List|a world list that rates how close species are to extinction|pandaigdig na listahang nagsasabi kung gaano kalapit maubos ang species
CITES|a treaty that controls trade in endangered animals and plants|kasunduang kumokontrol sa kalakalan ng nanganganib na hayop at halaman
bycatch|sea animals caught by accident while fishing|hayop-dagat na nahuli nang di sinasadya sa pangingisda
aquaculture|the farming of fish, shrimp and other water life|pag-aalaga ng isda, hipon at iba pang nasa tubig
an algal bloom|a sudden growth of algae that can color or poison water|biglang pagdami ng algae na puwedeng magkulay o lumason sa tubig
a dead zone in the sea|an area with too little oxygen for most sea life|lugar na kulang sa oxygen para sa karamihan ng nasa dagat
molting in animals|the shedding of an old outer skeleton so an arthropod can grow|pagpapalit ng lumang balat para lumaki ang arthropod
"""

MORE_SPECIES = """
a millipede|a slow many-legged animal that eats dead leaves and curls when scared|mabagal na hayop na maraming paa, kumakain ng tuyong dahon at bumibilog kapag takot
a slug|a snail relative with no outer shell|kamag-anak ng suso na walang kabibe sa labas
a sea slug|a soft sea snail without a shell|malambot na susong-dagat na walang kabibe
a scallop|a shellfish that swims by clapping its shells|kabibeng lumalangoy sa pagpalakpak ng talukab
an abalone|a sea snail with a colorful inner shell, prized as food|susong-dagat na makulay ang loob ng kabibe at mahalagang pagkain
the giant squid|a deep-sea squid that can grow longer than 10 meters|pusit sa malalim na dagat na umaabot sa mahigit 10 metro
the vampire squid|a small deep-sea animal with webbed arms|maliit na hayop sa malalim na dagat na may lamad sa galamay
the electric eel|a South American fish that can give shocks of hundreds of volts|isda ng South America na nakapangunguryente nang daan-daang volt
a moray eel|a snake-like fish that hides in reef holes|isdang parang ahas na nagtatago sa butas ng bahura
a barracuda|a long, fast hunting fish with sharp teeth|mahaba at mabilis na mangangasong isda na matalas ang ngipin
a grouper|a large reef fish called lapu-lapu in the Philippines|malaking isda sa bahura na tinatawag na lapu-lapu
the ocean sunfish|the heaviest bony fish group, with a flat round body|kabilang sa pinakamabibigat na isdang may buto, sapad at bilog ang katawan
the leafy sea dragon|an Australian fish with leaf-like parts for hiding|isda ng Australia na may parang dahon para magtago
a remora|a fish that sticks to sharks with a sucker on its head|isdang dumidikit sa pating gamit ang sucker sa ulo
a flying fish|a fish that leaps and glides above water|isdang tumatalon at dumudulas sa hangin
an archerfish|a fish that shoots water to knock insects down|isdang bumubuga ng tubig para mahulog ang insekto
the snakehead fish|a freshwater fish called dalag that can breathe air|isdang-tabang na dalag na nakahihinga sa hangin
the climbing perch|a fish called martiniko that can crawl over wet land|isdang martiniko na nakagagapang sa basang lupa
the tarantula hawk|a large wasp that hunts tarantulas|malaking putakti na nangangaso ng tarantula
the Hercules beetle|a giant beetle with long horns|higanteng salagubang na may mahahabang sungay
the monarch butterfly|an orange butterfly that migrates across North America|kulay-kahel na paruparong naglalakbay sa North America
a dung beetle|a beetle that rolls and buries animal droppings|salagubang na nagpapagulong at nagbabaon ng dumi ng hayop
a water strider|an insect that walks on water using surface tension|insektong lumalakad sa tubig dahil sa surface tension
an antlion|an insect whose young trap ants in sand pits|insektong ang anak ay humuhuli ng langgam sa hukay ng buhangin
an earwig|a small insect with pincers at its tail|maliit na insektong may sipit sa buntot
a silverfish|a small wingless insect that eats paper and starch|maliit na insektong walang pakpak na kumakain ng papel at starch
a weevil|a small beetle with a long snout, called bukbok in rice|maliit na salagubang na may mahabang nguso, bukbok sa bigas
the emperor penguin|the largest penguin, which breeds in the Antarctic winter|pinakamalaking penguin na nangingitlog sa taglamig ng Antarctica
the harpy eagle|a powerful eagle of American rainforests|malakas na agila ng rainforest ng Americas
the bald eagle|a large fish-eating eagle and symbol of the United States|malaking agilang kumakain ng isda at simbolo ng United States
a condor|a very large vulture of the Americas|napakalaking buwitre ng Americas
a hawk|a hunting bird that is active in the day|mangangasong ibon na gising sa araw
a heron|a long-legged bird that stands still to catch fish|ibong mahaba ang paa na nakatayong tahimik para manghuli ng isda
an egret|a white heron, called tagak, often seen near carabaos|puting heron na tinatawag na tagak, madalas malapit sa kalabaw
a stork|a tall wading bird with a long beak|matangkad na ibong-tubig na may mahabang tuka
a crane as a bird|a tall bird known for its dancing courtship|matangkad na ibong kilala sa sayaw ng panliligaw
a seagull|a common coastal bird that eats almost anything|karaniwang ibon sa baybayin na kumakain ng halos lahat
a turkey as a bird|a large ground bird from North America raised for meat|malaking ibong-lupa mula North America na inaalagaan sa karne
a cockatiel|a small crested parrot from Australia|maliit na loro mula Australia na may palong
a lovebird|a small African parrot known for strong pairs|maliit na loro ng Africa na kilala sa matibay na pagpapares
a mynah|a dark noisy bird that can copy sounds|maitim at maingay na ibong nakagagaya ng tunog
the common ostrich fern|a tall fern shaped like ostrich feathers|matangkad na pako na hugis-balahibo ng ostrich
a fern|a leafy plant without flowers that spreads by spores|halamang madahon na walang bulaklak at kumakalat sa spore
moss|a tiny soft plant without true roots that grows in damp places|maliit at malambot na halaman na walang tunay na ugat, tumutubo sa basang lugar
a cycad|an ancient palm-like plant that bears cones|sinaunang halamang parang palma na may cone
the talipot palm|a palm with the largest branched flower cluster, which blooms once and dies|palmang may pinakamalaking kumpol ng bulaklak, isang beses mamulaklak saka mamamatay
the rattan palm|a climbing palm whose stems make furniture|gumagapang na palma na ginagawang muwebles ang tangkay
the neem tree|an Asian tree whose oil is used against insects|puno ng Asia na ang langis ay panlaban sa insekto
the moringa tree|the fast-growing tree called malunggay, eaten for its leaves|mabilis tumubong puno na malunggay, kinakain ang dahon
the calamansi plant|a small citrus tree with sour fruit common in the Philippines|maliit na citrus na may maasim na bunga, karaniwan sa Pilipinas
turmeric|a yellow root, called luyang dilaw, used as spice and dye|dilaw na ugat na luyang dilaw, gamit na pampalasa at pangkulay
vanilla|a flavor from the pods of a climbing orchid|lasa mula sa pods ng gumagapang na orchid
the tulip|a spring bulb flower long grown in the Netherlands|bulaklak tuwing tagsibol na matagal nang itinatanim sa Netherlands
the rose|a thorny shrub with fragrant flowers|matinik na halaman na may mababangong bulaklak
lavender|a fragrant purple herb|mabangong lilang halaman
the poinsettia|a plant with red leaves, popular at Christmas|halamang may pulang dahon, uso tuwing Pasko
the dandelion|a wild yellow flower whose seeds float on the wind|ligaw na dilaw na bulaklak na lumilipad ang buto sa hangin
poison ivy|a North American plant whose oil causes an itchy rash|halaman ng North America na ang langis ay nagdudulot ng makating pantal
"""

MORE_CHEM = """
Dalton's atomic theory|the idea that matter is made of atoms and each element has its own kind|ideya na gawa sa atom ang matter at may sariling uri ang bawat element
the plum pudding model|J.J. Thomson's old model of an atom as a positive ball with electrons inside|lumang modelo ni J.J. Thomson: positibong bola na may electron sa loob
the gold foil experiment|Rutherford's test that showed atoms have a tiny dense nucleus|pagsubok ni Rutherford na nagpakitang may maliit at siksik na nucleus ang atom
the law of definite proportions|the rule that a compound always has the same elements in the same mass ratio|tuntuning laging pareho ang ratio ng mass ng element sa isang compound
a chemical symbol|the short letter code of an element, like Fe for iron|maikling titik ng element, gaya ng Fe sa iron
a coefficient in a chemical equation|the number in front of a formula that tells how many molecules take part|bilang sa unahan ng formula na nagsasabi kung ilang molecule ang kasali
a subscript in a formula|the small number that tells how many atoms are present|maliit na bilang na nagsasabi kung ilang atom ang naroon
a dilute solution|a solution with little solute|solusyong kaunti ang solute
a concentrated solution|a solution with a lot of solute|solusyong marami ang solute
a supersaturated solution|a solution holding more solute than it normally can|solusyong may solute na higit sa karaniwang kaya
melting point|the temperature at which a solid turns to liquid|temperatura kung kailan nagiging likido ang solid
freezing point|the temperature at which a liquid turns to solid; for water it is 0 °C|temperatura kung kailan nagiging solid ang likido; 0 °C sa tubig
malleability|the ability of a metal to be hammered into sheets|kakayahan ng metal na mapitpit nang manipis
ductility|the ability of a metal to be drawn into wire|kakayahan ng metal na mahila bilang alambre
flammability|how easily something burns|kung gaano kadaling magliyab ang isang bagay
the fire triangle|heat, fuel and oxygen, the three things a fire needs|init, panggatong at oxygen, tatlong kailangan ng apoy
incomplete combustion|burning with too little oxygen, which makes carbon monoxide and soot|pagsunog na kulang sa oxygen kaya may carbon monoxide at uling
the thermite reaction|a very hot reaction where aluminum takes oxygen from iron oxide, used to weld rails|napakainit na reaksiyon kung saan inaagaw ng aluminum ang oxygen ng iron oxide, gamit sa pagdugtong ng riles
a chelating agent|a substance that grabs metal ions, used in cleaners and medicine|sangkap na humahawak ng metal ion, gamit sa panlinis at medisina
chirality|the property of a molecule that does not match its mirror image, like left and right hands|katangian ng molecule na di-tugma sa salamin nito, gaya ng kaliwa at kanang kamay
"""

MORE_PHYS = """
equilibrium in physics|the state where all forces on an object balance|kalagayang balanse ang lahat ng puwersa sa bagay
a free-body diagram|a drawing of all the forces on one object|guhit ng lahat ng puwersa sa isang bagay
resultant force|the single force that has the same effect as all forces together|iisang puwersang kapareho ng epekto ng lahat ng puwersa
gravitational acceleration|the rate at which objects speed up when falling, about 9.8 m/s² on Earth|bilis ng pagbilis ng bumabagsak, mga 9.8 m/s² sa Daigdig
gravity on the Moon|about one sixth of Earth's, so a 60 kg person feels like 10 kg|mga isang-kaanim ng sa Daigdig, kaya parang 10 kg ang 60 kg na tao
gravity on Mars|about 38% of Earth's gravity|mga 38% ng gravity ng Daigdig
sound absorption|the soaking up of sound by soft materials|pagsipsip ng tunog ng malalambot na materyal
the speed of sound in water|about 1,480 meters per second, over four times faster than in air|mga 1,480 metro bawat segundo, mahigit apat na ulit ng sa hangin
a harmonic in sound|a tone whose frequency is a whole multiple of the main one|tunog na ang frequency ay buong multiple ng pangunahin
an opaque material|a material that blocks light|materyal na humaharang ng liwanag
a transparent material|a material that lets light pass clearly, like glass|materyal na malinaw na dinaraanan ng liwanag, gaya ng salamin
a translucent material|a material that lets some light through but blurs it, like wax paper|materyal na bahagyang dinaraanan ng liwanag pero malabo, gaya ng wax paper
an umbra|the darkest part of a shadow|pinakamadilim na bahagi ng anino
a penumbra|the lighter outer part of a shadow|mas maliwanag na gilid ng anino
fluorescence|light given off by a material while it absorbs other light|liwanag na inilalabas ng materyal habang sumisipsip ng ibang liwanag
static discharge|the sudden jump of charge that gives a small shock|biglang pagtalon ng charge na nagbibigay ng maliit na kuryente
a lightning rod|a metal rod that leads lightning safely to the ground|baras na metal na ligtas na nagdadala ng kidlat sa lupa
a solenoid|a coil of wire that acts like a magnet when current flows|coil ng wire na nagiging magnet kapag may kuryente
a transistor|a tiny switch or amplifier in electronic chips|napakaliit na switch o amplifier sa electronic chip
a relay|a switch controlled by an electromagnet|switch na kontrolado ng electromagnet
regenerative braking|braking that turns motion back into stored electricity|pagpreno na ginagawang nakaimbak na kuryente ang galaw
a fuel cell|a device that makes electricity from hydrogen and oxygen, leaving water|kagamitang gumagawa ng kuryente mula hydrogen at oxygen, tubig ang natitira
nuclear waste|used radioactive material that must be stored safely for a long time|gamit nang radioactive na materyal na dapat ligtas na itago nang matagal
background radiation|low natural radiation from rocks, air and space|mababang natural na radiation mula bato, hangin at kalawakan
"""

MORE_EARTH = """
the Moho|the boundary between Earth's crust and mantle|hangganan ng crust at mantle ng Daigdig
isostasy|the floating balance of the crust on the mantle|balanse ng crust na lumulutang sa mantle
Gondwana|the ancient southern supercontinent that broke apart|sinaunang supercontinent sa timog na nagkahiwa-hiwalay
Laurasia|the ancient northern landmass of North America, Europe and Asia|sinaunang lupain sa hilaga ng North America, Europe at Asia
a lagoon|shallow water separated from the sea by a reef or sandbar|mababaw na tubig na nakahiwalay sa dagat dahil sa bahura o buhangin
a peninsula|land surrounded by water on three sides|lupang napalilibutan ng tubig sa tatlong panig
an isthmus|a narrow strip of land joining two larger lands|makitid na lupang nagdurugtong ng dalawang malaking lupain
a strait|a narrow waterway between two lands that joins two seas|makitid na tubig sa pagitan ng dalawang lupain na nagdurugtong ng dalawang dagat
an archipelago|a group of islands, like the Philippines|pangkat ng mga isla, gaya ng Pilipinas
a plateau|a high, mostly flat area of land|mataas at halos patag na lupain
a mesa in geology|a flat-topped hill with steep sides|burol na patag ang tuktok at matarik ang gilid
a canyon|a deep valley with steep sides cut by a river|malalim na lambak na matarik ang gilid at inukit ng ilog
an oasis in a desert|a place in a desert with water and plants|lugar sa disyerto na may tubig at halaman
permeability of rock|how easily water passes through rock or soil|kung gaano kadaling dumaan ang tubig sa bato o lupa
a barometric reading|the air pressure at a place, used to forecast weather|presyon ng hangin sa isang lugar, gamit sa pagtaya ng panahon
a weather front|the border between two different air masses|hangganan ng dalawang magkaibang air mass
the trade winds|steady winds that blow toward the equator from the east|tuloy-tuloy na hangin mula silangan patungo sa equator
the doldrums|the calm belt near the equator with weak winds|kalmadong bahagi malapit sa equator na mahina ang hangin
a sea breeze|cool air blowing from sea to land in the day|malamig na hangin mula dagat papuntang lupa sa araw
a land breeze|air blowing from land to sea at night|hangin mula lupa papuntang dagat sa gabi
cloud seeding|adding particles to clouds to encourage rain|paglalagay ng butil sa ulap para umulan
a gully|a small steep channel cut by running water|maliit at matarik na kanal na inukit ng tubig
"""

MORE_SPACE = """
a light-minute|the distance light travels in one minute, about 18 million km|layong nararating ng liwanag sa isang minuto, mga 18 milyong km
a solar mass|the mass of the Sun, used as a unit for stars|mass ng Araw na ginagamit na yunit para sa mga bituin
the solar cycle|the roughly 11-year rise and fall of sunspots|mga 11 taong pagtaas at pagbaba ng sunspot
a coronal mass ejection|a huge burst of gas and magnetic field from the Sun|napakalaking buga ng gas at magnetic field mula sa Araw
a geomagnetic storm|a disturbance of Earth's magnetic field caused by the Sun|gulo sa magnetic field ng Daigdig dahil sa Araw
the Van Allen belts|two zones of trapped charged particles around Earth|dalawang sona ng nakulong na charged particle sa paligid ng Daigdig
an impact crater|a bowl-shaped hole made by a space rock|hukay na hugis-mangkok na gawa ng batong galing kalawakan
a near-Earth object|an asteroid or comet whose path comes close to Earth's|asteroid o comet na malapit sa Daigdig ang daanan
a trojan asteroid|an asteroid that shares a planet's orbit|asteroid na kasabay ng planeta sa orbit
a hot Jupiter|a gas giant planet that orbits very close to its star|gas giant na napakalapit sa bituin nito
a super-Earth|a planet with more mass than Earth but less than Neptune|planetang mas mabigat sa Daigdig pero mas magaan sa Neptune
a rogue planet|a planet that drifts without a star|planetang palutang-lutang na walang bituin
the Ring Nebula|a planetary nebula in Lyra shaped like a ring|planetary nebula sa Lyra na hugis-singsing
the Horsehead Nebula|a dark cloud in Orion shaped like a horse's head|maitim na ulap sa Orion na hugis-ulo ng kabayo
the Pillars of Creation|tall columns of gas in the Eagle Nebula photographed by Hubble|matataas na haligi ng gas sa Eagle Nebula na kinunan ng Hubble
the Sombrero Galaxy|a galaxy that looks like a wide-brimmed hat|galaxy na parang malapad na sombrero
the Whirlpool Galaxy|a spiral galaxy pulling on a small companion|spiral na galaxy na humihila sa maliit na kasama
the Summer Triangle|a pattern made by the stars Vega, Deneb and Altair|hugis na gawa ng mga bituing Vega, Deneb at Altair
Orion's Belt|three bright stars in a row in Orion|tatlong maliwanag na bituing magkakahilera sa Orion
the Milky Way band|the pale strip of stars seen across a dark sky|maputlang guhit ng mga bituin sa madilim na langit
a gravity assist|using a planet's pull to speed up a spacecraft|paggamit ng hila ng planeta para bumilis ang spacecraft
a space probe|an uncrewed craft sent to explore space|sasakyang walang tao na ipinapadala para tuklasin ang kalawakan
a lander|a spacecraft made to land on another world|spacecraft na ginawa para lumapag sa ibang mundo
terraforming|the idea of changing a planet so people could live on it|ideya ng pagbabago ng planeta para matirahan ng tao
"""

# hayop (maramihan)|TL|kinakain EN|kinakain TL   (sd3)
DIET = """
lions|leon|zebras, wildebeest, buffalo and other large animals; they are carnivores|zebra, wildebeest, buffalo at iba pang malalaking hayop; carnivore sila
tigers|tigre|deer, wild pigs and other animals; they are carnivores|usa, baboy-ramo at iba pang hayop; carnivore sila
elephants|elepante|grass, leaves, bark and fruit, often over 100 kg a day|damo, dahon, balat ng puno at prutas, madalas mahigit 100 kg sa isang araw
giraffes|giraffe|leaves from tall trees, mostly acacia|dahon ng matataas na puno, karamihan acacia
pandas|panda|almost only bamboo|halos kawayan lang
koalas|koala|eucalyptus leaves|dahon ng eucalyptus
kangaroos|kangaroo|grass and leaves|damo at dahon
polar bears|polar bear|mostly seals|karamihan ay seal
bears|oso|plants, fruit, fish, insects and meat; most kinds are omnivores|halaman, prutas, isda, insekto at karne; omnivore ang karamihan
wolves|lobo|deer, elk and smaller animals|usa, elk at mas maliliit na hayop
foxes|fox|small animals, insects, fruit and eggs|maliliit na hayop, insekto, prutas at itlog
monkeys|unggoy|fruit, leaves, seeds and insects|prutas, dahon, buto at insekto
gorillas|gorilla|leaves, stems, fruit and some insects|dahon, tangkay, prutas at ilang insekto
rabbits|kuneho|grass, hay and leafy plants; too many carrots are not good for them|damo, hay at madahong halaman; hindi mabuti ang sobrang carrot
cows|baka|grass, hay and grain|damo, hay at butil
carabaos|kalabaw|grass and other plants|damo at iba pang halaman
goats|kambing|leaves, shrubs and grass|dahon, palumpong at damo
pigs|baboy|almost anything: plants, grain, roots and small animals|halos lahat: halaman, butil, ugat at maliliit na hayop
chickens|manok|grain, seeds, insects and greens|butil, buto, insekto at gulay
ducks|pato|water plants, seeds, insects and small fish|halamang-tubig, buto, insekto at maliliit na isda
eagles|agila|fish, birds and small animals; the Philippine eagle hunts flying lemurs and monkeys|isda, ibon at maliliit na hayop; kagwang at unggoy ang huli ng Philippine eagle
owls|kuwago|mice, insects and small birds|daga, insekto at maliliit na ibon
penguins|penguin|fish, krill and squid|isda, krill at pusit
crocodiles|buwaya|fish, birds and land animals that come near water|isda, ibon at hayop-lupa na lumalapit sa tubig
snakes|ahas|other animals such as rats, frogs, birds and eggs; all snakes are carnivores|ibang hayop gaya ng daga, palaka, ibon at itlog; carnivore lahat ng ahas
geckos|butiki|insects such as mosquitoes and moths|insekto gaya ng lamok at gamugamo
frogs|palaka|insects, worms and other small animals|insekto, bulate at iba pang maliliit na hayop
sea turtles|pawikan|seagrass, algae, jellyfish or crabs, depending on the species|seagrass, algae, dikya o alimango, depende sa species
sharks|pating|fish, squid and seals; the biggest ones filter plankton|isda, pusit at seal; plankton ang sinasala ng pinakamalalaki
whale sharks|butanding|plankton, small fish and krill|plankton, maliliit na isda at krill
dolphins|dolphin|fish and squid|isda at pusit
blue whales|blue whale|krill, up to several tonnes a day|krill, hanggang ilang tonelada sa isang araw
octopuses|pugita|crabs, shrimp and shellfish|alimango, hipon at kabibe
starfish|starfish|clams, mussels and other slow animals|kabibe, tahong at iba pang mabagal na hayop
bees|bubuyog|nectar and pollen|nectar at pollen
butterflies|paruparo|nectar as adults; caterpillars eat leaves|nectar kapag malaki na; dahon ang kinakain ng uod
ants|langgam|sugar, seeds, insects and scraps|asukal, buto, insekto at tira-tira
spiders|gagamba|mostly insects|karamihan ay insekto
mosquitoes|lamok|nectar; only females bite, using blood to make eggs|nectar; babae lang ang nangangagat para sa pangingitlog
bats|paniki|insects or fruit, depending on the species; only three species drink blood|insekto o prutas, depende sa species; tatlong species lang ang umiinom ng dugo
tarsiers|tarsier|only animals: insects, small lizards and birds|hayop lang: insekto, maliliit na butiki at ibon
hippos|hippopotamus|mostly grass, eaten at night|karamihan ay damo, kinakain sa gabi
zebras|zebra|grass|damo
squirrels|squirrel|nuts, seeds, fruit and buds|mani, buto, prutas at usbong
earthworms|bulate|dead leaves and bits of matter in soil|tuyong dahon at piraso ng nabubulok sa lupa
snails|suso|plants, algae and decaying matter|halaman, algae at nabubulok na bagay
"""

# tanong EN|tanong TL|sagot EN|sagot TL|keyword   (sd3)
KIND = """
a whale a fish|isda ang balyena|A whale is a mammal, not a fish. It breathes air, is warm-blooded and feeds its young milk.|Mammal ang balyena, hindi isda. Humihinga ito ng hangin, warm-blooded at nagpapasuso.|whale
a dolphin a fish|isda ang dolphin|A dolphin is a mammal. It breathes air through a blowhole and feeds its young milk.|Mammal ang dolphin. Humihinga ito sa blowhole at nagpapasuso ng anak.|dolphin
a bat a bird|ibon ang paniki|A bat is a mammal, the only kind that truly flies. It has fur and feeds its young milk.|Mammal ang paniki, ang tanging mammal na tunay na lumilipad. May balahibo ito at nagpapasuso.|bat
a spider an insect|insekto ang gagamba|A spider is an arachnid. It has eight legs and two body parts; insects have six legs and three parts.|Arachnid ang gagamba. Walo ang paa at dalawa ang bahagi ng katawan; anim ang paa at tatlo ang bahagi ng insekto.|spider
a penguin a bird|ibon ang penguin|Yes. A penguin is a bird with feathers that lays eggs, though it swims instead of flying.|Oo. Ibon ang penguin na may balahibo at nangingitlog, pero lumalangoy ito imbes na lumipad.|penguin
a shark a mammal|mammal ang pating|A shark is a fish. It breathes with gills and its skeleton is cartilage.|Isda ang pating. Humihinga ito sa hasang at cartilage ang kalansay.|shark
a whale shark a whale|balyena ang butanding|The whale shark is a fish, in fact the largest fish. It is a shark, not a whale.|Isda ang butanding, ang pinakamalaking isda. Pating ito, hindi balyena.|whale shark
a jellyfish a fish|isda ang dikya|A jellyfish is a cnidarian, related to corals. It has no bones, brain or gills.|Cnidarian ang dikya, kamag-anak ng coral. Wala itong buto, utak o hasang.|jellyfish
a starfish a fish|isda ang starfish|A starfish is an echinoderm, related to sea urchins. It is also called a sea star.|Echinoderm ang starfish, kamag-anak ng sea urchin. Tinatawag din itong sea star.|starfish
a seahorse a fish|isda ang seahorse|Yes. A seahorse is a fish with gills and a swim bladder, even if it looks unusual.|Oo. Isda ang seahorse na may hasang at swim bladder kahit kakaiba ang itsura.|seahorse
coral an animal or a plant|hayop o halaman ang coral|Coral is an animal. Each small polyp catches food and houses algae that share sugar with it.|Hayop ang coral. Kumakain ang bawat maliit na polyp at may kasamang algae na nagbibigay ng asukal.|coral
a mushroom a plant|halaman ang kabute|A mushroom is a fungus. It has no chlorophyll and takes food from dead or living matter.|Fungus ang kabute. Wala itong chlorophyll at kumukuha ng pagkain sa patay o buhay na bagay.|mushroom
a frog a reptile|reptile ang palaka|A frog is an amphibian. It has moist skin and starts life in water as a tadpole.|Amphibian ang palaka. Basa ang balat nito at nagsisimula sa tubig bilang butete.|frog
a crocodile a dinosaur|dinosaur ang buwaya|No. Crocodiles are reptiles whose ancestors lived alongside dinosaurs. Birds are the living relatives closest to dinosaurs.|Hindi. Reptile ang buwaya na kasabay ng dinosaur ang mga ninuno. Ibon ang pinakamalapit na buhay na kamag-anak ng dinosaur.|crocodile
a banana a berry|berry ang saging|In botany, yes. A banana grows from one flower with one ovary and has soft flesh, so it counts as a berry.|Sa botany, oo. Tumutubo ang saging mula sa isang bulaklak na may isang ovary at malambot ang laman kaya berry ito.|banana berry
a strawberry a berry|berry ang strawberry|In botany, no. The red part is swollen flower base, and the tiny dots are the true fruits.|Sa botany, hindi. Namagang base ng bulaklak ang pulang bahagi, at ang maliliit na tuldok ang tunay na prutas.|strawberry
a peanut a nut|nut ang mani|A peanut is a legume, like beans. It grows in pods underground.|Legume ang mani, gaya ng beans. Tumutubo ito sa pods sa ilalim ng lupa.|peanut legume
bamboo a tree|puno ang kawayan|Bamboo is a giant grass, not a tree. Some kinds grow close to a meter a day.|Higanteng damo ang kawayan, hindi puno. May ilang uring halos isang metro sa isang araw ang tubo.|bamboo grass
a human an animal|hayop ang tao|In biology, yes. Humans are mammals in the primate group, with the species name Homo sapiens.|Sa biology, oo. Mammal ang tao sa pangkat ng primate, at Homo sapiens ang species.|human animal
a virus alive|buhay ang virus|Scientists do not fully agree. A virus has genes but cannot reproduce or use energy outside a host cell.|Hindi pa lubos na nagkakasundo ang mga siyentipiko. May gene ang virus pero di makapagparami o gumamit ng enerhiya sa labas ng host cell.|virus alive
glass a liquid|likido ang salamin|Glass is an amorphous solid. The story that old windows flow downward is a myth.|Amorphous solid ang salamin. Hindi totoo ang kuwentong dumadaloy pababa ang lumang bintana.|glass solid
fire a solid, liquid or gas|solid, likido o gas ang apoy|Fire is a chemical reaction. The flame is mostly hot glowing gas and soot.|Kemikal na reaksiyon ang apoy. Mainit at umiilaw na gas at uling ang halos buong liyab.|fire matter
the sun a star or a planet|bituin o planeta ang Araw|The Sun is a star, the closest one to Earth.|Bituin ang Araw, ang pinakamalapit sa Daigdig.|Sun star
water a compound or an element|compound o element ang tubig|Water is a compound of hydrogen and oxygen, H₂O.|Compound ang tubig ng hydrogen at oxygen, H₂O.|water compound
air a mixture or a compound|mixture o compound ang hangin|Air is a mixture of gases, mostly nitrogen and oxygen, not chemically joined.|Mixture ng mga gas ang hangin, karamihan nitrogen at oxygen, na di magkakabit.|air mixture
"""

# sangkap|TL|melting °C|boiling °C   (sd5)
POINTS = """
iron|bakal|1,538|2,862
gold|ginto|1,064|2,970
silver|pilak|962|2,162
copper|tanso|1,085|2,562
aluminum|aluminum|660|2,470
lead|tingga|327|1,749
tin|tin|232|2,602
zinc|zinc|420|907
mercury|asoge (mercury)|−39|357
tungsten|tungsten|3,422|5,930
platinum|platinum|1,768|3,825
titanium|titanium|1,668|3,287
nickel|nickel|1,455|2,730
sodium|sodium|98|883
potassium|potassium|64|759
calcium|calcium|842|1,484
magnesium|magnesium|650|1,091
oxygen|oxygen|−219|−183
nitrogen|nitrogen|−210|−196
hydrogen|hydrogen|−259|−253
chlorine|chlorine|−102|−34
bromine|bromine|−7|59
gallium|gallium|30|2,400
silicon|silicon|1,414|3,265
table salt|asin|801|1,465
ethanol|ethanol|−114|78
ammonia|ammonia|−78|−33
methane|methane|−182|−162
acetone|acetone|−95|56
propane|propane|−188|−42
"""

# planeta|layo sa Araw (milyong km)|light-min|diameter km|ulit ng Daigdig|temperatura EN|temperatura TL   (sd8)
PLANETS = """
Mercury|58|3|4,879|0.38|from about 430 °C in the day to −180 °C at night|mula mga 430 °C sa araw hanggang −180 °C sa gabi
Venus|108|6|12,104|0.95|about 465 °C, the hottest planet|mga 465 °C, pinakamainit na planeta
Mars|228|13|6,779|0.53|about −60 °C on average|mga −60 °C sa karaniwan
Jupiter|778|43|139,820|11|about −110 °C at the cloud tops|mga −110 °C sa ibabaw ng ulap
Saturn|1,430|80|116,460|9.1|about −140 °C at the cloud tops|mga −140 °C sa ibabaw ng ulap
Uranus|2,870|160|50,724|4|about −195 °C in the upper air|mga −195 °C sa itaas na hangin
Neptune|4,500|250|49,244|3.9|about −200 °C in the upper air|mga −200 °C sa itaas na hangin
"""

# Dagdag: agham sa araw-araw at paraan ng agham   (sd11)
METHOD = """
a hypothesis test|a check of whether data support a claim|pagsusuri kung sinusuportahan ng datos ang isang pahayag
qualitative data|information in words, such as color or smell|impormasyong nasa salita, gaya ng kulay o amoy
quantitative data|facts recorded as counts or measurements, like length or mass|impormasyong nabibilang o nasusukat, gaya ng haba o mass
an observation in science|something noticed with the senses or a tool|bagay na napansin gamit ang pandama o kagamitan
an inference in science|a conclusion drawn from what was observed|konklusyong hinango mula sa naobserbahan
peer review|the checking of a study by other experts before it is published|pagsusuri ng ibang eksperto sa pag-aaral bago ilathala
a double-blind study|a test where neither the subjects nor the researchers know who gets the real treatment|pagsubok kung saan di alam ng kalahok at mananaliksik kung sino ang may tunay na gamot
a placebo|a fake treatment used for comparison in tests|kunwaring gamot na ginagamit na pambatayan sa pagsubok
replication in science|repeating a study to see if the result holds|pag-uulit ng pag-aaral para makita kung pareho ang resulta
~accuracy and precision in science|=accuracy is closeness to the true value, while precision is closeness of repeated results|=accuracy ang lapit sa tunay na halaga, at precision ang lapit ng paulit-ulit na resulta
margin of error|the amount a result may differ from the true value|laki ng posibleng layo ng resulta sa tunay na halaga
pseudoscience|a claim that looks scientific but does not follow the evidence, like astrology|pahayag na mukhang siyentipiko pero di sumusunod sa ebidensiya, gaya ng astrolohiya
Occam's razor|the idea that the simplest explanation that fits the facts is usually best|ideya na karaniwang pinakamainam ang pinakasimpleng paliwanag na tugma sa ebidensiya
a scientific model|a simple version of something real used to explain or predict|payak na anyo ng totoong bagay na gamit sa pagpaliwanag o paghula
a sample size|the number of people or things studied|bilang ng tao o bagay na pinag-aralan
laboratory safety|the set of rules that prevents harm in a lab, such as wearing goggles and never tasting chemicals|mga tuntuning pumipigil sa pinsala sa lab, gaya ng pagsuot ng goggles at di pagtikim ng kemikal
a safety data sheet|a document that lists a chemical's hazards and safe handling|dokumentong naglilista ng panganib at ligtas na paghawak ng kemikal
basic research|study done to understand something without a direct use in mind|pag-aaral para maunawaan ang isang bagay nang walang agarang gamit
applied research|study done to solve a practical problem|pag-aaral para lutasin ang praktikal na problema
scientific notation|a way to write very large or small numbers with powers of ten, like 3 × 10⁸|paraan ng pagsulat ng napakalaki o napakaliit na bilang gamit ang power of ten, gaya ng 3 × 10⁸
the metric system|a measuring system based on tens, using meters, liters and grams|sistema ng pagsukat na nakabatay sa sampu, gamit ang metro, litro at gramo
STEM|science, technology, engineering and mathematics|science, technology, engineering at mathematics
a patent|a legal right that stops others from making an invention for a set time|legal na karapatang pumipigil sa ibang gumawa ng imbensiyon sa takdang panahon
citizen science|research done with help from the public|pananaliksik na tinutulungan ng publiko
"""

MORE_BIO += """
blubber|a thick layer of fat that keeps sea mammals warm|makapal na taba na nagpapainit sa mammal sa dagat
a swim bladder|a gas-filled organ that helps fish float at one depth|organ na may gas na tumutulong sa isda na manatili sa lalim
a lateral line|a sense organ of fish that feels movement in water|pandama ng isda na nakadarama ng galaw sa tubig
a gizzard|a strong stomach part in birds that grinds food|malakas na bahagi ng tiyan ng ibon na gumigiling ng pagkain
a cocoon|a silk case spun by some insects, like moths, before becoming adults|balot na seda na gawa ng ilang insekto gaya ng gamugamo bago lumaki
a chrysalis|the hard case of a butterfly pupa|matigas na balot ng pupa ng paruparo
a larva|the young form of an animal that looks very different from the adult|batang anyo ng hayop na ibang-iba sa malaki na
a pupa|the resting stage between larva and adult in some insects|yugto ng pahinga sa pagitan ng larva at malaking insekto
a nymph as an insect stage|a young insect that looks like a small adult|batang insekto na parang maliit na bersiyon ng malaki
a tadpole|the young water stage of a frog|batang yugto ng palaka sa tubig, tinatawag na butete
molting in birds|the shedding and regrowth of feathers|paglalagas at muling pagtubo ng balahibo
~venom and poison|=venom is injected by a bite or sting, while poison harms when touched or eaten|=tinuturok ang venom sa kagat o tibo, habang nakasasama ang poison kapag nahawakan o nakain
antivenom|a medicine that blocks the effect of venom|gamot na humaharang sa epekto ng kamandag
a hoof|the hard foot covering of animals like horses and carabaos|matigas na takip ng paa ng hayop gaya ng kabayo at kalabaw
~antlers and horns|=antlers are bone and fall off each year, while horns are kept for life|=buto ang antlers at nalalaglag taon-taon, habang habambuhay ang horns
a ruminant|an animal that chews its food again after swallowing, like a cow|hayop na nginunguya muli ang nalunok na pagkain, gaya ng baka
binocular vision|the use of two eyes together to judge distance|paggamit ng dalawang mata para matantiya ang layo
~compound eyes in insects|eyes made of many tiny lenses that notice movement well|matang gawa sa maraming maliliit na lens na mabilis makapansin ng galaw
"""

MORE_EARTH += """
an avalanche|a mass of snow sliding fast down a slope|bulto ng niyebe na mabilis dumadausdos sa dalisdis
a flash flood|a sudden flood soon after heavy rain|biglang baha pagkatapos ng malakas na ulan
a whirlpool|a spinning body of water where currents meet|umiikot na tubig kung saan nagtatagpo ang agos
quicksand|loose sand full of water that gives way under weight|buhanging puno ng tubig na lumulubog kapag may bigat
an earthquake fault scarp|a step in the ground made when a fault moves|parang baitang sa lupa na nagawa ng galaw ng fault
sunrise direction|the way the Sun rises in the east, because Earth spins from west to east|pagsikat ng Araw sa silangan dahil umiikot ang Daigdig mula kanluran pasilangan
petrified wood|wood turned to stone as minerals replaced it|kahoy na naging bato dahil pinalitan ng mineral
a geode|a round rock with crystals inside|bilog na bato na may kristal sa loob
crude oil|raw petroleum formed from ancient sea life|hilaw na petrolyo mula sa sinaunang buhay sa dagat
natural gas|a fuel that is mostly methane, found underground|panggatong na halos methane at nasa ilalim ng lupa
peat|partly decayed plants that can be burned and may become coal|bahagyang nabulok na halaman na nasusunog at puwedeng maging coal
compost soil|dark crumbly material from rotted plants that feeds soil|maitim at buhaghag na materyal mula sa nabulok na halaman na nagpapataba ng lupa
"""

MORE_SPECIES += """
the giraffe weevil|a red beetle of Madagascar with a very long neck|pulang salagubang ng Madagascar na napakahaba ang leeg
an okra plant|a warm-climate plant grown for its green pods|halaman sa mainit na klima na itinatanim para sa berdeng bunga
a papaya tree|a fast-growing tropical plant with sweet orange fruit|mabilis tumubong tropikal na halaman na may matamis na kulay-kahel na bunga
the pineapple plant|a low plant with stiff leaves that bears one fruit at a time|mababang halaman na matigas ang dahon at isang bunga lang bawat tubo
the mangosteen|a tropical fruit with thick purple skin and white flesh|tropikal na prutas na may makapal na lilang balat at puting laman
the lanzones|a small sweet fruit that grows in bunches, known in Camiguin|maliit na matamis na prutas na kumpol-kumpol, kilala sa Camiguin
the rambutan|a red hairy fruit of Southeast Asia|pula at parang mabuhok na prutas ng Southeast Asia
kangkong|a leafy vegetable that grows in water or wet soil|madahong gulay na tumutubo sa tubig o basang lupa
the ube yam|a purple yam used in Filipino desserts|lilang ugat na gamit sa panghimagas na Pilipino
the taro plant|a plant called gabi, whose leaves and corms must be cooked before eating|halamang gabi na dapat lutuin ang dahon at laman bago kainin
sorghum|a dry-land grain used for food and animal feed|butil sa tuyong lupa na pagkain ng tao at hayop
barley|a grain used for bread, soup and beer|butil na gamit sa tinapay, sopas at beer
"""

MORE_PHYS += """
light intensity|the amount of light that reaches an area; it falls with the square of distance|dami ng liwanag na umaabot sa lugar; humihina sa square ng layo
a shadow|a dark area where an object blocks light|madilim na bahagi kung saan hinaharang ng bagay ang liwanag
magnetic levitation|lifting an object with magnetic force|pag-angat ng bagay gamit ang magnetic force
an electric arc|a bright flow of current through air, as in welding|maliwanag na daloy ng kuryente sa hangin, gaya sa welding
electrical overload|too much current in a circuit, which can cause fire|sobrang kuryente sa circuit na puwedeng magdulot ng sunog
thermal imaging|making pictures from the heat objects give off|paggawa ng larawan mula sa init ng mga bagay
night vision|technology that makes dim or infrared light visible|teknolohiyang nagpapakita ng mahina o infrared na liwanag
"""
