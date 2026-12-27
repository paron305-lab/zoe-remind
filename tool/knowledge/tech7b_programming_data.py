"""H6+3 — dagdag sa te7: JavaScript/HTML DOM, Java/C, NumPy/pandas, regex, petsa, Flutter. Binabasa ng gen_tech.py kasama ng tech7."""

CODE = """
NumPy|np.array()|makes an array from a list|gumagawa ng array mula sa list|np.array([1, 2, 3])
NumPy|np.zeros()|makes an array filled with zeros|gumagawa ng array na puro zero|np.zeros((2, 3))
NumPy|np.arange()|makes evenly spaced numbers with a step|gumagawa ng pantay na numero na may hakbang|np.arange(0, 10, 2)
NumPy|np.linspace()|makes a set count of evenly spaced numbers|gumagawa ng takdang bilang ng pantay na numero|np.linspace(0, 1, 5)
NumPy|np.reshape()|changes the rows and columns of an array|binabago ang row at column ng array|a.reshape(2, 3)
NumPy|np.dot()|multiplies vectors or matrices|nagmu-multiply ng vector o matrix|np.dot(a, b)
NumPy|np.mean()|computes the average of an array|kinukuwenta ang average ng array|np.mean(a)
NumPy|np.where()|picks values depending on a condition|pumipili ng value ayon sa kondisyon|np.where(a > 0, a, 0)
pandas|read_csv()|loads a CSV file into a table|nilo-load ang CSV file bilang table|df = pd.read_csv("sales.csv")
pandas|a DataFrame|holds data in rows and columns|may hawak na datos sa row at column|pd.DataFrame({"name": ["Ana"], "age": [20]})
pandas|a Series|holds one column of data with labels|isang column ng datos na may label|df["age"]
pandas|head()|shows the first rows of a table|ipinapakita ang unang row ng table|df.head(5)
pandas|info()|lists columns, types and missing values|inililista ang column, type at kulang na value|df.info()
pandas|describe()|gives count, mean, minimum and maximum of number columns|ibinibigay ang bilang, mean, minimum at maximum|df.describe()
pandas|groupby()|groups rows so each group can be summarized|iginugrupo ang row para mabuod|df.groupby("city")["sales"].sum()
pandas|merge()|joins two tables on a shared column|pinagdudugtong ang dalawang table sa parehong column|pd.merge(a, b, on="id")
pandas|dropna()|removes rows with missing values|inaalis ang row na may kulang|df.dropna()
pandas|fillna()|replaces missing values|pinapalitan ang kulang na value|df["age"].fillna(0)
pandas|sort_values()|sorts a table by a column|inaayos ang table ayon sa column|df.sort_values("sales", ascending=False)
pandas|value_counts()|counts how often each value appears|binibilang kung gaano kadalas ang bawat value|df["city"].value_counts()
pandas|loc|selects rows and columns by label or condition|pumipili ng row at column ayon sa label o kondisyon|df.loc[df["age"] > 18, "name"]
pandas|iloc|selects rows and columns by position|pumipili ng row at column ayon sa puwesto|df.iloc[0, 1]
pandas|pivot_table()|summarizes data in a grid like an Excel pivot table|binubuod ang datos sa grid gaya ng pivot table sa Excel|df.pivot_table(index="city", values="sales", aggfunc="sum")
pandas|to_excel()|saves a table as an Excel file|sine-save ang table bilang Excel file|df.to_excel("out.xlsx", index=False)
JavaScript|getElementById()|finds the page element with a given id|hinahanap ang element na may ganoong id|document.getElementById("menu")
JavaScript|createElement()|makes a new page element|gumagawa ng bagong element sa pahina|document.createElement("li")
JavaScript|innerHTML|reads or sets the HTML inside an element; unsafe with user text|binabasa o itinatakda ang HTML sa loob; delikado sa text ng user|box.innerHTML = "<b>Hi</b>"
JavaScript|textContent|reads or sets plain text in an element|binabasa o itinatakda ang simpleng text ng element|box.textContent = "Hi"
JavaScript|classList|adds or removes CSS classes on an element|nagdadagdag o nag-aalis ng CSS class|box.classList.add("open")
JavaScript|preventDefault()|stops the browser's normal action, such as sending a form|pinipigilan ang karaniwang kilos ng browser, gaya ng pag-submit ng form|event.preventDefault()
JavaScript|Object.keys()|lists the property names of an object|inililista ang pangalan ng property ng object|Object.keys({a: 1, b: 2}) gives ["a", "b"]
JavaScript|array find()|returns the first item that passes a test|ibinabalik ang unang item na pasado|users.find(u => u.id === 3)
JavaScript|array some()|checks if at least one item passes a test|sinusuri kung may pumasa kahit isa|nums.some(n => n > 5)
JavaScript|array every()|checks if all items pass a test|sinusuri kung pasado ang lahat|nums.every(n => n > 0)
JavaScript|toFixed()|writes a number with a set count of decimals as text|isinusulat ang numero na may takdang decimal bilang text|(3.14159).toFixed(2) gives "3.14"
JavaScript|Promise.all()|waits for several promises to finish together|hinihintay matapos ang ilang promise|await Promise.all([a, b])
JavaScript|the optional chaining operator|reads a property safely when the object may be missing|ligtas na binabasa ang property kahit wala ang object|user?.address?.city
JavaScript|the nullish coalescing operator|gives a backup only for null or undefined|nagbibigay ng kapalit kapag null o undefined lang|name ?? "Guest"
JavaScript|NaN|marks the result of invalid math|tanda ng resulta ng maling math|Number("abc")
Java|public static void main|is the method where a Java program starts|method kung saan nagsisimula ang Java program|public static void main(String[] args)
Java|the new keyword|creates an object from a class|gumagawa ng object mula sa class|Dog d = new Dog();
Java|the extends keyword|makes a class inherit from another|pinapamana sa class ang isa pang class|class Dog extends Animal
Java|the implements keyword|makes a class follow an interface|pinapasunod ang class sa interface|class Dog implements Runnable
Java|the private keyword|hides a field or method from other classes|itinatago ang field o method sa ibang class|private int age;
Java|the public keyword|lets any class use a field or method|pinapagamit sa lahat ng class ang field o method|public void run()
Java|the static keyword|ties a member to the class instead of an object|ikinakabit ang member sa class sa halip na sa object|static int count;
Java|ArrayList|is a list that can grow|list na lumalaki|ArrayList<String> names = new ArrayList<>();
Java|HashMap|stores key and value pairs|nag-iimbak ng pares na key at value|map.put("Ana", 20);
Java|the Scanner class|reads typed input|bumabasa ng tina-type na input|Scanner in = new Scanner(System.in);
C|printf()|prints formatted text|nagpi-print ng naka-format na text|printf("%d", 5);
C|scanf()|reads formatted input|bumabasa ng naka-format na input|scanf("%d", &n);
C|malloc()|reserves memory by hand|manwal na naglalaan ng memory|int *p = malloc(10 * sizeof(int));
C|free()|gives back memory taken with malloc|ibinabalik ang memory na kinuha ng malloc|free(p);
C|sizeof|gives the size of a type in bytes|ibinibigay ang laki ng type sa byte|sizeof(int)
C|the include directive|brings in a header file before compiling|ipinapasok ang header file bago i-compile|#include <stdio.h>
C|a struct|groups several values under one type|iginugrupo ang ilang value sa isang type|struct Point { int x, y; };
C++|cout|prints to the screen|nagpi-print sa screen|std::cout << "Hi";
C++|cin|reads typed input|bumabasa ng tina-type na input|std::cin >> n;
C++|a vector|is an array that grows by itself|array na kusang lumalaki|std::vector<int> v; v.push_back(1);
Flutter|the Container widget|adds size, color, padding or a border around a child|naglalagay ng laki, kulay, padding o border sa child|Container(padding: EdgeInsets.all(8), child: t)
Flutter|the Expanded widget|makes a child fill the leftover space in a Row or Column|pinapupuno sa child ang natirang espasyo sa Row o Column|Expanded(child: text)
Flutter|the Stack widget|places children on top of each other|pinagpapatong-patong ang mga child|Stack(children: [photo, label])
Flutter|the Padding widget|adds space around a child|nagdadagdag ng espasyo sa paligid ng child|Padding(padding: EdgeInsets.all(16), child: t)
Flutter|the SizedBox widget|gives a fixed size or a gap|nagbibigay ng takdang laki o puwang|SizedBox(height: 12)
Flutter|the TextField widget|lets the user type text|nagpapa-type ng text sa user|TextField(controller: name)
Flutter|the GestureDetector widget|reacts to taps, drags and other touches|tumutugon sa tap, drag at iba pang hawak|GestureDetector(onTap: open, child: box)
Flutter|the FutureBuilder widget|builds the screen from data that arrives later|binubuo ang screen mula sa datos na darating pa|FutureBuilder(future: load(), builder: show)
Flutter|the SafeArea widget|keeps content away from notches and system bars|inilalayo ang laman sa notch at system bar|SafeArea(child: page)
Flutter|initState()|runs once when a stateful widget is created|tumatakbo nang isang beses pagkagawa ng stateful widget|void initState() { super.initState(); }
Flutter|dispose()|cleans up controllers when a widget is removed|naglilinis ng controller kapag inalis ang widget|void dispose() { name.dispose(); super.dispose(); }
"""

TOKENS = """
the caret in regex|matches the start of a line or text|tumutugma sa simula ng linya o text|^Hi
the dollar sign in regex|matches the end of a line or text|tumutugma sa dulo ng linya o text|end$
the dot in regex|matches any one character except a new line|tumutugma sa kahit anong isang character maliban sa bagong linya|c.t finds cat and cut
the star in regex|matches the item before it zero or more times|tumutugma sa nauna nang zero o higit na beses|ab* finds a, ab and abb
the plus in regex|matches the item before it one or more times|tumutugma sa nauna nang isa o higit na beses|[0-9]+ finds 42
the question mark in regex|makes the item before it optional|ginagawang opsyonal ang nauna|colou?r finds color and colour
square brackets in regex|match one character from a set|tumutugma sa isang character mula sa grupo|[aeiou]
curly braces in regex|set how many times the item before repeats|nagtatakda kung ilang ulit ang nauna|[0-9]{4} finds 2026
parentheses in regex|group part of a pattern and remember what matched|iginugrupo ang bahagi ng pattern at tinatandaan ang tugma|(ha)+ finds haha
backslash d in regex|matches a digit|tumutugma sa digit|\\d\\d finds 07
backslash w in regex|matches a letter, digit or underscore|tumutugma sa letra, digit o underscore|\\w+ finds a word
backslash s in regex|matches a space, tab or new line|tumutugma sa space, tab o bagong linya|\\s+
"""

HOWTO = """
Python|check if a string contains a word|malaman kung may salita sa string|"cat" in text
Python|find the smallest number in a list|hanapin ang pinakamaliit na numero sa list|min(nums)
Python|add all numbers in a list|itotal ang numero sa list|sum(nums)
Python|sort words by length|ayusin ang salita ayon sa haba|sorted(words, key=len)
Python|remove an item from a list by position|alisin ang item sa list ayon sa puwesto|del nums[2], or nums.pop(2)
Python|remove a key from a dictionary|alisin ang key sa dictionary|ages.pop("Ana", None)
Python|loop with an index|mag-loop na may index|for i, x in enumerate(items):
Python|loop through two lists together|mag-loop sa dalawang list nang sabay|for a, b in zip(xs, ys):
Python|convert Celsius to Fahrenheit|i-convert ang Celsius sa Fahrenheit|f = c * 9 / 5 + 32
Python|check if a year is a leap year|malaman kung leap year|import calendar; calendar.isleap(2028)
Python|save data as JSON|mag-save ng datos bilang JSON|json.dump(data, open("a.json", "w"))
Python|read a JSON file|magbasa ng JSON file|import json; data = json.load(open("a.json"))
Python|list files in a folder|ilista ang file sa folder|from pathlib import Path; list(Path(".").glob("*.txt"))
Python|rename a file|palitan ang pangalan ng file|import os; os.rename("old.txt", "new.txt")
Python|make a random password|gumawa ng random na password|import secrets; secrets.token_urlsafe(16)
Python|draw a simple chart|gumuhit ng simpleng chart|import matplotlib.pyplot as plt; plt.plot([1, 4, 9]); plt.show()
Python|send values to a program from the command line|magpasa ng value mula sa command line|import sys; sys.argv[1]
Python|count from 10 down to 1|magbilang mula 10 pababa sa 1|for i in range(10, 0, -1): print(i)
Python|repeat a string|ulitin ang string|"ha" * 3 gives "hahaha"
Python|find common items in two lists|hanapin ang parehong item sa dalawang list|set(a) & set(b)
JavaScript|join two arrays|pagsamahin ang dalawang array|[...a, ...b]
JavaScript|check if a string contains a word|malaman kung may salita sa string|text.includes("cat")
JavaScript|find the largest number in an array|hanapin ang pinakamalaki sa array|Math.max(...nums)
JavaScript|wait a few seconds|maghintay ng ilang segundo|await new Promise(r => setTimeout(r, 2000))
JavaScript|hide a page element|itago ang element sa pahina|box.style.display = "none"
JavaScript|save data in the browser|mag-save ng datos sa browser|localStorage.setItem("name", "Ana")
JavaScript|handle an error|humawak ng error|try { run(); } catch (e) { console.error(e); }
Java|make an array|gumawa ng array|int[] nums = {1, 2, 3};
Java|loop through a list|mag-loop sa list|for (String n : names) { }
Java|convert a string to a number|gawing numero ang string|Integer.parseInt("5")
Flutter|show a short message|magpakita ng maikling mensahe|ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Saved")))
Flutter|run an app on a phone|patakbuhin ang app sa phone|turn on USB debugging, connect the phone, then flutter run
Flutter|go back to the previous screen|bumalik sa nakaraang screen|Navigator.pop(context)
"""
