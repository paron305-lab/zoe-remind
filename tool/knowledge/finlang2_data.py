"""Financial part 2 + Language part 2. Binabasa ng gen_part2.py.

FINANCE: pareho ang anyo sa ENTRIES ng science2_data.py. Paliwanag lang — walang personal na payo.
PHRASALS / WORDS_EN / WORDS_TL / AFFIXES / SYN_TL / ABBR / FIGURES: isang linya bawat entry (tingnan ang gen_part2.py).
"""

FINANCE = """
@ fl1b define openstax_finance
financial literacy|financial literacy|Financial literacy is knowing how money works well enough to earn, save, spend, borrow, invest and protect it wisely. It includes reading fees, interest and contracts before agreeing.|Ang financial literacy ay kaalaman kung paano kumita, mag-ipon, gumastos, umutang, mag-invest at mag-ingat ng pera. Kasama ang pagbasa ng fees, interes at kontrata bago pumayag.|money skills;kaalaman sa pera;personal finance
~assets that lose value|depreciation|Depreciation is the loss of value of something over time from use or age. A new motorcycle or phone sells for less a year later, which is why it differs from an investment.|Ang depreciation ay pagbaba ng halaga ng gamit dahil sa edad o paggamit. Mas mura na ang bagong motor o phone makalipas ang isang taon, kaya iba ito sa investment.|loss of value;motorcycle;phone;resale
!What is depreciation?|Ano ang depreciation?
active and passive income|active at passive income|Active income is paid for work you do, like salary. Passive income comes with little daily work, like rent, interest or royalties, though it usually needs money or effort first.|Ang active income ay bayad sa trabaho, gaya ng sahod. Ang passive income ay pumapasok nang kaunti ang araw-araw na gawa, gaya ng upa, interes o royalty, pero may puhunan o hirap muna.|rent;royalties;salary;kita
liquidity|=|Liquidity is how quickly something can be turned into cash without losing much value. Savings are very liquid; land is not, because selling takes time.|Ang liquidity ay bilis na maging cash ang isang bagay nang hindi gaanong nababawasan ang halaga. Napaka-liquid ng savings; hindi ang lupa dahil matagal ibenta.|cash;easy to sell;savings vs land
impulse buying|biglaang pagbili|Impulse buying is an unplanned purchase driven by feeling or a sale. Common ways people slow it down are a shopping list, a 24-hour wait and removing saved cards from apps.|Ang impulse buying ay hindi planadong pagbili dahil sa damdamin o sale. Karaniwang pampabagal ang listahan, 24 oras na paghihintay at pag-alis ng naka-save na card sa app.|budol;sale;online shopping;shopping list
q What is budol? || Ano ang budol?
the 52-week money challenge|52-week money challenge|It is a saving plan where the amount grows each week. Saving ₱20 in week 1, ₱40 in week 2, and so on gives ₱27,560 in total after 52 weeks.|Plano ito sa pag-iipon na lumalaki ang hulog linggo-linggo. Kung ₱20 sa unang linggo, ₱40 sa ikalawa, at tuloy-tuloy, ₱27,560 ito pagkatapos ng 52 linggo.|ipon challenge;weekly savings;iponaryo
a financial goal|financial goal|A financial goal names an amount, a purpose and a date, like an emergency fund of ₱30,000 by December. Dividing it by the months left shows how much to set aside each month.|Ang financial goal ay may halaga, layunin at petsa, gaya ng emergency fund na ₱30,000 sa Disyembre. Hatiin sa natitirang buwan para malaman ang itatabi bawat buwan.|target;monthly savings;goal

@ fl2b define bsp
a passbook account|passbook account|A passbook account records deposits and withdrawals in a small booklet updated by the bank. An ATM account uses a card and app instead. Some accounts offer both.|Sa passbook account, nakatala ang deposito at withdrawal sa maliit na aklat na ina-update ng bangko. Card at app ang gamit sa ATM account. May account na pareho.|savings account;ATM account;booklet
a joint account|joint account|A joint account has two or more owners. In an AND account all must sign to withdraw; in an OR account any one owner can.|May dalawa o higit pang may-ari ang joint account. Sa AND account, lahat dapat pumirma para mag-withdraw; sa OR, puwede ang isa lang.|and/or account;two owners;couple
a dormant account|dormant account|A savings account usually becomes dormant after two years with no deposit or withdrawal. Banks may then charge a fee under BSP rules. A visit or transaction makes it active again.|Karaniwang nagiging dormant ang savings account pagkatapos ng dalawang taon na walang deposito o withdrawal. Puwede nang maningil ng fee ang bangko ayon sa BSP. Bumabalik ito sa aktibo kapag may transaksiyon.|inactive account;two years;dormancy
KYC|=|KYC means know your customer. Banks and e-wallets must check a client's identity with IDs and details to prevent money laundering and fraud. A real bank never asks for an OTP or password for it.|Ang KYC ay know your customer. Kailangang tingnan ng bangko at e-wallet ang pagkakakilanlan ng kliyente laban sa money laundering at panloloko. Hindi hihingi ng OTP o password ang tunay na bangko para rito.|know your customer;verification;valid ID;e-wallet verification
money laundering|=|Money laundering is hiding the illegal source of money so it looks clean, usually by moving it through accounts or businesses. In the Philippines it is a crime under RA 9160, watched by the AMLC.|Ang money laundering ay pagtatago ng ilegal na pinanggalingan ng pera para magmukhang malinis, karaniwang idinadaan sa mga account o negosyo. Krimen ito sa Pilipinas sa ilalim ng RA 9160, at AMLC ang nagbabantay.|AMLC;RA 9160;dirty money
a manager's check|manager's check|A manager's check is drawn on the bank's own funds, so it is trusted more than a personal check for big payments. You pay the bank first plus a fee.|Ang manager's check ay galing sa pondo ng bangko mismo kaya mas pinagkakatiwalaan kaysa personal na tseke sa malaking bayaran. Binabayaran muna ito sa bangko, may kasamang fee.|cashier's check;bank check;tseke
an ATM|ATM|ATM means automated teller machine. It lets you withdraw, check a balance and sometimes deposit with a card and PIN. Using another bank's machine usually has a fee shown on the screen first.|Ang ATM ay automated teller machine. Nakapagwi-withdraw at nakatitingin ng balanse gamit ang card at PIN. Karaniwang may fee sa makina ng ibang bangko at ipinapakita muna ito sa screen.|automated teller machine;PIN;withdraw

@ fl3b define openstax_finance,bsp
APR and effective interest rate|effective interest rate|The effective interest rate counts interest plus the way it is charged over time. A loan with 1.5% add-on interest a month can cost far more in effective terms than it sounds.|Kasama sa effective interest rate ang interes at paraan ng paniningil sa paglipas ng panahon. Ang utang na 1.5% add-on kada buwan ay mas mahal sa effective rate kaysa pakinggan.|APR;true cost;add-on rate;EIR|as_of=2026-12
a grace period|grace period|A grace period is extra time after a bill is due, or before interest starts, when no penalty is charged. Its length depends on the contract.|Ang grace period ay dagdag na panahon pagkatapos ng due date, o bago magsimula ang interes, na walang multa. Nasa kontrata ang haba nito.|due date;late fee;palugit
default on a loan|default sa utang|Default is failing to pay a loan as agreed. It can bring penalties, a bad credit record, collection calls and loss of any collateral. In the Philippines no one is jailed for debt alone; fraud and bouncing checks are separate offenses.|Ang default ay hindi pagbabayad ng utang ayon sa kasunduan. Puwedeng magdulot ng multa, masamang credit record, tawag ng collector at pagkawala ng collateral. Walang nakukulong sa utang lang sa Pilipinas; hiwalay na kaso ang panloloko at tumalbog na tseke.|unpaid loan;collection;hindi nabayarang utang
q Can you go to jail for debt in the Philippines? || Nakukulong ba kapag may utang sa Pilipinas?
debt consolidation|=|Debt consolidation joins several debts into one loan with one payment. It helps only if the new total cost is lower; a longer term can cost more even with a lower monthly payment.|Pinagsasama ng debt consolidation ang ilang utang sa iisang loan. Nakatutulong lang kung mas mababa ang kabuuang gastos; puwedeng mas mahal ang mas mahabang term kahit mababa ang buwanang hulog.|one loan;combine debts;balance transfer
debt-to-income ratio|=|Debt-to-income ratio is monthly debt payments divided by monthly income. Paying ₱6,000 on a ₱20,000 income is 30%. Lenders use it to judge whether a borrower can take more debt.|Ang debt-to-income ratio ay buwanang bayad sa utang hati sa buwanang kita. 30% kung ₱6,000 ang bayad at ₱20,000 ang kita. Ginagamit ito ng nagpapautang sa pagsusuri.|DTI;borrower;monthly payment
a promissory note|promissory note|A promissory note is a signed written promise to pay a set amount by a certain date, with any interest. It serves as proof of the debt.|Ang promissory note ay nakasulat at pirmadong pangako na magbabayad ng tiyak na halaga sa takdang petsa, kasama ang interes. Katibayan ito ng utang.|kasulatan ng utang;IOU;written promise
a mortgage|mortgage o sangla ng bahay|A mortgage is a loan secured by a house or land. If payments stop, the lender can foreclose, meaning take and sell the property.|Ang mortgage ay utang na bahay o lupa ang garantiya. Kapag tumigil ang bayad, puwedeng i-foreclose o kunin at ibenta ng nagpautang ang ari-arian.|foreclosure;home loan;sangla
!What is a mortgage?|Ano ang mortgage?

@ fl4b define openstax_finance,sec_ph
risk and return|risk at return|Investments that may earn more usually can also lose more. Bank deposits carry low risk and low return; stocks can swing widely. An offer of high return that claims it cannot lose is a warning sign.|Karaniwan, ang investment na puwedeng kumita nang malaki ay puwede ring malugi nang malaki. Mababa ang risk at kita ng deposito; malaki ang galaw ng stocks. Babala ang alok na malaking kita na hindi raw malulugi.|high risk high return;volatility;panganib
a portfolio|investment portfolio|A portfolio is all the investments a person holds, such as cash, bonds, funds and stocks. How it is split among them is called asset allocation.|Ang portfolio ay lahat ng investment ng isang tao, gaya ng cash, bonds, funds at stocks. Asset allocation ang tawag sa hatian ng mga ito.|asset allocation;investments;mix
capital gains|capital gain|A capital gain is profit from selling something for more than it cost. Shares bought at ₱100 and sold at ₱130 give a ₱30 gain before fees and taxes.|Ang capital gain ay tubo kapag naibenta ang isang bagay nang mas mahal sa bili. Kung ₱100 binili at ₱130 naibenta ang share, ₱30 ang gain bago ang fees at buwis.|profit;selling shares;tubo|as_of=2026-12
a NAVPU|NAVPU o NAVPS|NAVPU, net asset value per unit, is the price of one unit of a UITF; NAVPS is the same for a mutual fund share. It is the fund's total value less costs, divided by units, computed each banking day.|Ang NAVPU o net asset value per unit ay presyo ng isang unit ng UITF; NAVPS naman sa mutual fund. Kabuuang halaga ito ng pondo bawas ang gastos hati sa dami ng unit, kinukuwenta bawat banking day.|net asset value;UITF price;mutual fund share
market capitalization|market cap|Market capitalization is a company's share price times its number of shares. A ₱50 share with 1 billion shares gives ₱50 billion. It shows size, not whether the price is fair.|Ang market cap ay presyo ng share times dami ng shares. Kung ₱50 ang share at 1 bilyon ang shares, ₱50 bilyon ito. Ipinapakita nito ang laki, hindi kung sulit ang presyo.|company size;share price;market value
the price-to-earnings ratio|price-to-earnings ratio|The price-to-earnings ratio is share price divided by yearly earnings per share. A ₱100 share earning ₱10 has a P/E of 10. It is best compared with similar companies.|Ang price-to-earnings ratio ay presyo ng share hati sa taunang kita bawat share. P/E na 10 ang ₱100 na share na kumikita ng ₱10. Mas mainam ikumpara sa kaparehong kompanya.|PE ratio;P/E;valuation;earnings per share
a stockbroker|stockbroker|A stockbroker is a licensed firm or person who buys and sells shares for clients. In the Philippines, trading on the PSE goes through accredited brokers, many with online accounts.|Ang stockbroker ay lisensiyadong kompanya o taong bumibili at nagbebenta ng shares para sa kliyente. Sa Pilipinas, dumadaan sa accredited broker ang trading sa PSE, marami ang online.|online broker;PSE;trading account
NFTs|NFT|An NFT is a unique digital token on a blockchain that records who owns an item such as digital art. Owning one does not always give copyright. Prices fell sharply after the 2021 boom.|Ang NFT ay natatanging digital token sa blockchain na nagtatala kung sino ang may-ari ng item gaya ng digital art. Hindi laging kasama ang copyright. Bumagsak nang malaki ang presyo pagkatapos ng 2021.|non-fungible token;digital art;blockchain token|as_of=2026-12
short selling|=|Short selling is selling borrowed shares in the hope of buying them back cheaper. If the price rises instead, losses can grow without limit, so it is high risk.|Ang short selling ay pagbebenta ng hiniram na shares sa pag-asang mabibili ulit nang mas mura. Kapag tumaas ang presyo, puwedeng lumaki nang walang hangganan ang lugi.|borrowed shares;bet on fall;high risk
leverage in investing|leverage|Leverage is using borrowed money to invest. It makes gains bigger and losses bigger too, and a person can lose more than what was put in.|Ang leverage ay paggamit ng hiram na pera sa investment. Lumalaki ang kita pero pati ang lugi, at puwedeng malugi nang higit sa inilagay.|borrowed money;margin;amplify losses

@ fl6b define bsp,sec_ph
an advance fee scam|advance fee scam|The victim is told a prize, loan or inheritance is ready but a fee must be paid first. After paying, more fees follow and nothing arrives. Real lenders deduct fees from the loan.|Sinasabihan ang biktima na may premyo, utang o mana pero kailangang magbayad muna. Pagkabayad, may kasunod pang bayarin at walang dumarating.|prize scam;processing fee;nanalo sa raffle
q Is it a scam if I have to pay to claim a prize? || Scam ba kapag may bayad muna bago makuha ang premyo?
a fake seller scam|bogus seller|A bogus seller takes payment and never ships, or sends something else. Warning signs are a new account, a price far below normal, refusal of cash on delivery and pressure to pay outside the platform.|Ang bogus seller ay tumatanggap ng bayad pero hindi nagpapadala o iba ang ipinadala. Babala ang bagong account, sobrang murang presyo, ayaw ng COD at pagpilit magbayad sa labas ng platform.|online selling scam;COD;joy reserver;budol online
a deepfake scam|deepfake scam|Scammers use AI to copy a person's face or voice, such as a relative asking for money or a celebrity selling an investment. Calling the person back on a known number exposes it.|Gumagamit ang scammer ng AI para gayahin ang mukha o boses, gaya ng kamag-anak na humihingi ng pera o artistang nag-aalok ng investment. Nabubuking ito kapag tinawagan ang tao sa kilalang numero.|AI voice;fake video;impersonation
a SIM swap|SIM swap|In a SIM swap, a criminal gets a phone number moved to a new SIM and receives its OTPs. A sudden loss of signal is a sign; the telco and bank should be told at once.|Sa SIM swap, naililipat ng kriminal ang numero sa bagong SIM at siya ang nakatatanggap ng OTP. Palatandaan ang biglang pagkawala ng signal; ipaalam agad sa telco at bangko.|OTP;lost signal;phone number takeover
a fake charity scam|pekeng donasyon|Fake charities appear after disasters and ask for transfers to personal accounts. A real group can show registration, an official page and receipts.|Lumalabas ang pekeng charity pagkatapos ng sakuna at humihingi ng padala sa personal na account. May rehistro, opisyal na page at resibo ang tunay na grupo.|donation scam;typhoon relief;charity

@ fl7b define openstax_economics
economics|ekonomiks|Economics studies how people, businesses and governments use limited resources to meet needs and wants. Microeconomics looks at single buyers and firms, macroeconomics at whole economies.|Pinag-aaralan ng ekonomiks kung paano ginagamit ang limitadong yaman para sa pangangailangan at gusto. Microeconomics ang sa indibidwal at kompanya, macroeconomics ang sa buong ekonomiya.|scarcity;micro;macro;kakapusan
scarcity|kakapusan|Scarcity means resources like time, money and materials are limited while wants are not, so people must choose. It is the basic problem economics studies.|Ang kakapusan ay limitado ang yaman gaya ng oras, pera at materyales habang walang hanggan ang gusto, kaya kailangang pumili. Ito ang pangunahing suliranin ng ekonomiks.|limited resources;kakulangan;choice
~kinds of economic systems|sistemang pang-ekonomiya|In a market economy buyers and sellers decide; in a command economy the state does; a traditional one follows custom; and a mixed economy, like the Philippines, blends market and government.|Sa market economy, mamimili at nagtitinda ang nagpapasya; sa command, ang estado; sa traditional, ang kaugalian; at sa mixed economy, gaya ng Pilipinas, pinagsasama ang merkado at gobyerno.|market economy;command economy;mixed economy
~the factors of production|salik ng produksiyon|The four factors are land (natural resources), labor (workers), capital (tools and machines) and entrepreneurship (people who organize and take risk).|Apat ang salik: lupa (likas na yaman), paggawa (manggagawa), kapital (kagamitan at makina) at entrepreneurship (nag-oorganisa at sumusugal).|land labor capital;entrepreneur;lupa paggawa kapital
~public goods|public goods|Public goods are things everyone can use and that are hard to charge for, like street lights and national defense. Markets rarely supply enough, so governments pay through taxes.|Ang public goods ay nagagamit ng lahat at mahirap singilin, gaya ng ilaw sa kalsada at tanggulang pambansa. Kaya gobyerno ang gumagastos mula sa buwis.|street lights;free rider;government spending
an externality|externality|An externality is a cost or benefit that falls on people outside a deal. Factory smoke hurts neighbors (negative); vaccination protects others too (positive).|Ang externality ay epekto sa mga taong wala sa transaksiyon. Usok ng pabrika ang masama (negative); proteksiyon ng bakuna sa iba ang mabuti (positive).|pollution cost;side effect;third party
a subsidy|subsidy o tulong ng gobyerno|A subsidy is government money that lowers the price or cost of something, such as fuel aid for jeepney drivers or free college tuition. It is paid from public funds.|Ang subsidy ay pera ng gobyerno na nagpapababa ng presyo o gastos, gaya ng fuel aid sa tsuper o libreng matrikula. Galing ito sa pondo ng bayan.|ayuda;fuel subsidy;government aid
imports and exports|import at export|Imports are goods bought from other countries; exports are goods sold to them. The Philippines' top exports are electronics; it imports much of its fuel and some of its rice.|Ang import ay produktong binili sa ibang bansa; ang export ay ibinenta sa kanila. Electronics ang pangunahing export ng Pilipinas; nag-i-import ito ng langis at bahagi ng bigas.|trade;electronics;angkat;luwas
comparative advantage|=|Comparative advantage means a person or country gives up less to make something than others do. If each makes what it is relatively best at and trades, both can have more.|Ang comparative advantage ay mas maliit ang isinusuko sa paggawa ng isang bagay kaysa sa iba. Kung gagawin ng bawat isa ang pinakaangkop at magpapalitan, pareho silang makikinabang.|trade;opportunity cost;David Ricardo
the poverty line|poverty line o threshold|The poverty threshold is the minimum income a family needs for basic food and other needs. The PSA computes the Philippine figure from surveys.|Ang poverty threshold ay pinakamababang kitang kailangan ng pamilya para sa pagkain at iba pang batayang pangangailangan. PSA ang nagkukuwenta nito sa Pilipinas.|PSA;basic needs;kahirapan
a business plan|business plan|A business plan describes the product, customers, competitors, costs, prices and how the business will earn. Banks and investors read it, and it helps owners test an idea on paper first.|Inilalarawan ng business plan ang produkto, customer, kakompetensiya, gastos, presyo at paano kikita. Binabasa ito ng bangko at investor, at nakatutulong subukin ang ideya sa papel muna.|startup;negosyo;market;feasibility
the break-even point|break-even point|Break-even is where sales just cover costs. Units = fixed costs ÷ (price − variable cost per unit). With ₱5,000 fixed cost, ₱50 price and ₱30 cost, it takes 250 units.|Break-even ang puntong sakto ang benta sa gastos. Units = fixed cost ÷ (presyo − variable cost bawat piraso). Kung ₱5,000 fixed, ₱50 presyo at ₱30 gastos, 250 piraso.|fixed cost;tubo;puhunan;negosyo
q How do you compute the break-even point? || Paano kinukuwenta ang break-even?
gross profit and net profit|gross profit at net profit|Gross profit is sales minus the cost of goods sold. Net profit is what is left after rent, wages, taxes and all other costs too.|Ang gross profit ay benta bawas ang halaga ng panindang naibenta. Ang net profit ay natira matapos ibawas pati upa, sahod, buwis at iba pa.|tubo;negosyo;cost of goods sold
markup and profit margin|markup at margin ng negosyo|Markup is profit over cost; margin is profit over price. An item costing ₱80 and sold for ₱100 has a 25% markup but a 20% margin.|Ang markup ay tubo hati sa puhunan; ang margin ay tubo hati sa presyo. Ang ₱80 na puhunan at ₱100 na benta ay may 25% markup pero 20% margin.|patong;tubo;selling price
q How do you compute markup? || Paano kinukuwenta ang patong o markup?
inventory turnover|inventory turnover|Inventory turnover shows how many times stock is sold and replaced in a period: cost of goods sold ÷ average inventory. A higher number means items move faster.|Ipinapakita ng inventory turnover kung ilang beses naubos at napalitan ang stock: cost of goods sold ÷ average inventory. Mas mabilis ang benta kapag mataas.|stock;imbentaryo;cost of goods sold
FIFO and LIFO|FIFO at LIFO|They are ways to value stock. FIFO assumes the oldest items are sold first; LIFO the newest. FIFO also suits goods that expire. International accounting standards do not allow LIFO.|Paraan ito ng pagpapahalaga ng stock. Sa FIFO, unang naibenta ang pinakaluma; sa LIFO, ang pinakabago. Bagay ang FIFO sa nag-e-expire. Hindi pinapayagan ang LIFO sa international standards.|first in first out;inventory;stock rotation

@ fl8b define bir,dole
the BIR|BIR|The Bureau of Internal Revenue collects national taxes such as income tax and VAT, issues TINs and checks receipts. It is under the Department of Finance.|Ang Bureau of Internal Revenue ang nangongolekta ng pambansang buwis gaya ng income tax at VAT, naglalabas ng TIN at nagsusuri ng resibo. Nasa ilalim ito ng Department of Finance.|Bureau of Internal Revenue;tax agency;TIN
BIR Form 2316|BIR Form 2316|Form 2316 is the certificate an employer gives each employee showing pay earned and tax withheld for the year. A new employer usually asks for it when someone changes jobs.|Ang Form 2316 ay sertipiko mula sa employer na nagpapakita ng kita at ibinawas na buwis sa isang taon. Karaniwang hinihingi ito ng bagong employer kapag lumipat ng trabaho.|ITR;certificate of compensation;withheld tax
an ITR|ITR|ITR means income tax return, the form that reports income and tax for a year. Annual returns are due on or before April 15. Many employees with one employer are covered by substituted filing.|Ang ITR ay income tax return, form na nag-uulat ng kita at buwis sa isang taon. Hanggang Abril 15 ang taunang return. Marami sa mga may iisang employer ang sakop ng substituted filing.|income tax return;April 15;substituted filing
night shift differential|night differential|Night shift differential is extra pay of at least 10% of the regular hourly wage for work between 10 p.m. and 6 a.m., under the Labor Code, with some exceptions.|Ang night differential ay dagdag na hindi bababa sa 10% ng regular na sahod kada oras sa trabahong 10 p.m. hanggang 6 a.m., ayon sa Labor Code, may ilang eksepsiyon.|graveyard shift;10%;night work|as_of=2026-12
a holiday in payroll terms|regular holiday at special non-working day|On a regular holiday, covered workers are paid even if they do not work, and double if they do. On a special non-working day the usual rule is no work, no pay, with at least 30% extra if they work.|Sa regular holiday, bayad ang sakop na manggagawa kahit hindi pumasok, at doble kung pumasok. Sa special non-working day, karaniwang no work, no pay, at hindi bababa sa 30% dagdag kung pumasok.|double pay;no work no pay;holiday pay|as_of=2026-12
!What is the difference between a regular holiday and a special non-working day?|Ano ang pagkakaiba ng regular holiday at special non-working day?
"""

# Phrasal verb|ibig sabihin EN|TL|halimbawa
PHRASALS = """
look after|to take care of someone or something|mag-alaga|She looks after her younger brother.
look forward to|to feel happy about something that will happen|manabik; umasa sa darating|I look forward to seeing you.
come across|to find by chance|matagpuan nang hindi sinasadya|I came across an old photo.
figure out|to understand or solve something|malaman; malutas|I finally figured out the answer.
get along|to have a good relationship|magkasundo|The two cousins get along well.
pass away|to die, said gently|pumanaw|Her grandfather passed away last year.
pick up|to lift; to collect someone or something|pulutin; sunduin|I will pick up the kids at four.
point out|to draw attention to something|ituro; banggitin|She pointed out a mistake in the report.
sort out|to fix or put in order|ayusin|Let us sort out the schedule.
think over|to consider carefully|pag-isipang mabuti|Think over the offer before you answer.
throw away|to put in the trash|itapon|Do not throw away the receipt.
try on|to wear something to see if it fits|isukat|Try on the shoes first.
turn down|to refuse; to lower the volume|tanggihan; hinaan|He turned down the job offer.
end up|to finally be in a place or state|humantong|We ended up staying home.
fall apart|to break into pieces; to fail|magkawatak-watak|The old chair fell apart.
"""

# salitang Ingles|ibig sabihin|TL|halimbawa
WORDS_EN = """
acknowledge|to accept or admit that something is true or received|kilalanin; aminin|Please acknowledge my message.
allocate|to set aside for a purpose|ilaan|They allocated funds for the clinic.
alleviate|to make pain or a problem less severe|pagaanin|Rest can alleviate stress.
assumption|something believed true without proof|palagay; akala|That plan rests on an assumption.
barrier|something that blocks movement or progress|hadlang|Language can be a barrier.
burden|a heavy load or duty|pasanin|Debt became a burden to the family.
comprehensive|including everything or nearly everything|komprehensibo; buo|They made a comprehensive report.
conceal|to hide something|itago|He tried to conceal the mistake.
conflict|a serious disagreement or fight|tunggalian; alitan|The conflict lasted for years.
consequence|a result of an action|bunga; kahihinatnan|Every choice has a consequence.
contribute|to give or add to something shared|mag-ambag|Everyone contributed food.
crucial|very important|napakahalaga|Water is crucial for life.
decline|to become less; to politely refuse|bumaba; tumanggi|Sales declined in June.
demonstrate|to show clearly|ipakita|She demonstrated how to use the tool.
deprive|to take away something needed|pagkaitan|No child should be deprived of school.
determine|to find out or decide|tukuyin; pagpasyahan|Tests determine the cause.
dignity|the quality of being worthy of respect|dangal; dignidad|Every worker deserves dignity.
eliminate|to remove completely|alisin; puksain|We must eliminate waste.
emphasize|to give special importance|bigyang-diin|The teacher emphasized honesty.
encounter|to meet or face, often by surprise|makasalubong; makaharap|We encountered heavy rain.
estimate|to make a careful guess of an amount|tantiyahin|Workers estimated the cost.
expand|to become or make larger|lumawak; palawakin|Metal expands when heated.
flexible|able to bend or change easily|nababaluktot; madaling makibagay|My schedule is flexible.
fragile|easily broken|marupok; babasagin|The box is marked fragile.
generous|willing to give|mapagbigay|Our neighbor is generous.
gradual|happening slowly over time|unti-unti|There was a gradual change.
grief|deep sadness, especially after a loss|dalamhati|Grief takes time.
humble|not proud|mapagpakumbaba|He stayed humble after winning.
identical|exactly the same|magkapareho|The twins wore identical shirts.
initiative|the ability to act without being told|kusa; inisyatiba|She took the initiative to help.
interpret|to explain the meaning of something|bigyang-kahulugan|Doctors interpret test results.
justify|to give a good reason for something|bigyang-katwiran|Can you justify the cost?
legitimate|allowed by law or rules; real|lehitimo; totoo|It is a legitimate business.
maintain|to keep in good condition or continue|panatilihin|We maintain the garden.
mandatory|required by rule or law|sapilitan|Helmets are mandatory for riders.
mutual|shared by two or more people|kapwa; para sa isa't isa|They have mutual respect.
neglect|to fail to care for something|pabayaan|Do not neglect your health.
obligation|something one must do|obligasyon; tungkulin|Paying taxes is an obligation.
obstacle|something that blocks the way|balakid; sagabal|Fear was her biggest obstacle.
pending|not yet decided or finished|nakabinbin|My application is still pending.
perspective|a way of seeing something|pananaw|Travel gives a new perspective.
precise|exact and careful|eksakto; tiyak|Give me precise measurements.
preserve|to keep safe from harm or change|pangalagaan; ipreserba|We preserve old buildings.
prohibit|to forbid by rule or law|ipagbawal|Smoking is prohibited here.
prominent|well known; easy to notice|tanyag; litaw|She is a prominent scientist.
reconcile|to become friends again; to make agree|magkasundo; pagtugmain|The brothers reconciled.
reinforce|to make stronger|patibayin|Steel bars reinforce the wall.
remorse|deep regret for doing wrong|pagsisisi|He showed remorse for his actions.
resilient|able to recover quickly|matatag; madaling makabangon|The town proved resilient.
restrict|to limit|limitahan|The rule restricts parking.
reveal|to make known|ibunyag|The test revealed the problem.
sacrifice|to give up something for another purpose|magsakripisyo; isakripisyo|Parents sacrifice for their children.
scarce|not enough; hard to find|kapos; madalang|Water is scarce in summer.
severe|very bad or serious|malubha; matindi|The storm caused severe damage.
stubborn|refusing to change one's mind|matigas ang ulo|He is too stubborn to ask for help.
substitute|to use in place of another; a replacement|ipalit; kapalit|You can substitute vinegar for lemon.
sustainable|able to continue without using up resources|napapanatili; sustenable|They use sustainable farming.
temporary|lasting only a short time|pansamantala|This is a temporary job.
tremendous|very large or great|napakalaki; kahanga-hanga|It took tremendous effort.
valid|acceptable by rule or based on good reason|balido; may bisa|Bring a valid ID.
vast|extremely large|napakalawak|The ocean is vast.
verify|to check that something is true|tiyakin; beripikahin|Verify the news before sharing.
violate|to break a rule or right|lumabag|He violated the contract.
wisdom|good judgment from experience|karunungan|Lola is full of wisdom.
"""

# salitang Filipino|EN|bahagi|halimbawa TL|halimbawa EN
WORDS_TL = """
alipusta|insult; contempt|pangngalan|Hindi niya pinansin ang alipusta.|She ignored the insult.
antala|delay|pangngalan|Humingi siya ng paumanhin sa antala.|He apologized for the delay.
araro|plow|pangngalan|Hila ng kalabaw ang araro.|The carabao pulls the plow.
bagabag|worry; unease|pangngalan|May bagabag sa puso niya.|There is unease in her heart.
bagwis|wing feathers; wing|pangngalan|Malakas ang bagwis ng agila.|The eagle's wings are strong.
bahaghari|rainbow|pangngalan|Lumitaw ang bahaghari pagkatapos ng ulan.|A rainbow appeared after the rain.
balintataw|pupil of the eye; mind's eye|pangngalan|Nasa balintataw ko pa ang tanawin.|The view is still in my mind's eye.
balintuna|ironic; contrary to what is expected|pang-uri|Balintuna ang nangyari.|What happened was ironic.
banaag|soft glow; faint light|pangngalan|Nakita ko ang banaag ng umaga.|I saw the faint light of morning.
bathala|god; supreme being|pangngalan|Naniwala ang mga sinaunang Tagalog kay Bathala.|Ancient Tagalogs believed in Bathala.
bighani|charm; attraction|pangngalan|May bighani ang kaniyang tinig.|Her voice has charm.
budhi|conscience|pangngalan|Makinig ka sa iyong budhi.|Listen to your conscience.
dagitab|electric spark; electricity|pangngalan|May dagitab sa kable.|There is a spark in the wire.
dalangin|prayer|pangngalan|Dalangin ko ang paggaling mo.|Your healing is my prayer.
dalubhasa|expert|pangngalan|Dalubhasa siya sa halaman.|She is an expert on plants.
dayuhan|foreigner|pangngalan|Maraming dayuhan sa isla.|There are many foreigners on the island.
dilim|darkness|pangngalan|Natakot siya sa dilim.|He was afraid of the dark.
gunam-gunam|deep thought; reflection|pangngalan|Nasa gunam-gunam siya buong gabi.|He was deep in thought all night.
halaga|value; price|pangngalan|Alam niya ang halaga ng oras.|She knows the value of time.
halimuyak|fragrance|pangngalan|Dama ko ang halimuyak ng sampagita.|I smell the fragrance of sampagita.
hapis|deep sorrow|pangngalan|Bakas sa mukha niya ang hapis.|Sorrow showed on her face.
hinaharap|future|pangngalan|Mag-ipon para sa hinaharap.|Save for the future.
hinanakit|resentment; hurt feelings|pangngalan|Wala na akong hinanakit sa kaniya.|I no longer have hurt feelings toward him.
huwad|fake; false|pang-uri|Huwad ang pirma sa papel.|The signature on the paper is fake.
kabalintunaan|irony; paradox|pangngalan|May kabalintunaan ang kuwento.|The story has irony.
kabihasnan|civilization|pangngalan|Mayaman ang sinaunang kabihasnan.|The ancient civilization was rich.
kalinangan|culture|pangngalan|Ipinagmamalaki namin ang aming kalinangan.|We are proud of our culture.
kalinga|care; nurturing|pangngalan|Salamat sa iyong kalinga.|Thank you for your care.
kalungkutan|sadness; loneliness|pangngalan|Lumipas din ang kalungkutan.|The sadness passed.
kamalayan|awareness; consciousness|pangngalan|Pinalawak ng aklat ang aking kamalayan.|The book widened my awareness.
kasarinlan|independence|pangngalan|Ipinaglaban nila ang kasarinlan.|They fought for independence.
katiwalian|corruption|pangngalan|Labanan ang katiwalian.|Fight corruption.
kaugalian|custom; tradition|pangngalan|Kaugalian namin ang magmano.|It is our custom to do the mano.
kawanggawa|charity|pangngalan|Nag-abot siya ng tulong bilang kawanggawa.|He gave help as charity.
kinabukasan|future; the next day|pangngalan|Nag-aaral siya para sa kinabukasan.|She studies for the future.
lakas-loob|courage|pangngalan|Lakas-loob siyang nagsalita.|She spoke with courage.
layunin|purpose; objective|pangngalan|Ano ang layunin ng proyekto?|What is the purpose of the project?
liwayway|dawn|pangngalan|Gumising kami sa liwayway.|We woke at dawn.
lumanay|gentleness|pangngalan|Nagsalita siya nang may lumanay.|She spoke with gentleness.
maligaya|happy|pang-uri|Maligaya ang buong pamilya.|The whole family is happy.
marikit|beautiful; lovely|pang-uri|Marikit ang bulaklak.|The flower is lovely.
masalimuot|complicated|pang-uri|Masalimuot ang kaso.|The case is complicated.
matiwasay|peaceful; orderly|pang-uri|Matiwasay ang pagtitipon.|The gathering was peaceful.
mutya|pearl; beloved one; muse|pangngalan|Siya ang mutya ng baryo.|She is the muse of the village.
pagbabago|change|pangngalan|Dahan-dahan ang pagbabago.|Change is slow.
pagdiriwang|celebration|pangngalan|Masaya ang pagdiriwang ng pista.|The fiesta celebration was happy.
pagkakaisa|unity|pangngalan|May lakas sa pagkakaisa.|There is strength in unity.
pagpupunyagi|persistence; striving|pangngalan|Bunga ito ng pagpupunyagi.|This is the fruit of persistence.
paham|scholar; wise person|pangngalan|Tinanong nila ang isang paham.|They asked a scholar.
palaisipan|puzzle; riddle|pangngalan|Mahirap ang palaisipan.|The puzzle is hard.
pananaw|point of view|pangngalan|Iba ang pananaw niya.|His point of view is different.
pangamba|fear; apprehension|pangngalan|Napawi ang kaniyang pangamba.|Her fear was eased.
panukala|proposal; bill|pangngalan|Inaprubahan ang panukala.|The proposal was approved.
patakaran|policy|pangngalan|May bagong patakaran sa opisina.|There is a new policy in the office.
sagisag|symbol; emblem|pangngalan|Sagisag ng kapayapaan ang kalapati.|The dove is a symbol of peace.
salinlahi|generation|pangngalan|Ipapasa ito sa susunod na salinlahi.|It will be passed to the next generation.
sikap|diligence; effort|pangngalan|Sa sikap siya umasenso.|He got ahead through effort.
sinag|ray; beam|pangngalan|Pumasok ang sinag ng araw.|A ray of sun came in.
tadhana|destiny; fate|pangngalan|Naniniwala ka ba sa tadhana?|Do you believe in destiny?
tagumpay|success; victory|pangngalan|Ipinagdiwang nila ang tagumpay.|They celebrated the victory.
talino|intelligence|pangngalan|Ginamit niya ang talino para tumulong.|She used her intelligence to help.
tugma|rhyme; match|pangngalan|May tugma ang dulo ng tula.|The ends of the poem rhyme.
tunggalian|conflict; struggle|pangngalan|May tunggalian sa kuwento.|There is a conflict in the story.
ugnayan|relationship; connection|pangngalan|Maganda ang ugnayan ng magkapitbahay.|The neighbors have a good relationship.
"""

# salita|kasingkahulugan|kasalungat
SYN_TL = """
maganda|marikit, kaakit-akit|pangit
mabilis|matulin, maliksi|mabagal
masaya|maligaya, natutuwa|malungkot
matalino|marunong, matalas ang isip|mangmang
mayaman|masalapi, nakaririwasa|mahirap
matapang|magiting, walang takot|duwag
malaki|malawak, dambuhala|maliit
malinis|dalisay, walang dungis|marumi
mabait|mabuti, butihin|masama
tahimik|payapa, walang imik|maingay
mahirap|dukha, salat|mayaman
matibay|matatag, malakas|marupok
luma|dati, antigo|bago
mataas|matayog, matangkad|mababa
masarap|malinamnam, malasa|matabang
"""

# panlapi|ibig sabihin EN|TL|halimbawa
AFFIXES = """
un-|not, or the reverse of|hindi; kabaligtaran|unhappy, untie, unsafe
re-|again or back|muli; pabalik|rewrite, return, rebuild
pre-|before|bago|preview, preschool, prepay
post-|after|pagkatapos|postwar, postpone, postscript
mis-|wrongly|mali|misspell, misunderstand, misuse
sub-|under or below|ilalim|submarine, subway, subtitle
inter-|between or among|sa pagitan|international, internet, interview
trans-|across or through|patawid|transport, translate, transparent
anti-|against|laban sa|antibiotic, antivirus, antisocial
auto-|self|sarili|autobiography, automatic, autograph
bio-|life|buhay|biology, biography, biodiversity
geo-|earth|lupa o mundo|geography, geology, geothermal
tele-|far or distant|malayo|telephone, television, telescope
micro-|very small|napakaliit|microscope, microchip, microwave
multi-|many|marami|multicolored, multimedia, multiply
semi-|half or partly|kalahati|semicircle, semifinal, semiconductor
-ful|full of|puno ng|helpful, beautiful, careful
-less|without|walang (kulang o wala nito)|homeless, careless, endless
-able|can be done|puwedeng gawin|washable, readable, breakable
-ology|the study of|pag-aaral ng|biology, psychology, zoology
-ment|the act or result of|kilos o bunga|agreement, movement, payment
-ness|the state or quality of|kalagayan o katangian|kindness, darkness, happiness
"""

# daglat|buong pangalan|paliwanag EN|TL
ABBR = """
ASAP|as soon as possible|used to ask for something quickly|gamit kapag kailangan agad
RSVP|répondez s'il vous plaît|French for please reply; it asks guests to say whether they will come|Pranses para sa "pakisagot"; hinihinging sabihin ng bisita kung darating
FYI|for your information|used when sharing something that needs no reply|gamit kapag may ipinaaalam na hindi kailangang sagutin
ETA|estimated time of arrival|when someone or something is expected to arrive|inaasahang oras ng dating
CC|carbon copy|in email, people who get a copy and can be seen by everyone|sa email, mga binigyan ng kopya at nakikita ng lahat
BCC|blind carbon copy|in email, people who get a copy that other receivers cannot see|sa email, binigyan ng kopya na hindi nakikita ng iba
i.e.|id est|Latin for that is; it explains or restates|Latin para sa "ibig sabihin"; nagpapaliwanag o inuulit sa ibang salita
e.g.|exempli gratia|Latin for for example; it gives samples|Latin para sa "halimbawa"
etc.|et cetera|Latin for and the rest|Latin para sa "at iba pa"
CV|curriculum vitae|a detailed record of a person's education and work|detalyadong tala ng pinag-aralan at trabaho
DIY|do it yourself|making or fixing something without paying a professional|paggawa o pag-aayos nang mag-isa
FAQ|frequently asked questions|a list of common questions with answers|listahan ng madalas itanong at sagot
AM and PM|ante meridiem and post meridiem|Latin for before noon and after noon|Latin para sa bago at pagkatapos ng tanghali
PS|postscript|a note added after the signature of a letter|dagdag na sulat pagkatapos ng pirma
TBA|to be announced|the detail will be given later|iaanunsyo pa ang detalye
NGO|non-governmental organization|a group, usually nonprofit, that is not run by the government|samahang hindi hawak ng gobyerno, karaniwang nonprofit
CEO|chief executive officer|the top manager of a company|pinakamataas na tagapamahala ng kompanya
HR|human resources|the department that handles hiring, pay and employee concerns|departamentong humahawak sa hiring, sahod at empleyado
KPI|key performance indicator|a number that shows how well a goal is being met|bilang na nagpapakita kung natutugunan ang layunin
SOP|standard operating procedure|written steps for doing a task the same way each time|nakasulat na hakbang para pare-pareho ang paggawa
"""

# slug|EN|TL|sagot EN|sagot TL|halimbawa (wika at gramatika)
LANG = """
@ la1b define wikipedia
a simile|simile|A simile compares two things using like or as, for example: her smile is as bright as the sun.|Ang simile ay paghahambing ng dalawang bagay gamit ang like o as, gaya ng parang o tulad ng sa Filipino.|like or as;comparison;pagtutulad
a metaphor|metaphor|A metaphor says one thing is another to show a likeness, without like or as, for example: time is money.|Ang metaphor ay tuwirang paghahambing na walang like o as, gaya ng "time is money." Pagwawangis ito sa Filipino.|comparison;pagwawangis;time is money
personification|=|Personification gives human actions or feelings to things that are not human, such as the wind whispered.|Ang personification ay pagbibigay ng kilos o damdamin ng tao sa hindi tao, gaya ng "bumulong ang hangin." Pagsasatao ito sa Filipino.|pagsasatao;figure of speech
hyperbole|=|Hyperbole is exaggeration for effect, not meant to be taken as fact, like I have told you a million times.|Ang hyperbole ay sadyang pagpapalabis para sa diin, gaya ng "bumaha ng luha." Pagmamalabis ito sa Filipino.|exaggeration;pagmamalabis
onomatopoeia|=|Onomatopoeia is a word that imitates a sound, like buzz, splash, or the Filipino tiktak and aw-aw.|Ang onomatopoeia ay salitang ginagaya ang tunog, gaya ng tiktak, aw-aw at buzz. Paghihimig ito sa Filipino.|sound words;paghihimig;buzz
alliteration|=|Alliteration repeats the same first sound in nearby words, like Peter picked peppers.|Ang alliteration ay pag-uulit ng unang tunog sa magkakatabing salita, gaya ng "bata, bakit bumaba." Pag-uulit ito sa Filipino.|repeated sounds;tongue twister
an oxymoron|oxymoron|An oxymoron puts opposite words together, like bittersweet, deafening silence or open secret.|Ang oxymoron ay pagtatabi ng magkasalungat na salita, gaya ng "nakabibinging katahimikan" at "bittersweet."|opposite words;deafening silence;pagtatambis
irony|=|Irony is when what happens or is said is the opposite of what is expected, like a fire station burning down.|Ang irony ay kapag kabaligtaran ng inaasahan ang nangyari o sinabi, gaya ng nasusunog na istasyon ng bombero.|opposite;sarcasm;balintuna
~homophones|homophone|Homophones sound alike but differ in meaning and often spelling: see and sea, two and too, right and write.|Ang homophone ay magkatunog pero iba ang kahulugan at madalas ang baybay: see at sea, two at too, right at write.|same sound;see sea;magkatunog
a palindrome|palindrome|A palindrome reads the same forward and backward, like level, radar. Numbers like 1221 count too.|Ang palindrome ay pareho ang basa pasulong at pabalik, gaya ng level, radar at numerong 1221.|level;radar;spelled backward
an acronym|acronym|An acronym is a word made from first letters and read as a word, like NASA or PAGASA. If each letter is said, like BSP, it is called an initialism.|Ang acronym ay salitang buo sa mga unang letra at binabasang salita, gaya ng NASA o PAGASA. Initialism kapag binibigkas ang bawat letra, gaya ng BSP.|initialism;abbreviation;daglat
a preposition|preposition o pang-ukol sa English|A preposition shows how a noun relates to other words, often place, time or direction: under the table, after lunch, to school.|Ipinapakita ng preposition ang kaugnayan ng noun sa ibang salita, madalas lugar, oras o direksiyon: under the table, after lunch, to school.|under;after;to;in on at
an adverb|adverb|An adverb tells how, when, where or how much. It describes a verb, adjective or another adverb: she sings beautifully, very tall, he left early.|Sinasabi ng adverb kung paano, kailan, saan o gaano. Inilalarawan nito ang verb, adjective o ibang adverb: sings beautifully, very tall, left early.|quickly;very;pang-abay
an interjection|interjection|An interjection is a short word that shows sudden feeling: wow, ouch, hey. Aray and naku are Filipino ones.|Ang interjection ay maikling salitang nagpapakita ng biglang damdamin: wow, ouch, aray, naku. Padamdam ang tawag sa Filipino.|wow;aray;naku;padamdam
direct and indirect objects|direct at indirect object|The direct object receives the action; the indirect object receives the direct object. In Ana gave Ben a book, book is direct and Ben is indirect.|Direct object ang tumatanggap ng kilos; indirect ang pinagbigyan nito. Sa "Ana gave Ben a book," direct ang book at indirect si Ben.|object of verb;grammar;layon
transitive and intransitive verbs|transitive at intransitive verb|A transitive verb needs an object: she bought bread. An intransitive verb does not: the baby slept. Some verbs can be both.|Kailangan ng object ng transitive verb: she bought bread. Hindi kailangan ng intransitive: the baby slept. May verb na puwedeng pareho.|object;palipat;katawanin
a topic sentence|topic sentence|A topic sentence states the main idea of a paragraph, usually at the start. The other sentences support it with facts, reasons or examples.|Inilalahad ng topic sentence ang pangunahing ideya ng talata, karaniwang nasa simula. Sinusuportahan ito ng ibang pangungusap.|main idea;paragraph;paksang pangungusap
prose and poetry|tuluyan at tula|Prose is ordinary writing in sentences and paragraphs, like stories and essays. Poetry uses lines and stanzas, with attention to rhythm, sound and images.|Ang tuluyan ay karaniwang sulat sa pangungusap at talata, gaya ng kuwento at sanaysay. Ang tula ay may taludtod at saknong, at pinahahalagahan ang ritmo, tunog at larawan.|prose;poetry;taludtod;saknong
fiction and nonfiction|fiction at nonfiction|Fiction comes from imagination, like novels and short stories. Nonfiction is about real people and facts, like biographies, news and textbooks.|Ang fiction ay likha ng imahinasyon, gaya ng nobela at maikling kuwento. Ang nonfiction ay tungkol sa totoong tao at datos, gaya ng talambuhay, balita at textbook.|novel;biography;kathang-isip
point of view in stories|point of view sa kuwento|First person uses I or we, second person uses you, and third person uses he, she or they. A third-person narrator may know everyone's thoughts (omniscient) or only one person's (limited).|Ang first person ay I o we, second person ay you, at third person ay he, she o they. Puwedeng alam ng third person ang isip ng lahat (omniscient) o ng isa lang (limited).|first person;third person;narrator;pananaw

~common phrasal verbs|karaniwang phrasal verb|A phrasal verb is a verb plus a small word, with its own meaning. Common ones: give up (stop trying), look up (search for), put off (delay), call off (cancel), run out of (have none left), break down (stop working), find out (discover).|Ang phrasal verb ay verb na may kasamang maikling salita at sariling kahulugan. Karaniwan: give up (sumuko), look up (maghanap ng impormasyon), put off (ipagpaliban), call off (kanselahin), run out of (maubusan), break down (masira), find out (malaman).|phrasal verbs;verb plus preposition

@ la2b define kwf
kung and kapag|kung at kapag|Kung is for something uncertain: kung uulan, if it rains. Kapag is for something sure or repeated: kapag umuulan, whenever it rains.|Gamitin ang kung kapag hindi tiyak: kung uulan. Gamitin ang kapag sa tiyak o paulit-ulit: kapag umuulan, bumabaha.|if;when;kung vs kapag
daan and raan|daan at raan|After a vowel sound, d often becomes r: apat na raan, but tatlong daan. The same change turns dami into marami.|Karaniwang nagiging r ang d kapag patinig ang sinusundan: apat na raan, pero tatlong daan. Ganito rin ang marami mula sa dami.|d to r;hundred;pagpapalit ng d at r
kina and sina|kina at sina|Sina marks two or more named people as doers: sina Ana at Ben. Kina points toward or to them: pupunta ako kina Ana. For one person use si and kay.|Ang sina ay para sa dalawa o higit pang pangalan: sina Ana at Ben. Ang kina ay patungo sa kanila: pupunta ako kina Ana. Si at kay kapag isa lang.|si;kay;pantukoy;plural names
pantukoy|=|Pantukoy are Filipino markers placed before nouns: ang and ang mga for common nouns, si, sina, ni, nina, kay and kina for people's names.|Ang pantukoy ay salitang inilalagay bago ang pangngalan: ang at ang mga sa pambalana; si, sina, ni, nina, kay at kina sa pangalan ng tao.|ang;si;sina;markers;articles in Filipino
pang-uring pamilang|=|Pang-uring pamilang are number words that describe nouns: isa, dalawa (count), una, ikalawa (order), kalahati (part), tigdalawa (two each).|Ang pang-uring pamilang ay nagsasaad ng bilang: isa, dalawa (patakaran), una, ikalawa (panunuran), kalahati (pamahagi), tigdalawa (pamahagi sa bawat isa).|number adjectives;una;kalahati;tigdalawa
salitang-ugat|=|A salitang-ugat is a root word with no affix, like ganda, sulat or takbo. Adding affixes makes new words: maganda, sumulat, takbuhan.|Ang salitang-ugat ay payak na salitang walang panlapi, gaya ng ganda, sulat o takbo. Dinaragdagan ito ng panlapi: maganda, sumulat, takbuhan.|root word;ugat ng salita;panlapi
tambalang salita|=|A tambalang salita joins two words, sometimes keeping both meanings, like bahay-kubo, and sometimes making a new one, like hampaslupa.|Ang tambalang salita ay pinagsamang dalawang salita. Minsan nananatili ang kahulugan, gaya ng bahay-kubo, at minsan nagbabago, gaya ng hampaslupa.|compound words;bahay-kubo;hampaslupa
awiting-bayan|=|Awiting-bayan are Filipino folk songs passed down by singing, such as Bahay Kubo, Leron Leron Sinta and Dandansoy. Many tell of work, love or daily life.|Ang awiting-bayan ay mga katutubong awit na ipinasa sa bibig, gaya ng Bahay Kubo, Leron Leron Sinta at Dandansoy. Tungkol ito sa gawain, pag-ibig o araw-araw na buhay.|folk songs;Bahay Kubo;Leron Leron Sinta
alamat, mito and pabula|alamat, mito at pabula|An alamat tells where something came from; a mito tells of gods and creation; a pabula has animals that act like people and gives a lesson.|Ang alamat ay tungkol sa pinagmulan ng bagay; ang mito ay tungkol sa diyos at paglikha; ang pabula ay may mga hayop na parang tao at nagbibigay ng aral.|legend;myth;fable;kuwentong-bayan
tanaga|=|A tanaga is a short Filipino poem of four lines with seven syllables each, traditionally with one rhyme. It dates from before Spanish rule.|Ang tanaga ay maikling tulang Pilipino na may apat na taludtod at tigpipitong pantig, karaniwang iisa ang tugma. Mula pa ito bago dumating ang mga Espanyol.|short poem;seven syllables;katutubong tula
balagtasan|=|Balagtasan is a debate in verse on a chosen issue, first held on April 6, 1924, in Manila and named after the poet Francisco Balagtas. José Corazón de Jesús was its first king.|Ang balagtasan ay pagtatalo sa anyong patula, unang ginanap noong Abril 6, 1924 sa Maynila at ipinangalan kay Francisco Balagtas. Si José Corazón de Jesús ang unang hari nito.|debate in verse;Huseng Batute;1924
sanaysay|=|A sanaysay is an essay: a prose work giving the writer's view on a topic. A formal one is researched and serious; an informal one is personal and light.|Ang sanaysay ay akdang tuluyan na naglalahad ng pananaw ng sumulat. Pormal kapag seryoso at sinaliksik; di-pormal kapag personal at magaan.|essay;pormal;di-pormal
"""
