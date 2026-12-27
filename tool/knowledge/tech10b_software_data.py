"""H6+3 — dagdag sa te8–te10 at te7: mga tanong na madalas ng nag-aaral ng programming. Binabasa ng gen_tech.py (EXTRA)."""

TE7 = {'GLOSS': """
an expression in programming|code that produces a value, like 2 + 3|code na may ibinibigay na value, gaya ng 2 + 3
~an expression and a statement|two pieces of code: an expression gives a value, a statement does an action|dalawang piraso ng code: nagbibigay ng value ang expression, gumagawa ng kilos ang statement
a keyword in programming|a word reserved by the language, such as if or class|salitang nakalaan sa wika, gaya ng if o class
an identifier in programming|the name you give a variable, function or class|pangalang ibinibigay sa variable, function o class
a literal in programming|a fixed value written in code, like 5 or "hi"|nakapirming value sa code, gaya ng 5 o "hi"
an assignment in programming|storing a value in a variable|paglalagay ng value sa variable
initialization in programming|giving a variable its first value|pagbibigay ng unang value sa variable
a compound assignment|a short way to update a variable, like x += 1|maikling pag-update ng variable, gaya ng x += 1
~pre-increment and post-increment|two forms: ++x adds before the value is used, x++ adds after|dalawang anyo: nagdadagdag bago gamitin ang ++x, pagkatapos ang x++
operator precedence|the order in which operators run, such as * before +|ayos ng pagtakbo ng operator, gaya ng * bago ang +
~logical and bitwise operators|two groups: logical work on true and false, bitwise on each bit|dalawang grupo: true at false ang logical, bawat bit ang bitwise
a comparison operator|a sign such as < or != that gives true or false|tandang gaya ng < o != na nagbibigay ng true o false
a code block|lines of code grouped to run together|mga linya ng code na magkakasamang tumatakbo
a guard clause|an early return that handles bad cases first|maagang return na humahawak muna sa masamang kaso
a counter variable|a variable that keeps count inside a loop|variable na nagbibilang sa loob ng loop
an accumulator variable|a variable that builds up a total in a loop|variable na nag-iipon ng total sa loop
a flag variable|a true or false variable that records if something happened|variable na true o false na nagtatala kung may nangyari
an enum|a type with a fixed list of named values|type na may takdang listahan ng pangalan
a namespace|a container that keeps names from clashing|lalagyan para hindi magkabanggaan ang mga pangalan
generics in programming|types and functions that work with any type you choose|type at function na gumagana sa anumang piling type
type annotations|notes that state the type of a variable or result|tala na nagsasabi ng type ng variable o resulta
null safety|a language feature that makes you handle missing values before running|feature ng wika na pinahahawakan ang kawalan ng value bago tumakbo
~widgets and state in Flutter|two ideas: widgets describe the screen, state is the data that can change it|dalawang ideya: naglalarawan ng screen ang widget, datos na nagpapabago rito ang state
the widget tree|the nested structure of all widgets on a Flutter screen|magkakapatong na ayos ng lahat ng widget sa Flutter screen
an event listener|code that waits for a click, key press or other event|code na naghihintay ng click, pindot o ibang event
the event loop|the cycle that runs waiting tasks one at a time in JavaScript and Dart|siklo na isa-isang nagpapatakbo ng naghihintay na gawain sa JavaScript at Dart
callback hell|many callbacks nested so deeply that code is hard to read|sobrang patong-patong na callback na mahirap basahin
hoisting in JavaScript|moving declarations to the top of their scope before code runs|paglipat ng deklarasyon sa tuktok ng scope bago tumakbo ang code
the DOM tree|the page as a tree of elements that JavaScript can change|pahina bilang puno ng element na nababago ng JavaScript
event bubbling|an event moving from the clicked element up to its parents|pag-akyat ng event mula sa pinindot papunta sa magulang nito
a JavaScript module|a file that shares code with export and import|file na nagbabahagi ng code gamit ang export at import
minimum SDK version|the oldest Android version an app supports|pinakalumang Android na sinusuportahan ng app
target SDK version|the Android version an app is built and tested for|Android version na pinaggawaan at tinest ng app
app signing|marking an app with a private key to prove who made it; losing the key can block updates|paglalagay ng private key sa app para patunayan ang gumawa; puwedeng hindi na maka-update kapag nawala
an Android manifest|the file that lists an app's name, screens and permissions|file na naglilista ng pangalan, screen at permission ng app
~debug and release builds|two versions of an app: debug is for testing, release is fast and signed for users|dalawang bersyon ng app: pang-test ang debug, mabilis at signed para sa user ang release
code obfuscation|renaming parts of code so it is harder to read by others|pagpapalit ng pangalan sa code para mahirap basahin ng iba
cross-platform development|writing one code base for several systems|iisang code para sa ilang system
embedded programming|writing code for devices such as appliances and cars|pagsulat ng code para sa device gaya ng appliance at sasakyan
an Arduino sketch|a program for an Arduino board, with setup() and loop()|program para sa Arduino board, may setup() at loop()
game loop|the cycle of reading input, updating and drawing many times a second|siklo ng pagbasa ng input, pag-update at pagguhit nang maraming beses bawat segundo
collision detection in games|checking if two game objects touch|pagsuri kung nagdikit ang dalawang bagay sa laro
delta time|the time since the last frame, used to keep motion even|oras mula sa huling frame, pampantay ng galaw
a sprite in games|a 2D picture that moves in a game|2D na larawang gumagalaw sa laro
a scene in Godot|a reusable group of nodes saved together|grupo ng node na naka-save at nagagamit muli
a node in Godot|the basic building part of a Godot game|pangunahing bahagi ng laro sa Godot
a signal in Godot|a message a node sends when something happens|mensaheng ipinapadala ng node kapag may nangyari
""", 'ACRONYMS': """
AST|Abstract Syntax Tree|code shown as a tree of its parts|code bilang puno ng mga bahagi
FP sa programming|Functional Programming|building programs from pure functions|paggawa ng program mula sa pure function
DSL sa programming|Domain-Specific Language|a small language for one kind of task|maliit na wika para sa isang uri ng gawain
EOF|End Of File|the mark that a file has no more data|tanda na wala nang datos ang file
UTF-8|Unicode Transformation Format, 8-bit|the most common way to store text of all languages|pinakakaraniwang imbak ng teksto ng lahat ng wika
"""}

TE8 = {'GLOSS': """
a singly linked list|a linked list where nodes point only forward|linked list na pasulong lang ang turo
~a tree and a graph in programming|two linked structures: a tree has one root and no loops, a graph can link anything|dalawang magkakaugnay na estruktura: may isang ugat at walang loop ang tree, kahit ano ang ugnay sa graph
~a binary tree and a binary search tree|two trees: any with at most two children, and one that also keeps values in order|dalawang tree: hanggang dalawang anak, at ang isa ay may ayos pa ang value
a complete binary tree|a binary tree filled level by level from the left|binary tree na napupuno nang antas-antas mula kaliwa
a full binary tree|a binary tree where every node has zero or two children|binary tree na zero o dalawa ang anak ng bawat node
the lowest common ancestor|the deepest node that has both given nodes under it|pinakamalalim na node na nasa ilalim ang dalawang node
tree rotation|a small rearrangement that keeps a search tree balanced|maliit na pag-aayos para manatiling balanse ang search tree
a k-d tree|a tree that organizes points in space for nearest searches|tree na nag-aayos ng punto sa espasyo para sa pinakamalapit
a quadtree|a tree that splits a flat area into four parts again and again|tree na paulit-ulit na hinahati sa apat ang lugar
a suffix array|a sorted list of all endings of a text, used for fast searching|nakaayos na listahan ng lahat ng dulo ng teksto, para sa mabilis na hanap
a sparse matrix|a matrix that is mostly zeros and can be stored compactly|matrix na karamihan ay zero at naiimbak nang siksik
a strongly connected component|a group in a directed graph where each point can reach the others|grupo sa directed graph na naaabot ng bawat punto ang iba
graph coloring|giving colors so linked points never match|pagkulay para hindi magkapareho ang magkaugnay na punto
an Eulerian path|a route that uses every edge exactly once|rutang gumagamit ng bawat edge nang isang beses
a Hamiltonian path|a route that visits every point exactly once|rutang bumibisita sa bawat punto nang isang beses
maximum flow|the most that can pass through a network from start to end|pinakamaraming makakadaan sa network mula simula hanggang dulo
a pivot in quicksort|the value used to split items into smaller and larger|value na ginagamit sa paghati ng item sa mas maliit at mas malaki
an inversion in sorting|a pair of items that are in the wrong order|pares ng item na mali ang ayos
external sorting|sorting data too big for memory by using files|pag-sort ng datos na hindi kasya sa memory gamit ang file
~a subarray and a subsequence|two parts of a list: a subarray is unbroken, a subsequence may skip items|dalawang bahagi ng list: tuloy-tuloy ang subarray, puwedeng lumaktaw ang subsequence
the longest common subsequence|the longest ordered set of items found in two sequences, used by diff tools|pinakamahabang nakaayos na item na nasa dalawang sequence, gamit ng diff
the coin change problem|finding the fewest coins that make an amount|paghahanap ng pinakakaunting baryang bubuo sa halaga
a permutation in programming|one ordering of a set of items; n items have n! of them|isang ayos ng mga item; n! ang bilang sa n na item
~permutations and combinations in programming|two counts: order matters in permutations, not in combinations|dalawang bilang: mahalaga ang ayos sa permutation, hindi sa combination
a lookup table|precomputed answers read by index instead of calculated|nakahandang sagot na binabasa sa index sa halip na kuwentahin
lazy evaluation|computing a value only when it is needed|pagkuwenta ng value kapag kailangan lang
a checksum algorithm|a short computed value used to detect changed data|maikling value na gamit para malaman kung nagbago ang datos
a pseudo-random number generator|a formula that makes numbers that look random from a seed|formula na gumagawa ng numerong mukhang random mula sa seed
a seed in programming|the starting value of a random generator; the same one repeats the same numbers|simulang value ng random generator; pareho ang numero kapag pareho ito
"""}

TE9 = {'GLOSS': """
~a schema and a table|two levels: a schema groups and describes tables, a table holds rows|dalawang antas: iginugrupo ng schema ang table, may row ang table
~a clustered and a non-clustered index|two indexes: one sets the order of the rows, the other is a separate list that points to them|dalawang index: isa ang nagtatakda ng ayos ng row, hiwalay na listahan ang isa
~COUNT(*) and COUNT(column)|two counts: the first counts all rows, the second skips nulls|dalawang bilang: lahat ng row ang una, nilalaktawan ang null ng ikalawa
~a view and a table|two things you can query: a table stores rows, a view is a saved query|dalawang nake-query: nag-iimbak ng row ang table, naka-save na query ang view
~a stored procedure and a function in SQL|two saved routines: a function returns a value inside queries, a procedure runs steps|dalawang naka-save na routine: nagbabalik ng value ang function, nagpapatakbo ng hakbang ang procedure
~MySQL and PostgreSQL|two free relational databases: MySQL is simple and common on web hosts, PostgreSQL has richer types and stricter rules|dalawang libreng relational database: simple at karaniwan sa web host ang MySQL, mas maraming type at mas istrikto ang PostgreSQL
~SQLite and MySQL|two databases: SQLite is one file inside an app, MySQL is a server for many users|dalawang database: isang file sa loob ng app ang SQLite, server para sa maraming user ang MySQL
a covering index|an index that holds every column a query needs|index na nasa loob na ang lahat ng column na kailangan ng query
a composite index|an index on two or more columns, useful from the leftmost column on|index sa dalawa o higit pang column, gumagana mula sa pinakakaliwa
the isolation level|a setting for how much transactions can see of each other|setting kung gaano nakikita ng mga transaction ang isa't isa
a phantom read|new rows appearing when the same query runs again in a transaction|bagong row na lumilitaw kapag inulit ang query sa transaction
write-ahead logging|recording changes in a log before the main file, so a crash can be repaired|pagtatala muna ng pagbabago sa log bago ang pangunahing file, para maayos kapag nag-crash
an upsert|inserting a row, or updating it if it already exists|pagdagdag ng row, o pag-update kung mayroon na
a bulk insert|adding many rows in one step, much faster than one by one|sabay na pagdagdag ng maraming row, mas mabilis kaysa isa-isa
pagination in databases|returning results page by page|pagbabalik ng resulta nang pahina-pahina
a data model|a plan of what data exists and how it relates|plano kung anong datos ang mayroon at paano magkakaugnay
an attribute in databases|a property of a thing, stored as a column|katangian ng isang bagay na nakaimbak bilang column
a weak entity|something that cannot be identified without its parent record|bagay na hindi makilala kung wala ang magulang na rekord
a lookup table in databases|a small table of fixed choices, such as order status|maliit na table ng nakapirming pagpipilian, gaya ng order status
a UUID as a key|a long random ID that can be made without asking the database|mahabang random na ID na nagagawa nang hindi tinatanong ang database
a data warehouse fact table|the central table of measured events, such as sales|gitnang table ng nasusukat na pangyayari, gaya ng benta
a dimension table|a table that describes facts, such as dates or products|table na naglalarawan sa fact, gaya ng petsa o produkto
database normalization levels|steps from first to third normal form and beyond that remove repeated data|mga hakbang mula first hanggang third normal form na nag-aalis ng ulit na datos
""", 'CODE': """
SQL|DENSE_RANK()|ranks rows without gaps after ties|nira-rank ang row nang walang puwang pagkatapos ng tabla|DENSE_RANK() OVER (ORDER BY score DESC)
SQL|LEAD()|reads a value from the next row|binabasa ang value ng kasunod na row|LEAD(sales) OVER (ORDER BY month)
SQL|NTILE()|splits ordered rows into equal groups|hinahati ang nakaayos na row sa pantay na grupo|NTILE(4) OVER (ORDER BY score)
SQL|LENGTH()|gives the number of characters in a text|ibinibigay ang bilang ng character sa text|SELECT LENGTH(name) FROM users;
SQL|REPLACE()|swaps part of a text for another|pinapalitan ang bahagi ng text|SELECT REPLACE(phone, '-', '') FROM users;
SQL|ABS()|gives the value without its minus sign|ibinibigay ang value nang walang minus|SELECT ABS(-5);
SQL|NULLIF()|returns null when two values are equal, handy against division by zero|null ang balik kapag pareho ang dalawang value, panlaban sa hati sa zero|SELECT total / NULLIF(n, 0) FROM t;
SQL|GROUP_CONCAT()|joins the values of a group into one text in MySQL and SQLite|pinagdudugtong ang value ng grupo sa MySQL at SQLite|SELECT GROUP_CONCAT(name) FROM users;
SQL|the ANY operator|is true if a comparison holds for at least one value of a subquery|totoo kung pasado sa kahit isang value ng subquery|WHERE price > ANY (SELECT price FROM b)
SQL|USING in a join|joins on a column with the same name in both tables|nagdudugtong sa column na pareho ang pangalan|FROM a JOIN b USING (id)
SQLite|strftime()|formats dates in SQLite|nagpo-format ng petsa sa SQLite|SELECT strftime('%Y', 'now');
SQLite|the ON CONFLICT clause|says what to do when a row already exists|sinasabi ang gagawin kapag may ganoong row na|INSERT INTO t (id, n) VALUES (1, 5) ON CONFLICT(id) DO UPDATE SET n = 5;
MongoDB|updateOne()|changes the first document that matches|binabago ang unang document na tugma|db.users.updateOne({name: "Ana"}, {$set: {age: 21}})
MongoDB|deleteOne()|removes the first document that matches|binubura ang unang document na tugma|db.users.deleteOne({name: "Ana"})
"""}

TE10 = {'GLOSS': """
~a commit and a push|two steps: a commit saves on your computer, a push sends it to the server|dalawang hakbang: nagse-save sa computer ang commit, nagpapadala sa server ang push
~a fork and a branch|two ways to split off work: a fork is a separate copy of the repository, a branch lives inside it|dalawang paghihiwalay ng gawa: hiwalay na kopya ang fork, nasa loob ng repository ang branch
a fast-forward merge|a merge that only moves the branch forward because nothing else changed|merge na iniusog lang ang branch dahil walang ibang nagbago
squashing commits|combining several commits into one|pagsasama ng ilang commit sa isa
a detached HEAD|being on a commit instead of a branch; make a branch before you work|nasa commit sa halip na branch; gumawa muna ng branch bago gumawa
a Git submodule|a repository placed inside another one|repository na nasa loob ng isa pa
Git LFS|Large File Storage, an add-on that keeps big files outside normal history|Large File Storage, dagdag na nag-iingat ng malalaking file sa labas ng karaniwang history
a Git hook|a script that runs at certain moments, such as before a commit|script na tumatakbo sa takdang sandali, gaya ng bago mag-commit
a protected branch|a branch that needs review or tests before changes go in|branch na kailangan ng review o test bago mabago
a stale branch|a branch nobody has updated for a long time|branch na matagal nang walang update
a GitHub release|a packaged version of a project with notes and files|naka-package na bersyon ng project na may tala at file
a GitHub gist|a quick way to share one snippet of code|mabilis na paraan ng pagbabahagi ng piraso ng code
a GitHub star|a bookmark that also shows a project is liked|bookmark na nagpapakita ring gusto ang project
a CODEOWNERS file|a list of who must review which parts of a project|listahan kung sino ang dapat mag-review ng bawat bahagi
a monorepo|one repository that holds many projects|iisang repository na maraming project ang laman
trunk-based development|working in very short branches merged to main often|paggawa sa napakaikling branch na madalas i-merge sa main
Gitflow|a branching plan with main, develop, feature and release branches|plano ng branch na may main, develop, feature at release
~functional and non-functional requirements|two kinds: what a system must do, and how well it must do it|dalawang uri: ano ang dapat gawin ng system, at gaano kahusay
acceptance criteria|the conditions a feature must meet to be accepted|mga kondisyong dapat matugunan para tanggapin ang feature
story points|a rough score of how hard a task is|tantiyang score kung gaano kahirap ang gawain
a sprint retrospective|a meeting about what went well and what to improve|pulong tungkol sa naging maayos at dapat pahusayin
a Scrum Master|the person who helps the team follow Scrum and removes obstacles|taong tumutulong sa team na sundin ang Scrum at nag-aalis ng hadlang
a product owner|the person who decides what the team builds first|taong nagpapasya kung ano ang unang gagawin ng team
scope creep|a project growing with extra requests until it is late|paglaki ng project dahil sa dagdag na hiling hanggang mahuli
a proof of concept|a small trial that shows an idea can work|maliit na pagsubok na nagpapakitang gagana ang ideya
~black-box and white-box testing|two views: testing without seeing the code, or with it|dalawang tingin: pag-test nang hindi nakikita ang code, o nakikita
smoke testing|a quick check that the main parts run at all|mabilis na pagsuri kung tumatakbo ang pangunahing bahagi
load testing|checking how a system behaves with many users|pagsuri sa kilos ng system kapag marami ang user
a test case|steps, input and expected result for one check|hakbang, input at inaasahang resulta ng isang pagsusuri
a bug report|a note with steps to repeat a problem, what happened and what was expected|tala na may hakbang para maulit ang problema, ano ang nangyari at inaasahan
logging in software|recording what a program does so problems can be traced|pagtatala ng ginagawa ng program para matunton ang problema
software documentation|written help on how code or an app works|nakasulat na tulong kung paano gumagana ang code o app
a deprecated feature|a feature still working but planned for removal|feature na gumagana pa pero nakatakdang alisin
backward compatibility|new versions still working with old data or code|gumagana pa ang bagong bersyon sa lumang datos o code
a breaking change|an update that makes old code stop working|update na nagpapahinto sa lumang code
a release candidate|a version that will be final if no serious bug is found|bersyong magiging pinal kung walang malubhang bug
"""}
