"""H6+3 — Tech & IT: data structures at algorithms (te8). Binabasa ng gen_tech.py.

ALGOS: pangalan (walang "algorithm")|EN|TL|bilis (Big O)|tala EN|tala TL
COSTS: estruktura|gawain EN|gawain TL|Big O|dahilan EN|dahilan TL
"""

ALGOS = """
linear search|checks each item from the start until it finds the target|isa-isang sinusuri ang item mula simula hanggang makita ang hanap|O(n)|It works on unsorted data.|Gumagana kahit hindi nakaayos ang datos.
binary search|looks at the middle of sorted data and throws away half each time|tinitingnan ang gitna ng nakaayos na datos at itinatapon ang kalahati bawat beses|O(log n)|The data must be sorted first.|Dapat nakaayos muna ang datos.
jump search|skips ahead in blocks through sorted data, then checks one block item by item|tumatalon nang bloke-bloke sa nakaayos na datos, saka sinusuri ang isang bloke|O(√n)|The usual block size is the square root of n.|Square root ng n ang karaniwang laki ng bloke.
interpolation search|guesses where a value should be in sorted, evenly spread data|hinuhulaan ang puwesto ng value sa nakaayos at pantay na datos|O(log log n) on average, O(n) at worst|It is like opening a dictionary near the right letter.|Parang pagbukas ng diksiyonaryo malapit sa tamang letra.
exponential search|doubles its range until it passes the target, then uses binary search|dinodoble ang saklaw hanggang malampasan ang hanap, saka binary search|O(log n)|It helps when the length is unknown.|Bagay kapag hindi alam ang haba.
bubble sort|swaps neighbors that are out of order until nothing moves|pinagpapalit ang magkatabing mali ang ayos hanggang wala nang gumalaw|O(n²)|It is easy to learn but slow.|Madaling aralin pero mabagal.
selection sort|finds the smallest remaining item and puts it next in line|hinahanap ang pinakamaliit na natitira at inilalagay sa kasunod na puwesto|O(n²)|It makes few swaps.|Kaunti ang pagpapalit nito.
insertion sort|takes each item and slides it into place among the sorted ones|kinukuha ang bawat item at isinisingit sa tamang puwesto|O(n²), near O(n) if almost sorted|It works like arranging playing cards in your hand.|Parang pag-aayos ng baraha sa kamay.
merge sort|splits the list in half, sorts each half and merges them|hinahati ang list, inaayos ang bawat kalahati at pinagsasama|O(n log n)|It is stable but needs extra memory.|Stable ito pero kailangan ng dagdag na memory.
quicksort|picks a pivot and splits items into smaller and larger groups|pumipili ng pivot at hinahati ang item sa mas maliit at mas malaki|O(n log n) on average, O(n²) at worst|Tony Hoare devised it around 1960.|Ginawa ito ni Tony Hoare noong mga 1960.
heapsort|builds a heap and removes the largest item again and again|gumagawa ng heap at paulit-ulit na inaalis ang pinakamalaki|O(n log n)|It needs almost no extra memory.|Halos walang dagdag na memory.
counting sort|counts how many times each value appears, then writes them in order|binibilang kung ilang beses lumabas ang bawat value, saka isinusulat nang ayos|O(n + k)|It suits whole numbers in a small range k.|Bagay sa buong numero na maliit ang saklaw na k.
radix sort|sorts numbers digit by digit|inaayos ang numero nang digit por digit|O(d(n + k))|Here d is the number of digits.|Bilang ng digit ang d.
bucket sort|spreads items into buckets, sorts each and joins them|ipinamamahagi ang item sa mga bucket, inaayos at pinagdudugtong|O(n + k) on average|It is best when values are evenly spread.|Mahusay kapag pantay ang kalat ng value.
shell sort|does insertion sort on items far apart, then closer and closer|insertion sort sa magkakalayong item, saka palapit nang palapit|between O(n log n) and O(n²), depending on the gaps|Donald Shell published it in 1959.|Inilathala ito ni Donald Shell noong 1959.
Timsort|mixes merge sort and insertion sort, using runs already in order|pinaghahalo ang merge sort at insertion sort, gamit ang mga bahaging nakaayos na|O(n log n)|Tim Peters wrote it for Python in 2002.|Isinulat ito ni Tim Peters para sa Python noong 2002.
bogosort|shuffles items at random until they happen to be sorted|sina-shuffle nang random hanggang magkataong nakaayos|O(n × n!) on average|It is a joke that shows how bad an algorithm can be.|Biro ito na nagpapakita kung gaano kapangit ang algorithm.
breadth-first search|visits a graph level by level using a queue|binibisita ang graph nang antas-antas gamit ang queue|O(V + E)|It finds the shortest path when all edges count the same.|Nahahanap nito ang pinakamaikling daan kapag pantay ang bigat ng edge.
depth-first search|follows one path as far as it can, then backs up|sinusundan ang isang daan hanggang dulo, saka bumabalik|O(V + E)|It uses a stack or recursion.|Gumagamit ng stack o recursion.
Dijkstra's|finds the shortest paths from one point when no edge is negative|hinahanap ang pinakamaikling daan mula sa isang punto kapag walang negatibong edge|O((V + E) log V) with a heap|Map apps build on this idea.|Dito nakabatay ang map app.
Bellman-Ford|finds shortest paths even with negative edges and detects negative cycles|hinahanap ang pinakamaikling daan kahit may negatibong edge at nakikita ang negatibong cycle|O(V × E)|It is slower than Dijkstra's method.|Mas mabagal ito kaysa Dijkstra.
Floyd-Warshall|finds the shortest path between every pair of points|hinahanap ang pinakamaikling daan sa bawat pares ng punto|O(V³)|It suits small, dense graphs.|Bagay sa maliit at siksik na graph.
A* search|finds a path using the cost so far plus a guess of what remains|naghahanap ng daan gamit ang gastos na at hula sa natitira|depends on the guess used|Games use it to move characters around walls.|Gamit sa laro para makaiwas sa pader ang karakter.
Kruskal's|builds a minimum spanning tree by adding the cheapest edge that makes no loop|gumagawa ng minimum spanning tree sa pagdagdag ng pinakamurang edge na walang loop|O(E log E)|It uses a union-find structure.|Gumagamit ng union-find.
Prim's|grows a minimum spanning tree from one point, taking the cheapest link each time|pinalalaki ang minimum spanning tree mula sa isang punto, pinakamurang ugnay bawat beses|O(E log V) with a heap|It suits dense graphs.|Bagay sa siksik na graph.
topological sort|orders tasks so each comes after the ones it depends on|inaayos ang gawain para mauna ang kailangan ng iba|O(V + E)|It works only when there is no cycle.|Gumagana lang kung walang cycle.
Euclid's|finds the greatest common divisor by repeated remainders|hinahanap ang GCD sa paulit-ulit na remainder|O(log n)|It dates from about 300 BC.|Mula pa noong mga 300 BC.
the sieve of Eratosthenes|lists primes by crossing out multiples|inililista ang prime sa pag-ekis ng multiple|O(n log log n)|It is over two thousand years old.|Mahigit dalawang libong taon na ito.
KMP string search|finds a word in text without rechecking matched letters|naghahanap ng salita sa text nang hindi inuulit ang nasuri na|O(n + m)|KMP stands for Knuth, Morris and Pratt.|Knuth, Morris at Pratt ang KMP.
Rabin-Karp|compares hashes of text pieces to find a pattern|inihahambing ang hash ng piraso ng text para mahanap ang pattern|O(n + m) on average|It is handy for finding copied text.|Bagay sa paghahanap ng kinopyang text.
Huffman coding|gives short codes to common symbols to shrink data|maikling code sa madalas na simbolo para lumiit ang datos|O(n log n)|ZIP and JPEG use it.|Gamit ito sa ZIP at JPEG.
Kadane's|finds the largest sum of a run of neighbors in one pass|hinahanap ang pinakamalaking kabuuan ng magkakatabi sa isang daan|O(n)|It keeps the best sum ending at each spot.|Tinatandaan ang pinakamataas na kabuuan sa bawat puwesto.
the Fisher-Yates shuffle|mixes a list fairly by swapping each item with a random remaining one|patas na hinahalo ang list sa pagpalit ng item sa random na natitira|O(n)|Every order is equally likely.|Pantay ang tsansa ng bawat ayos.
PageRank|scores web pages by the links that point to them|nagbibigay ng score sa web page ayon sa link na nakaturo rito|grows with the number of links|Larry Page and Sergey Brin built Google on it.|Dito itinayo nina Larry Page at Sergey Brin ang Google.
quickselect|finds the k-th smallest item without sorting everything|hinahanap ang ika-k na pinakamaliit nang hindi inaayos lahat|O(n) on average|It borrows the pivot idea of quicksort.|Hiram ang ideya ng pivot sa quicksort.
flood fill|spreads from one cell to all connected cells of the same kind|kumakalat mula sa isang cell papunta sa magkakadikit na kapareho|O(n)|The paint bucket tool works this way.|Ganito gumagana ang paint bucket.
"""

COSTS = """
an array|reading an item by index|pagbasa ng item gamit ang index|O(1)|the address is computed directly|direktang nakukuwenta ang address
an array|inserting at the front|pagsingit sa unahan|O(n)|every other item must shift|kailangang umusog ang lahat ng iba
an array|searching for a value when unsorted|paghahanap ng value kapag hindi nakaayos|O(n)|each item may need checking|maaaring suriin ang bawat item
a dynamic array|adding an item at the end|pagdagdag ng item sa dulo|O(1) on average|space is grown only once in a while|paminsan-minsan lang nagpapalaki ng espasyo
a linked list|inserting at the front|pagsingit sa unahan|O(1)|only one or two links change|isa o dalawang link lang ang nababago
a linked list|reaching the item at a position|pagpunta sa item sa isang puwesto|O(n)|you must follow links from the start|kailangang sundan ang link mula simula
a stack|pushing or popping|push o pop|O(1)|work happens only at the top|sa ibabaw lang gumagalaw
a queue|adding or removing|pagdagdag o pag-alis|O(1)|work happens only at the ends|sa mga dulo lang gumagalaw
a hash table|looking up a key|paghahanap ng key|O(1) on average, O(n) at worst|the hash points close to the item|itinuturo ng hash ang puwesto
a balanced search tree|searching, inserting or deleting|paghahanap, pagsingit o pagbura|O(log n)|each step drops half of the tree|kalahati ng tree ang natatanggal bawat hakbang
an unbalanced search tree|searching at worst|paghahanap sa pinakamasamang kaso|O(n)|it can turn into one long chain|puwede itong maging isang mahabang kadena
a binary heap|reading the smallest or largest item|pagbasa ng pinakamaliit o pinakamalaki|O(1)|it always sits at the root|lagi itong nasa ugat
a binary heap|inserting an item|pagsingit ng item|O(log n)|the item climbs one level at a time|isa-isang antas ang akyat ng item
a trie|looking up a word|paghahanap ng salita|O(m), where m is the word length|one step per letter|isang hakbang bawat letra
a Python set|checking if an item is inside|pagsuri kung nasa loob ang item|O(1) on average|sets are hash tables|hash table ang set
a Python list|checking if an item is inside|pagsuri kung nasa loob ang item|O(n)|it looks one by one|isa-isa ang tingin
an adjacency matrix|checking if two points are linked|pagsuri kung magkaugnay ang dalawang punto|O(1)|it is a table lookup|pagtingin lang sa table
a union-find structure|joining or finding groups|pagsama o paghanap ng grupo|almost O(1)|paths are shortened as you go|umiikli ang daan habang ginagamit
"""

GLOSS = """
a data structure|a way to arrange data so it is easy to use, such as a list or tree|paraan ng pag-aayos ng datos para madaling gamitin, gaya ng list o tree
an abstract data type|a description of what a structure can do, without saying how it is built|paglalarawan ng kayang gawin ng estruktura, hindi kung paano ginawa
~a data structure and an algorithm|two partners: the structure holds the data, the algorithm is the steps that work on it|magkatuwang: hawak ng data structure ang datos, algorithm ang mga hakbang na gumagawa rito
an algorithm|a clear list of steps that solves a problem and ends|malinaw na listahan ng hakbang na lumulutas sa problema at may katapusan
an array in programming|a row of items stored side by side and reached by number|hanay ng item na magkakatabi at naaabot gamit ang numero
a two-dimensional array|an array of rows and columns, like a grid|array na may row at column, parang grid
a dynamic array|an array that grows by itself when it gets full, like a Python list|array na kusang lumalaki kapag puno, gaya ng list sa Python
a matrix in programming|a grid of numbers stored in rows and columns|grid ng numero na nasa row at column
a jagged array|an array of arrays with different lengths|array ng mga array na iba-iba ang haba
a linked list|a chain of nodes where each one points to the next|kadena ng node na nakaturo sa kasunod
a doubly linked list|a linked list whose nodes point both forward and back|linked list na nakaturo ang node pasulong at pabalik
a circular linked list|a linked list whose last node points back to the first|linked list na ang huling node ay nakaturo sa una
~an array and a linked list|two ways to store a row of items: arrays jump to any position fast, linked lists add at the front fast|dalawang imbakan ng hanay: mabilis tumalon sa puwesto ang array, mabilis magdagdag sa unahan ang linked list
a node in data structures|one unit that holds a value and links to others|isang yunit na may value at ugnay sa iba
a head pointer|the link to the first node of a linked list|ugnay sa unang node ng linked list
a stack in programming|a pile where the last item in is the first out, like plates|patong na ang huling pumasok ang unang lumalabas, gaya ng plato
a queue in programming|a line where the first item in is the first out|pila na ang unang pumasok ang unang lumalabas
~a stack and a queue|two orders: a stack takes the newest item first, a queue takes the oldest first|dalawang ayos: pinakabago ang una sa stack, pinakaluma ang una sa queue
a priority queue|a queue that serves the most important item first|pila na inuuna ang pinakamahalagang item
a deque|a queue you can add to or remove from at both ends|pila na puwedeng dagdagan o bawasan sa magkabilang dulo
a circular buffer|a fixed-size queue that wraps around and reuses space|queue na may takdang laki na umiikot at inuulit ang espasyo
a hash table|a structure that uses a hash of the key to jump to its value|estrukturang gumagamit ng hash ng key para tumalon sa value
a hash function|a function that turns any data into a number of fixed size|function na ginagawang numerong may takdang laki ang datos
a hash collision|when two keys land in the same slot of a hash table|kapag napunta sa iisang puwesto ng hash table ang dalawang key
separate chaining|handling collisions by keeping a small list in each slot|paghawak ng collision sa paglalagay ng maliit na list sa bawat puwesto
open addressing|handling collisions by looking for another free slot|paghawak ng collision sa paghanap ng ibang bakanteng puwesto
the load factor of a hash table|items divided by slots; a high one makes the table slower|item hati sa puwesto; bumabagal ang table kapag mataas
a Bloom filter|a small structure that says an item is maybe in or surely not in a set|maliit na estrukturang nagsasabing baka nasa set o tiyak na wala
a tree in data structures|nodes branching from one root, with no loops|mga node na sumasanga mula sa isang ugat, walang loop
the root of a tree in data structures|the top node, the only one without a parent|node sa tuktok, ang tanging walang magulang
a leaf node|a tree node with no children|node ng tree na walang anak
the height of a tree in data structures|the number of steps from the root to its farthest leaf|bilang ng hakbang mula ugat hanggang pinakamalayong dahon
a subtree|a node together with everything under it|node kasama ang lahat ng nasa ilalim nito
a binary tree|a tree where each node has at most two children|tree na hanggang dalawa ang anak ng bawat node
a binary search tree|a binary tree with smaller values on the left and larger on the right|binary tree na nasa kaliwa ang mas maliit at nasa kanan ang mas malaki
a balanced tree|a tree kept short so searches stay fast|tree na pinananatiling mababa para mabilis ang paghahanap
an AVL tree|a search tree that rebalances when two sides differ by more than one level|search tree na nag-aayos kapag lampas isang antas ang agwat ng dalawang panig
a red-black tree|a search tree that colors nodes to stay roughly balanced|search tree na kinukulayan ang node para manatiling halos balanse
a B-tree|a wide, balanced tree used by databases and file systems|malapad at balanseng tree na gamit ng database at file system
a trie data structure|a tree that stores words letter by letter, used for autocomplete|tree na nag-iimbak ng salita nang letra por letra, gamit sa autocomplete
a heap data structure|a tree where each parent is larger, or smaller, than its children|tree na mas malaki, o mas maliit, ang magulang kaysa anak
~a min-heap and a max-heap|two kinds of heap: the smallest item on top, or the largest|dalawang uri ng heap: pinakamaliit ang nasa tuktok, o pinakamalaki
a segment tree|a tree that answers range questions, such as the sum from item 3 to 9|tree na sumasagot ng tanong sa saklaw, gaya ng kabuuan mula item 3 hanggang 9
a Fenwick tree|a compact structure for running totals that change|siksik na estruktura para sa running total na nagbabago
a skip list|a linked list with express lanes that speed up searching|linked list na may mabilis na linya para bilisan ang paghahanap
a disjoint set|a structure that tracks which items are in the same group|estrukturang nagbabantay kung sino ang magkakagrupo
tree traversal|visiting every node of a tree in some order|pagbisita sa bawat node ng tree sa isang ayos
inorder traversal|left side, node, then right side; it lists a search tree in order|kaliwa, node, saka kanan; nakaayos ang labas sa search tree
preorder traversal|node first, then left and right|node muna, saka kaliwa at kanan
postorder traversal|left and right first, node last|kaliwa at kanan muna, huli ang node
level-order traversal|visiting a tree row by row from the top|pagbisita sa tree nang hanay-hanay mula taas
a graph in computer science|points joined by lines, such as cities and roads|mga puntong pinag-uugnay ng linya, gaya ng lungsod at kalsada
~a vertex and an edge|parts of a graph: a vertex is a point, an edge is the link between two|bahagi ng graph: vertex ang punto, edge ang ugnay ng dalawa
~directed and undirected graphs|two kinds: links with one direction, or links that go both ways|dalawang uri: may isang direksiyon ang ugnay, o parehong direksiyon
a weighted graph|a graph whose edges have a cost, like distance|graph na may halaga ang edge, gaya ng distansiya
an adjacency list|a graph stored as a list of neighbors for each point|graph na nakaimbak bilang listahan ng kapitbahay ng bawat punto
an adjacency matrix|a graph stored as a table showing which points are linked|graph na nakaimbak bilang table ng magkakaugnay na punto
a cycle in a graph|a path that returns to where it started|daan na bumabalik sa pinagsimulan
a directed acyclic graph|a one-way graph with no cycles, used for task order|graph na isang direksiyon at walang cycle, gamit sa ayos ng gawain
a minimum spanning tree|the cheapest set of links that connects every point|pinakamurang mga ugnay na nagkokonekta sa lahat ng punto
a connected graph|a graph where every point can reach every other|graph na naaabot ng bawat punto ang lahat
a bipartite graph|a graph whose points split into two groups with links only across them|graph na nahahati sa dalawang grupo at sa pagitan lang nila ang ugnay
Big O notation|a way to say how work grows as the input grows|paraan ng pagsabi kung paano lumalaki ang gawain habang lumalaki ang input
time complexity|how the number of steps grows with input size|kung paano dumadami ang hakbang ayon sa laki ng input
space complexity|how much extra memory an algorithm needs as input grows|kung gaano karaming dagdag na memory ang kailangan habang lumalaki ang input
constant time|O(1): the work stays the same however large the input is|O(1): pareho ang gawain gaano man kalaki ang input
logarithmic time|O(log n): doubling the input adds only one step|O(log n): isang hakbang lang ang dagdag kapag dinoble ang input
linear time|O(n): twice the input takes twice the work|O(n): dobleng input, dobleng gawain
linearithmic time|O(n log n): the usual speed of good sorting methods|O(n log n): karaniwang bilis ng mahusay na sorting
quadratic time|O(n²): twice the input takes four times the work, typical of nested loops|O(n²): dobleng input, apat na beses na gawain, karaniwan sa nested loop
exponential time|O(2ⁿ): one more item doubles the work|O(2ⁿ): dumodoble ang gawain sa bawat dagdag na item
factorial time|O(n!): trying every possible order; hopeless beyond small inputs|O(n!): pagsubok sa bawat posibleng ayos; hindi kaya kapag lumaki
~best, average and worst case|three views of speed: the luckiest input, the typical one and the hardest one|tatlong tingin sa bilis: pinakamasuwerte, karaniwan at pinakamahirap na input
amortized time|the average cost per step over many steps|average na gastos bawat hakbang sa maraming hakbang
the space-time tradeoff|using more memory to run faster, or the reverse|paggamit ng dagdag na memory para bumilis, o kabaligtaran
a stable sort|a sort that keeps equal items in their original order|sort na pinananatili ang orihinal na ayos ng magkapareho
an in-place algorithm|one that changes data directly with little extra memory|algorithm na direktang binabago ang datos na halos walang dagdag na memory
a comparison sort|a sort that only compares items; none can beat n log n at worst|sort na paghahambing lang ang gamit; walang mas mabilis sa n log n sa pinakamasama
a brute-force algorithm|one that tries every possibility|algorithm na sinusubok ang lahat ng posibilidad
divide and conquer|splitting a problem into smaller ones, solving them and joining the answers|paghati ng problema, paglutas sa bawat isa at pagsama ng sagot
dynamic programming|saving answers to small problems so they are not solved again|pag-save ng sagot sa maliliit na problema para hindi ulitin
memoization|storing a function's past results to reuse them|pag-iimbak ng nakaraang resulta ng function para magamit muli
~memoization and tabulation|two styles of dynamic programming: saving results as calls return, or filling a table from the smallest case|dalawang istilo ng dynamic programming: pag-save ng resulta ng tawag, o pagpuno ng table mula sa pinakamaliit
a greedy algorithm|one that takes the best choice at each step and never looks back|algorithm na kinukuha ang pinakamabuti sa bawat hakbang at hindi bumabalik
backtracking|trying a choice, and undoing it when it leads nowhere|pagsubok ng pili at pag-atras kapag walang patutunguhan
a heuristic|a practical shortcut that is usually good but not always right|praktikal na shortcut na madalas mahusay pero hindi laging tama
the two-pointer technique|moving two positions through data to avoid nested loops|paggalaw ng dalawang puwesto sa datos para iwas sa nested loop
the sliding window technique|moving a range across data and updating it instead of recomputing|paggalaw ng saklaw sa datos at pag-update nito sa halip na ulitin ang kuwenta
a prefix sum|a list of running totals that gives any range sum in one subtraction|listahan ng running total na nagbibigay ng kabuuan ng saklaw sa isang bawas
bit manipulation|working directly on the 0s and 1s of numbers|direktang paggalaw sa 0 at 1 ng numero
the traveling salesman problem|finding the shortest trip that visits every city once and returns|paghahanap ng pinakamaikling biyaheng dadaan sa bawat lungsod nang isang beses at babalik
the knapsack problem|choosing items with the most value within a weight limit|pagpili ng item na may pinakamataas na halaga sa limit ng bigat
the eight queens puzzle|placing eight queens on a chessboard so none attacks another|paglalagay ng walong reyna sa chessboard na walang nagkakainan
the Tower of Hanoi|a puzzle of moving stacked disks one at a time; n disks need 2ⁿ − 1 moves|puzzle ng paglipat ng patong na disk nang isa-isa; 2ⁿ − 1 galaw sa n na disk
the dining philosophers problem|a story about five people sharing forks, used to teach deadlock|kuwento ng limang nagsasalo sa tinidor, panturo ng deadlock
the two sum problem|finding two numbers in a list that add up to a target|paghahanap ng dalawang numero sa list na bumubuo ng target
the halting problem|the proof that no program can tell for every program whether it will stop|patunay na walang program na makapagsasabi kung hihinto ang bawat program
P versus NP|the open question of whether every answer that is quick to check is also quick to find|bukas na tanong kung madali ring hanapin ang sagot na madaling suriin
an NP-complete problem|one of the hardest problems whose answers are quick to check|isa sa pinakamahirap na problemang madaling suriin ang sagot
a Turing machine|a simple imaginary computer with a tape, used to study what can be computed|simpleng imahinasyong computer na may tape, gamit sa pag-aaral ng kayang kuwentahin
Turing complete|able to compute anything a general computer can, given time and memory|kayang kuwentahin ang anumang kaya ng computer, kung may oras at memory
a finite state machine|a model with a fixed set of states and rules for moving between them, like a traffic light|modelong may takdang state at tuntunin sa paglipat, gaya ng traffic light
a loop invariant|a fact that stays true on every turn of a loop, used to prove code correct|bagay na laging totoo sa bawat ikot ng loop, patunay na tama ang code
a randomized algorithm|one that uses random choices as part of its steps|algorithm na gumagamit ng random na pili
load balancing with round robin|giving each server or task a turn in order|sunod-sunod na pagbibigay ng turno sa bawat server o gawain
an LRU cache|a cache that removes the item unused for the longest time when it is full|cache na inaalis ang pinakamatagal nang hindi nagagamit kapag puno
~FIFO and LIFO|two orders: first in, first out like a line; last in, first out like a stack of plates|dalawang ayos: unang pasok, unang labas gaya ng pila; huling pasok, unang labas gaya ng patong ng plato
lossless compression|making data smaller so it can be restored exactly|pagpapaliit ng datos na eksaktong naibabalik
run-length encoding|shrinking repeats by writing a value and its count, like 5A for AAAAA|pagpapaliit ng ulit sa pagsulat ng bilang, gaya ng 5A sa AAAAA
edit distance|the fewest letter changes that turn one word into another|pinakakaunting palit ng letra para maging ibang salita
fuzzy matching|finding text that is close but not the same|paghahanap ng text na malapit pero hindi eksakto
autocomplete|guessing the rest of a word from its first letters|paghula ng kasunod ng salita mula sa unang letra
an inverted index|a list of words and the pages that hold them, the heart of a search engine|listahan ng salita at pahinang may laman nito, puso ng search engine
"""

FACTS = """
why_learn_dsa|why|Why should I learn data structures and algorithms? ; Why are data structures important?|Bakit kailangang aralin ang data structures at algorithms? ; Bakit mahalaga ang data structures?|They help you pick tools that stay fast as data grows, and many job interviews ask about them. For small apps, clear code matters more.|Tumutulong ito sa pagpili ng paraang mabilis kahit dumami ang datos, at madalas itanong sa interview. Sa maliit na app, mas mahalaga ang malinaw na code.|DSA
learn_dsa_order|how|How do I learn data structures and algorithms? ; What order should I study DSA?|Paano aralin ang data structures at algorithms? ; Ano ang unang aralin sa DSA?|Start with arrays, strings and hash tables. Then stacks, queues, linked lists, recursion, sorting, trees and graphs, and dynamic programming last. Write each one yourself once.|Magsimula sa array, string at hash table. Sunod ang stack, queue, linked list, recursion, sorting, tree at graph, at huli ang dynamic programming. Isulat mismo ang bawat isa.|study plan
which_data_structure|how|How do I choose a data structure? ; Which data structure should I use?|Paano pumili ng data structure? ; Aling data structure ang gagamitin?|Look at the action you do most. By position: array. By key: hash table. In sorted order: balanced tree. Newest first: stack. Oldest first: queue. By priority: heap. Links between things: graph.|Tingnan ang pinakamadalas na gawain. Ayon sa puwesto: array. Ayon sa key: hash table. Nakaayos: balanced tree. Pinakabago muna: stack. Pinakaluma muna: queue. Ayon sa halaga: heap. Ugnayan: graph.|choose structure
fastest_sort|what|What is the fastest sorting algorithm? ; Which sorting algorithm is best?|Ano ang pinakamabilis na sorting algorithm? ; Aling sorting algorithm ang pinakamahusay?|No single one wins everywhere. Quicksort and Timsort are fast in general, insertion sort for tiny or nearly sorted lists, counting or radix sort for whole numbers. In practice use your language's built-in sort.|Walang iisang panalo. Mabilis sa pangkalahatan ang quicksort at Timsort, insertion sort sa maliit o halos ayos, counting o radix sort sa buong numero. Sa praktika, gamitin ang built-in na sort.|sorting speed
stack_examples|what|What are real-life examples of a stack? ; Where is a stack used?|Ano ang halimbawa ng stack sa totoong buhay? ; Saan ginagamit ang stack?|A pile of plates, the undo button, the browser's back button and the call stack that remembers which function to return to.|Patong ng plato, undo button, back button ng browser at call stack na tumatanda kung saang function babalik.|undo;back button
queue_examples|what|What are real-life examples of a queue? ; Where is a queue used in computers?|Ano ang halimbawa ng queue sa totoong buhay? ; Saan ginagamit ang queue sa computer?|A line at a counter, print jobs, messages waiting to be sent and songs lined up in a player.|Pila sa counter, print job, mensaheng naghihintay ipadala at kantang nakapila sa player.|print queue
tree_examples|what|What are examples of trees in computers?|Ano ang halimbawa ng tree sa computer?|Folders inside folders, the elements of a web page, database indexes and the possible moves in a chess program.|Folder sa loob ng folder, element ng web page, index ng database at posibleng galaw sa chess program.|folder tree
graph_examples|what|What are examples of graphs in computer science?|Ano ang halimbawa ng graph sa computer science?|Friends in a social network, roads on a map, links between web pages and tasks that depend on each other.|Magkakaibigan sa social network, kalsada sa mapa, link ng web page at gawaing magkakaugnay.|social graph
array_vs_hash|compare|What is the difference between an array and a hash table?|Ano ang pagkakaiba ng array at hash table?|An array finds items by position and keeps order. A hash table finds them by key, such as a name, and uses more memory.|Ayon sa puwesto ang hanap sa array at may ayos. Ayon sa key gaya ng pangalan sa hash table, at mas malakas sa memory.|array;hash table
bfs_vs_dfs|compare|What is the difference between BFS and DFS? ; BFS vs DFS|Ano ang pagkakaiba ng BFS at DFS?|BFS explores near points first with a queue and finds shortest paths in unweighted graphs. DFS dives deep first with a stack and usually needs less memory in wide graphs.|Inuuna ng BFS ang malalapit gamit ang queue at nahahanap ang pinakamaikling daan kapag walang bigat. Sumisisid muna ang DFS gamit ang stack at madalas mas kaunti ang memory.|BFS;DFS
merge_vs_quick|compare|What is the difference between merge sort and quicksort?|Ano ang pagkakaiba ng merge sort at quicksort?|Merge sort is always O(n log n) and stable but needs extra memory. Quicksort works in place and is often faster, but bad pivots can make it O(n²).|Laging O(n log n) at stable ang merge sort pero may dagdag na memory. Sa mismong puwesto ang quicksort at madalas mas mabilis, pero O(n²) kapag pangit ang pivot.|merge sort;quicksort
recursion_vs_loop|compare|What is the difference between recursion and iteration? ; Is recursion better than a loop?|Ano ang pagkakaiba ng recursion at iteration? ; Mas mahusay ba ang recursion kaysa loop?|Recursion suits branching data such as trees and can be shorter to write. Loops use less memory and are often faster. Very deep recursion can overflow the stack.|Bagay ang recursion sa may sanga gaya ng tree at mas maikling isulat. Mas tipid sa memory at madalas mas mabilis ang loop. Puwedeng mag-overflow ang sobrang lalim na recursion.|recursion;loop
greedy_vs_dp|compare|What is the difference between greedy and dynamic programming?|Ano ang pagkakaiba ng greedy at dynamic programming?|Greedy commits to the best-looking step and may miss the best total. Dynamic programming compares subproblems and is safer, but does more work.|Pinipili agad ng greedy ang mukhang pinakamabuti at puwedeng sumablay sa kabuuan. Inihahambing ng dynamic programming ang maliliit na problema; mas tiyak pero mas maraming gawain.|greedy;dynamic programming
binary_search_steps|how|How does binary search work step by step? ; How many steps does binary search need?|Paano gumagana ang binary search? ; Ilang hakbang ang kailangan ng binary search?|Check the middle. If the target is smaller, keep the left half; if larger, the right half; repeat. A thousand sorted items need at most 10 checks, a million about 20.|Suriin ang gitna. Kung mas maliit ang hanap, sa kaliwang kalahati; kung mas malaki, sa kanan; ulitin. Hanggang 10 suri lang sa isang libong nakaayos na item, mga 20 sa isang milyon.|half;sorted
algorithm_name_origin|what|Where does the word algorithm come from?|Saan galing ang salitang algorithm?|From the name of al-Khwarizmi, a 9th-century scholar in Baghdad whose book on calculation was translated into Latin.|Sa pangalan ni al-Khwarizmi, iskolar sa Baghdad noong ika-9 na siglo na isinalin sa Latin ang libro tungkol sa pagkukuwenta.|al-Khwarizmi
compute_big_o|how|How do I find the Big O of my code? ; How to compute time complexity?|Paano malalaman ang Big O ng code? ; Paano kuwentahin ang time complexity?|Count how often the innermost step runs for n items. One loop gives O(n), a loop inside a loop O(n²), halving each time O(log n). Keep the biggest term and drop constants.|Bilangin kung ilang beses tumatakbo ang pinakaloob na hakbang sa n na item. Isang loop: O(n), loop sa loob ng loop: O(n²), paghahati: O(log n). Itira ang pinakamalaki at alisin ang constant.|complexity analysis
algorithm_example_daily|what|What is an example of an algorithm in daily life?|Ano ang halimbawa ng algorithm sa araw-araw?|A recipe, directions to a place, or the steps for long division: each gives clear steps in order that end with a result.|Recipe, direksiyon papunta sa lugar, o hakbang ng long division: malinaw at sunod-sunod na hakbang na may resulta.|recipe
"""

PEOPLE = """
al_khwarizmi|Muhammad ibn Musa al-Khwarizmi|c. 780 – c. 850|was a Persian scholar in Baghdad whose name gave us the word algorithm and whose book title gave us algebra|Persian na iskolar sa Baghdad na pinagmulan ng salitang algorithm, at ng algebra mula sa pamagat ng libro niya|algorithm;algebra
tony_hoare|Tony Hoare|1934–2026|was a British computer scientist who invented quicksort and called his null reference a billion-dollar mistake|British na computer scientist na nag-imbento ng quicksort at tinawag na pagkakamaling bilyong dolyar ang null reference|quicksort
robert_tarjan|Robert Tarjan|born 1948|is an American computer scientist known for graph algorithms and data structures|Amerikanong computer scientist na kilala sa graph algorithm at data structure|graph algorithms
stephen_cook|Stephen Cook|born 1939|is an American-Canadian computer scientist who set out the P versus NP question in 1971|American-Canadian na computer scientist na naglahad ng tanong na P versus NP noong 1971|P vs NP
richard_bellman|Richard Bellman|1920–1984|was an American mathematician who introduced dynamic programming in the 1950s|Amerikanong matematiko na nagpakilala ng dynamic programming noong 1950s|dynamic programming
"""
