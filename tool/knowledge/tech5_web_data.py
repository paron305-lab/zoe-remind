"""H6+2 — Tech & IT: web, email, apps, cloud (te5). Binabasa ng gen_tech.py.

TAGS: tag|gawain EN (-s)|gawain TL|halimbawa    CSS: property|gawain EN (-s)|gawain TL|halimbawa
INVENTIONS: anyo ng tech1 — dito, kung sino at kailan nagsimula ang app o serbisyo.
"""

TERMS = """
@ te5 define mdn
a web browser|web browser|A browser is an app that opens web pages, like Chrome, Safari, Edge and Firefox. It asks a server for the page and draws the HTML, CSS and JavaScript.|Ang browser ay app na nagbubukas ng web page, gaya ng Chrome, Safari, Edge at Firefox. Hinihingi nito ang pahina sa server at ginuguhit ang HTML, CSS at JavaScript.|Chrome;Safari;Firefox
~a browser and a search engine|browser at search engine|A browser opens websites. A search engine, like Google or Bing, is a website that finds pages for you. You use the browser to reach the search engine.|Nagbubukas ng website ang browser. Website na naghahanap ng pahina ang search engine gaya ng Google o Bing. Browser ang gamit para marating ang search engine.
a search engine|search engine|A search engine crawls the web, keeps an index of pages and ranks them for your words. Ads may appear first and are marked Sponsored.|Iniikot ng search engine ang web, gumagawa ng index ng pahina at niraranggo ayon sa salita mo. Puwedeng ads ang nasa unahan na may tatak na Sponsored.|Google;Bing
q How does a search engine work? || Paano gumagana ang search engine?
~a website and a web page|website at web page|A web page is one document with its own address. A website is a group of related pages under one domain.|Isang dokumentong may sariling address ang web page. Grupo ng magkakaugnay na pahina sa iisang domain ang website.
a website|website|A website is a set of pages under one domain, stored on a server and opened with a browser.|Ang website ay mga pahina sa iisang domain, nasa server at binubuksan sa browser.|homepage
~a website and a web app|website at web app|A website mainly shows information. A web app lets you do work in the browser, such as Google Docs or online banking.|Pangunahing nagpapakita ng impormasyon ang website. Gumagawa ka sa loob ng web app, gaya ng Google Docs o online banking.
web hosting|=|Web hosting is renting space on a server so a site is online all day. Shared hosting is cheapest; a VPS or cloud server gives more control.|Ang web hosting ay pag-upa ng espasyo sa server para laging online ang site. Pinakamura ang shared; mas may kontrol ang VPS o cloud server.|hosting
~a domain and web hosting|domain at hosting|The domain is the address, like example.com. Hosting is the place where the site's files live. A website needs both.|Address ang domain, gaya ng example.com. Lugar ng mga file ang hosting. Pareho itong kailangan ng website.
HTML|=|HTML, HyperText Markup Language, gives a web page its structure using tags for headings, paragraphs, links and images.|Ang HTML o HyperText Markup Language ang nagbibigay ng istruktura sa web page gamit ang tag para sa heading, talata, link at larawan.|markup;web page structure
CSS|=|CSS, Cascading Style Sheets, controls how a web page looks: colors, fonts, spacing and layout.|Kinokontrol ng CSS o Cascading Style Sheets ang itsura ng web page: kulay, font, espasyo at ayos.|web design
JavaScript|=|JavaScript is the programming language of the web. It makes pages react to clicks and update without reloading. It is not related to Java.|JavaScript ang programming language ng web. Pinakikilos nito ang pahina sa click at ina-update nang walang reload. Wala itong kaugnayan sa Java.|JS
~HTML, CSS and JavaScript|HTML, CSS at JavaScript|HTML is the structure, CSS the look and JavaScript the behavior. Think of a house: frame, paint and electricity.|Istruktura ang HTML, itsura ang CSS at kilos ang JavaScript. Parang bahay: balangkas, pintura at kuryente.|front end
~front end and back end|front end at back end|The front end is what users see and touch. The back end is the server, database and rules behind it. A full-stack developer works on both.|Front end ang nakikita at ginagalaw ng user. Back end ang server, database at tuntunin sa likod. Pareho ang gawa ng full-stack developer.|full stack
responsive web design|=|Responsive design lets one page adjust to phones, tablets and desktops, using flexible layouts and media queries.|Sa responsive design, umaangkop ang iisang pahina sa phone, tablet at desktop gamit ang flexible na layout at media query.|mobile-friendly
~static and dynamic websites|static at dynamic website|A static site sends the same files to everyone, so it is quick and cheap. A dynamic site builds pages for each user, like social media.|Parehong file sa lahat ang static site kaya mabilis at mura. Binubuo ng dynamic site ang pahina bawat user, gaya ng social media.
a content management system|content management system|A content management system, or CMS, lets people publish pages without coding. WordPress is the most used.|Sa content management system o CMS, nakapaglalathala nang walang coding. WordPress ang pinakaginagamit.|CMS;WordPress
search engine optimization|=|SEO is improving a site so search engines understand and rank it: useful content, clear titles, speed, mobile support and links from other sites.|Ang SEO ay pagpapaganda ng site para maunawaan at itaas ng search engine: kapaki-pakinabang na laman, malinaw na title, bilis, mobile at link mula sa iba.|SEO
a REST API|REST API|A REST API lets programs work with data through web addresses and HTTP methods: GET reads, POST creates, PUT or PATCH changes and DELETE removes.|Sa REST API, ginagamit ng programa ang web address at HTTP method: GET pangbasa, POST panggawa, PUT o PATCH pagbabago at DELETE pang-alis.|GET POST PUT DELETE
~GET and POST requests|GET at POST request|GET asks for data and puts details in the address. POST sends data in the body, such as a form or upload. Never put passwords in a GET address.|Humihingi ng datos ang GET at nasa address ang detalye. Nasa body ang datos ng POST, gaya ng form o upload. Huwag ilagay ang password sa address ng GET.
cloud computing|=|Cloud computing is using servers, storage and software over the internet and paying for what you use, instead of buying your own machines.|Ang cloud computing ay paggamit ng server, storage at software sa internet at pagbabayad ayon sa gamit, sa halip na bumili ng sariling makina.|AWS;Azure;Google Cloud
~IaaS, PaaS and SaaS|IaaS, PaaS at SaaS|IaaS rents raw servers, PaaS gives a ready place to run your code, and SaaS is finished software such as Gmail. You manage less as you move from the first to the last.|Server ang inuupahan sa IaaS, handang lugar para sa code ang PaaS, at tapos nang software ang SaaS gaya ng Gmail. Pakaunti ang inaalagaan mo mula una hanggang huli.|cloud service models
~public, private and hybrid clouds|public, private at hybrid cloud|A public cloud is shared by many customers, a private cloud serves one organization, and a hybrid mixes both.|Pinagsasaluhan ng maraming kliyente ang public cloud, para sa isang organisasyon ang private, at pinagsama ang hybrid.|cloud deployment models
serverless computing|=|In serverless computing you upload small functions and the provider runs them only when needed. Servers still exist, but you do not manage them.|Sa serverless, nag-a-upload ka ng maliliit na function at pinatatakbo lang ng provider kapag kailangan. May server pa rin pero hindi ikaw ang nag-aalaga.|cloud functions
a software container|container sa software|A container packs an app with everything it needs so it runs the same anywhere. It shares the host's kernel, so it is lighter than a virtual machine. Docker is the best known.|Pinagsasama ng container ang app at lahat ng kailangan nito para pareho ang takbo saanman. Kahati ito sa kernel ng host kaya mas magaan sa virtual machine. Docker ang pinakakilala.|Docker
~native and web apps|native at web app|A native app is made for one system and installed from a store, so it is fast and can use the device fully. A web app runs in the browser and needs no install.|Para sa isang system ang native app at galing sa store kaya mabilis at buo ang gamit sa device. Sa browser ang web app at walang install.|hybrid app
a progressive web app|progressive web app|A progressive web app is a website you can add to the home screen and use partly offline, much like an app.|Ang progressive web app ay website na naidadagdag sa home screen at bahagyang gumagana offline, halos parang app.|PWA
email|email|Email sends messages between addresses like ana@example.com. SMTP sends them, and IMAP or POP3 brings them to your app.|Nagpapadala ang email ng mensahe sa mga address gaya ng ana@example.com. SMTP ang nagpapadala, IMAP o POP3 ang kumukuha papunta sa app.|electronic mail
~To, CC and BCC in email|To, CC at BCC sa email|To is for people who must act, CC for people who should know, and BCC hides addresses from other readers. Use BCC for a group that does not know each other.|To ang dapat kumilos, CC ang dapat makaalam, at itinatago ng BCC ang address sa iba. BCC ang gamitin sa grupong hindi magkakakilala.|carbon copy
~Reply and Reply All|Reply at Reply All|Reply answers only the sender. Reply All answers everyone on the message. Use the second only when all of them need your answer.|Nagpadala lang ang sasagutin ng Reply. Lahat ng nasa mensahe ang Reply All. Gamitin ang ikalawa kung kailangan ng lahat ang sagot.
social media|=|Social media are apps where users make and share posts and connect with others. Most earn from ads, so their feeds favor what keeps you watching.|Ang social media ay mga app kung saan gumagawa at nagbabahagi ng post ang user. Ads ang kita ng karamihan kaya inuuna ng feed ang nagpapatagal sa iyo.
a social media algorithm|social media algorithm|A feed algorithm orders posts by what you are likely to watch, like or comment on. Following, hiding and searching teach it what to show.|Inaayos ng feed algorithm ang post ayon sa malamang mong panoorin, i-like o komentuhan. Natututo ito sa follow, hide at search mo.|feed;for you page
"""

TAGS = """
html|holds the whole page|naglalaman ng buong pahina|<html lang="tl">…</html>
head|holds page details that are not shown, like the title and styles|may detalyeng hindi nakikita, gaya ng title at style|<head><title>Zoe</title></head>
body|holds everything shown on the page|naglalaman ng lahat ng nakikita sa pahina|<body>Hello</body>
title|sets the name shown on the browser tab|nagtatakda ng pangalan sa tab ng browser|<title>My Site</title>
meta|gives details such as character set and description|nagbibigay ng detalye gaya ng character set at paglalarawan|<meta charset="utf-8">
link|connects a stylesheet or icon to the page|nagkokonekta ng stylesheet o icon sa pahina|<link rel="stylesheet" href="style.css">
script|runs or loads JavaScript|nagpapatakbo o naglo-load ng JavaScript|<script src="app.js"></script>
style|holds CSS inside the page|naglalaman ng CSS sa loob ng pahina|<style>p { color: red; }</style>
h1|marks the main heading; h2 to h6 are smaller ones|pangunahing heading; mas maliit ang h2 hanggang h6|<h1>Welcome</h1>
p|makes a paragraph|gumagawa ng talata|<p>Hello</p>
a|makes a link|gumagawa ng link|<a href="https://example.com">Visit</a>
img|shows an image; alt describes it for screen readers|nagpapakita ng larawan; paglalarawan ang alt para sa screen reader|<img src="cat.jpg" alt="A cat">
br|breaks to a new line|naglilipat sa bagong linya|Line one<br>Line two
hr|draws a line between topics|gumuguhit ng linya sa pagitan ng paksa|<hr>
strong|marks important text, shown in bold|nagmamarka ng mahalagang teksto, naka-bold|<strong>Warning</strong>
em|marks emphasis, shown in italics|nagmamarka ng diin, naka-italic|<em>really</em>
ul|makes a bulleted list|gumagawa ng listahang may bullet|<ul><li>Rice</li></ul>
ol|makes a numbered list|gumagawa ng listahang may numero|<ol><li>First</li></ol>
li|makes one item in a list|isang item sa listahan|<li>Rice</li>
div|groups content into a block with no meaning of its own|naggugrupo ng laman bilang bloke na walang sariling kahulugan|<div class="card">…</div>
span|groups a small piece of text inside a line|naggugrupo ng maikling teksto sa loob ng linya|<span class="red">Sale</span>
header|holds introductory content or a page's top part|naglalaman ng pambungad o itaas ng pahina|<header><h1>Blog</h1></header>
footer|holds the bottom part, like contact and copyright|naglalaman ng ibaba, gaya ng contact at copyright|<footer>© 2026</footer>
nav|holds the main navigation links|naglalaman ng pangunahing link sa navigation|<nav><a href="/">Home</a></nav>
main|holds the main content of the page|naglalaman ng pangunahing laman ng pahina|<main>…</main>
section|groups content under one theme|naggugrupo ng laman sa iisang tema|<section><h2>News</h2></section>
article|holds content that can stand alone, like a post|naglalaman ng kayang tumayong mag-isa, gaya ng post|<article>…</article>
aside|holds side content, like related links|naglalaman ng nasa gilid, gaya ng kaugnay na link|<aside>Related</aside>
table|makes a table|gumagawa ng table|<table><tr><td>1</td></tr></table>
tr|makes a table row|gumagawa ng row sa table|<tr><td>1</td></tr>
td|makes a table cell|gumagawa ng cell sa table|<td>1</td>
th|makes a header cell in a table|gumagawa ng header cell sa table|<th>Name</th>
form|collects user input and sends it|nangongolekta ng input at ipinapadala|<form action="/send" method="post">…</form>
input|makes a field, such as text, email or checkbox|gumagawa ng field gaya ng text, email o checkbox|<input type="email">
textarea|makes a box for long text|gumagawa ng kahon para sa mahabang teksto|<textarea rows="4"></textarea>
button|makes a clickable button|gumagawa ng button na napipindot|<button type="submit">Send</button>
select|makes a dropdown list|gumagawa ng dropdown na listahan|<select><option>Manila</option></select>
label|names a form field, which helps accessibility|nagpapangalan ng form field, tulong sa accessibility|<label for="age">Age</label>
video|plays a video|nagpe-play ng video|<video src="clip.mp4" controls></video>
audio|plays sound|nagpe-play ng tunog|<audio src="song.mp3" controls></audio>
iframe|shows another page inside this one|nagpapakita ng ibang pahina sa loob nito|<iframe src="map.html" title="Map"></iframe>
canvas|gives an area for drawing with JavaScript|nagbibigay ng lugar na ginuguhitan ng JavaScript|<canvas width="300" height="150"></canvas>
code|shows computer code in a fixed-width font|nagpapakita ng code sa pantay na font|<code>print(1)</code>
pre|keeps spaces and line breaks as typed|pinananatili ang espasyo at bagong linya|<pre>a   b</pre>
"""

CSS = """
color|sets the text color|nagtatakda ng kulay ng teksto|p { color: navy; }
background-color|sets the color behind an element|nagtatakda ng kulay sa likod ng element|div { background-color: #fff; }
font-size|sets how large text is|nagtatakda ng laki ng teksto|p { font-size: 16px; }
font-family|chooses the font, with backups|pumipili ng font, may pamalit|body { font-family: Arial, sans-serif; }
font-weight|sets how thick text is|nagtatakda ng kapal ng teksto|b { font-weight: 700; }
text-align|lines text up left, center or right|naghahanay ng teksto sa kaliwa, gitna o kanan|h1 { text-align: center; }
text-decoration|adds or removes lines such as underlines|naglalagay o nag-aalis ng linya gaya ng salungguhit|a { text-decoration: none; }
line-height|sets the space between lines of text|nagtatakda ng pagitan ng mga linya|p { line-height: 1.5; }
margin|sets the space outside an element|nagtatakda ng espasyo sa labas ng element|div { margin: 16px; }
padding|sets the space inside an element, around its content|nagtatakda ng espasyo sa loob, sa paligid ng laman|div { padding: 16px; }
border|draws a line around an element|gumuguhit ng linya sa paligid ng element|div { border: 1px solid gray; }
border-radius|rounds the corners|binibilog ang mga kanto|div { border-radius: 12px; }
width|sets how wide an element is|nagtatakda ng lapad ng element|img { width: 100%; }
height|sets how tall an element is|nagtatakda ng taas ng element|div { height: 200px; }
display|sets how an element is laid out, such as block, inline, flex, grid or none|nagtatakda ng ayos ng element, gaya ng block, inline, flex, grid o none|div { display: flex; }
position|sets how an element is placed: static, relative, absolute, fixed or sticky|nagtatakda ng puwesto: static, relative, absolute, fixed o sticky|nav { position: sticky; top: 0; }
z-index|sets which positioned element is in front|nagtatakda kung aling element ang nasa harap|div { z-index: 10; }
opacity|sets how see-through an element is, from 0 to 1|nagtatakda kung gaano ka-transparent, 0 hanggang 1|img { opacity: 0.5; }
overflow|decides what happens when content does not fit|nagpapasya kung ano ang mangyayari kapag hindi kasya ang laman|div { overflow: auto; }
box-shadow|adds a shadow around a box|naglalagay ng anino sa kahon|div { box-shadow: 0 2px 8px #0003; }
justify-content|spaces flex or grid items along the main direction|nag-aayos ng pagitan ng flex o grid item sa pangunahing direksiyon|div { justify-content: center; }
align-items|lines up flex or grid items across the other direction|naghahanay ng flex o grid item sa kabilang direksiyon|div { align-items: center; }
flex-direction|sets whether flex items run in a row or a column|nagtatakda kung pahalang o pababa ang flex item|div { flex-direction: column; }
flex-wrap|lets flex items move to a new line|pinalilipat ang flex item sa bagong linya|div { flex-wrap: wrap; }
gap|sets the space between flex or grid items|nagtatakda ng pagitan ng flex o grid item|div { gap: 12px; }
grid-template-columns|sets the columns of a grid|nagtatakda ng column ng grid|div { grid-template-columns: 1fr 1fr; }
transition|makes a change happen smoothly over time|ginagawang makinis ang pagbabago|a { transition: color 0.2s; }
transform|moves, turns or resizes an element|naglilipat, nagpapaikot o nagpapalit ng laki ng element|img { transform: rotate(10deg); }
animation|plays keyframes on an element|nagpapatakbo ng keyframes sa element|div { animation: fade 1s; }
cursor|changes the mouse pointer|nagpapalit ng pointer ng mouse|button { cursor: pointer; }
max-width|limits how wide an element can grow|naglilimita ng lapad ng element|main { max-width: 960px; }
object-fit|sets how an image fills its box|nagtatakda kung paano pinupuno ng larawan ang kahon|img { object-fit: cover; }
"""

ACRONYMS = """
HTML|HyperText Markup Language|the language that gives web pages structure|wikang nagbibigay ng istruktura sa web page
CSS|Cascading Style Sheets|the language that styles web pages|wikang nag-aayos ng itsura ng web page
JS|JavaScript|the programming language of web pages|programming language ng web page
DOM|Document Object Model|the page as a tree that JavaScript can change|ang pahina bilang puno na nababago ng JavaScript
AJAX|Asynchronous JavaScript and XML|updating part of a page without a full reload|pag-update ng bahagi ng pahina nang walang buong reload
CMS|Content Management System|software for publishing a site without coding|software sa paglalathala ng site nang walang coding
SEO|Search Engine Optimization|making pages easier to find in search|pagpapadali na mahanap ang pahina sa search
SEM|Search Engine Marketing|paying for ads in search results|pagbabayad ng ads sa resulta ng search
UI|User Interface|the screens and buttons people use|mga screen at button na ginagamit
UX|User Experience|how easy and pleasant a product feels to use|kung gaano kadali at kasarap gamitin ang produkto
CTA|Call to Action|a button or line that asks you to act, like Sign up|button o linyang nag-aanyayang kumilos, gaya ng Sign up
CTR|Click-Through Rate|the share of viewers who click|bahagi ng nakakita na nag-click
PWA|Progressive Web App|a website that installs and works much like an app|website na nai-install at halos parang app
SPA sa web|Single-Page Application|a web app that changes content without loading new pages|web app na nagpapalit ng laman nang walang bagong pahina
CORS|Cross-Origin Resource Sharing|browser rules on which other sites may read a server's data|tuntunin ng browser kung aling ibang site ang puwedeng magbasa ng datos ng server
REST|Representational State Transfer|a common style of web API built on HTTP|karaniwang estilo ng web API na nakabatay sa HTTP
CRUD|Create, Read, Update, Delete|the four basic things apps do with data|apat na batayang gawain ng app sa datos
SaaS|Software as a Service|software used online by subscription|software na ginagamit online sa subscription
PaaS|Platform as a Service|a ready cloud place to run your code|handang lugar sa cloud para sa code mo
IaaS|Infrastructure as a Service|servers and storage rented from the cloud|server at storage na inuupahan sa cloud
AWS|Amazon Web Services|Amazon's cloud platform, launched in 2006|cloud platform ng Amazon, inilunsad noong 2006
GCP|Google Cloud Platform|Google's cloud services|mga cloud service ng Google
VPS|Virtual Private Server|your own slice of a physical server|sariling hati mo sa pisikal na server
SLA|Service Level Agreement|a promise about uptime and support|pangako tungkol sa uptime at suporta
SPF record|Sender Policy Framework|a DNS record listing who may send email for a domain|DNS record ng puwedeng magpadala ng email para sa domain
DKIM|DomainKeys Identified Mail|a signature proving an email was not changed|pirma na nagpapatunay na hindi nabago ang email
DMARC|Domain-based Message Authentication, Reporting and Conformance|a rule on what to do with emails that fail SPF or DKIM|tuntunin sa email na bumagsak sa SPF o DKIM
LMS|Learning Management System|a school platform for lessons and grades, like Moodle or Canvas|platform ng paaralan para sa aralin at grado, gaya ng Moodle o Canvas
CRM|Customer Relationship Management|software for tracking customers and sales|software sa pagsubaybay ng kliyente at benta
ERP|Enterprise Resource Planning|one system for a company's finance, stock, HR and more|iisang sistema para sa finance, stock, HR at iba pa ng kumpanya
AFK|Away From Keyboard|not at the device at the moment|wala sa harap ng device
DM|Direct Message|a private message on social media|pribadong mensahe sa social media
"""

GLOSS = """
a homepage|the first or main page of a website|una o pangunahing pahina ng website
a landing page|a single page made for one goal, like signing up|iisang pahina para sa isang layunin, gaya ng pag-sign up
a hyperlink|text or a picture that opens another page when clicked|teksto o larawan na nagbubukas ng ibang pahina
a broken link|a link to a page that is gone or moved|link sa pahinang wala na o nailipat
a bookmark in a browser|a saved shortcut to a page|nakasave na shortcut sa pahina
a browser tab|one open page in a browser window|isang bukas na pahina sa browser
browser history|the list of pages you visited|listahan ng binisita mong pahina
browser cache|saved copies of page files so sites open faster|nakasave na kopya ng file ng pahina para bumilis
~cache and cookies|two kinds of saved data: cache speeds up pages, cookies remember you and your settings|dalawang uri ng nakasave: pinabibilis ng cache ang pahina, tinatandaan ka ng cookies
a third-party cookie|a cookie set by a site other than the one you are on, often for ads|cookie mula sa ibang site, madalas para sa ads
a session cookie|a cookie that disappears when you close the browser|cookie na nawawala pagsara ng browser
local storage in browsers|space where a site keeps data on your device without an expiry date|espasyo kung saan nagtatago ng datos ang site sa device nang walang expiry
a browser extension|a small add-on that gives a browser new features|maliit na add-on na nagdaragdag ng feature sa browser
the address bar|the box at the top of a browser for addresses and searches|kahon sa itaas ng browser para sa address at search
a favicon|the small icon on a browser tab|maliit na icon sa tab ng browser
a sitemap|a list of a site's pages for visitors or search engines|listahan ng pahina ng site para sa bisita o search engine
a robots.txt file|a file that tells search crawlers which pages to skip|file na nagsasabi sa crawler kung aling pahina ang laktawan
a web crawler|a program that follows links to collect pages for a search engine|programang sumusunod sa link para mangolekta ng pahina
a backlink|a link from another site to yours, which can help ranking|link mula sa ibang site papunta sa iyo, nakatutulong sa ranking
a keyword in search|a word or phrase people type to find something|salita o pariralang tina-type para makahanap
an online ad impression|one time an ad is shown|isang beses na ipinakita ang ad
a conversion in marketing|when a visitor does what you hoped, like buying|kapag ginawa ng bisita ang gusto mo, gaya ng pagbili
bounce rate|the share of visits that end without further action|bahagi ng pagbisita na umalis agad
web analytics|measuring how visitors use a site|pagsukat kung paano ginagamit ang site
an A/B test|showing two versions to see which works better|pagpapakita ng dalawang bersyon para makita kung alin ang mas epektibo
a wireframe|a plain sketch of a screen's layout|simpleng balangkas ng ayos ng screen
a mockup in design|a detailed picture of how a screen will look|detalyadong larawan ng magiging itsura ng screen
a prototype in design|a clickable model of an app for testing ideas|modelong napipindot para subukan ang ideya
~UI and UX|two parts of design: UI is the look of screens, UX is the whole experience of using them|dalawang bahagi ng disenyo: itsura ng screen ang UI, buong karanasan ang UX
Figma|a design tool that works in the browser and lets teams edit together|design tool sa browser na sabay na nae-edit ng grupo
a design system|shared colors, parts and rules that keep an app consistent|pinagsasaluhang kulay, parte at tuntunin para pare-pareho ang app
web accessibility|making sites usable by people with disabilities|paggawa ng site na magagamit ng may kapansanan
alt text|a written description of an image for screen readers and when the image fails|paglalarawan ng larawan para sa screen reader at kapag ayaw mag-load
a CSS selector|the part of a rule that picks which elements to style|bahagi ng tuntunin na pumipili ng element
a CSS class|a reusable name for styling many elements, written with a dot|pangalang nagagamit sa maraming element, may tuldok
~a CSS class and an ID|two kinds of names: a class can be used many times, an ID only once per page|dalawang uri ng pangalan: maraming beses ang class, isang beses lang sa pahina ang ID
the CSS box model|content, padding, border and margin around every element|laman, padding, border at margin ng bawat element
Flexbox|a CSS layout for lining items in one row or column|CSS layout para ihanay ang item sa isang row o column
CSS Grid|a CSS layout with rows and columns together|CSS layout na may row at column
a media query|a CSS rule that applies only at certain screen sizes|tuntunin ng CSS na para lang sa ilang laki ng screen
a hex color code|a color written with # and six digits, such as #FF0000 for red|kulay na may # at anim na digit, gaya ng #FF0000 para sa pula
~px, em and rem units|sizes in CSS: px is fixed, em follows the parent's text, rem follows the page's base text|laki sa CSS: takda ang px, sumusunod sa parent ang em, sa batayang teksto ng pahina ang rem
Bootstrap|a free set of ready CSS and components for quick layouts|libreng CSS at component para sa mabilis na layout
Tailwind CSS|a CSS framework that styles with small utility classes|CSS framework na maliliit na utility class ang gamit
React|a JavaScript library from Meta for building interfaces from components|JavaScript library ng Meta para bumuo ng interface mula sa component
Vue.js|a JavaScript framework by Evan You for building interfaces|JavaScript framework ni Evan You para sa interface
Angular|Google's TypeScript framework for large web apps|TypeScript framework ng Google para sa malalaking web app
Next.js|a React framework that can render pages on the server|React framework na kayang bumuo ng pahina sa server
Node.js|a program that runs JavaScript outside the browser, often on servers|programang nagpapatakbo ng JavaScript sa labas ng browser, madalas sa server
npm|the package manager and library store of Node.js|package manager at imbakan ng library ng Node.js
jQuery|an older JavaScript library that made page scripting easier|mas lumang JavaScript library na nagpadali ng script sa pahina
a web framework|a set of tools and rules for building web apps faster|mga gamit at tuntunin para mas mabilis gumawa ng web app
Django|a Python web framework with many features built in|Python web framework na maraming kasamang feature
Flask|a small Python web framework|maliit na Python web framework
Laravel|a popular PHP web framework|sikat na PHP web framework
WordPress|free software, started in 2003, that runs a large share of websites|libreng software na sinimulan noong 2003 at nagpapatakbo ng malaking bahagi ng website
Wix|a drag-and-drop website builder|website builder na drag-and-drop
Shopify|a service for building online stores|serbisyo sa paggawa ng online store
an online marketplace|a site where many sellers offer goods, like Shopee or Lazada|site kung saan maraming nagtitinda, gaya ng Shopee o Lazada
a payment gateway|a service that moves card or e-wallet payments from buyer to seller|serbisyong nagpapadaan ng bayad sa card o e-wallet mula bumibili papunta sa nagbebenta
Apache HTTP Server|a long-used free web server|matagal nang gamit na libreng web server
Nginx|a fast free web server also used as a reverse proxy|mabilis na libreng web server na gamit ding reverse proxy
localhost in web development|your own computer acting as the server while you test|sarili mong computer bilang server habang nagte-test
GitHub Pages|a free way to host simple sites from a GitHub repository|libreng pag-host ng simpleng site mula sa GitHub repository
Vercel|a hosting service popular for front-end projects|hosting na sikat sa front-end na proyekto
Netlify|a hosting service for static sites and small functions|hosting ng static site at maliliit na function
Firebase|Google's set of app services such as login, database and hosting|mga serbisyo ng Google sa app gaya ng login, database at hosting
Supabase|an open-source app backend built on PostgreSQL|open-source na backend ng app na nakabatay sa PostgreSQL
Microsoft Azure|Microsoft's cloud platform|cloud platform ng Microsoft
a cloud region|a place with data centers you choose so users get quick service|lugar na may data center na pinipili para mabilis sa user
an availability zone|a separate data center group in a region so one failure does not stop all|hiwalay na grupo ng data center sa region para hindi tumigil ang lahat
cloud scalability|adding or removing resources as demand changes|pagdagdag o pagbawas ng resource ayon sa dami ng gumagamit
~vertical and horizontal scaling|two ways to grow: a stronger machine, or more machines|dalawang paraan ng paglaki: mas malakas na makina, o mas maraming makina
autoscaling|the cloud adding or removing servers by itself as traffic changes|kusang pagdagdag o pagbawas ng server ng cloud
object storage|cloud storage that keeps files as objects with addresses, like Amazon S3|cloud storage na may address ang bawat file, gaya ng Amazon S3
cloud migration|moving systems from your own machines to the cloud|paglipat ng system mula sariling makina papunta sa cloud
on-premises software|software that runs on a company's own machines|software na nasa sariling makina ng kumpanya
vendor lock-in|when it is hard to leave a service because your work depends on it|kapag mahirap umalis sa serbisyo dahil dito nakaasa ang trabaho
Docker|a tool for building and running containers|gamit sa paggawa at pagpapatakbo ng container
a microservice|a small service that does one job in a larger app|maliit na serbisyong may iisang gawain sa mas malaking app
a monolithic app|an app built and released as one piece|app na binuo at inilalabas bilang iisang piraso
file syncing|keeping the same files up to date on several devices|pananatiling pareho ng file sa ilang device
~syncing and backup|two different things: syncing copies changes and deletions everywhere, backup keeps older copies|magkaibang bagay: kinokopya ng sync ang bago at inalis, may lumang kopya ang backup
Google Drive|Google's cloud storage, with 15 GB free shared with Gmail and Photos|cloud storage ng Google, 15 GB na libre at hati sa Gmail at Photos
OneDrive|Microsoft's cloud storage, built into Windows|cloud storage ng Microsoft, kasama sa Windows
iCloud|Apple's cloud storage and sync, with 5 GB free|cloud storage at sync ng Apple, 5 GB ang libre
Dropbox|a cloud storage service that made folder syncing popular|cloud storage na nagpasikat ng folder syncing
version history in documents|a list of older versions you can open or restore|listahan ng lumang bersyon na mabubuksan o maibabalik
real-time collaboration|several people editing the same file at once|sabay na pag-edit ng ilang tao sa iisang file
a shared link|a web address that opens a file; check if it is view only or can edit|web address na nagbubukas ng file; tingnan kung view lang o puwedeng mag-edit
an email attachment|a file sent with an email, usually up to about 25 MB|file na kasama ng email, karaniwang hanggang mga 25 MB
an email signature|the lines with your name and contact at the end of an email|mga linyang may pangalan at contact sa dulo ng email
an email subject line|the short title that tells what the email is about|maikling pamagat na nagsasabi ng paksa ng email
an email draft|an unsent email that is saved for later|email na hindi pa naipapadala at nakasave
an email alias|an extra address that delivers to the same inbox|dagdag na address na sa parehong inbox pumupunta
an email filter|a rule that sorts messages automatically|tuntuning kusang nag-aayos ng mensahe
archiving an email|moving it out of the inbox without deleting it|pag-alis sa inbox nang hindi binubura
an email newsletter|a regular email sent to people who signed up|regular na email sa mga nag-sign up
an unsubscribe link|the link that stops a mailing list; use it only for senders you know|link na nagpapatigil ng mailing list; gamitin lang sa kilalang nagpadala
a bounced email|a message returned because it could not be delivered|mensaheng ibinalik dahil hindi naihatid
an out-of-office reply|an automatic answer that says when you will be back|awtomatikong sagot kung kailan ka babalik
an email thread|a message and all its replies grouped together|mensahe at lahat ng sagot na magkakasama
an instant messenger|an app for quick chats, calls and files, like Messenger or Viber|app sa mabilis na chat, tawag at file, gaya ng Messenger o Viber
video conferencing|meeting by live video, as in Zoom, Google Meet or Teams|pulong sa live na video, gaya ng Zoom, Google Meet o Teams
a virtual background|an image that replaces your room in a video call|larawang pumapalit sa silid mo sa video call
a meeting link|the address that lets people join an online meeting|address para makasali sa online na pulong
a hashtag|a word after # that groups posts on the same topic|salitang may # na naggugrupo ng post sa iisang paksa
an online meme|a funny idea or image people copy and change|nakakatawang ideya o larawan na kinokopya at binabago
an emoji|a small picture character used in messages|maliit na larawang karakter sa mensahe
a viral post|a post that spreads very quickly|post na napakabilis kumalat
an influencer|a person whose posts can shape what followers buy or do|taong nakakaimpluwensiya sa binibili o ginagawa ng followers
a verified badge|a mark showing an account was confirmed or, on some apps, paid for|tandang nakumpirma ang account o, sa ilang app, binayaran
clickbait|a headline made to tempt clicks but that gives little|headline na pang-akit ng click pero kaunti ang laman
an echo chamber online|a feed that mostly shows opinions like your own|feed na halos kapareho lang ng opinyon mo ang laman
a podcast|an audio show released in episodes|palabas na audio na may mga episode
a vlog|a video diary or video blog|talaarawan o blog na video
a blog|a site or page with dated posts by a person or group|site o pahina na may petsadong post ng tao o grupo
a wiki|a site that many people can edit together, like Wikipedia|site na puwedeng i-edit ng marami, gaya ng Wikipedia
an online forum|a site for discussions in topics and replies|site ng talakayan na may paksa at sagot
an app store|a place to find, install and update apps|lugar para maghanap, mag-install at mag-update ng app
an in-app purchase|buying extra features or items inside an app|pagbili ng dagdag na feature o item sa loob ng app
a freemium app|an app that is free with paid extras|app na libre pero may bayad ang dagdag
a subscription service|paying regularly to keep using something|regular na pagbabayad para magamit
a free trial|a period to use a paid service at no cost; set a reminder before it renews|panahong libre ang serbisyo; mag-set ng reminder bago ma-renew
a push notification|a message an app sends to your screen even when closed|mensaheng ipinapadala ng app sa screen kahit sarado
a deep link|a link that opens a certain screen inside an app|link na nagbubukas ng tiyak na screen sa app
a super app|one app with many services, like GCash, Grab or WeChat|iisang app na maraming serbisyo, gaya ng GCash, Grab o WeChat
an e-wallet|an app that stores money for payments and transfers|app na may lamang pera pambayad at transfer
a chatbot|a program that chats with people by text or voice|programang nakikipag-chat sa teksto o boses
a digital assistant|software that follows voice or text requests, like Siri or Google Assistant|software na sumusunod sa boses o teksto, gaya ng Siri o Google Assistant
a CAPTCHA test|a small puzzle that checks whether a visitor is human|maliit na puzzle na sumusuri kung tao ang bisita
a paywall|a block that asks for payment before you can read more|harang na humihingi ng bayad bago makabasa pa
an open web standard|a public rule set, like HTML, that any browser can follow|pampublikong tuntunin, gaya ng HTML, na masusunod ng kahit anong browser
the W3C|the group that develops many web standards, founded by Tim Berners-Lee in 1994|grupong bumubuo ng maraming pamantayan ng web, itinatag ni Tim Berners-Lee noong 1994
~Web 1.0, Web 2.0 and Web3|names for stages of the web: read-only pages, user-made content, and blockchain-based ideas|mga yugto ng web: pahinang babasahin lang, laman mula sa user, at ideyang nakabatay sa blockchain
a blockchain|a shared record whose linked blocks are very hard to change|pinagsasaluhang talaan na magkakaugnay ang block at napakahirap baguhin
the metaverse|the idea of shared 3D online worlds|ideya ng pinagsasaluhang 3D na mundo online
the Wayback Machine|the Internet Archive's tool for viewing old versions of web pages|gamit ng Internet Archive para makita ang lumang bersyon ng web page
"""

INVENTIONS = """
google|the Google search engine|Google|Larry Page and Sergey Brin|Larry Page at Sergey Brin|1998|It began as a Stanford research project.|Nagsimula ito bilang proyekto sa Stanford.
facebook|Facebook|Facebook|Mark Zuckerberg and Harvard classmates|Mark Zuckerberg at mga kaklase sa Harvard|2004|Its parent company has been called Meta since 2021.|Meta ang tawag sa kumpanya mula 2021.
youtube|YouTube|YouTube|Chad Hurley, Steve Chen and Jawed Karim|Chad Hurley, Steve Chen at Jawed Karim|2005|Google bought it in 2006.|Binili ito ng Google noong 2006.
twitter|Twitter|Twitter|Jack Dorsey, Noah Glass, Biz Stone and Evan Williams|Jack Dorsey, Noah Glass, Biz Stone at Evan Williams|2006|It was renamed X in 2023.|Pinalitan ang pangalan nito ng X noong 2023.
instagram|Instagram|Instagram|Kevin Systrom and Mike Krieger|Kevin Systrom at Mike Krieger|2010|Facebook bought it in 2012.|Binili ito ng Facebook noong 2012.
whatsapp|WhatsApp|WhatsApp|Jan Koum and Brian Acton|Jan Koum at Brian Acton|2009|Facebook bought it in 2014.|Binili ito ng Facebook noong 2014.
tiktok|TikTok|TikTok|ByteDance, founded by Zhang Yiming|ByteDance na itinatag ni Zhang Yiming|2016|Its Chinese version, Douyin, came first in 2016; TikTok opened abroad in 2017.|Nauna ang bersyong Chinese na Douyin noong 2016; 2017 lumabas sa ibang bansa ang TikTok.
wikipedia|Wikipedia|Wikipedia|Jimmy Wales and Larry Sanger|Jimmy Wales at Larry Sanger|2001|Volunteers write and edit it.|Mga volunteer ang sumusulat at nag-e-edit.
amazon|Amazon|Amazon|Jeff Bezos|Jeff Bezos|1994|It started as an online bookstore.|Nagsimula ito bilang online na bookstore.
ebay|eBay|eBay|Pierre Omidyar|Pierre Omidyar|1995|It began as AuctionWeb.|AuctionWeb ang unang pangalan.
yahoo|Yahoo|Yahoo|Jerry Yang and David Filo|Jerry Yang at David Filo|1994|It started as a hand-made list of websites.|Nagsimula bilang mano-manong listahan ng website.
gmail|Gmail|Gmail|Paul Buchheit at Google|Paul Buchheit sa Google|2004|It opened with 1 GB of storage, a lot at that time.|1 GB ang storage nang magbukas, napakalaki noon.
netflix|Netflix|Netflix|Reed Hastings and Marc Randolph|Reed Hastings at Marc Randolph|1997|It mailed DVDs first and began streaming in 2007.|DVD sa koreo ang una at nag-streaming noong 2007.
spotify|Spotify|Spotify|Daniel Ek and Martin Lorentzon|Daniel Ek at Martin Lorentzon|2006|The service opened to users in 2008.|Nagbukas sa user noong 2008.
linkedin|LinkedIn|LinkedIn|Reid Hoffman and partners|Reid Hoffman at mga kasama|2002|It launched in 2003 for work connections.|Inilunsad noong 2003 para sa koneksyon sa trabaho.
reddit|Reddit|Reddit|Steve Huffman and Alexis Ohanian|Steve Huffman at Alexis Ohanian|2005|Its topic groups are called subreddits.|Subreddit ang tawag sa mga grupo nito.
discord|Discord|Discord|Jason Citron and Stanislav Vishnevskiy|Jason Citron at Stanislav Vishnevskiy|2015|It was first made for gamers.|Una itong ginawa para sa gamer.
telegram|Telegram|Telegram|Pavel and Nikolai Durov|Pavel at Nikolai Durov|2013|Only its secret chats are end-to-end encrypted.|Secret chat lang ang end-to-end encrypted.
viber|Viber|Viber|Talmon Marco and Igor Magazinnik|Talmon Marco at Igor Magazinnik|2010|Rakuten of Japan bought it in 2014.|Binili ito ng Rakuten ng Japan noong 2014.
zoom_app|Zoom|Zoom|Eric Yuan|Eric Yuan|2011|The app was released in 2013 and boomed in 2020.|Lumabas ang app noong 2013 at sumikat nang husto noong 2020.
canva|Canva|Canva|Melanie Perkins, Cliff Obrecht and Cameron Adams|Melanie Perkins, Cliff Obrecht at Cameron Adams|2013|It is an Australian company.|Kumpanya ito sa Australia.
github|GitHub|GitHub|Tom Preston-Werner, Chris Wanstrath, PJ Hyett and Scott Chacon|Tom Preston-Werner, Chris Wanstrath, PJ Hyett at Scott Chacon|2008|Microsoft bought it in 2018.|Binili ito ng Microsoft noong 2018.
friendster|Friendster|Friendster|Jonathan Abrams|Jonathan Abrams|2002|It was hugely popular in the Philippines before Facebook.|Sobrang sikat nito sa Pilipinas bago ang Facebook.
netscape|the Netscape Navigator browser|Netscape Navigator|Marc Andreessen, Jim Clark and team|Marc Andreessen, Jim Clark at grupo|1994|It was the leading browser of the mid-1990s.|Ito ang nangungunang browser noong kalagitnaan ng 1990s.
javascript_lang|the JavaScript language|JavaScript language|Brendan Eich at Netscape|Brendan Eich sa Netscape|1995|He wrote the first version in about ten days.|Mga sampung araw niya ginawa ang unang bersyon.
css_lang|CSS|CSS|Håkon Wium Lie|Håkon Wium Lie|1994|That is the year he proposed it; the standard came out in 1996.|Taon ito ng panukala; 1996 lumabas ang pamantayan.
php_lang|the PHP language|PHP|Rasmus Lerdorf|Rasmus Lerdorf|1994|It began as tools for his personal home page.|Nagsimula bilang gamit sa personal niyang home page.
bitcoin|Bitcoin|Bitcoin|Satoshi Nakamoto, an unknown person or group|Satoshi Nakamoto, hindi kilalang tao o grupo|2009|Its paper was published in 2008.|Inilathala ang papel nito noong 2008.
shopee|Shopee|Shopee|Forrest Li's Sea Group in Singapore|Sea Group ni Forrest Li sa Singapore|2015|It serves Southeast Asia and Taiwan.|Nagsisilbi ito sa Timog-silangang Asya at Taiwan.
lazada|Lazada|Lazada|Rocket Internet|Rocket Internet|2012|Alibaba took control of it in 2016.|Nakontrol ito ng Alibaba noong 2016.
grab|the Grab app|Grab|Anthony Tan and Tan Hooi Ling|Anthony Tan at Tan Hooi Ling|2012|It started in Malaysia as MyTeksi.|Nagsimula sa Malaysia bilang MyTeksi.
gcash|GCash|GCash|Globe Telecom|Globe Telecom|2004|It began as a text-based money service.|Nagsimula bilang serbisyong pera sa text.
"""

FACTS = """
make_website|how|How do you make a website? ; How to create a website for beginners|Paano gumawa ng sariling website? ; Paano gumawa ng website?|Pick a goal, get a domain, then use a builder such as WordPress or Wix, or write HTML and CSS. Put it on a host, test it on a phone and keep it updated.|Pumili ng layunin, kumuha ng domain, saka gumamit ng WordPress o Wix, o sumulat ng HTML at CSS. Ilagay sa hosting, subukan sa phone at i-update.|create site
website_cost|how|How much does a website cost? ; Cost of a domain and hosting|Magkano ang gastos sa website? ; Magkano ang domain at hosting?|A simple site can be free on GitHub Pages or a builder's free plan. A .com domain is often around 10 to 20 US dollars a year, and hosting is extra.|Puwedeng libre ang simpleng site sa GitHub Pages o free plan ng builder. Madalas mga 10 hanggang 20 US dollars bawat taon ang .com, hiwalay ang hosting.|domain price|as_of=2026-12
clear_cache|how|How do you clear browser cache? ; Clear cookies in Chrome|Paano mag-clear ng cache sa browser? ; Paano mag-clear ng cookies sa Chrome?|Press Ctrl+Shift+Delete, choose cached files or cookies and a time range, then confirm. Clearing cookies signs you out of sites.|Pindutin ang Ctrl+Shift+Delete, piliin ang cached files o cookies at saklaw ng oras, saka kumpirmahin. Mala-log out ka sa mga site kapag cookies ang nilinis.|browsing data
search_better|how|How do you search Google better? ; Google search tricks|Paano mas maayos maghanap sa Google? ; Mga trick sa Google search|Use a few exact words, put a phrase in quotes, add site:gov.ph to search one kind of site, use a minus sign to remove a word, and filter by date under Tools.|Gumamit ng ilang eksaktong salita, ilagay ang parirala sa panipi, idagdag ang site:gov.ph para sa isang uri ng site, minus para mag-alis ng salita, at Tools para sa petsa.|search operators
reverse_image_search|how|How do you search using an image? ; Reverse image search|Paano maghanap gamit ang larawan? ; Paano mag-reverse image search?|Open Google Images or Lens and upload the picture. It helps find where a photo came from and can expose fake profiles and old news photos.|Buksan ang Google Images o Lens at i-upload ang larawan. Nakikita kung saan ito galing at nalalantad ang pekeng profile o lumang larawan sa balita.|Google Lens
page_not_loading|why|Why is a website not loading? ; Web page will not open|Bakit ayaw mag-load ng website? ; Ano ang gagawin kapag ayaw bumukas ng website?|Check other sites first. If only one fails, refresh with Ctrl+F5, try a private window or another browser, check the spelling, or wait because the site may be down.|Tingnan muna ang ibang site. Kung isa lang ang ayaw, Ctrl+F5, subukan ang private window o ibang browser, tingnan ang spelling, o maghintay dahil baka down.|site down
email_job_application|how|How do you email a job application? ; What to write in an application email|Paano mag-email ng job application? ; Ano ang isusulat sa email kapag nag-a-apply?|Put the position and your name in the subject. In three or four sentences say the job, why you fit and what is attached. Send the resume as a PDF named with your name.|Ilagay ang posisyon at pangalan sa subject. Sa tatlo o apat na pangungusap, sabihin ang trabaho, bakit ka bagay at ano ang naka-attach. PDF ang resume na may pangalan mo.|resume;PDF
email_not_received|why|Why did my email not arrive? ; Email not received|Bakit hindi natanggap ang email? ; Hindi dumating ang email|Check spam and other tabs, the spelling of the address, attachment size and full storage. Look for a bounce message, then resend or use another way.|Tingnan ang spam at ibang tab, spelling ng address, laki ng attachment at punong storage. Hanapin ang bounce message, saka ipadala ulit o gumamit ng ibang paraan.|spam folder
recall_email|how|Can you unsend an email? ; Undo send in Gmail|Puwede bang bawiin ang naipadalang email? ; Paano mag-undo send sa Gmail?|Gmail can delay sending up to 30 seconds; click Undo in time. Set it in Settings, General, Undo Send. After that the message cannot be pulled back.|Kaya ng Gmail na maantala hanggang 30 segundo; pindutin agad ang Undo. Nasa Settings, General, Undo Send. Pagkatapos noon, hindi na mababawi.|undo send
gmail_storage_full|how|How do you free up Gmail storage? ; Gmail storage is full|Paano magbawas ng storage sa Gmail? ; Puno na ang Gmail storage|Search has:attachment larger:10M and delete what you do not need, empty Trash and Spam, then check Google Drive and Photos, which share the 15 GB.|I-search ang has:attachment larger:10M at alisin ang hindi kailangan, linisin ang Trash at Spam, saka tingnan ang Drive at Photos na kahati sa 15 GB.|Google storage
create_gmail|how|How do you create a Gmail account? ; Make a new Google account|Paano gumawa ng Gmail account? ; Paano mag-sign up sa Gmail?|Go to accounts.google.com, choose Create account, enter your name, pick a username and strong password, add a recovery phone and turn on 2-Step Verification.|Pumunta sa accounts.google.com, piliin ang Create account, ilagay ang pangalan, pumili ng username at malakas na password, magdagdag ng recovery phone at buksan ang 2-Step Verification.|Google account
app_vs_website|compare|Is it better to use the app or the website? ; App vs website|Mas maganda bang gumamit ng app o website? ; App o website?|Apps are quicker, send alerts and may work offline. Websites need no install, use no storage and can be easier to keep private.|Mas mabilis ang app, may alert at puwedeng offline. Walang install at storage ang website at minsan mas madaling panatilihing pribado.|native app
app_making|how|How do you make a mobile app? ; Create an app for beginners|Paano gumawa ng mobile app? ; Paano magsimulang gumawa ng app?|Start with one problem and sketch the screens. Learn Flutter, React Native or Kotlin, build the smallest useful version, test with real users, then publish.|Magsimula sa isang problema at iguhit ang mga screen. Mag-aral ng Flutter, React Native o Kotlin, gawin ang pinakamaliit na kapaki-pakinabang na bersyon, subukan sa totoong user, saka ilathala.|app development
publish_play_store|how|How do you publish an app on Google Play? ; Google Play developer fee|Paano mag-publish ng app sa Google Play? ; Magkano ang developer account sa Google Play?|Open a Play Console account with a one-time 25 US dollar fee, verify your identity, upload a signed AAB, fill in the store and privacy forms, test, then submit for review.|Magbukas ng Play Console account na may isang beses na 25 US dollars, i-verify ang identity, i-upload ang signed AAB, punan ang store at privacy form, mag-test, saka isumite.|Play Console|as_of=2026-12
how_free_apps_earn|how|How do free apps make money? ; How does Facebook earn money?|Paano kumikita ang libreng app? ; Paano kumikita ang Facebook?|Mostly from ads aimed with user data, plus subscriptions, in-app purchases, seller fees or paid plans for businesses.|Karamihan sa ads na nakabatay sa datos ng user, dagdag ang subscription, in-app purchase, bayad ng seller o plan para sa negosyo.|business model
cancel_subscription|how|How do you cancel an app subscription? ; Stop auto-renewal|Paano ihinto ang subscription ng app? ; Paano patigilin ang auto-renew?|On Android open Play Store, your picture, Payments and subscriptions. On iPhone open Settings, your name, Subscriptions. Removing the app does not stop the charges.|Sa Android, Play Store, larawan mo, Payments and subscriptions. Sa iPhone, Settings, pangalan mo, Subscriptions. Hindi humihinto ang singil kahit alisin ang app.|auto-renew
download_own_data|how|How do you download your Facebook or Google data? ; What is Google Takeout?|Paano i-download ang data mo sa Google? ; Ano ang Google Takeout?|Google Takeout exports your mail, photos and files. Facebook has Download your information in its settings. Keep the file private.|Ini-export ng Google Takeout ang mail, larawan at file. Download your information naman sa settings ng Facebook. Panatilihing pribado ang file.|export data
wikipedia_reliable|what|Is Wikipedia reliable? ; Can I cite Wikipedia in school?|Maaasahan ba ang Wikipedia? ; Puwede bang i-cite ang Wikipedia sa school?|It is a good place to start and to find sources, but anyone can edit it. For school work, open the references at the bottom and cite those.|Magandang panimula at hanapan ng source, pero puwedeng i-edit ng kahit sino. Sa school work, buksan ang references sa ibaba at iyon ang i-cite.|school citation
free_images|where|Where can you get free images legally? ; Free stock photos|Saan makakakuha ng libreng larawan nang legal? ; Libreng stock photo|Unsplash, Pexels, Pixabay and Wikimedia Commons have free images. Read each license, since some need credit. Google Images results are not automatically free.|May libreng larawan sa Unsplash, Pexels, Pixabay at Wikimedia Commons. Basahin ang lisensiya dahil kailangan ng credit ng ilan. Hindi awtomatikong libre ang nasa Google Images.|stock photos;copyright
creative_commons|define|What is Creative Commons? ; What does CC BY mean?|Ano ang Creative Commons? ; Ano ang ibig sabihin ng CC BY?|Creative Commons licenses let creators share work with conditions: BY needs credit, SA same license, NC no commercial use, ND no changes. CC0 has none.|Sa Creative Commons, nakapagbabahagi ang gumawa nang may kondisyon: BY may credit, SA parehong lisensiya, NC hindi pang-negosyo, ND walang pagbabago. Wala sa CC0.|license;copyright
who_can_see_post|how|How do you make a Facebook post private? ; Change who can see my posts|Paano gawing private ang Facebook post? ; Paano palitan kung sino ang makakakita ng post?|Tap the three dots on the post, choose Edit audience and pick Friends or Only me. For the future, set the default audience in Privacy settings.|Pindutin ang tatlong tuldok sa post, Edit audience, at piliin ang Friends o Only me. Para sa susunod, itakda ang default audience sa Privacy settings.|post audience
online_meeting_tips|how|How do you prepare for an online meeting? ; Zoom meeting tips|Paano maghanda sa online meeting? ; Mga tip sa Zoom meeting|Test the mic, camera and internet, face a light, close extra apps, mute when not speaking and join a few minutes early.|Subukan ang mic, camera at internet, humarap sa ilaw, isara ang ibang app, mag-mute kapag hindi nagsasalita at pumasok nang mas maaga.|video call
dark_patterns|define|What are dark patterns in apps? ; Tricky app design|Ano ang dark pattern sa app? ; Mapanlinlang na disenyo ng app|Dark patterns are designs that push you into choices you did not want, like a hidden cancel button, fake countdowns or boxes already checked.|Ang dark pattern ay disenyong nagtutulak sa hindi mo gustong pili, gaya ng nakatagong cancel, pekeng countdown o naka-check na kahon.|deceptive design
"""

PEOPLE = """
larry_page|Larry Page|born 1973|is an American computer scientist who co-founded Google with Sergey Brin|Amerikanong computer scientist na nagtatag ng Google kasama si Sergey Brin|Google
sergey_brin|Sergey Brin|born 1973|is a Russian-American computer scientist who co-founded Google with Larry Page|Russian-American na computer scientist na nagtatag ng Google kasama si Larry Page|Google
mark_zuckerberg|Mark Zuckerberg|born 1984|is an American who co-founded Facebook in 2004 and leads its parent company Meta|Amerikanong katuwang sa pagtatag ng Facebook noong 2004 at namumuno sa Meta|Facebook;Meta
jeff_bezos|Jeff Bezos|born 1964|is an American who founded Amazon in 1994 and the space company Blue Origin|Amerikanong nagtatag ng Amazon noong 1994 at ng space company na Blue Origin|Amazon
marc_andreessen|Marc Andreessen|born 1971|is an American who co-wrote the Mosaic browser and co-founded Netscape|Amerikanong katuwang sa Mosaic browser at sa pagtatag ng Netscape|Mosaic;Netscape
brendan_eich|Brendan Eich|born 1961|is an American programmer who created JavaScript in 1995 and co-founded Mozilla and Brave|Amerikanong programmer na lumikha ng JavaScript noong 1995 at katuwang sa Mozilla at Brave|JavaScript
ray_tomlinson|Ray Tomlinson|1941–2016|was an American programmer who sent the first network email in 1971 and chose the @ sign|Amerikanong programmer na nagpadala ng unang network email noong 1971 at pumili ng @|email
aaron_swartz|Aaron Swartz|1986–2013|was an American programmer who worked on RSS, Creative Commons and Reddit and campaigned for open access to knowledge|Amerikanong programmer na tumulong sa RSS, Creative Commons at Reddit at nagsulong ng bukas na kaalaman|RSS;open access
"""

GLOSS += """
the Same-Origin Policy|a browser rule that stops one site from reading another site's data|tuntunin ng browser na pumipigil sa isang site na basahin ang datos ng iba
a web server|software or a computer that answers requests for web pages|software o computer na sumasagot sa hiling ng web page
a web form|a set of fields where visitors type and send information|mga field kung saan nagta-type at nagpapadala ng impormasyon ang bisita
a breadcrumb on websites|a small trail like Home > Phones > Cases that shows where you are|maliit na landas gaya ng Home > Phones > Cases na nagpapakita kung nasaan ka
a carousel on websites|a row of pictures or cards that slides|hanay ng larawan o card na dumudulas
a hamburger menu|the three-line icon that opens a menu|icon na tatlong guhit na nagbubukas ng menu
a modal window|a box that covers the page until you answer or close it|kahong tumatakip sa pahina hanggang sagutin o isara
a tooltip|a short note that appears when you point at something|maikling paliwanag na lumalabas kapag itinuro ang bagay
infinite scroll|a page that keeps loading more as you go down|pahinang tuloy ang load habang bumababa ka
lazy loading|loading pictures only when they are about to be seen|pag-load ng larawan kapag makikita na lang
minification|removing spaces and comments from code to make files smaller|pag-alis ng espasyo at comment sa code para lumiit ang file
server-side rendering|building the page on the server before sending it|pagbuo ng pahina sa server bago ipadala
client-side rendering|building the page in the browser with JavaScript|pagbuo ng pahina sa browser gamit ang JavaScript
a single sign-on button|a button that logs you in with an account you already have, like Google|button na nagla-login gamit ang account na mayroon ka na, gaya ng Google
rate limiting|a cap on how many requests one user may send in a time|hangganan ng request na puwedeng ipadala ng user sa isang oras
an API endpoint|one web address of an API that does a certain job|isang web address ng API na may tiyak na gawain
an HTTP header|extra details sent with a web request or reply|dagdag na detalye sa web request o sagot
a user agent|the text a browser sends to say what it is|tekstong ipinapadala ng browser para sabihin kung ano ito
a query string|the part of an address after the question mark, like ?q=rice|bahagi ng address pagkatapos ng tandang pananong, gaya ng ?q=rice
a URL slug|the readable end of a page address, like /how-to-cook-rice|madaling basahing dulo ng address, gaya ng /how-to-cook-rice
a redirect on the web|sending visitors from one address to another automatically|kusang pagdala ng bisita sa ibang address
GraphQL|a query language from Facebook that lets apps ask for exactly the data they need|query language mula sa Facebook na eksaktong datos lang ang hinihingi
Postman|a tool for trying and testing web APIs|gamit sa pagsubok ng web API
Swagger|tools for describing and testing web APIs, based on the OpenAPI format|mga gamit sa paglalarawan at pagsubok ng web API, batay sa OpenAPI
Mozilla Firefox|a free open-source browser from the nonprofit-backed Mozilla|libreng open-source browser ng Mozilla
Google Chrome|Google's browser, released in 2008 and the most used in the world|browser ng Google, inilabas noong 2008 at pinakaginagamit sa mundo
Microsoft Edge|Microsoft's browser that replaced Internet Explorer|browser ng Microsoft na pumalit sa Internet Explorer
Apple Safari|the browser on iPhones, iPads and Macs|browser ng iPhone, iPad at Mac
Internet Explorer|Microsoft's old browser, retired in June 2022|lumang browser ng Microsoft, iniretiro noong Hunyo 2022
the Chromium browser project|the open-source base of Chrome, Edge, Brave and Opera|open-source na pinagbatayan ng Chrome, Edge, Brave at Opera
DuckDuckGo|a search engine that says it does not track users|search engine na nagsasabing hindi nagta-track ng user
Google Docs|a free online word processor for writing together|libreng online na word processor para sabay na magsulat
Google Sheets|a free online spreadsheet|libreng online na spreadsheet
Google Forms|a free tool for surveys and quizzes that collects answers in a sheet|libreng gamit sa survey at quiz na nag-iipon ng sagot sa sheet
Google Classroom|a school tool for giving and collecting classwork|gamit sa paaralan para magbigay at mangolekta ng gawain
Google Maps|Google's map app for directions, traffic and places|app ng mapa ng Google para sa direksiyon, trapiko at lugar
Google Meet|Google's video meeting service|video meeting ng Google
Microsoft Teams|Microsoft's app for work chat, calls and meetings|app ng Microsoft para sa chat, tawag at pulong sa trabaho
Slack|a work chat app organized in channels|chat app sa trabaho na hati sa channel
Trello|a task board app with cards you move between lists|task board app na may card na inililipat sa mga listahan
Notion|an app for notes, databases and team pages|app sa notes, database at pahina ng grupo
Jira|Atlassian's tool for tracking software tasks and bugs|gamit ng Atlassian sa pagsubaybay ng gawain at bug sa software
Moodle|a free learning platform used by many schools|libreng learning platform ng maraming paaralan
CapCut|a video editing app from ByteDance|video editing app ng ByteDance
Photoshop|Adobe's well-known photo editing program, first sold in 1990|kilalang photo editor ng Adobe, unang ibinenta noong 1990
GIMP|a free open-source photo editor|libreng open-source na photo editor
VLC media player|a free player that opens almost any video or audio file|libreng player na nagbubukas ng halos lahat ng video o audio
OBS Studio|free software for recording the screen and live streaming|libreng software sa pag-record ng screen at live stream
Audacity|a free sound recorder and editor|libreng recorder at editor ng tunog
7-Zip|a free program for opening and making compressed files|libreng programa sa pagbukas at paggawa ng compressed file
an online survey|a form shared by link to gather answers|form na ibinabahagi sa link para mangolekta ng sagot
crowdfunding|raising money from many people online|pangangalap ng pera mula sa maraming tao online
the gig economy|short jobs found through apps, like delivery and freelancing|maiikling trabahong galing sa app, gaya ng delivery at freelancing
e-commerce|buying and selling through the internet|pagbili at pagbenta sa internet
e-government|government services offered online, like clearances and payments|serbisyo ng gobyerno online, gaya ng clearance at bayad
the eGovPH app|the Philippine government's app that gathers public services and digital IDs|app ng gobyerno ng Pilipinas na pinagsama ang serbisyo at digital ID
telecommuting|working from home or elsewhere using the internet|pagtatrabaho mula sa bahay o ibang lugar gamit ang internet
"""

# Payak na salita na madalas itanong ("ano ang app?").
GLOSS += """
an app|a program made for a certain job, like messaging, maps or games, on a phone, computer or browser|programang may tiyak na gawain, gaya ng chat, mapa o laro, sa phone, computer o browser
software|the programs and instructions that tell a computer what to do|mga programa at utos na nagsasabi sa computer ng gagawin
hardware|the physical parts of a computer, such as the screen, chips and keyboard|mga pisikal na parte ng computer, gaya ng screen, chip at keyboard
a router|the device that shares your internet with phones and computers at home|device na nagbabahagi ng internet sa mga phone at computer sa bahay
a modem|the device that connects your home to the internet provider's line|device na nagkokonekta ng bahay sa linya ng internet provider
a laptop|a portable computer with a built-in screen, keyboard and battery|computer na nadadala, may sariling screen, keyboard at baterya
a printer|a device that puts text and pictures from a computer onto paper|device na naglilipat ng teksto at larawan mula computer papunta sa papel
a password|a secret set of characters that proves an account is yours|lihim na mga karakter na nagpapatunay na sa iyo ang account
Microsoft Excel|Microsoft's spreadsheet program for tables, formulas and charts|spreadsheet program ng Microsoft para sa table, formula at chart
Microsoft Word|Microsoft's program for writing documents|programa ng Microsoft sa pagsulat ng dokumento
Microsoft PowerPoint|Microsoft's program for making slide presentations|programa ng Microsoft sa paggawa ng slides
Google as a company|the US company behind Google Search, Android, Chrome, Gmail and YouTube, owned by Alphabet|kumpanya sa US sa likod ng Google Search, Android, Chrome, Gmail at YouTube, pag-aari ng Alphabet
Facebook as an app|a social network for posts, photos, groups and messages, owned by Meta|social network para sa post, larawan, grupo at mensahe, pag-aari ng Meta
TikTok as an app|an app for short videos, owned by ByteDance|app para sa maiikling video, pag-aari ng ByteDance
YouTube as a site|Google's site for watching and sharing videos|site ng Google sa panonood at pagbabahagi ng video
Gmail as a service|Google's free email service|libreng email ng Google
Git|a version control tool that records changes to code and lets people work on it together|version control na nagtatala ng pagbabago sa code at nagpapahintulot magtulungan
GitHub as a site|a website that stores Git projects online and helps teams review code, owned by Microsoft|website na nag-iimbak ng Git na proyekto at tulong sa pag-review ng code, pag-aari ng Microsoft
Flutter|Google's toolkit for building phone, web and desktop apps from one Dart codebase|toolkit ng Google para gumawa ng app sa phone, web at desktop mula sa iisang Dart code
Dart|Google's programming language, best known for Flutter apps|programming language ng Google, kilala sa Flutter
Python|an easy-to-read programming language by Guido van Rossum, first released in 1991 and popular in AI and data|madaling basahing programming language ni Guido van Rossum, unang inilabas noong 1991 at sikat sa AI at datos
Java|a programming language released in 1995 that runs on many systems through the Java Virtual Machine|programming language na inilabas noong 1995 at tumatakbo sa maraming system sa Java Virtual Machine
SQL|the language for asking and changing data in relational databases|wika sa pagkuha at pagbago ng datos sa relational database
computer code|instructions written in a programming language|mga utos na nakasulat sa programming language
a robot|a machine that can sense, decide and move to do tasks|makinang nakakaramdam, nagpapasya at gumagalaw para gumawa ng gawain
"""
