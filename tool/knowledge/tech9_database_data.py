"""H6+3 — Tech & IT: databases at SQL (te9). Binabasa ng gen_tech.py. Anyo: tech7 (CODE, HOWTO) at tech1 (GLOSS…)."""

CODE = """
SQL|SELECT|reads chosen columns from a table|binabasa ang piniling column ng table|SELECT name FROM students;
SQL|FROM|names the table to read|pinapangalanan ang table na babasahin|SELECT * FROM orders;
SQL|WHERE|keeps only rows that meet a condition|itinitira lang ang row na pasado sa kondisyon|WHERE age >= 18
SQL|ORDER BY|sorts the result|inaayos ang resulta|ORDER BY price DESC
SQL|GROUP BY|gathers rows with the same value so they can be totaled|pinagsasama ang row na pareho ang value para matotal|GROUP BY city
SQL|HAVING|filters groups after GROUP BY|sinasala ang grupo pagkatapos ng GROUP BY|HAVING COUNT(*) > 5
SQL|DISTINCT|removes repeated rows from the result|inaalis ang ulit na row sa resulta|SELECT DISTINCT city FROM users;
SQL|LIMIT|returns only the first few rows|unang ilang row lang ang ibinabalik|LIMIT 10
SQL|OFFSET|skips some rows before returning results|nilalaktawan ang ilang row bago magbalik|LIMIT 10 OFFSET 20
SQL|TOP|limits rows in Microsoft SQL Server|nililimitahan ang row sa Microsoft SQL Server|SELECT TOP 5 * FROM orders;
SQL|AS|gives a column or table a temporary name|pansamantalang pangalan ng column o table|SELECT price * 2 AS doubled
SQL|INSERT INTO|adds new rows to a table|nagdadagdag ng bagong row sa table|INSERT INTO pets (name) VALUES ('Bantay');
SQL|UPDATE|changes values in rows that already exist|binabago ang value ng umiiral na row|UPDATE pets SET age = 3 WHERE id = 1;
SQL|SET in UPDATE|lists the columns to change and their new values|inililista ang column na babaguhin at bagong value|SET age = 3, name = 'Mingming'
SQL|DELETE|removes rows from a table; without WHERE it removes all of them|binubura ang row; kapag walang WHERE, lahat ay mabubura|DELETE FROM pets WHERE id = 1;
SQL|TRUNCATE|empties a table quickly but keeps its structure|mabilis na inaalis ang laman ng table pero nananatili ang ayos|TRUNCATE TABLE logs;
SQL|CREATE TABLE|makes a new table with named columns|gumagawa ng bagong table na may column|CREATE TABLE pets (id INT, name TEXT);
SQL|CREATE DATABASE|makes a new database|gumagawa ng bagong database|CREATE DATABASE shop;
SQL|ALTER TABLE|changes the structure of a table|binabago ang ayos ng table|ALTER TABLE pets ADD color TEXT;
SQL|DROP TABLE|deletes a table and all its data|binubura ang table at lahat ng laman|DROP TABLE old_logs;
SQL|CREATE INDEX|builds an index so searches on a column run faster|gumagawa ng index para bumilis ang paghahanap sa column|CREATE INDEX i_name ON users(name);
SQL|CREATE VIEW|saves a query under a name so it can be read like a table|sine-save ang query na may pangalan para mabasa gaya ng table|CREATE VIEW adults AS SELECT * FROM users WHERE age >= 18;
SQL|INNER JOIN|returns rows that match in both tables|ibinabalik ang row na tugma sa parehong table|FROM a INNER JOIN b ON a.id = b.a_id
SQL|LEFT JOIN|returns all rows of the left table and matches from the right|lahat ng row ng kaliwang table at ang tugma sa kanan|FROM users u LEFT JOIN orders o ON u.id = o.user_id
SQL|RIGHT JOIN|returns all rows of the right table and matches from the left|lahat ng row ng kanang table at ang tugma sa kaliwa|FROM a RIGHT JOIN b ON a.id = b.a_id
SQL|FULL OUTER JOIN|returns all rows of both tables, matched where possible|lahat ng row ng dalawang table, pinagtutugma kung kaya|FROM a FULL OUTER JOIN b ON a.id = b.a_id
SQL|CROSS JOIN|pairs every row of one table with every row of another|pinapares ang bawat row ng isang table sa bawat row ng iba|FROM sizes CROSS JOIN colors
SQL|SELF JOIN|joins a table to itself, for example staff and their managers|idinudugtong ang table sa sarili, gaya ng empleyado at manager|FROM staff s JOIN staff m ON s.boss_id = m.id
SQL|ON in a join|says which columns must match|sinasabi kung aling column ang dapat magtugma|ON orders.user_id = users.id
SQL|UNION|stacks two results and drops repeated rows|pinagpapatong ang dalawang resulta at inaalis ang ulit|SELECT name FROM a UNION SELECT name FROM b;
SQL|UNION ALL|stacks two results and keeps repeated rows|pinagpapatong ang dalawang resulta kasama ang ulit|SELECT name FROM a UNION ALL SELECT name FROM b;
SQL|INTERSECT|keeps rows found in both results|itinitira ang row na nasa parehong resulta|SELECT id FROM a INTERSECT SELECT id FROM b;
SQL|EXCEPT|keeps rows of the first result that are not in the second|itinitira ang row ng una na wala sa ikalawa|SELECT id FROM a EXCEPT SELECT id FROM b;
SQL|LIKE|matches text patterns, with % for any letters|naghahanap ng pattern sa text, % ang kahit anong letra|WHERE name LIKE 'A%'
SQL|the IN operator|tests if a value is in a list|sinusuri kung nasa listahan ang value|WHERE city IN ('Cebu', 'Tokyo')
SQL|BETWEEN|tests if a value is inside a range, ends included|sinusuri kung nasa saklaw ang value, kasama ang dulo|WHERE price BETWEEN 10 AND 20
SQL|IS NULL|finds rows with no value, since = NULL does not work|hinahanap ang row na walang value, dahil hindi gumagana ang = NULL|WHERE phone IS NULL
SQL|the EXISTS operator|is true when a subquery returns any row|totoo kapag may naibalik na row ang subquery|WHERE EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.id)
SQL|CASE WHEN|returns different values depending on conditions|iba-ibang value ayon sa kondisyon|CASE WHEN score >= 75 THEN 'pass' ELSE 'fail' END
SQL|COUNT()|counts rows|binibilang ang row|SELECT COUNT(*) FROM users;
SQL|SUM()|adds up a column|tinotal ang column|SELECT SUM(amount) FROM sales;
SQL|AVG()|gives the average of a column|ibinibigay ang average ng column|SELECT AVG(price) FROM items;
SQL|MIN()|gives the smallest value of a column|ibinibigay ang pinakamaliit sa column|SELECT MIN(price) FROM items;
SQL|MAX()|gives the largest value of a column|ibinibigay ang pinakamalaki sa column|SELECT MAX(price) FROM items;
SQL|ROUND()|rounds a number to a number of decimals|nagra-round sa takdang decimal|SELECT ROUND(price, 2) FROM items;
SQL|UPPER()|turns text into capital letters|ginagawang malaking letra ang text|SELECT UPPER(name) FROM users;
SQL|LOWER()|turns text into small letters|ginagawang maliit na letra ang text|SELECT LOWER(email) FROM users;
SQL|TRIM()|removes spaces around text|inaalis ang space sa paligid ng text|SELECT TRIM(name) FROM users;
SQL|SUBSTRING()|takes part of a text|kinukuha ang bahagi ng text|SELECT SUBSTRING(code, 1, 3) FROM items;
SQL|CONCAT()|joins texts together|pinagdudugtong ang text|SELECT CONCAT(first_name, ' ', last_name) FROM users;
SQL|COALESCE()|returns the first value that is not null|ibinabalik ang unang value na hindi null|SELECT COALESCE(nickname, name) FROM users;
SQL|CAST()|changes a value to another data type|pinapalitan ang data type ng value|SELECT CAST('12' AS INTEGER);
SQL|NOW()|returns the current date and time in MySQL and PostgreSQL|ibinabalik ang petsa at oras sa MySQL at PostgreSQL|SELECT NOW();
SQL|ROW_NUMBER()|numbers rows in a chosen order|nilalagyan ng numero ang row ayon sa ayos|ROW_NUMBER() OVER (ORDER BY score DESC)
SQL|RANK()|ranks rows and gives ties the same place|nira-rank ang row at pareho ang puwesto ng tabla|RANK() OVER (ORDER BY score DESC)
SQL|LAG()|reads a value from the previous row|binabasa ang value ng naunang row|LAG(sales) OVER (ORDER BY month)
SQL|the OVER clause|sets the group and order a window function looks at|itinatakda ang grupo at ayos na titingnan ng window function|SUM(x) OVER (PARTITION BY city)
SQL|PARTITION BY|splits rows into groups inside a window function|hinahati ang row sa grupo sa loob ng window function|RANK() OVER (PARTITION BY class ORDER BY score DESC)
SQL|the WITH clause|names a temporary result used in the same query|pinapangalanan ang pansamantalang resulta sa query|WITH top AS (SELECT * FROM s LIMIT 5) SELECT * FROM top;
SQL|PRIMARY KEY|marks the column that uniquely identifies each row|minamarkahan ang column na natatangi sa bawat row|id INTEGER PRIMARY KEY
SQL|FOREIGN KEY|links a column to the key of another table|iniuugnay ang column sa key ng ibang table|FOREIGN KEY (user_id) REFERENCES users(id)
SQL|UNIQUE|stops repeated values in a column|pinipigilan ang ulit na value sa column|email TEXT UNIQUE
SQL|NOT NULL|requires a value in the column|kailangang may value ang column|name TEXT NOT NULL
SQL|the DEFAULT constraint|fills in a value when none is given|naglalagay ng value kapag walang ibinigay|status TEXT DEFAULT 'new'
SQL|the CHECK constraint|refuses values that break a rule|tinatanggihan ang value na labag sa tuntunin|CHECK (age >= 0)
SQL|AUTO_INCREMENT|gives each new row the next number in MySQL|awtomatikong susunod na numero sa bawat bagong row sa MySQL|id INT AUTO_INCREMENT PRIMARY KEY
SQL|ON DELETE CASCADE|deletes linked rows when the parent row is deleted|binubura rin ang nakaugnay na row kapag binura ang magulang|REFERENCES users(id) ON DELETE CASCADE
SQL|BEGIN|starts a transaction|nagsisimula ng transaction|BEGIN; UPDATE …; COMMIT;
SQL|COMMIT|saves the changes of a transaction for good|tuluyang sine-save ang pagbabago ng transaction|COMMIT;
SQL|ROLLBACK|undoes the changes of a transaction not yet committed|binabawi ang pagbabago ng transaction na hindi pa na-commit|ROLLBACK;
SQL|SAVEPOINT|marks a spot inside a transaction to roll back to|tanda sa loob ng transaction na puwedeng balikan|SAVEPOINT step1;
SQL|GRANT|gives a user permission|nagbibigay ng pahintulot sa user|GRANT SELECT ON sales TO ana;
SQL|REVOKE|takes a permission back|binabawi ang pahintulot|REVOKE SELECT ON sales FROM ana;
SQL|EXPLAIN|shows how the database plans to run a query|ipinapakita kung paano patatakbuhin ng database ang query|EXPLAIN SELECT * FROM users;
SQLite|PRAGMA|reads or changes SQLite settings|binabasa o binabago ang settings ng SQLite|PRAGMA table_info(users);
SQLite|VACUUM|rebuilds the file to free unused space|binubuo muli ang file para lumaya ang espasyo|VACUUM;
SQLite|FTS|adds fast full-text search to a table|nagdadagdag ng mabilis na paghahanap ng text|CREATE VIRTUAL TABLE n USING fts5(body);
MongoDB|find()|returns documents that match a filter|ibinabalik ang document na tugma sa filter|db.users.find({age: 20})
MongoDB|insertOne()|adds one document to a collection|nagdadagdag ng isang document sa collection|db.users.insertOne({name: "Ana"})
Redis|the SET command|stores a value under a key|nag-iimbak ng value sa ilalim ng key|SET name zoe
"""

HOWTO = """
SQL|find duplicate rows|hanapin ang duplicate na row|SELECT email, COUNT(*) FROM users GROUP BY email HAVING COUNT(*) > 1;
SQL|get the second highest value|kunin ang ikalawang pinakamataas|SELECT DISTINCT salary FROM staff ORDER BY salary DESC LIMIT 1 OFFSET 1;
SQL|count rows in a table|bilangin ang row sa table|SELECT COUNT(*) FROM users;
SQL|get the newest rows|kunin ang pinakabagong row|SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;
SQL|join two tables|pagdugtungin ang dalawang table|SELECT u.name, o.total FROM users u JOIN orders o ON o.user_id = u.id;
SQL|find rows without a match in another table|hanapin ang row na walang katugma sa ibang table|SELECT u.* FROM users u LEFT JOIN orders o ON o.user_id = u.id WHERE o.id IS NULL;
SQL|add a column to a table|magdagdag ng column sa table|ALTER TABLE users ADD COLUMN phone TEXT;
SQL|rename a table|palitan ang pangalan ng table|ALTER TABLE old_name RENAME TO new_name;
SQL|insert several rows at once|magdagdag ng maraming row nang sabay|INSERT INTO pets (name) VALUES ('A'), ('B'), ('C');
SQL|sort by two columns|mag-sort sa dalawang column|ORDER BY last_name, first_name
SQL|search part of a word|maghanap ng bahagi ng salita|SELECT * FROM items WHERE name LIKE '%rice%';
SQL|total sales for each month|itotal ang benta bawat buwan|in SQLite: SELECT strftime('%Y-%m', day) AS m, SUM(amount) FROM sales GROUP BY m;
SQL|copy a table|kopyahin ang table|CREATE TABLE backup AS SELECT * FROM users;
SQL|delete duplicate rows|burahin ang duplicate na row|in SQLite: DELETE FROM t WHERE rowid NOT IN (SELECT MIN(rowid) FROM t GROUP BY email); back up first
SQL|update rows safely|mag-update nang ligtas|run a SELECT with the same WHERE first, then UPDATE inside BEGIN and COMMIT
SQL|get a random row|kumuha ng random na row|SELECT * FROM quotes ORDER BY RANDOM() LIMIT 1;
SQL|write a comment|maglagay ng comment|-- everything after two dashes is ignored
SQL|compute a percentage of the total|kuwentahin ang porsiyento ng kabuuan|SELECT city, 100.0 * COUNT(*) / SUM(COUNT(*)) OVER () FROM users GROUP BY city;
SQLite|list all tables|ilista ang lahat ng table|.tables in the sqlite3 shell, or SELECT name FROM sqlite_master WHERE type = 'table';
SQLite|back up a database|i-back up ang database|.backup copy.db in the sqlite3 shell
MySQL|list all databases|ilista ang lahat ng database|SHOW DATABASES;
MySQL|list all tables|ilista ang lahat ng table|SHOW TABLES;
MySQL|see the columns of a table|makita ang column ng table|DESCRIBE users;
MySQL|back up a database|i-back up ang database|mysqldump -u root -p shop > shop.sql
PostgreSQL|list all tables|ilista ang lahat ng table|\\dt in the psql shell
PostgreSQL|back up a database|i-back up ang database|pg_dump shop > shop.sql
"""

GLOSS = """
a database|an organized collection of data that programs can search and change|nakaayos na koleksiyon ng datos na nahahanap at nababago ng program
a relational database|a database that keeps data in linked tables of rows and columns|database na nasa magkakaugnay na table na may row at column
~a database and a spreadsheet|two tools for data: a spreadsheet suits one person and quick math, a database suits many users, big data and strict rules|dalawang gamit sa datos: bagay sa isang tao at mabilis na kuwenta ang spreadsheet, sa maraming user at malaking datos ang database
~SQL and NoSQL|two families of databases: SQL uses fixed tables, NoSQL stores documents, keys or graphs more freely|dalawang pamilya ng database: nakapirming table sa SQL, mas malayang document, key o graph sa NoSQL
~SQL and MySQL|a language and a product: SQL is the query language, MySQL is one database that uses it|wika at produkto: query language ang SQL, isang database na gumagamit nito ang MySQL
a table in a database|a set of rows and columns about one kind of thing|hanay ng row at column tungkol sa isang uri ng bagay
~a row and a column in a database|two directions: a row is one record, a column is one kind of detail|dalawang direksiyon: isang rekord ang row, isang uri ng detalye ang column
a field in a database|one piece of data in a record, such as a phone number|isang piraso ng datos sa rekord, gaya ng phone number
a record in a database|all the details about one item, stored as a row|lahat ng detalye ng isang item, nakaimbak bilang row
a database schema|the plan of tables, columns, types and links in a database|plano ng table, column, type at ugnay sa database
a query|a request for data from a database|paghingi ng datos mula sa database
a subquery|a query placed inside another query|query sa loob ng isa pang query
a correlated subquery|a subquery that uses values from the outer query's current row|subquery na gumagamit ng value ng row ng query sa labas
a database join|combining rows of two tables by a matching column|pagsasama ng row ng dalawang table ayon sa tugmang column
~INNER JOIN and LEFT JOIN|two joins: INNER keeps only matching rows, LEFT keeps every row of the first table|dalawang join: tugmang row lang sa INNER, lahat ng row ng unang table sa LEFT
~WHERE and HAVING|two filters: WHERE works on rows before grouping, HAVING on groups after|dalawang pansala: sa row bago mag-grupo ang WHERE, sa grupo pagkatapos ang HAVING
~DELETE, TRUNCATE and DROP|three ways to remove: DELETE chosen rows, TRUNCATE all rows, DROP the whole table|tatlong paraan ng pagtanggal: piling row sa DELETE, lahat ng row sa TRUNCATE, buong table sa DROP
~UNION and UNION ALL|two ways to stack results: UNION drops repeats, UNION ALL keeps them and is faster|dalawang pagpatong ng resulta: inaalis ng UNION ang ulit, itinitira ng UNION ALL at mas mabilis
a primary key|the column whose value is different for every row, like an ID number|column na natatangi ang value sa bawat row, gaya ng ID number
a foreign key|a column that points to a row in another table|column na nakaturo sa row ng ibang table
~a primary key and a foreign key|two roles: a primary key names its own row, a foreign key refers to a row elsewhere|dalawang papel: pangalan ng sariling row ang primary key, tumutukoy sa ibang table ang foreign key
a composite key|a key made of two or more columns together|key na binubuo ng dalawa o higit pang column
a candidate key|any column or set that could serve as the primary key|anumang column na puwedeng maging primary key
~a natural key and a surrogate key|two kinds of ID: one taken from real data such as an email, one made up by the system|dalawang uri ng ID: galing sa totoong datos gaya ng email, o gawa ng system
a unique constraint|a rule that no two rows may share a value|tuntuning walang dalawang row na pareho ang value
referential integrity|the rule that every foreign key must point to a row that exists|tuntuning may umiiral na row ang tinuturo ng bawat foreign key
a database index|an extra sorted structure that finds rows fast, at the cost of slower writes|dagdag na nakaayos na estruktura para mabilis mahanap ang row, kapalit ang mas mabagal na sulat
a clustered index|an index that decides the physical order of the rows|index na nagtatakda ng mismong ayos ng row
a full table scan|reading every row because no index helps|pagbasa ng bawat row dahil walang index na makatulong
a query plan|the steps a database chooses to answer a query|mga hakbang na pinili ng database para sagutin ang query
a slow query|a query that takes too long, often because of a missing index|query na masyadong matagal, madalas dahil walang index
database normalization|splitting tables to avoid repeated data|paghati ng table para iwas sa paulit-ulit na datos
first normal form|the rule that each cell holds one value and rows can be told apart|tuntuning isang value lang bawat cell at natatangi ang row
second normal form|first normal form plus every column depending on the whole key|first normal form at nakadepende sa buong key ang bawat column
third normal form|second normal form with no column depending on another non-key column|second normal form at walang column na nakadepende sa hindi key
denormalization|repeating some data on purpose to make reading faster|sadyang pag-ulit ng ilang datos para mabilis ang pagbasa
data redundancy|the same data stored in more than one place|parehong datos na nakaimbak sa higit sa isang lugar
a one-to-many relationship|a link where one row connects to many, like one customer and many orders|ugnay na isang row sa marami, gaya ng isang customer at maraming order
a many-to-many relationship|a link where both sides can have many, like students and classes|ugnay na marami sa magkabilang panig, gaya ng estudyante at klase
a one-to-one relationship|a link where each row matches just one other row|ugnay na isang row sa isang row lang
a junction table|a middle table that links two tables in a many-to-many relationship|gitnang table na nag-uugnay sa dalawang table na many-to-many
an entity-relationship diagram|a drawing of the things in a database and how they are linked|guhit ng mga bagay sa database at ugnayan nila
cardinality in databases|how many rows can match across a link, or how many different values a column has|kung ilang row ang maaaring magtugma, o ilang magkakaibang value ang column
a database transaction|a group of changes that all succeed or all fail together|grupo ng pagbabago na sabay na nagtatagumpay o pumapalya
~the ACID properties|four promises of transactions: atomic, consistent, isolated and durable|apat na pangako ng transaction: atomic, consistent, isolated at durable
atomicity|the promise that a transaction happens completely or not at all|pangakong buo ang transaction o hindi ito nangyari
isolation in databases|the promise that transactions running together do not spoil each other|pangakong hindi nagkakasiraan ang sabay na transaction
durability in databases|the promise that saved changes survive a crash|pangakong nananatili ang na-save kahit mag-crash
a dirty read|reading changes another transaction has not committed yet|pagbasa ng pagbabagong hindi pa na-commit ng iba
database locking|stopping others from changing data while it is being used|pagpigil sa iba na baguhin ang datos habang ginagamit
optimistic locking|letting everyone edit, then checking for conflicts when saving|pagpayag sa lahat na mag-edit, saka titingnan ang salungatan sa pag-save
a stored procedure|a set of SQL steps saved inside the database|mga hakbang na SQL na naka-save sa database
a database trigger|SQL that runs by itself when rows change|SQL na kusang tumatakbo kapag nagbago ang row
a database view|a saved query that looks like a table|naka-save na query na mukhang table
a materialized view|a view whose result is stored and refreshed from time to time|view na nakaimbak ang resulta at nire-refresh paminsan-minsan
a window function|a SQL function that looks at nearby rows without merging them|SQL function na tumitingin sa kalapit na row nang hindi pinagsasama
a common table expression|a named temporary result written with WITH|pansamantalang resultang may pangalan na isinusulat gamit ang WITH
an aggregate function|a function that turns many rows into one value, like SUM|function na ginagawang isang value ang maraming row, gaya ng SUM
a NULL in SQL|a missing or unknown value; it is not zero and not empty text|nawawala o hindi alam na value; hindi zero at hindi blangkong text
a wildcard in SQL|a stand-in character for LIKE: % for any length, _ for one letter|pamalit na character sa LIKE: % sa kahit anong haba, _ sa isang letra
~VARCHAR and CHAR|two text types: VARCHAR varies in length, CHAR always has the same length|dalawang type ng text: pabago-bago ang haba ng VARCHAR, pare-pareho ang CHAR
the DECIMAL type|an exact number type suited to money|eksaktong type ng numero na bagay sa pera
the BLOB type|a type for raw bytes such as pictures|type para sa hilaw na byte gaya ng larawan
the TIMESTAMP type|a type that holds a date and time|type na may petsa at oras
a NoSQL database|a database that does not use fixed tables, such as MongoDB or Redis|database na walang nakapirming table, gaya ng MongoDB o Redis
a document database|a database that stores JSON-like documents|database na nag-iimbak ng document na parang JSON
a key-value store|a database that finds each value by one key, very fast|database na nahahanap ang value gamit ang isang key, napakabilis
a graph database|a database built for links between things, such as friends|database para sa ugnayan ng mga bagay, gaya ng magkakaibigan
a column-family database|a database that groups columns for very large data, such as Cassandra|database na iginugrupo ang column para sa napakalaking datos, gaya ng Cassandra
a time series database|a database tuned for values recorded over time|database para sa value na itinatala sa paglipas ng oras
an in-memory database|a database that keeps data in RAM for speed|database na nasa RAM ang datos para bumilis
an embedded database|a database that runs inside an app without a server, such as SQLite|database na nasa loob ng app at walang server, gaya ng SQLite
a distributed database|a database spread over several computers|database na nakakalat sa ilang computer
the CAP theorem|the rule that when a network splits, a distributed database must choose between consistent and available|tuntuning kapag naputol ang network, pipili ang distributed database ng consistent o available
eventual consistency|copies of data may differ for a moment but match later|puwedeng magkaiba sandali ang kopya pero magtutugma rin
database replication|keeping copies of a database on other servers|pagpapanatili ng kopya ng database sa ibang server
~a primary and a replica database|two roles: the primary takes the writes, replicas copy it and serve reads|dalawang papel: sa primary ang sulat, kumokopya at nagpapabasa ang replica
database sharding|splitting one large database into parts on different servers|paghati ng malaking database sa iba-ibang server
table partitioning|splitting one table into pieces, for example by month|paghati ng isang table sa piraso, gaya ng bawat buwan
connection pooling|keeping a few open database connections and sharing them|pagpapanatili ng ilang bukas na koneksiyon sa database at paghahati nito
a database migration|a scripted change to a database's structure or its move to another system|naka-script na pagbabago sa ayos ng database o paglipat sa ibang system
a database backup|a copy kept for restoring lost data; test that it can be restored|kopyang pambalik ng nawalang datos; subukan kung naibabalik nga
a seed file for databases|starting data loaded for testing|panimulang datos para sa testing
a database cursor|a pointer that goes through results row by row|pointer na dumadaan sa resulta nang row por row
the N+1 query problem|running one extra query per row when one join would do|dagdag na query bawat row kahit sapat ang isang join
a prepared statement|a query sent with blanks and filled with values safely|query na may patlang na ligtas na nilalagyan ng value
a data dictionary|a list explaining each table and column|listahang nagpapaliwanag sa bawat table at column
data integrity|data that stays correct and complete|datos na nananatiling tama at kumpleto
data validation|checking data before it is accepted|pagsuri sa datos bago tanggapin
~structured and unstructured data|two kinds: data in neat fields, and data like photos or free text|dalawang uri: datos na nasa malinaw na field, at datos gaya ng larawan o malayang text
~OLTP and OLAP|two uses: OLTP handles daily transactions, OLAP answers large analysis questions|dalawang gamit: araw-araw na transaction sa OLTP, malaking pagsusuri sa OLAP
a star schema|a warehouse design with one fact table surrounded by detail tables|disenyo ng warehouse na may isang fact table na napapaligiran ng detalye
a flat file database|data kept in a single plain file, such as CSV|datos na nasa iisang simpleng file, gaya ng CSV
row-level security|rules that decide which rows each user may see|tuntunin kung aling row ang makikita ng bawat user
soft delete|marking a row as deleted instead of removing it|pagmarka sa row bilang bura sa halip na tuluyang alisin
an audit trail in databases|a record of who changed what and when|talaan kung sino ang nagbago ng ano at kailan
MySQL|a popular open-source relational database now owned by Oracle|sikat na open-source relational database na pag-aari na ng Oracle
PostgreSQL|a free relational database known for reliability and many features|libreng relational database na kilala sa tibay at dami ng feature
SQLite|a small database that lives in one file and is built into phones and browsers|maliit na database sa iisang file, nasa loob na ng phone at browser
MariaDB|a free database split off from MySQL by its original makers|libreng database na humiwalay sa MySQL, gawa ng orihinal na gumawa nito
Microsoft SQL Server|Microsoft's relational database for companies|relational database ng Microsoft para sa kumpanya
Oracle Database|a large commercial database used by big companies and banks|malaking komersiyal na database na gamit ng malalaking kumpanya at bangko
Microsoft Access|a desktop database with forms and reports, part of Office for Windows|desktop database na may form at report, bahagi ng Office sa Windows
MongoDB|a database that stores flexible JSON-like documents|database na nag-iimbak ng malayang document na parang JSON
Redis|a very fast in-memory store often used for caching|napakabilis na in-memory store na madalas gamit sa caching
Apache Cassandra|a database spread over many servers for very large data|database na nakakalat sa maraming server para sa napakalaking datos
Neo4j|a well-known graph database|kilalang graph database
Elasticsearch|a search engine that stores and finds text quickly|search engine na mabilis mag-imbak at maghanap ng text
DynamoDB|Amazon's managed key-value and document database|key-value at document database ng Amazon
Firestore|Google's cloud document database, part of Firebase|cloud document database ng Google, bahagi ng Firebase
BigQuery|Google's service for running SQL on very large data|serbisyo ng Google sa pagpapatakbo ng SQL sa napakalaking datos
Snowflake as a data platform|a cloud data warehouse service|serbisyo ng cloud data warehouse
DuckDB|a small analytics database that runs inside a program|maliit na analytics database na tumatakbo sa loob ng program
DBeaver|a free app for browsing many kinds of databases|libreng app sa pagtingin ng iba-ibang database
phpMyAdmin|a web page for managing MySQL databases|web page sa pamamahala ng MySQL database
pgAdmin|the main free tool for managing PostgreSQL|pangunahing libreng gamit sa pamamahala ng PostgreSQL
a database administrator|a person who keeps databases fast, safe and backed up|taong nagpapanatiling mabilis, ligtas at naka-backup ang database
"""

ACRONYMS = """
DBMS|Database Management System|the software that stores and serves data|software na nag-iimbak at naglalabas ng datos
RDBMS|Relational Database Management System|a DBMS that uses linked tables|DBMS na gumagamit ng magkakaugnay na table
SQL|Structured Query Language|the language for relational databases|wika para sa relational database
DDL|Data Definition Language|SQL that builds structure, like CREATE and ALTER|SQL na gumagawa ng ayos, gaya ng CREATE at ALTER
DML|Data Manipulation Language|SQL that changes data, like INSERT and UPDATE|SQL na nagbabago ng datos, gaya ng INSERT at UPDATE
DCL sa database|Data Control Language|SQL for permissions, like GRANT|SQL sa pahintulot, gaya ng GRANT
ACID sa database|Atomicity, Consistency, Isolation, Durability|the promises of safe transactions|mga pangako ng ligtas na transaction
ORM|Object-Relational Mapping|a tool that lets code use tables as objects|gamit na ginagawang object ang table sa code
ERD|Entity-Relationship Diagram|a drawing of tables and their links|guhit ng table at ugnayan
CTE|Common Table Expression|a named result written with WITH|resultang may pangalan na gamit ang WITH
DBA|Database Administrator|the person who takes care of databases|taong nag-aalaga ng database
"""

FACTS = """
learn_sql|how|How do I learn SQL? ; Is SQL hard to learn?|Paano matuto ng SQL? ; Mahirap ba ang SQL?|The basics are quick: SELECT, WHERE, ORDER BY, then JOIN and GROUP BY. Practice on a small SQLite database with data you know, such as your own expenses.|Mabilis ang batayan: SELECT, WHERE, ORDER BY, saka JOIN at GROUP BY. Magsanay sa maliit na SQLite database na may datos na alam mo, gaya ng gastos mo.|SQL beginner
sql_order_execution|what|In what order does SQL run a query? ; SQL order of execution|Ano ang ayos ng pagtakbo ng SQL query?|FROM and JOIN first, then WHERE, GROUP BY, HAVING, SELECT, ORDER BY and LIMIT. That is why WHERE cannot use a name made in SELECT.|Una ang FROM at JOIN, saka WHERE, GROUP BY, HAVING, SELECT, ORDER BY at LIMIT. Kaya hindi magamit ng WHERE ang pangalang ginawa sa SELECT.|execution order
which_database|how|Which database should I use for my app? ; How do I choose a database?|Aling database ang gagamitin sa app? ; Paano pumili ng database?|SQLite for one device or a small tool. PostgreSQL or MySQL for a shared web app. A document store when records vary a lot. Redis as a fast helper, not the only copy.|SQLite sa isang device o maliit na tool. PostgreSQL o MySQL sa web app na maraming user. Document store kapag iba-iba ang rekord. Redis bilang mabilis na katulong, hindi nag-iisang kopya.|choose database
slow_query_fix|how|How do I make a slow SQL query faster? ; Why is my SQL query slow?|Paano pabilisin ang mabagal na SQL query? ; Bakit mabagal ang SQL query?|Run EXPLAIN, add an index on columns used in WHERE and JOIN, ask only for needed columns, and avoid one query per row in a loop.|Patakbuhin ang EXPLAIN, maglagay ng index sa column ng WHERE at JOIN, kailangang column lang ang kunin, at iwasan ang isang query bawat row sa loop.|optimize query
index_everything|why|Why not index every column? ; Can you have too many indexes?|Bakit hindi lagyan ng index ang lahat ng column? ; Puwede bang sumobra ang index?|Each index takes space and must be updated on every insert, update and delete. Index the columns you search or join on often.|Kumakain ng espasyo ang bawat index at kailangang i-update sa bawat insert, update at delete. I-index lang ang madalas hanapin o i-join.|too many indexes
store_passwords_db|what|What is the safe way to store user passwords in a database? ; Hashing user passwords in a database|Ano ang ligtas na pag-store ng password ng user sa database?|Never as plain text. Store a slow, salted hash made with a tool such as Argon2 or bcrypt, or let a trusted login service handle it.|Huwag kailanman bilang plain text. Mag-store ng mabagal at may salt na hash gaya ng Argon2 o bcrypt, o ipaubaya sa pinagkakatiwalaang login service.|password hash
store_images_db|what|Should I store images in a database? ; Where should an app keep its images?|Dapat bang i-store ang larawan sa database?|Usually keep files in a folder or object storage and save only the path. Small images in SQLite can be fine for a phone app.|Karaniwang nasa folder o object storage ang file at path lang ang nasa database. Ayos ang maliit na larawan sa SQLite ng phone app.|images
forgot_where|what|What happens if I forget WHERE in an UPDATE or DELETE?|Ano ang mangyayari kapag nakalimutan ang WHERE sa UPDATE o DELETE?|Every row is changed or deleted. If you are in a transaction, use ROLLBACK at once. Otherwise you need a backup.|Mababago o mabubura ang lahat ng row. Kung nasa transaction, mag-ROLLBACK agad. Kung hindi, backup ang kailangan.|missing WHERE
sql_inventor|who|Who invented SQL? ; When was SQL created?|Sino ang nag-imbento ng SQL? ; Kailan ginawa ang SQL?|Donald Chamberlin and Raymond Boyce at IBM created it in the early 1970s as SEQUEL, based on Edgar Codd's relational model.|Ginawa ito nina Donald Chamberlin at Raymond Boyce sa IBM noong simula ng 1970s bilang SEQUEL, batay sa relational model ni Edgar Codd.|SEQUEL;IBM
sql_pronounce|how|How do you pronounce SQL?|Paano bigkasin ang SQL?|Both are common: the letters S-Q-L, and the word sequel, from its first name.|Parehong karaniwan ang mga letrang S-Q-L at ang salitang sequel, mula sa una nitong pangalan.|sequel
excel_to_database|when|When should I move from Excel to a database?|Kailan dapat lumipat mula Excel sa database?|When several people edit at once, files get slow, the same details repeat across sheets, or mistakes in one cell cause trouble.|Kapag sabay-sabay ang nag-e-edit, mabagal na ang file, paulit-ulit ang detalye sa mga sheet, o nakakagulo ang mali sa isang cell.|spreadsheet to database
"""

PEOPLE = """
edgar_codd|Edgar F. Codd|1923–2003|was a British computer scientist at IBM who proposed the relational model of databases in 1970|British na computer scientist sa IBM na nagmungkahi ng relational model ng database noong 1970|relational model
larry_ellison|Larry Ellison|born 1944|is an American businessman who co-founded Oracle in 1977|Amerikanong negosyante na katuwang sa pagtatag ng Oracle noong 1977|Oracle
richard_hipp|D. Richard Hipp|born 1961|is an American programmer who created SQLite in 2000|Amerikanong programmer na lumikha ng SQLite noong 2000|SQLite
michael_stonebraker|Michael Stonebraker|born 1943|is an American computer scientist whose Postgres project became PostgreSQL|Amerikanong computer scientist na ang proyektong Postgres ay naging PostgreSQL|PostgreSQL
michael_widenius|Michael Widenius|born 1962|is a Finnish programmer who co-created MySQL and later MariaDB, both named after his daughters|Finnish na programmer na katuwang sa MySQL at MariaDB, parehong ipinangalan sa mga anak niya|MySQL;MariaDB
"""
