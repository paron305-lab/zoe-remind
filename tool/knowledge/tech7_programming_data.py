"""H6+3 — Tech & IT: programming at Python (te7). Binabasa ng gen_tech.py.

CODE: wika|pangalan|gawain EN (-s)|gawain TL|halimbawa      HOWTO: wika|gawain EN|gawain TL|code
ERRORS: pangalan|dahilan EN|dahilan TL|ayos EN|ayos TL      LANGS: wika|gumawa|taon|EN|TL
GLOSS, ACRONYMS, PEOPLE, FACTS: anyo ng tech1.
"""

CODE = """
Python|print()|shows text or values on the screen|nagpapakita ng teksto o value sa screen|print("Hi", 5)
Python|input()|asks the user to type something and returns it as text|humihingi ng type ng user at ibinabalik bilang text|name = input("Name? ")
Python|len()|counts the items in a list or the letters in a string|binibilang ang item sa list o letra sa string|len("zoe") gives 3
Python|type()|tells the data type of a value|sinasabi ang data type ng value|type(5) gives int
Python|int()|turns a value into a whole number|ginagawang buong numero ang value|int("12") gives 12
Python|float()|turns a value into a number with decimals|ginagawang numerong may decimal ang value|float("2.5") gives 2.5
Python|str()|turns a value into text|ginagawang text ang value|str(10) gives "10"
Python|bool()|turns a value into True or False|ginagawang True o False ang value|bool(0) gives False
Python|list()|makes a list from other items|gumagawa ng list mula sa ibang item|list("abc") gives ["a", "b", "c"]
Python|tuple()|makes a tuple, a list that cannot change|gumagawa ng tuple, list na hindi nababago|tuple([1, 2]) gives (1, 2)
Python|dict()|makes a dictionary of keys and values|gumagawa ng dictionary na may key at value|dict(a=1) gives {"a": 1}
Python|set()|makes a set, which drops repeated items|gumagawa ng set na walang ulit na item|set([1, 1, 2]) gives {1, 2}
Python|range()|makes a run of numbers, often for loops|gumagawa ng sunod-sunod na numero, madalas sa loop|range(3) gives 0, 1, 2
Python|sum()|adds all the numbers in a list|dinadagdag ang lahat ng numero sa list|sum([1, 2, 3]) gives 6
Python|min()|returns the smallest item|ibinabalik ang pinakamaliit|min(4, 2, 9) gives 2
Python|max()|returns the largest item|ibinabalik ang pinakamalaki|max(4, 2, 9) gives 9
Python|abs()|returns the distance of a number from zero|ibinabalik ang layo ng numero sa zero|abs(-7) gives 7
Python|round()|rounds a number; exact halves go to the nearest even number|nagra-round ng numero; ang eksaktong kalahati ay sa pinakamalapit na even|round(2.5) gives 2
Python|pow()|raises a number to a power|itinataas ang numero sa power|pow(2, 3) gives 8
Python|divmod()|returns the quotient and remainder together|sabay ibinabalik ang quotient at remainder|divmod(7, 2) gives (3, 1)
Python|sorted()|returns a new sorted list and leaves the old one alone|nagbabalik ng bagong nakaayos na list, hindi ginagalaw ang luma|sorted([3, 1, 2]) gives [1, 2, 3]
Python|reversed()|gives the items from last to first|ibinibigay ang item mula huli hanggang una|list(reversed([1, 2])) gives [2, 1]
Python|enumerate()|gives each item together with its position|ibinibigay ang item kasama ang puwesto|for i, x in enumerate(items):
Python|zip()|pairs items from two or more lists|pinapares ang item ng dalawa o higit pang list|list(zip([1, 2], "ab")) gives [(1, "a"), (2, "b")]
Python|map()|runs a function on every item|pinapatakbo ang function sa bawat item|list(map(str, [1, 2])) gives ["1", "2"]
Python|filter()|keeps only the items that pass a test|itinitira lang ang item na pasado sa test|list(filter(str.isdigit, "a1")) gives ["1"]
Python|any()|returns True if at least one item is true|True kung may kahit isang totoo|any([0, 1]) gives True
Python|all()|returns True only if every item is true|True lang kung totoo ang lahat|all([1, 0]) gives False
Python|open()|opens a file for reading or writing|binubuksan ang file para basahin o sulatan|with open("a.txt") as f:
Python|isinstance()|checks if a value is of a given type|sinusuri kung ganoong type ang value|isinstance(5, int) gives True
Python|id()|returns a number that identifies an object while it exists|ibinabalik ang numerong pagkakakilanlan ng object|id(x)
Python|dir()|lists the names and methods an object has|inililista ang pangalan at method ng object|dir("text")
Python|help()|shows the documentation of a function or module|ipinapakita ang dokumentasyon ng function o module|help(len)
Python|chr()|returns the character for a code number|ibinabalik ang character ng code number|chr(65) gives "A"
Python|ord()|returns the code number of a character|ibinabalik ang code number ng character|ord("A") gives 65
Python|bin()|writes a whole number in binary|isinusulat ang buong numero sa binary|bin(5) gives "0b101"
Python|hex()|writes a whole number in hexadecimal|isinusulat ang buong numero sa hexadecimal|hex(255) gives "0xff"
Python|eval()|runs text as a Python expression, so it is unsafe with user input|pinapatakbo ang text bilang Python, kaya delikado sa input ng user|eval("1+2") gives 3
Python|iter()|makes an iterator from a collection|gumagawa ng iterator mula sa koleksiyon|it = iter([1, 2])
Python|next()|gets the next item of an iterator|kinukuha ang susunod na item ng iterator|next(it)
Python|super()|reaches a method of the parent class|inaabot ang method ng parent class|super().__init__()
Python|getattr()|reads an attribute by its name as text|binabasa ang attribute gamit ang pangalan nito|getattr(cat, "name")
Python|hash()|returns the number used to place an object in a dict or set|ibinabalik ang numerong gamit sa paglalagay sa dict o set|hash("zoe")
Python|upper()|returns the text in capital letters|ibinabalik ang text sa malalaking letra|"zoe".upper() gives "ZOE"
Python|lower()|returns the text in small letters|ibinabalik ang text sa maliliit na letra|"ZOE".lower() gives "zoe"
Python|title()|capitalizes the first letter of each word|pinalalaki ang unang letra ng bawat salita|"ana cruz".title() gives "Ana Cruz"
Python|capitalize()|capitalizes the first letter and lowers the rest|pinalalaki ang unang letra at pinaliliit ang iba|"hELLO".capitalize() gives "Hello"
Python|strip()|removes spaces from both ends of text|inaalis ang space sa magkabilang dulo ng text|" hi ".strip() gives "hi"
Python|split()|cuts text into a list|hinahati ang text at ginagawang list|"a,b".split(",") gives ["a", "b"]
Python|join()|glues a list of strings into one|pinagdidikit ang list ng string|"-".join(["a", "b"]) gives "a-b"
Python|replace()|swaps one piece of text for another|pinapalitan ang bahagi ng text|"cat".replace("c", "b") gives "bat"
Python|startswith()|checks how a string begins|sinusuri ang simula ng string|"zoe".startswith("z") gives True
Python|endswith()|checks how a string ends|sinusuri ang dulo ng string|"a.py".endswith(".py") gives True
Python|find()|returns the position of text inside a string, or -1 if absent|ibinabalik ang puwesto ng text sa string, o -1 kung wala|"hello".find("l") gives 2
Python|count()|counts how many times an item appears|binibilang kung ilang beses lumabas ang item|"banana".count("a") gives 3
Python|isdigit()|checks if text is made only of digits|sinusuri kung puro digit ang text|"123".isdigit() gives True
Python|isalpha()|checks if text is made only of letters|sinusuri kung puro letra ang text|"abc".isalpha() gives True
Python|zfill()|adds zeros in front of text until it reaches a length|naglalagay ng zero sa unahan hanggang sa haba|"7".zfill(3) gives "007"
Python|format()|puts values into the {} spots of a string|inilalagay ang value sa {} ng string|"{} cats".format(2) gives "2 cats"
Python|encode()|turns text into bytes|ginagawang bytes ang text|"hi".encode("utf-8")
Python|append()|adds one item to the end of a list|nagdadagdag ng isang item sa dulo ng list|nums.append(4)
Python|extend()|adds all items of another list to the end|idinadagdag sa dulo ang lahat ng item ng ibang list|a.extend([3, 4])
Python|insert()|puts an item at a chosen position in a list|inilalagay ang item sa piniling puwesto ng list|nums.insert(0, "first")
Python|remove()|deletes the first matching item from a list|binubura ang unang katugmang item sa list|nums.remove(3)
Python|pop()|removes and returns the last item, or the item at a position|inaalis at ibinabalik ang huling item, o ang nasa puwesto|[1, 2].pop() gives 2
Python|sort()|puts a list in order in place and returns None|inaayos mismo ang list at None ang balik|nums.sort(reverse=True)
Python|reverse()|flips the order of a list in place|binabaligtad mismo ang ayos ng list|nums.reverse()
Python|index()|returns the position of the first matching item|ibinabalik ang puwesto ng unang katugma|["a", "b"].index("b") gives 1
Python|clear()|removes everything from a list, dict or set|inaalis ang lahat sa list, dict o set|nums.clear()
Python|copy()|makes a shallow copy of a list or dict|gumagawa ng mababaw na kopya ng list o dict|b = a.copy()
Python|dictionary get()|reads a key and returns a default when it is missing|binabasa ang key at may default kung wala|ages.get("Ana", 0)
Python|dictionary keys()|gives all keys of a dictionary|ibinibigay ang lahat ng key ng dictionary|list(ages.keys())
Python|dictionary values()|gives all values of a dictionary|ibinibigay ang lahat ng value ng dictionary|sum(ages.values())
Python|dictionary items()|gives key and value pairs together|ibinibigay ang pares ng key at value|for k, v in ages.items():
Python|dictionary update()|merges another dictionary into this one|isinasama ang ibang dictionary dito|ages.update({"Ben": 9})
Python|setdefault()|returns a key's value, adding a default first if missing|ibinabalik ang value ng key, idinadagdag muna ang default kung wala|d.setdefault("a", []).append(1)
Python|set add()|adds one item to a set|nagdadagdag ng isang item sa set|tags.add("new")
Python|set discard()|removes an item from a set without an error if it is absent|inaalis ang item sa set nang walang error kung wala|tags.discard("old")
Python|set union()|joins two sets without repeats|pinagsasama ang dalawang set nang walang ulit|{1, 2}.union({2, 3}) gives {1, 2, 3}
Python|set intersection()|keeps only items found in both sets|itinitira lang ang nasa parehong set|{1, 2}.intersection({2, 3}) gives {2}
Python|set difference()|keeps items in the first set but not the second|itinitira ang nasa una pero wala sa ikalawa|{1, 2}.difference({2}) gives {1}
Python|readlines()|reads a file into a list of lines|binabasa ang file bilang list ng linya|lines = f.readlines()
Python|the def keyword|starts a function definition|nagsisimula ng paggawa ng function|def add(a, b): return a + b
Python|the return keyword|ends a function and sends back a value|tinatapos ang function at ibinabalik ang value|return total
Python|the class keyword|starts the definition of a new class|nagsisimula ng paggawa ng bagong class|class Dog:
Python|the import keyword|loads a module so its code can be used|nilo-load ang module para magamit ang code|import math
Python|the from keyword|imports only chosen names from a module|piling pangalan lang ang ini-import sa module|from math import sqrt
Python|the as keyword|gives an import or opened file another name|nagbibigay ng ibang pangalan sa import o binuksang file|import numpy as np
Python|the if keyword|runs code only when a condition is true|pinapatakbo lang ang code kapag totoo ang kondisyon|if age >= 18:
Python|the elif keyword|tests another condition when the earlier ones were false|sinusubok ang ibang kondisyon kapag mali ang nauna|elif score > 80:
Python|the else keyword|runs when no earlier condition was true|tumatakbo kapag walang totoong kondisyon bago ito|else: print("no")
Python|the break keyword|leaves a loop right away|agad na lumalabas sa loop|if x == 5: break
Python|the continue keyword|skips to the next turn of a loop|tumatalon sa susunod na ikot ng loop|if x < 0: continue
Python|the pass keyword|does nothing and holds the place of future code|walang ginagawa, pampuno sa code na susunod pa|def later(): pass
Python|the yield keyword|hands out one value at a time from a generator|naglalabas ng isang value sa bawat pagkakataon mula sa generator|yield n
Python|the lambda keyword|makes a small function without a name|gumagawa ng maliit na function na walang pangalan|double = lambda x: x * 2
Python|the with keyword|opens a resource and closes it on its own afterward|binubuksan ang resource at kusang sinasara pagkatapos|with open("a.txt") as f:
Python|the try keyword|marks code that might raise an error|minamarkahan ang code na maaaring mag-error|try: x = int(text)
Python|the except keyword|handles an error raised in the try block|humahawak sa error mula sa try block|except ValueError: x = 0
Python|the finally keyword|runs code whether or not an error happened|pinapatakbo ang code may error man o wala|finally: f.close()
Python|the raise keyword|causes an error on purpose|sadyang gumagawa ng error|raise ValueError("bad age")
Python|the assert keyword|stops the program if a condition is false, used in tests|pinapahinto ang program kapag mali ang kondisyon, gamit sa test|assert total == 10
Python|the global keyword|lets a function change a variable made outside it|pinapayagan ang function na baguhin ang variable sa labas|global score
Python|the nonlocal keyword|lets an inner function change the outer function's variable|pinapayagan ang inner function na baguhin ang variable ng outer|nonlocal count
Python|the del keyword|deletes a variable, key or list item|binubura ang variable, key o item ng list|del ages["Ana"]
Python|the in keyword|checks if an item is inside a collection|sinusuri kung nasa koleksiyon ang item|"a" in "cat" gives True
Python|the is keyword|checks if two names point to the same object|sinusuri kung iisang object ang dalawang pangalan|if x is None:
Python|the and keyword|is true only when both sides are true|totoo lang kapag totoo ang dalawang panig|if a > 0 and b > 0:
Python|the or keyword|is true when at least one side is true|totoo kapag may isang panig na totoo|if rain or storm:
Python|the not keyword|flips true and false|binabaligtad ang true at false|if not done:
Python|the None value|stands for no value at all|kumakatawan sa kawalan ng value|result = None
Python|the async keyword|marks a function that can pause while it waits|minamarkahan ang function na puwedeng huminto habang naghihintay|async def load():
Python|the await keyword|waits for an async task without blocking others|hinihintay ang async na gawain nang hindi hinaharangan ang iba|data = await load()
Python|the match statement|compares a value with several patterns, since Python 3.10|inihahambing ang value sa ilang pattern, mula Python 3.10|match cmd: case "go": move()
Python|the __init__ method|sets up a new object when it is made|inihahanda ang bagong object pagkagawa|def __init__(self, name): self.name = name
Python|the self parameter|refers to the object whose method is running|tumutukoy sa object na may tumatakbong method|self.age += 1
Python|the __name__ variable|tells if a file is run directly or imported|sinasabi kung direktang pinatakbo o in-import ang file|if __name__ == "__main__":
Python|the math module|gives functions such as sqrt and sin|may function gaya ng sqrt at sin|math.sqrt(16) gives 4.0
Python|the random module|makes random numbers and choices, not for passwords|gumagawa ng random na numero at pili, hindi pang-password|random.randint(1, 6)
Python|the secrets module|makes random values safe for passwords and tokens|gumagawa ng random na ligtas sa password at token|secrets.token_hex(16)
Python|the datetime module|works with dates and times|gumagana sa petsa at oras|datetime.date.today()
Python|the time module|measures time and pauses a program|sumusukat ng oras at nagpapahinto ng program|time.sleep(2)
Python|the os module|talks to the operating system about files and folders|nakikipag-usap sa operating system tungkol sa file at folder|os.listdir(".")
Python|the sys module|gives details of the running Python, such as arguments|nagbibigay ng detalye ng tumatakbong Python, gaya ng argument|sys.argv
Python|the pathlib module|handles file paths as objects|hinahawakan ang file path bilang object|Path("a.txt").exists()
Python|the json module|reads and writes JSON data|nagbabasa at nagsusulat ng JSON|json.loads('{"a": 1}')
Python|the csv module|reads and writes CSV tables|nagbabasa at nagsusulat ng CSV na table|csv.reader(f)
Python|the re module|searches text with regular expressions|naghahanap sa text gamit ang regular expression|re.findall(r"[0-9]+", "a1b22")
Python|the collections module|adds containers such as Counter, deque and defaultdict|nagdadagdag ng container gaya ng Counter, deque at defaultdict|Counter("banana")
Python|the itertools module|has tools for combining and repeating items in loops|may gamit sa pagsasama at pag-uulit ng item sa loop|itertools.permutations("abc")
Python|the functools module|has helpers for functions, such as caching results|may tulong sa function, gaya ng pag-cache ng resulta|@functools.lru_cache
Python|the sqlite3 module|uses SQLite databases without extra installs|gumagamit ng SQLite database nang walang dagdag na install|sqlite3.connect("app.db")
Python|the unittest module|runs automatic tests that come with Python|nagpapatakbo ng automatic na test na kasama sa Python|python -m unittest
Python|the logging module|records messages about a running program|nagtatala ng mensahe tungkol sa tumatakbong program|logging.warning("low disk")
Python|the argparse module|reads options typed on the command line|binabasa ang option na tina-type sa command line|parser.add_argument("--name")
Python|the subprocess module|runs other programs from Python|nagpapatakbo ng ibang program mula sa Python|subprocess.run(["ls"])
Python|the threading module|runs tasks in several threads|nagpapatakbo ng gawain sa ilang thread|threading.Thread(target=work).start()
Python|the asyncio module|runs many waiting tasks at once in one thread|nagpapatakbo ng maraming naghihintay na gawain sa iisang thread|asyncio.run(main())
Python|the shutil module|copies, moves and zips files|kumokopya, naglilipat at nag-zi-zip ng file|shutil.copy("a.txt", "b.txt")
Python|the statistics module|computes mean, median and spread|kumukuwenta ng mean, median at spread|statistics.mean([1, 2, 3])
Python|the decimal module|does exact decimal math, good for money|eksaktong decimal na math, bagay sa pera|Decimal("0.1") + Decimal("0.2")
Python|the copy module|makes shallow and deep copies of objects|gumagawa ng mababaw at malalim na kopya ng object|copy.deepcopy(data)
Python|the turtle module|draws pictures with simple commands, popular with beginners|gumuguhit gamit ang simpleng utos, sikat sa baguhan|turtle.forward(100)
Python|the tkinter module|makes windows and buttons for desktop apps|gumagawa ng window at button sa desktop app|tkinter.Tk().mainloop()
Python|the requests library|sends web requests with short code|nagpapadala ng web request sa maikling code|requests.get(url).json()
Python|the matplotlib library|draws charts and graphs|gumuguhit ng chart at graph|plt.plot([1, 4, 9])
Python|the pytest tool|runs tests with plain assert lines|nagpapatakbo ng test gamit ang simpleng assert|pytest test_app.py
Python|the Beautiful Soup library|pulls data out of HTML pages|kumukuha ng datos mula sa HTML|soup.find("h1").text
Python|the Pygame library|helps make simple 2D games|tumutulong gumawa ng simpleng 2D na laro|pygame.init()
Python|the FastAPI framework|builds web APIs using type hints|gumagawa ng web API gamit ang type hint|@app.get("/")
Python|the pip tool|installs Python packages from PyPI|nag-i-install ng Python package mula sa PyPI|pip install requests
JavaScript|console.log()|shows a value in the browser or Node console|nagpapakita ng value sa console ng browser o Node|console.log("hi")
JavaScript|let|declares a variable that can change|gumagawa ng variable na nababago|let score = 0;
JavaScript|const|declares a name that cannot be pointed to another value|gumagawa ng pangalang hindi na maituturo sa ibang value|const max = 10;
JavaScript|var|declares a variable the old way, seen by the whole function|lumang paraan ng variable, kita sa buong function|var x = 1;
JavaScript|array push()|adds an item to the end of an array|nagdadagdag ng item sa dulo ng array|nums.push(4)
JavaScript|array pop()|removes and returns the last item of an array|inaalis at ibinabalik ang huling item ng array|nums.pop()
JavaScript|array shift()|removes and returns the first item of an array|inaalis at ibinabalik ang unang item ng array|nums.shift()
JavaScript|array map()|makes a new array by running a function on each item|gumagawa ng bagong array sa pagpapatakbo ng function sa bawat item|[1, 2].map(x => x * 2) gives [2, 4]
JavaScript|array filter()|makes a new array of items that pass a test|gumagawa ng bagong array ng pasado sa test|[1, 5].filter(x => x > 2) gives [5]
JavaScript|array reduce()|combines all items into one value|pinagsasama ang lahat ng item sa iisang value|[1, 2, 3].reduce((a, b) => a + b, 0) gives 6
JavaScript|forEach()|runs a function once for each item|pinapatakbo ang function nang isang beses sa bawat item|names.forEach(n => console.log(n))
JavaScript|array includes()|checks if an array holds a value|sinusuri kung nasa array ang value|[1, 2].includes(2) gives true
JavaScript|array slice()|copies part of an array without changing it|kinokopya ang bahagi ng array nang hindi binabago|[1, 2, 3].slice(0, 2) gives [1, 2]
JavaScript|array splice()|adds or removes items inside the same array|nagdadagdag o nag-aalis ng item sa mismong array|nums.splice(1, 1)
JavaScript|JSON.parse()|turns JSON text into an object|ginagawang object ang JSON na text|JSON.parse('{"a":1}').a gives 1
JavaScript|JSON.stringify()|turns an object into JSON text|ginagawang JSON na text ang object|JSON.stringify({a: 1})
JavaScript|setTimeout()|runs a function once after a delay|pinapatakbo ang function nang isang beses pagkatapos ng delay|setTimeout(hello, 1000)
JavaScript|setInterval()|runs a function again and again at a set gap|paulit-ulit na pinapatakbo ang function sa takdang pagitan|setInterval(tick, 1000)
JavaScript|fetch()|requests data from a web address|humihingi ng datos mula sa web address|const r = await fetch(url)
JavaScript|querySelector()|finds the first page element matching a CSS selector|hinahanap ang unang element na tugma sa CSS selector|document.querySelector("#menu")
JavaScript|addEventListener()|runs a function when something happens, like a click|pinapatakbo ang function kapag may nangyari, gaya ng click|btn.addEventListener("click", go)
JavaScript|parseInt()|reads a whole number from text|binabasa ang buong numero mula sa text|parseInt("42px") gives 42
JavaScript|typeof|tells the type of a value as text|sinasabi ang type ng value bilang text|typeof 5 gives "number"
JavaScript|the triple equals|compares value and type without converting|inihahambing ang value at type nang walang convert|1 === "1" gives false
JavaScript|undefined|marks a variable that has no value yet|tanda ng variable na wala pang value|let x; // undefined
JavaScript|a Promise|stands for a result that will arrive later|kumakatawan sa resultang darating pa|fetch(url).then(show)
JavaScript|the spread operator|unpacks the items of an array or object|inilalabas ang laman ng array o object|[...a, ...b]
JavaScript|an arrow function|writes a function in a short form|isinusulat ang function sa maikling anyo|const add = (a, b) => a + b
Dart|the final keyword|makes a variable that is set only once|gumagawa ng variable na isang beses lang nalalagyan|final name = getName();
Dart|the const keyword|makes a value fixed when the program is compiled|gumagawa ng value na nakapirmi na sa pag-compile|const pi = 3.14;
Dart|the late keyword|promises a variable will get its value before use|pangakong malalagyan ang variable bago gamitin|late String title;
Dart|the question mark after a type|allows the variable to be null|pinapayagang maging null ang variable|String? nickname;
Dart|the double question mark|gives a backup when a value is null|nagbibigay ng kapalit kapag null ang value|name ?? "Guest"
Dart|a Future|holds a result that will be ready later|may hawak ng resultang handa pa mamaya|Future<int> load() async => 5;
Dart|a Stream|delivers many values over time|naghahatid ng maraming value sa paglipas ng oras|stream.listen(print)
Dart|the cascade notation|calls several methods on one object with two dots|tumatawag ng ilang method sa iisang object gamit ang dalawang tuldok|list..add(1)..add(2)
Dart|the required keyword|marks a named parameter that must be given|minamarkahan ang named parameter na dapat ibigay|Box({required this.width});
Dart|pub.dev|hosts packages for Dart and Flutter|imbakan ng package para sa Dart at Flutter|flutter pub add http
Flutter|setState()|tells Flutter that data changed so the widget is redrawn|sinasabi sa Flutter na nagbago ang datos para iguhit muli ang widget|setState(() => count++);
Flutter|a StatelessWidget|draws a screen part that keeps no changing data|gumuguhit ng bahagi ng screen na walang nagbabagong datos|class Logo extends StatelessWidget
Flutter|a StatefulWidget|draws a screen part that can change while in use|gumuguhit ng bahagi ng screen na puwedeng magbago|class Counter extends StatefulWidget
Flutter|the Scaffold widget|gives a page its app bar, body and buttons|nagbibigay ng app bar, body at button sa pahina|Scaffold(body: Text("Hi"))
Flutter|the Column widget|stacks children from top to bottom|pinagpapatong ang child mula taas pababa|Column(children: [a, b])
Flutter|the Row widget|places children side by side|pinagtatabi ang mga child|Row(children: [a, b])
Flutter|the ListView widget|shows a list that scrolls|nagpapakita ng list na nai-scroll|ListView.builder(itemBuilder: build)
Flutter|the BuildContext|tells a widget where it sits in the widget tree|sinasabi kung nasaan ang widget sa widget tree|Theme.of(context)
Flutter|hot reload|shows code changes in seconds without losing the app state|ipinapakita ang bagong code sa ilang segundo nang hindi nawawala ang state|press r in the terminal
Flutter|the pubspec.yaml file|lists the app's packages, assets and version|naglilista ng package, asset at version ng app|flutter pub get
"""

HOWTO = """
Python|reverse a string|baligtarin ang string|text[::-1]
Python|reverse a list|baligtarin ang list|nums[::-1] makes a copy; nums.reverse() changes it
Python|remove duplicates from a list|alisin ang duplicate sa list|list(dict.fromkeys(nums)) keeps the order
Python|read a text file|magbasa ng text file|with open("a.txt", encoding="utf-8") as f: text = f.read()
Python|write to a text file|magsulat sa text file|with open("a.txt", "w") as f: f.write("hi")
Python|add text to the end of a file|magdagdag ng text sa dulo ng file|open the file with mode "a": open("a.txt", "a")
Python|check if a file exists|malaman kung may file|from pathlib import Path; Path("a.txt").exists()
Python|delete a file|magbura ng file|import os; os.remove("a.txt")
Python|make a new folder|gumawa ng bagong folder|import os; os.makedirs("photos", exist_ok=True)
Python|make a random number|gumawa ng random na numero|import random; random.randint(1, 10)
Python|pick a random item from a list|pumili ng random na item sa list|import random; random.choice(names)
Python|shuffle a list|i-shuffle ang list|import random; random.shuffle(cards)
Python|get the current date and time|kunin ang petsa at oras|from datetime import datetime; datetime.now()
Python|format a date|i-format ang petsa|date.strftime("%Y-%m-%d") gives 2026-12-27
Python|find days between two dates|bilangin ang araw sa pagitan ng dalawang petsa|(date2 - date1).days
Python|pause a program for a few seconds|pahintuin ang program nang ilang segundo|import time; time.sleep(3)
Python|find the largest number in a list|hanapin ang pinakamalaking numero sa list|max(nums)
Python|find the average of a list|kunin ang average ng list|sum(nums) / len(nums)
Python|sort a dictionary by value|ayusin ang dictionary ayon sa value|sorted(d.items(), key=lambda p: p[1])
Python|sort a list from highest to lowest|ayusin ang list mula mataas pababa|sorted(nums, reverse=True)
Python|join two lists|pagsamahin ang dalawang list|a + b
Python|merge two dictionaries|pagsamahin ang dalawang dictionary|{**a, **b}, where b wins on repeated keys
Python|check if a list is empty|malaman kung walang laman ang list|if not nums:
Python|check if a key is in a dictionary|malaman kung nasa dictionary ang key|if "name" in person:
Python|loop through a dictionary|mag-loop sa dictionary|for key, value in d.items():
Python|loop from 1 to 10|mag-loop mula 1 hanggang 10|for i in range(1, 11): print(i)
Python|check if a number is even|malaman kung even ang numero|n % 2 == 0
Python|check if a number is prime|malaman kung prime ang numero|n > 1 and all(n % d for d in range(2, int(n**0.5) + 1))
Python|find a factorial|kunin ang factorial|import math; math.factorial(5) gives 120
Python|print Fibonacci numbers|mag-print ng Fibonacci|a, b = 0, 1; then repeat: print(a); a, b = b, a + b
Python|check for a palindrome|malaman kung palindrome ang salita|word == word[::-1]
Python|swap two variables|pagpalitin ang dalawang variable|a, b = b, a
Python|count words in a text|bilangin ang salita sa text|len(text.split())
Python|count letters in a word|bilangin ang bawat letra sa salita|from collections import Counter; Counter("banana")
Python|convert a string to a number|gawing numero ang string|int("5") or float("5.2")
Python|convert a list to a string|gawing string ang list|", ".join(map(str, items))
Python|round to two decimal places|mag-round sa dalawang decimal|round(3.14159, 2) gives 3.14; f"{x:.2f}" for display
Python|add commas to a big number|lagyan ng comma ang malaking numero|f"{1234567:,}" gives 1,234,567
Python|print without a new line|mag-print nang walang bagong linya|print("hi", end="")
Python|write a comment|maglagay ng comment|# this line is ignored
Python|write a string on several lines|magsulat ng string sa maraming linya|use three quotes at the start and at the end
Python|make a virtual environment|gumawa ng virtual environment|python -m venv .venv, then activate it
Python|install a package|mag-install ng package|python -m pip install requests
Python|check which version is installed|malaman ang version na naka-install|python --version
Python|handle an error|humawak ng error|try: x = int(t) then except ValueError: x = 0
Python|get the last item of a list|kunin ang huling item ng list|nums[-1]
Python|get the first three items of a list|kunin ang unang tatlong item ng list|nums[:3]
Python|flatten a list of lists|gawing iisa ang list ng mga list|[x for row in rows for x in row]
Python|make a list of zeros|gumawa ng list ng zero|[0] * 5
Python|square every number in a list|i-square ang bawat numero sa list|[n * n for n in nums]
Python|remove spaces from a string|alisin ang space sa string|text.replace(" ", "")
Python|read a CSV file|magbasa ng CSV file|import csv; rows = list(csv.DictReader(open("a.csv")))
Python|read an Excel file|magbasa ng Excel file|import pandas as pd; pd.read_excel("a.xlsx")
Python|get data from an API|kumuha ng datos sa API|import requests; requests.get(url, timeout=10).json()
Python|measure how long code takes|sukatin kung gaano katagal ang code|t = time.perf_counter(); run it; subtract again
Python|stop a running program|ihinto ang tumatakbong program|press Ctrl+C in the terminal
Python|make a class|gumawa ng class|class Dog: def __init__(self, name): self.name = name
Python|return two values from a function|magbalik ng dalawang value sa function|return low, high; then low, high = f()
Python|give a parameter a default value|lagyan ng default ang parameter|def greet(name="friend"):
Python|copy a list safely|kopyahin nang ligtas ang list|b = a.copy(), or copy.deepcopy(a) for nested lists
JavaScript|reverse a string|baligtarin ang string|[...text].reverse().join("")
JavaScript|remove duplicates from an array|alisin ang duplicate sa array|[...new Set(nums)]
JavaScript|sort numbers|mag-sort ng numero|nums.sort((a, b) => a - b)
JavaScript|make a random number|gumawa ng random na numero|Math.floor(Math.random() * 10) + 1
JavaScript|get the current date|kunin ang petsa|new Date()
JavaScript|convert a string to a number|gawing numero ang string|Number("5")
JavaScript|loop through an array|mag-loop sa array|for (const x of items) { }
JavaScript|change the text of a page element|palitan ang text ng element sa pahina|document.querySelector("h1").textContent = "Hi"
JavaScript|copy an object|kopyahin ang object|structuredClone(obj), or {...obj} for one level
JavaScript|check if a variable is an array|malaman kung array ang variable|Array.isArray(x)
Dart|convert a string to a number|gawing numero ang string|int.parse("5") or int.tryParse(text)
Dart|loop through a list|mag-loop sa list|for (final x in items) { }
Dart|put a variable inside a string|maglagay ng variable sa string|"Hi $name" or "${a + b}"
Flutter|make a new app|gumawa ng bagong app|flutter create my_app
Flutter|build an APK|gumawa ng APK|flutter build apk --release
Flutter|build an app bundle for Google Play|gumawa ng app bundle para sa Google Play|flutter build appbundle
Flutter|check the setup|suriin ang setup|flutter doctor
Flutter|open a new screen|magbukas ng bagong screen|Navigator.push(context, MaterialPageRoute(builder: (_) => Page2()))
Flutter|clean a project|linisin ang project|flutter clean, then flutter pub get
Java|print text|mag-print ng text|System.out.println("Hi");
Java|read user input|magbasa ng input ng user|Scanner in = new Scanner(System.in); in.nextInt();
Java|compare two strings|maghambing ng dalawang string|a.equals(b), not a == b
C|print text|mag-print ng text|printf("Hi");
C++|print text|mag-print ng text|std::cout << "Hi";
"""

ERRORS = """
SyntaxError|Python cannot read the code because it breaks the writing rules|hindi mabasa ng Python ang code dahil mali ang pagkakasulat|look at the marked line and the one above for a missing colon, quote or bracket|tingnan ang minarkahang linya at ang nasa itaas kung may kulang na colon, quote o bracket
IndentationError|the spaces at the start of a line do not match the block|hindi tugma sa block ang space sa simula ng linya|use four spaces for each level and do not mix tabs and spaces|gumamit ng apat na space bawat antas at huwag paghaluin ang tab at space
NameError|a name is used before it was created, or it is misspelled|ginamit ang pangalan bago gawin, o mali ang spelling|check the spelling and define or import it first|suriin ang spelling at gawin o i-import muna
TypeError|an operation got the wrong kind of value, like adding text to a number|maling uri ng value sa operation, gaya ng text plus numero|convert first with int() or str()|i-convert muna gamit ang int() o str()
ValueError|the type is right but the value is not, like int("abc")|tama ang type pero mali ang value, gaya ng int("abc")|check the input before converting|suriin ang input bago i-convert
IndexError|the code asks for a list position that does not exist|humihingi ang code ng puwestong wala sa list|remember that positions start at 0 and compare with len()|tandaang sa 0 nagsisimula ang puwesto at ihambing sa len()
KeyError|a dictionary does not have the key you asked for|walang ganoong key sa dictionary|use .get() or test with in first|gumamit ng .get() o subukan muna gamit ang in
AttributeError|an object does not have that method or property, often because it is None|walang ganoong method o property ang object, madalas dahil None ito|print the type and check where the value came from|i-print ang type at tingnan kung saan galing ang value
ZeroDivisionError|a number was divided by zero|hinati sa zero ang numero|test that the divisor is not 0 first|siguraduhing hindi 0 ang divisor
FileNotFoundError|the file path is wrong or the program runs in another folder|mali ang path o nasa ibang folder tumatakbo ang program|print the full path and check the working folder|i-print ang buong path at suriin ang working folder
ModuleNotFoundError|the package is not installed in the Python being used|hindi naka-install ang package sa Python na gamit|install it with the same Python: python -m pip install name|i-install sa parehong Python: python -m pip install pangalan
ImportError|a name could not be loaded from a module|hindi ma-load ang pangalan mula sa module|check the spelling, version and circular imports|suriin ang spelling, version at circular import
RecursionError|a function kept calling itself too many times|sobrang dami ng pagtawag ng function sa sarili|add or correct the case that stops it|dagdagan o itama ang kondisyong nagpapahinto
UnboundLocalError|a function reads its own variable before giving it a value|binasa ng function ang sarili nitong variable bago lagyan ng value|set it first, or pass it in as a parameter|lagyan muna ng value, o ipasa bilang parameter
UnicodeDecodeError|a file was read with the wrong text encoding|maling text encoding ang gamit sa pagbasa ng file|try open(path, encoding="utf-8")|subukan ang open(path, encoding="utf-8")
MemoryError|the program ran out of memory|naubusan ng memory ang program|work on the data in smaller pieces|iproseso ang datos nang pira-piraso
KeyboardInterrupt|someone pressed Ctrl+C to stop the program|may pumindot ng Ctrl+C para ihinto ang program|nothing is broken; run it again if you want|walang sira; patakbuhin muli kung gusto
StopIteration|next() was called when no items were left|tinawag ang next() pero wala nang item|use a for loop, or next(it, None)|gumamit ng for loop, o next(it, None)
PermissionError|the program may not read or write that file|walang pahintulot ang program sa file|close the file elsewhere and check its permissions|isara ang file sa ibang app at suriin ang permission
AssertionError|an assert line found a condition that is false|may assert na mali ang kondisyon|read the failed line; the values are not what you expected|basahin ang linyang pumalya; iba ang value sa inaasahan
NullPointerException|Java code used an object that is null|gumamit ang Java ng object na null|find which variable was never set|hanapin ang variable na hindi nalagyan
ReferenceError|JavaScript used a name that was never declared|gumamit ang JavaScript ng pangalang hindi idineklara|declare it with let or const, or fix the spelling|ideklara gamit ang let o const, o itama ang spelling
a segmentation fault|a C or C++ program touched memory it may not use|gumalaw ang C o C++ program ng memory na bawal|check pointers and array limits|suriin ang pointer at hangganan ng array
a stack overflow error|too many nested calls filled the call stack, often from endless recursion|napuno ng sunod-sunod na tawag ang call stack, madalas sa walang katapusang recursion|check the stopping case|suriin ang kondisyong nagpapahinto
an infinite loop|a loop's condition never becomes false|hindi nagiging false ang kondisyon ng loop|make sure something in the loop changes the condition|siguraduhing may nagbabago ng kondisyon sa loob ng loop
an off-by-one error|a loop or index runs one step too far or too short|sobra o kulang ng isa ang loop o index|test the first and last items by hand|subukan nang mano-mano ang una at huling item
"""

LANGS = """
C|Dennis Ritchie|1972|operating systems, drivers and small devices; many later languages copied its style|operating system, driver at maliliit na device; ginaya ng maraming wika ang istilo nito
C++|Bjarne Stroustrup|1985|games, browsers and fast software; it grew out of C and added classes|laro, browser at mabilis na software; galing sa C at nagdagdag ng class
C#|Anders Hejlsberg at Microsoft|2000|Windows apps, business software and Unity games|Windows app, software ng negosyo at laro sa Unity
Java|James Gosling at Sun Microsystems|1995|Android apps, banks and large company systems|Android app, bangko at system ng malalaking kumpanya
Go|Robert Griesemer, Rob Pike and Ken Thompson at Google|2009|servers, cloud tools and network programs|server, cloud tool at network program
Rust|Graydon Hoare|2015|fast programs that need memory safety, such as system tools|mabilis na program na kailangan ng memory safety, gaya ng system tool
Swift|Chris Lattner at Apple|2014|iPhone, iPad and Mac apps|app sa iPhone, iPad at Mac
Kotlin|JetBrains|2011|Android apps; Google has preferred it since 2019|Android app; ito ang mas gusto ng Google mula 2019
TypeScript|Anders Hejlsberg at Microsoft|2012|large web apps; it is JavaScript with types added|malalaking web app; JavaScript ito na may dagdag na type
Ruby|Yukihiro Matsumoto|1995|web apps, especially with the Rails framework|web app, lalo na sa Rails framework
Perl|Larry Wall|1987|text processing and system scripts|pagproseso ng text at system script
R|Ross Ihaka and Robert Gentleman|1993|statistics and data charts|statistics at data chart
MATLAB|Cleve Moler|1984|engineering and math work with matrices|engineering at math gamit ang matrix
Scratch|Mitchel Resnick and the MIT Media Lab|2007|teaching children to code with colored blocks|pagtuturo sa bata ng coding gamit ang makukulay na block
Pascal|Niklaus Wirth|1970|teaching programming, very common in schools before|pagtuturo ng programming, karaniwan noon sa paaralan
BASIC|John Kemeny and Thomas Kurtz|1964|letting beginners write programs; early home computers came with it|para makapag-program ang baguhan; kasama ito sa mga unang home computer
Visual Basic|Microsoft|1991|making Windows programs by dragging buttons and forms|paggawa ng Windows program sa pag-drag ng button at form
COBOL|a committee guided by Grace Hopper's ideas|1959|banks, insurance and government records, still in use|bangko, insurance at rekord ng gobyerno, gamit pa rin
Fortran|John Backus and his team at IBM|1957|science and engineering calculations|kuwenta sa agham at engineering
Lisp|John McCarthy|1958|early AI research; its code is written as lists|maagang AI research; nakasulat bilang list ang code
Prolog|Alain Colmerauer and Robert Kowalski|1972|logic problems, where you state facts and ask questions|problema sa logic, naglalagay ng fact at nagtatanong
Smalltalk|Alan Kay and his team at Xerox PARC|1972|object-oriented programming; it shaped many later languages|object-oriented programming; humubog sa maraming wika
Haskell|a committee named after Haskell Curry|1990|purely functional programming and research|purong functional programming at research
Scala|Martin Odersky|2004|big data and server programs on the Java platform|big data at server program sa Java platform
Erlang|Joe Armstrong and his team at Ericsson|1986|phone networks and messaging systems that must not stop|phone network at messaging system na hindi dapat huminto
Elixir|José Valim|2012|web and messaging systems, built on Erlang|web at messaging system, nakapatong sa Erlang
Lua|a team at PUC-Rio in Brazil|1993|scripts inside games such as Roblox and World of Warcraft|script sa loob ng laro gaya ng Roblox at World of Warcraft
Julia|Jeff Bezanson and three partners|2012|fast scientific computing|mabilis na scientific computing
Ada|Jean Ichbiah and his team|1980|airplanes, trains and defense systems; it honors Ada Lovelace|eroplano, tren at depensa; parangal kay Ada Lovelace
Objective-C|Brad Cox and Tom Love|1984|older Apple apps before Swift|mas lumang Apple app bago ang Swift
Bash|Brian Fox|1989|commands and scripts in the Linux terminal|utos at script sa terminal ng Linux
Assembly|Kathleen Booth, an early pioneer|1947|direct control of a processor, one instruction at a time|direktang kontrol sa processor, isa-isang utos
GDScript|the Godot Engine team|2014|game scripts in Godot; it looks like Python|script ng laro sa Godot; kahawig ng Python
Solidity|Gavin Wood and the Ethereum team|2014|smart contracts on the Ethereum blockchain|smart contract sa Ethereum blockchain
"""

GLOSS = """
programming|writing instructions a computer can follow|pagsulat ng mga utos na masusunod ng computer
a programming language|a set of words and rules for writing instructions to a computer|mga salita at tuntunin sa pagsulat ng utos sa computer
~high-level and low-level languages|two groups: high-level ones like Python read more like English, low-level ones like Assembly stay close to the machine|dalawang grupo: mas parang English ang high-level gaya ng Python, malapit sa makina ang low-level gaya ng Assembly
a compiler|a program that translates the whole source code before it runs|program na isinasalin ang buong source code bago patakbuhin
an interpreter in programming|a program that reads and runs code line by line|program na binabasa at pinapatakbo ang code nang linya por linya
~a compiler and an interpreter|two translators: a compiler changes all the code first, an interpreter does it while running|dalawang tagasalin: isinasalin muna lahat ng compiler, habang tumatakbo naman ang interpreter
source code|the human-readable text a programmer writes|text na nababasa ng tao na isinusulat ng programmer
machine code|the numbers a processor runs directly|mga numerong direktang pinapatakbo ng processor
bytecode|a middle form of code that a virtual machine runs, as in Java and Python|panggitnang anyo ng code na pinapatakbo ng virtual machine, gaya sa Java at Python
pseudocode|a plan of a program in plain words, not tied to a language|plano ng program sa simpleng salita, walang partikular na wika
a flowchart|a drawing of steps and decisions using boxes and arrows|guhit ng hakbang at desisyon gamit ang kahon at arrow
syntax in programming|the writing rules of a language|tuntunin sa pagsulat ng isang wika
semantics in programming|what the code means when it runs|kahulugan ng code kapag tumakbo
a variable in programming|a name that holds a value|pangalang may hawak na value
a constant in programming|a name whose value should not change|pangalang hindi dapat magbago ang value
a data type|the kind of a value, such as number, text or true/false|uri ng value, gaya ng numero, text o true/false
an integer in programming|a whole number type, like 7 or -2|uri ng buong numero, gaya ng 7 o -2
a floating-point number|a number type with decimals, stored in an approximate way|uri ng numerong may decimal, tinatayang imbak lang
a string in programming|a piece of text, written inside quotes|piraso ng text na nasa loob ng quote
a boolean|a value that is either true or false, named after George Boole|value na true o false lang, ipinangalan kay George Boole
a null value|a marker that means no value|tanda na walang value
type casting|changing a value from one type to another|pagpapalit ng type ng value
~static and dynamic typing|two ways to handle types: checked before running, as in Java, or while running, as in Python|dalawang paraan sa type: sinusuri bago tumakbo gaya sa Java, o habang tumatakbo gaya sa Python
~strong and weak typing|two styles: strong refuses to mix types silently, weak converts them on its own|dalawang istilo: tumatanggi sa halo-halong type ang strong, kusang nagko-convert ang weak
type inference|when the compiler works out a type by itself|kapag kusang nalalaman ng compiler ang type
a type hint|a note in Python saying what type is expected; it is not enforced when running|tala sa Python kung anong type ang inaasahan; hindi ipinipilit habang tumatakbo
an operator in programming|a symbol that acts on values, such as + or ==|simbolong gumagawa sa value, gaya ng + o ==
the modulo operator|the % sign, which gives the remainder of a division|tandang %, ibinibigay ang remainder ng division
floor division|division that drops the decimal part, written // in Python|division na inaalis ang decimal, // sa Python
a conditional statement|code that runs only when a test is true, like if and else|code na tumatakbo lang kapag totoo ang test, gaya ng if at else
a ternary operator|a one-line if and else that returns a value|isang linyang if at else na nagbabalik ng value
a switch statement|a way to choose one branch from many by matching a value|paraan ng pagpili ng isang sanga sa marami ayon sa value
a loop in programming|code that repeats until a condition stops it|code na umuulit hanggang pahintuin ng kondisyon
a for loop|a loop that goes through items or a set count|loop na dumadaan sa mga item o takdang bilang
a while loop|a loop that repeats as long as a condition is true|loop na umuulit habang totoo ang kondisyon
~a for loop and a while loop|two kinds of loop: for is best when you know the items or count, while when you wait for a condition|dalawang uri ng loop: for kapag alam ang item o bilang, while kapag naghihintay ng kondisyon
a nested loop|a loop inside another loop|loop sa loob ng isa pang loop
iteration in programming|one pass through a loop|isang ikot ng loop
a function in programming|a named block of code that does one job and can be reused|may pangalang block ng code na may isang gawain at nagagamit muli
~a parameter and an argument|two sides of a call: the parameter is the name in the function, the argument is the value you pass|dalawang panig ng tawag: parameter ang pangalan sa function, argument ang value na ipinapasa
~a function and a method|almost the same thing: a method is a function that belongs to an object or class|halos pareho: method ang function na kabilang sa object o class
a return value|the result a function gives back|resultang ibinabalik ng function
a side effect in code|a change a function makes outside itself, like saving a file|pagbabagong ginagawa ng function sa labas nito, gaya ng pag-save ng file
a pure function|a function that always gives the same output for the same input and changes nothing else|function na pareho lagi ang output sa parehong input at walang ibang binabago
a callback function|a function passed to other code to be called later|function na ipinapasa sa ibang code para tawagin mamaya
a higher-order function|a function that takes or returns another function|function na tumatanggap o nagbabalik ng ibang function
an anonymous function|a function without a name, such as a lambda|function na walang pangalan, gaya ng lambda
a closure in programming|a function that remembers variables from where it was made|function na naaalala ang variable kung saan ito ginawa
recursion|when a function calls itself to solve a smaller part of the problem|kapag tinatawag ng function ang sarili para sa mas maliit na bahagi ng problema
a base case|the condition that stops a recursive function|kondisyong nagpapahinto sa recursive na function
variable scope|the part of a program where a name can be used|bahagi ng program kung saan nagagamit ang pangalan
~a local and a global variable|two reaches: a local variable lives inside one function, a global one is seen by the whole file|dalawang saklaw: sa loob ng isang function lang ang local, kita sa buong file ang global
~pass by value and pass by reference|two ways to give data to a function: a copy, or a link to the original|dalawang paraan ng pagpasa ng datos sa function: kopya, o ugnay sa orihinal
~mutable and immutable objects|two groups: mutable ones like lists can change, immutable ones like strings cannot|dalawang grupo: nababago ang mutable gaya ng list, hindi ang immutable gaya ng string
a list in Python|an ordered collection that can change, written in square brackets|nakaayos na koleksiyong nababago, nasa square bracket
a tuple in Python|an ordered collection that cannot change, written in parentheses|nakaayos na koleksiyong hindi nababago, nasa parenthesis
~a list and a tuple|two ordered collections: a list can change, a tuple cannot|dalawang nakaayos na koleksiyon: nababago ang list, hindi ang tuple
a dictionary in Python|a collection of key and value pairs, written in curly braces|koleksiyon ng pares na key at value, nasa curly brace
a set in Python|a collection with no order and no repeats|koleksiyong walang ayos at walang ulit
a list comprehension|a one-line way to build a list, like [x * 2 for x in nums]|isang linyang paggawa ng list, gaya ng [x * 2 for x in nums]
an f-string|a Python string that holds values inside braces, like f"Hi {name}"|string sa Python na may value sa loob ng brace, gaya ng f"Hi {name}"
slicing in Python|taking part of a list or string with start:stop:step|pagkuha ng bahagi ng list o string gamit ang start:stop:step
a generator in Python|a function that yields values one by one to save memory|function na isa-isang naglalabas ng value para tipid sa memory
a decorator in Python|a function that wraps another to add behavior, written with @|function na bumabalot sa iba para magdagdag ng gawi, isinusulat na may @
a context manager|an object used with the with keyword that cleans up after itself|object na gamit sa with na kusang naglilinis pagkatapos
a docstring|text at the top of a function that explains it|text sa simula ng function na nagpapaliwanag dito
~args and kwargs|two extras in Python: *args collects loose values, **kwargs collects named ones|dalawang dagdag sa Python: iniipon ng *args ang value, ng **kwargs ang may pangalan
a Python module|one .py file whose code can be imported|isang .py file na nai-import ang code
a Python package|a folder of modules that can be installed or imported|folder ng module na nai-install o nai-import
~a library and a framework|two kinds of ready code: you call a library, a framework calls your code|dalawang uri ng handang code: ikaw ang tumatawag sa library, ang framework ang tumatawag sa code mo
a virtual environment in Python|a separate folder of packages for one project|hiwalay na folder ng package para sa isang project
PyPI|the Python Package Index, the public site where pip gets packages|Python Package Index, site na pinagkukunan ng pip ng package
PEP 8|the style guide for writing Python code|gabay sa istilo ng pagsulat ng Python
the Zen of Python|a short list of design ideas shown by typing import this|maikling listahan ng prinsipyo, lumalabas sa import this
CPython|the standard Python interpreter, written in C|karaniwang Python interpreter, nakasulat sa C
the Global Interpreter Lock|a lock that lets only one thread run Python code at a time in standard CPython|lock na isang thread lang ang nagpapatakbo ng Python code sa karaniwang CPython
duck typing|judging an object by what it can do instead of its class|paghusga sa object ayon sa nagagawa, hindi sa class
object-oriented programming|organizing code into objects that hold data and actions|pag-aayos ng code sa mga object na may datos at gawain
a class in programming|a blueprint for making objects|blueprint sa paggawa ng object
an object in programming|one thing made from a class, with its own data|isang bagay na gawa mula sa class, may sariling datos
~a class and an object|a plan and the thing made from it, like a house plan and a house|plano at ang bagay na gawa mula rito, gaya ng plano ng bahay at bahay
an instance of a class|another word for an object made from that class|ibang tawag sa object na gawa mula sa class
a constructor|the code that runs when an object is made|code na tumatakbo kapag ginagawa ang object
an attribute in a class|a piece of data that belongs to an object|datos na kabilang sa object
encapsulation|keeping an object's data and methods together and hiding inner details|pagsasama ng datos at method ng object at pagtago ng detalye sa loob
inheritance in programming|when a class takes the data and methods of another class|kapag namamana ng class ang datos at method ng ibang class
polymorphism|using the same method name on different objects, each acting its own way|paggamit ng iisang pangalan ng method sa iba-ibang object na may kanya-kanyang gawi
abstraction in programming|showing only what is needed and hiding how it works|pagpapakita lang ng kailangan at pagtago kung paano gumagana
~the four pillars of OOP|encapsulation, abstraction, inheritance and polymorphism|encapsulation, abstraction, inheritance at polymorphism
an interface in programming|a list of methods a class promises to have|listahan ng method na ipinapangakong mayroon ang class
an abstract class|a class made only to be extended, not used directly|class na ginawa para i-extend, hindi direktang gamitin
method overriding|when a child class replaces a method of its parent|kapag pinalitan ng child class ang method ng parent
method overloading|having several methods with one name but different parameters|pagkakaroon ng ilang method na iisa ang pangalan pero iba ang parameter
composition over inheritance|the advice to build objects from smaller parts rather than long family trees of classes|payo na buuin ang object sa maliliit na bahagi kaysa mahabang mana ng class
a static method|a method called on the class itself, not on an object|method na tinatawag sa mismong class, hindi sa object
~getters and setters|methods that read and change an object's data|mga method na bumabasa at nagbabago ng datos ng object
functional programming|a style that builds programs from pure functions and avoids changing data|istilong gumagamit ng pure function at umiiwas magbago ng datos
procedural programming|a style that runs steps in order using functions|istilong sunod-sunod na hakbang gamit ang function
declarative programming|saying what result you want and leaving the steps to the system, as in SQL|pagsasabi ng gustong resulta at bahala ang system sa hakbang, gaya ng SQL
event-driven programming|a style where code waits for events such as clicks|istilong naghihintay ang code ng event gaya ng click
a programming paradigm|a general style of organizing code|pangkalahatang istilo ng pag-aayos ng code
an exception in programming|an error signal that interrupts normal running and can be caught|senyas ng error na pumuputol sa takbo at puwedeng saluhin
exception handling|catching errors so the program can respond instead of crashing|pagsalo ng error para makatugon ang program sa halip na mag-crash
a stack trace|the list of calls that led to an error; in Python the last line names it|listahan ng tawag papunta sa error; sa Python, nasa huling linya ang pangalan
a software bug|a mistake in code that gives wrong or unexpected results|mali sa code na nagbibigay ng mali o di-inaasahang resulta
debugging|finding and correcting the cause of a bug|paghahanap at pagtatama ng sanhi ng bug
a debugger|a tool that pauses code and shows its values step by step|gamit na nagpapahinto sa code at ipinapakita ang value bawat hakbang
a breakpoint|a mark where a debugger pauses the program|tanda kung saan ihihinto ng debugger ang program
rubber duck debugging|explaining your code aloud to an object, which often reveals the mistake|pagpapaliwanag ng code nang malakas sa isang bagay, madalas lumalabas ang mali
~syntax, runtime and logic errors|three kinds: code that cannot be read, code that fails while running, and code that runs but gives a wrong answer|tatlong uri: hindi mabasang code, pumapalya habang tumatakbo, at tumatakbo pero mali ang sagot
an edge case|an unusual input at the limits, like an empty list|kakaibang input sa hangganan, gaya ng walang lamang list
a code editor|an app for writing code with colors and shortcuts, like VS Code|app sa pagsulat ng code na may kulay at shortcut, gaya ng VS Code
Visual Studio Code|a free code editor by Microsoft that works with many languages|libreng code editor ng Microsoft para sa maraming wika
PyCharm|a Python IDE made by JetBrains|Python IDE na gawa ng JetBrains
Android Studio|Google's IDE for making Android apps|IDE ng Google sa paggawa ng Android app
Xcode|Apple's tool for making iPhone and Mac apps; it runs only on a Mac|gamit ng Apple sa paggawa ng iPhone at Mac app; sa Mac lang tumatakbo
a linter|a tool that points out style problems and likely mistakes in code|gamit na tumuturo ng problema sa istilo at posibleng mali sa code
a code formatter|a tool that arranges spacing and line breaks the same way everywhere|gamit na nag-aayos ng space at linya nang pare-pareho
an indentation|the space at the start of a line; in Python it marks blocks of code|space sa simula ng linya; sa Python, ito ang tanda ng block ng code
a code comment|a note for people that the computer ignores|tala para sa tao na hindi pinapansin ng computer
camelCase|joining words with capitals after the first, like totalPrice|pagdikit ng salita na malaki ang simula ng kasunod, gaya ng totalPrice
snake_case|joining words with underscores, like total_price|pagdikit ng salita gamit ang underscore, gaya ng total_price
boilerplate code|repeated starting code that hardly changes|paulit-ulit na panimulang code na halos hindi nagbabago
spaghetti code|messy code whose flow is hard to follow|magulong code na mahirap sundan
hard-coding|writing fixed values straight into the code|direktang pagsulat ng nakapirming value sa code
a magic number in code|an unexplained number in code; a named constant is clearer|numerong walang paliwanag sa code; mas malinaw ang may pangalang constant
the DRY principle|Do not Repeat Yourself: keep each piece of logic in one place|Do not Repeat Yourself: ilagay sa iisang lugar ang bawat logic
the KISS principle|Keep It Simple: prefer the plain solution that works|Keep It Simple: piliin ang simpleng solusyong gumagana
the YAGNI principle|You Are not Gonna Need It: do not build features before they are needed|You Are not Gonna Need It: huwag gumawa ng feature na hindi pa kailangan
~the SOLID principles|five design rules for object-oriented code, starting with one job per class|limang tuntunin sa object-oriented code, nagsisimula sa isang gawain bawat class
a design pattern|a common, named solution to a design problem in code|karaniwang solusyon na may pangalan sa problema ng disenyo ng code
the singleton pattern|a design where a class has only one object|disenyong iisa lang ang object ng class
the observer pattern|a design where objects are told when another one changes|disenyong sinasabihan ang mga object kapag may nagbago
the factory pattern|a design where one function decides which object to make|disenyong isang function ang nagpapasya kung anong object ang gagawin
the MVC pattern|splitting an app into Model (data), View (screen) and Controller (logic)|paghati ng app sa Model (datos), View (screen) at Controller (logic)
dependency injection|giving an object the things it needs from outside, which makes testing easier|pagbibigay sa object ng kailangan nito mula sa labas, mas madaling i-test
state management in apps|deciding where changing data lives and how screens learn about it|pagpapasya kung nasaan ang nagbabagong datos at paano ito malalaman ng screen
Riverpod|a Flutter package for sharing and watching app state|Flutter package sa pagbabahagi at pagbantay ng app state
~synchronous and asynchronous code|two ways of running: one step at a time, or starting a task and moving on while it waits|dalawang paraan ng takbo: isa-isang hakbang, o sinisimulan ang gawain at tumutuloy habang naghihintay
~concurrency and parallelism|two ideas: concurrency juggles many tasks, parallelism runs them at the same instant|dalawang ideya: salit-salit sa maraming gawain ang concurrency, sabay talaga ang parallelism
a race condition|a bug where the result depends on which thread finishes first|bug na nakadepende ang resulta sa kung aling thread ang mauna
a deadlock|when two tasks wait for each other forever|kapag habambuhay na naghihintayan ang dalawang gawain
a mutex|a lock that lets one thread at a time use shared data|lock na isang thread lang ang gumagamit ng pinagsasaluhang datos
garbage collection|automatic freeing of memory that a program no longer uses|kusang pagpapalaya ng memory na hindi na gamit ng program
a memory leak|memory a program keeps but no longer needs, so use keeps growing|memory na hawak ng program pero hindi na kailangan, kaya lumalaki ang gamit
a pointer in programming|a variable that holds a memory address|variable na may hawak na address sa memory
~stack and heap memory|two memory areas: the stack holds short-lived function data, the heap holds objects that last longer|dalawang bahagi ng memory: panandaliang datos ng function sa stack, mas matagal na object sa heap
regular expressions|patterns for searching text, like [0-9]+ for digits|pattern sa paghahanap sa text, gaya ng [0-9]+ para sa digit
serialization|turning an object into text or bytes so it can be saved or sent|paggawa ng object na text o bytes para mai-save o maipadala
JSON|a text format for data with names and values, used by most web APIs|format ng datos na may pangalan at value, gamit ng karamihan ng web API
YAML|a text format for settings that uses indentation|format ng settings na gumagamit ng indentation
an environment variable|a setting kept outside the code, such as an API key|setting na nasa labas ng code, gaya ng API key
a command-line argument|a value typed after a program's name when starting it|value na tina-type pagkatapos ng pangalan ng program
the standard library|the modules that come with a language|mga module na kasama na sa wika
a dependency in software|outside code that a project needs to work|code mula sa labas na kailangan ng project
a software license|the terms that say how code may be used and shared|mga kondisyon kung paano magagamit at maibabahagi ang code
the MIT License|a short open-source license that allows almost any use if the notice is kept|maikling open-source license na halos lahat ng gamit ay puwede basta panatilihin ang notice
the GNU GPL|an open-source license that asks shared changes to stay open too|open-source license na nag-uutos na bukas din ang ibinabahaging pagbabago
refactoring|improving the structure of code without changing what it does|pagpapahusay ng ayos ng code nang hindi binabago ang ginagawa
~a script and a program|loosely, a script is short code run by an interpreter, a program is a larger built application|karaniwan, script ang maikling code na pinapatakbo ng interpreter, mas malaking application ang program
low-code and no-code tools|tools for building apps mostly by dragging parts instead of typing code|gamit sa paggawa ng app sa pag-drag ng bahagi sa halip na mag-type ng code
vibe coding|building software by describing it to an AI and accepting most of the code|paggawa ng software sa paglalarawan sa AI at pagtanggap ng karamihan ng code
competitive programming|solving coding puzzles against a time limit|paglutas ng coding puzzle na may limit sa oras
LeetCode|a site with coding practice questions often used for interviews|site ng coding practice na madalas gamit sa interview
Stack Overflow|a question and answer site for programmers, started in 2008|site ng tanong at sagot para sa programmer, sinimulan noong 2008
a hackathon|an event where teams build a project in a day or two|event kung saan gumagawa ng project ang mga team sa isa o dalawang araw
a game engine|software with the basic parts of a game, such as graphics and physics|software na may pangunahing bahagi ng laro, gaya ng graphics at physics
Unity as a game engine|a popular engine for 2D and 3D games that uses C#|sikat na engine sa 2D at 3D na laro na gumagamit ng C#
Unreal Engine|Epic Games' engine, known for realistic graphics|engine ng Epic Games, kilala sa makatotohanang graphics
the Godot Engine|a free, open-source engine for 2D and 3D games|libre at open-source na engine para sa 2D at 3D na laro
a Hello World program|the first program many beginners write; it only shows a greeting|unang program ng maraming baguhan; nagpapakita lang ng bati
FizzBuzz|a practice task: print numbers, but Fizz for multiples of 3 and Buzz for multiples of 5|pagsasanay: mag-print ng numero, pero Fizz sa multiple ng 3 at Buzz sa multiple ng 5
zero-based indexing|counting positions from 0, so the first item is item 0|pagbilang ng puwesto mula 0, kaya item 0 ang una
an escape character|a backslash mark for special characters, like \\n for a new line|backslash para sa espesyal na character, gaya ng \\n sa bagong linya
string concatenation|joining pieces of text end to end|pagdudugtong ng mga piraso ng text
integer overflow|when a number grows past what its type can hold and wraps around|kapag lumampas ang numero sa kaya ng type at umikot
truthy and falsy values|values treated as true or false in a test; empty text and 0 count as false|mga value na itinuturing na true o false sa test; false ang walang lamang text at 0
short-circuit evaluation|skipping the second part of an and/or test when the first already decides|paglaktaw sa ikalawang bahagi ng and/or kapag sapat na ang una
a sentinel value|a special value that marks the end or a missing result, like -1|espesyal na value na tanda ng dulo o kawalan, gaya ng -1
a software engineer|a person who designs, builds, tests and maintains software|taong nagdidisenyo, gumagawa, nagte-test at nag-aalaga ng software
a full-stack developer|a developer who works on both the front end and the back end|developer na gumagawa sa front end at back end
a mobile developer|a developer who makes phone apps|developer na gumagawa ng app sa phone
a game developer|a person who makes video games|taong gumagawa ng video game
"""

ACRONYMS = """
OOP|Object-Oriented Programming|organizing code into objects|pag-aayos ng code sa mga object
IDE|Integrated Development Environment|an app with an editor, runner and debugger in one|app na may editor, runner at debugger
SDK|Software Development Kit|tools and libraries for building on a platform|gamit at library sa paggawa para sa platform
API|Application Programming Interface|the set of requests a program accepts from other programs|mga request na tinatanggap ng program mula sa iba
JVM|Java Virtual Machine|the program that runs Java bytecode on any system|program na nagpapatakbo ng Java bytecode sa kahit anong system
JDK|Java Development Kit|the tools needed to write and build Java programs|mga gamit sa pagsulat at pagbuo ng Java program
REPL|Read-Eval-Print Loop|a prompt that runs each line of code as you type it|prompt na pinapatakbo ang bawat linya ng code habang nagta-type
GUI|Graphical User Interface|a screen with windows and buttons to click|screen na may window at button na mapipindot
CLI|Command-Line Interface|a program used by typing commands|program na ginagamit sa pag-type ng utos
MVVM|Model-View-ViewModel|a way to separate screen code from logic|paraan ng paghihiwalay ng code ng screen sa logic
JIT sa programming|Just-In-Time compilation|turning code into machine code while it runs|pagsasalin ng code sa machine code habang tumatakbo
AOT|Ahead-Of-Time compilation|turning code into machine code before it runs|pagsasalin ng code sa machine code bago tumakbo
LTS|Long-Term Support|a version that gets fixes for years|version na may update nang ilang taon
FOSS|Free and Open-Source Software|software anyone may use, study and change|software na magagamit, mapag-aaralan at mababago ng sinuman
WYSIWYG|What You See Is What You Get|an editor that shows the final look while you work|editor na ipinapakita ang huling itsura habang gumagawa
"""

PEOPLE = """
guido_van_rossum|Guido van Rossum|born 1956|is a Dutch programmer who created the Python language and guided it for almost thirty years|Dutch na programmer na lumikha ng Python at gumabay rito nang halos tatlumpung taon|Python
dennis_ritchie|Dennis Ritchie|1941–2011|was an American computer scientist who created the C language and helped build Unix|Amerikanong computer scientist na lumikha ng wikang C at katuwang sa Unix|C;Unix
bjarne_stroustrup|Bjarne Stroustrup|born 1950|is a Danish computer scientist who created C++|Danish na computer scientist na lumikha ng C++|C++
james_gosling|James Gosling|born 1955|is a Canadian computer scientist known as the father of Java|computer scientist na taga-Canada na tinatawag na ama ng Java|Java
yukihiro_matsumoto|Yukihiro Matsumoto|born 1965|is a Japanese programmer who created Ruby to make programmers happy|Hapones na programmer na lumikha ng Ruby para maging masaya ang programmer|Ruby;Matz
anders_hejlsberg|Anders Hejlsberg|born 1960|is a Danish engineer who designed Turbo Pascal, C# and TypeScript|Danish na inhinyero na nagdisenyo ng Turbo Pascal, C# at TypeScript|C#;TypeScript
niklaus_wirth|Niklaus Wirth|1934–2024|was a Swiss computer scientist who designed Pascal and other teaching languages|Swiss na computer scientist na nagdisenyo ng Pascal at iba pang wikang panturo|Pascal
john_backus|John Backus|1924–2007|was an American computer scientist who led the team behind Fortran|Amerikanong computer scientist na namuno sa grupo ng Fortran|Fortran
margaret_hamilton_engineer|Margaret Hamilton|born 1936|is an American software engineer who led the flight software team for the Apollo Moon missions|Amerikanang software engineer na namuno sa flight software ng Apollo|Apollo;NASA
barbara_liskov|Barbara Liskov|born 1939|is an American computer scientist whose work on data abstraction shaped modern programming|Amerikanang computer scientist na humubog sa modernong programming sa data abstraction|Liskov substitution
martin_fowler|Martin Fowler|born 1963|is a British software developer known for his book on refactoring|British na software developer na kilala sa libro tungkol sa refactoring|refactoring
kent_beck|Kent Beck|born 1961|is an American engineer who created Extreme Programming and popularized test-driven development|Amerikanong inhinyero na lumikha ng Extreme Programming at nagpasikat ng test-driven development|TDD
"""

FACTS = """
learn_programming|how|How do I start learning programming? ; How to learn to code? ; Best way to learn coding for beginners|Paano magsimula sa programming? ; Paano matuto mag-code? ; Paano mag-aral ng coding?|Pick one language, such as Python, and learn variables, conditions, loops and functions. Build tiny projects early and practice a little each day. Reading errors is part of the work.|Pumili ng isang wika gaya ng Python at aralin ang variable, kondisyon, loop at function. Gumawa agad ng maliliit na project at magsanay araw-araw. Bahagi ng gawain ang pagbasa ng error.|beginner;coding
first_language|what|What programming language should I learn first? ; Best first programming language?|Anong programming language ang unang aralin? ; Aling programming language ang bagay sa baguhan?|Python is a common first choice because it reads simply. JavaScript suits web pages, Dart or Kotlin phone apps, and C# or GDScript games. The basics carry over, so any of them is a fair start.|Karaniwang una ang Python dahil simple basahin. JavaScript sa web, Dart o Kotlin sa phone app, C# o GDScript sa laro. Nadadala ang batayan sa iba, kaya ayos magsimula sa alinman.|beginner language
python_uses|what|What is Python used for? ; What can you do with Python?|Para saan ang Python? ; Ano ang magagawa sa Python?|Data work, machine learning, web servers, automation, testing and teaching. It is less common for phone apps and high-speed games.|Data, machine learning, web server, automation, testing at pagtuturo. Mas bihira ito sa phone app at mabibilis na laro.|uses of Python
python_name|why|Why is Python called Python? ; Is Python named after a snake?|Bakit Python ang pangalan ng Python? ; Ahas ba ang pinagmulan ng pangalan ng Python?|It was named after the British comedy show Monty Python's Flying Circus, which its creator enjoyed, not after the snake.|Galing ito sa British na comedy show na Monty Python's Flying Circus na gusto ng gumawa, hindi sa ahas.|Monty Python
python_slow|why|Why is Python slow? ; Is Python slower than C?|Bakit mabagal ang Python? ; Mas mabagal ba ang Python kaysa C?|It checks types and translates code while running, so pure Python loops are far slower than C. Heavy math usually runs in libraries such as NumPy, which are written in faster languages.|Sinusuri nito ang type at isinasalin ang code habang tumatakbo, kaya mas mabagal ang loop kaysa C. Sa mabigat na math, gamit ang library gaya ng NumPy na nakasulat sa mas mabilis na wika.|speed of Python
python2_python3|compare|What is the difference between Python 2 and Python 3?|Ano ang pagkakaiba ng Python 2 at Python 3?|Python 3 came out in 2008 with better text handling and a print() function. Python 2 stopped getting updates in January 2020, so new code uses Python 3.|Lumabas ang Python 3 noong 2008 na may mas mahusay na text at print() function. Tumigil ang update ng Python 2 noong Enero 2020, kaya Python 3 ang gamit sa bago.|Python versions|as_of=2026-12
java_vs_javascript|compare|What is the difference between Java and JavaScript? ; Is Java the same as JavaScript?|Ano ang pagkakaiba ng Java at JavaScript? ; Pareho ba ang Java at JavaScript?|They are separate languages. Java is compiled and common in Android and company systems. JavaScript runs in browsers and makes pages interactive. The similar name was mostly marketing.|Magkaibang wika sila. Compiled ang Java at karaniwan sa Android at kumpanya. Tumatakbo sa browser ang JavaScript. Marketing ang dahilan ng magkahawig na pangalan.|Java;JavaScript
flutter_vs_react_native|compare|What is the difference between Flutter and React Native?|Ano ang pagkakaiba ng Flutter at React Native?|Flutter uses Dart and draws its own widgets. React Native uses JavaScript and shows the phone's own parts. Both build Android and iPhone apps from one code base.|Dart ang gamit ng Flutter at sarili nitong widget ang iginuguhit. JavaScript sa React Native at bahagi ng phone mismo ang ipinapakita. Parehong pang-Android at iPhone mula sa isang code.|cross-platform
point_one_point_two|why|Why is 0.1 + 0.2 not equal to 0.3 in programming? ; Why are floats not exact?|Bakit hindi 0.3 ang 0.1 + 0.2 sa programming? ; Bakit hindi eksakto ang float?|Computers store decimals in binary, and 0.1 has no exact binary form, so tiny errors appear. Compare with a small tolerance, and use whole cents or a decimal type for money.|Binary ang imbak ng decimal at walang eksaktong binary ang 0.1, kaya may maliit na mali. Gumamit ng maliit na tolerance sa paghambing, at sentimo o decimal type sa pera.|floating point
is_vs_equals|compare|What is the difference between is and == in Python?|Ano ang pagkakaiba ng is at == sa Python?|The == sign asks if two values are equal. The word is asks if they are the very same object. Use is mainly with None.|Tinatanong ng == kung magkapareho ang value. Tinatanong ng is kung iisang object. Gamitin ang is kadalasan sa None.|identity;equality
sort_vs_sorted|compare|What is the difference between sort() and sorted() in Python?|Ano ang pagkakaiba ng sort() at sorted() sa Python?|sort() changes the list itself and returns None. sorted() leaves the original alone and returns a new list.|Binabago ng sort() ang mismong list at None ang balik. Bagong list ang balik ng sorted() at hindi ginagalaw ang orihinal.|sorting lists
append_vs_extend|compare|What is the difference between append() and extend() in Python?|Ano ang pagkakaiba ng append() at extend() sa Python?|append() adds one item, even if it is a list. extend() adds each item of the other list one by one.|Isang item ang idinadagdag ng append(), kahit list pa. Isa-isang idinadagdag ng extend() ang laman ng ibang list.|lists
shallow_deep_copy|compare|What is the difference between a shallow and a deep copy?|Ano ang pagkakaiba ng shallow at deep copy?|A shallow copy makes a new outer container but shares the items inside. A deep copy also copies everything nested in it.|Bagong lalagyan lang ang gawa ng shallow copy pero pinagsasaluhan ang laman. Kinokopya rin ng deep copy ang lahat ng nasa loob.|copy
mutable_default|why|Why should I not use a list as a default argument in Python?|Bakit hindi dapat list ang default argument sa Python?|The default is made once, when the function is defined, so every call shares the same list. Use None and create the list inside.|Isang beses lang ginagawa ang default, kaya iisang list ang gamit ng lahat ng tawag. Gamitin ang None at gawin ang list sa loob.|default argument
let_const_var|compare|What is the difference between let, const and var in JavaScript?|Ano ang pagkakaiba ng let, const at var sa JavaScript?|let and const live inside the nearest braces; const cannot be reassigned. var is older and is seen by the whole function. Most people use const first, then let.|Sa loob ng pinakamalapit na brace ang let at const; hindi na maitatalaga muli ang const. Luma ang var at kita sa buong function. Karaniwang const muna, saka let.|JavaScript variables
null_vs_undefined|compare|What is the difference between null and undefined in JavaScript?|Ano ang pagkakaiba ng null at undefined sa JavaScript?|undefined means no value was ever given. null is a value the programmer sets on purpose to say empty.|Walang naibigay na value kapag undefined. Sadyang inilalagay ng programmer ang null para sabihing walang laman.|JavaScript null
programming_math|what|Do you need to be good at math to code? ; Is math needed in programming?|Kailangan bang magaling sa math para mag-code? ; Kailangan ba ang math sa programming?|Everyday coding needs clear thinking and basic arithmetic. Games, graphics, data science and AI use more math, which you can learn when you need it.|Malinaw na pag-iisip at simpleng arithmetic ang kailangan sa karaniwang coding. Mas maraming math sa laro, graphics, data science at AI, na maaaring aralin kapag kailangan.|coding math
how_long_learn_code|how|How long does it take to learn programming?|Gaano katagal matuto ng programming?|Many people grasp the basics in two or three months of steady practice. Becoming job-ready often takes a year or more, and it varies a lot by time and goals.|Marami ang nakukuha ang batayan sa dalawa o tatlong buwan ng tuloy-tuloy na praktis. Madalas isang taon o higit bago handa sa trabaho, at malaki ang pagkakaiba ng bawat tao.|learning time
read_error_message|how|How do you read an error message in code? ; What should I do when my code has an error?|Paano basahin ang error message sa code? ; Ano ang gagawin kapag may error ang code?|Read the last line for the error name, then find the file and line number. Check the values there, change one thing at a time, and search the exact message if you are stuck.|Basahin ang huling linya para sa pangalan ng error, saka hanapin ang file at line number. Suriin ang value roon, isa-isa ang baguhin, at i-search ang mismong mensahe kung hindi pa rin.|debugging tips
clean_code|how|How do you write clean code? ; What makes code good?|Paano magsulat ng malinis na code? ; Ano ang magandang code?|Use clear names, keep functions short with one job, avoid repeating logic, and write tests. Comment the reason, not the obvious.|Malinaw na pangalan, maikling function na may isang gawain, walang paulit-ulit na logic, at may test. Dahilan ang ilagay sa comment, hindi ang halata.|clean code
tabs_or_spaces|what|Should I use tabs or spaces? ; Tabs vs spaces in code|Tab ba o space ang dapat sa code?|Follow the project's style. Python's guide asks for four spaces; many JavaScript and Dart projects use two. Never mix both in one file.|Sundin ang istilo ng project. Apat na space sa gabay ng Python; dalawa sa maraming JavaScript at Dart. Huwag paghaluin sa isang file.|indentation style
why_python_popular|why|Why is Python so popular?|Bakit sikat ang Python?|It is easy to read, free, runs almost anywhere and has libraries for nearly every task, especially data and AI.|Madaling basahin, libre, tumatakbo halos saanman at may library sa halos lahat ng gawain, lalo na sa data at AI.|popular language
first_programmer|who|Who was the first computer programmer?|Sino ang unang computer programmer?|Ada Lovelace is often called the first. In 1843 she published steps for Charles Babbage's planned Analytical Engine to compute Bernoulli numbers.|Madalas ituring na una si Ada Lovelace. Noong 1843, naglathala siya ng mga hakbang para sa Analytical Engine ni Charles Babbage.|Ada Lovelace
first_bug|when|What was the first computer bug? ; Why is it called a bug?|Ano ang unang computer bug? ; Bakit bug ang tawag sa mali sa code?|In 1947 operators of the Harvard Mark II found a real moth in a relay and taped it in the log. Engineers had already used the word bug for faults before that.|Noong 1947, nakakita ng totoong gamugamo sa relay ng Harvard Mark II at idinikit sa log. Ginagamit na ng mga inhinyero ang salitang bug bago pa iyon.|moth;Mark II
ai_write_code|what|Can AI write code for me? ; Should beginners use AI to code?|Kaya bang magsulat ng code ang AI? ; Dapat bang gumamit ng AI ang baguhan sa coding?|AI tools can draft code and explain errors, but they make mistakes and can miss security problems. Read and test what they give. Beginners learn more by trying first, then asking.|Kaya ng AI na mag-draft ng code at magpaliwanag ng error, pero nagkakamali ito. Basahin at i-test ang bigay nito. Mas natututo ang baguhan kapag sumubok muna bago magtanong.|AI coding
"""
