"""H6+2 — Tech & IT: internet at networking (te4). Binabasa ng gen_tech.py.

PORTS: numero|protocol|gamit EN|gamit TL    HTTP: code|pangalan|kahulugan EN|kahulugan TL
CCTLD: dulo|bansa EN|bansa TL               GTLD: dulo|gamit EN|gamit TL
Ibang anyo: tingnan ang tech1_hardware_data.py.
"""

TERMS = """
@ te4 define computer_networking_bonaventure
the internet|internet|The internet is a worldwide network of networks that share the TCP/IP rules. The web, email, games and calls are services that run on it.|Ang internet ay pandaigdigang network ng mga network na gumagamit ng TCP/IP. Serbisyong tumatakbo rito ang web, email, laro at tawag.|network of networks
q How does the internet work? || Paano gumagana ang internet?
~the internet and the web|internet at web|The internet is the network itself. The World Wide Web is the pages and links you open in a browser, just one of the services that use the internet.|Ang internet ang mismong network. Ang World Wide Web ay mga pahina at link na binubuksan sa browser, isa lang sa mga serbisyong gumagamit ng internet.|www
a computer network|computer network|A computer network is two or more devices connected so they can share data, internet, files or printers.|Ang computer network ay dalawa o higit na device na magkakaugnay para magbahagi ng datos, internet, file o printer.|LAN;WAN
~a LAN and a WAN|LAN at WAN|A LAN covers a small area such as a home or office. A WAN links places far apart, such as branches in different cities. The internet is the largest WAN.|Maliit na lugar ang sakop ng LAN gaya ng bahay o opisina. Malalayong lugar ang pinag-uugnay ng WAN. Internet ang pinakamalaking WAN.|local area network;wide area network
~a modem and a router|modem at router|A modem or ONT turns your provider's signal into internet. A router shares that internet with many devices. Many providers give one box that does both.|Ginagawang internet ng modem o ONT ang signal ng provider. Ipinapamahagi ito ng router sa maraming device. Madalas, isang kahon lang ang gumagawa ng dalawa.|ONT;gateway
~a router and a switch|router at switch|A switch connects devices inside one network by cable. A router connects different networks, such as your home and the internet.|Nagkokonekta ang switch ng mga device sa loob ng iisang network gamit ang kable. Magkaibang network ang pinag-uugnay ng router, gaya ng bahay at internet.
~a hub and a switch|hub at switch|A hub repeats data to every port. A switch learns which device is on which port and sends data only there, so it is faster and more private. Hubs are obsolete.|Inuulit ng hub ang datos sa lahat ng port. Natututunan ng switch kung saang port ang device at doon lang nagpapadala, kaya mas mabilis at pribado. Laos na ang hub.
an IP address|IP address|An IP address is the number that identifies a device on a network, such as 192.168.1.5. It works like a delivery address for data.|Ang IP address ay numerong pagkakakilanlan ng device sa network, gaya ng 192.168.1.5. Parang address na padadalhan ng datos.|Internet Protocol
~IPv4 and IPv6|IPv4 at IPv6|IPv4 has about 4.3 billion addresses, written like 192.0.2.1, and they ran out. IPv6 uses 128 bits, written like 2001:db8::1, which gives a practically endless supply.|Mga 4.3 bilyon ang address ng IPv4, gaya ng 192.0.2.1, at naubos na. 128 bits ang IPv6, gaya ng 2001:db8::1, kaya halos hindi mauubos.
~public and private IP addresses|public at private IP address|A public IP is seen on the internet and given by your provider. Private ones, like 192.168.x.x and 10.x.x.x, work only inside your network. The router translates between them.|Nakikita sa internet ang public IP na bigay ng provider. Sa loob lang ng network ang private, gaya ng 192.168.x.x at 10.x.x.x. Router ang nagsasalin.|NAT
~static and dynamic IP addresses|static at dynamic IP address|A static IP stays the same, useful for servers. A dynamic IP may change and is what most homes have.|Hindi nagbabago ang static IP, bagay sa server. Puwedeng magbago ang dynamic at ito ang karaniwan sa bahay.|DHCP
a MAC address|MAC address|A MAC address is a 48-bit hardware number of a network card, written like 00:1A:2B:3C:4D:5E. It works inside the local network. Phones often use a random one for privacy.|Ang MAC address ay 48-bit na numero ng network card, gaya ng 00:1A:2B:3C:4D:5E. Gamit ito sa loob ng lokal na network. Random ang gamit ng maraming phone para sa privacy.|hardware address
DNS|=|DNS, the Domain Name System, turns names like example.com into IP addresses. It is often compared to the internet's phone book.|Ang DNS o Domain Name System ang nagsasalin ng pangalan gaya ng example.com sa IP address. Madalas itong ihambing sa phone book ng internet.|Domain Name System;nameserver
q What is a DNS server? ; How does DNS work? || Ano ang DNS server? ; Paano gumagana ang DNS?
DHCP|=|DHCP automatically gives each device an IP address and network settings when it joins. Without it you would type them by hand.|Kusang nagbibigay ang DHCP ng IP address at settings sa bawat device na sumasali. Kung wala ito, mano-mano mong ita-type.|Dynamic Host Configuration Protocol
NAT|=|NAT, network address translation, lets many home devices share one public IP. The router keeps track of which reply belongs to which device.|Dahil sa NAT o network address translation, iisang public IP ang gamit ng maraming device sa bahay. Tinatandaan ng router kung kanino ang bawat sagot.|CGNAT
~TCP and UDP|TCP at UDP|TCP checks that all data arrives in order, good for pages and files. UDP sends without checking, so it is quicker for calls, games and live video.|Tinitiyak ng TCP na dumating nang kumpleto at sunod-sunod ang datos, bagay sa pahina at file. Walang pag-check ang UDP kaya mas mabilis sa tawag, laro at live video.
the TCP three-way handshake|TCP three-way handshake|Before sending data, TCP opens a connection in three steps: SYN, SYN-ACK and ACK. Both sides then know the other is ready.|Bago magpadala, tatlong hakbang ang TCP: SYN, SYN-ACK at ACK. Sa gayon alam ng dalawang panig na handa ang isa't isa.
the OSI model|OSI model|The OSI model splits networking into seven layers: physical, data link, network, transport, session, presentation and application. It helps in learning and finding faults.|Hinahati ng OSI model ang networking sa pitong layer: physical, data link, network, transport, session, presentation at application. Tulong ito sa pag-aaral at paghanap ng sira.|7 layers
~the OSI and TCP/IP models|OSI at TCP/IP model|OSI has seven layers and is mainly for teaching. TCP/IP has four (link, internet, transport, application) and is what the internet really uses.|Pito ang layer ng OSI at pangunahing panturo. Apat ang TCP/IP (link, internet, transport, application) at ito ang totoong gamit ng internet.
a protocol|protocol sa network|A protocol is an agreed set of rules for exchanging data, like HTTP for web pages and SMTP for sending email.|Ang protocol ay napagkasunduang tuntunin sa palitan ng datos, gaya ng HTTP sa web page at SMTP sa pagpapadala ng email.
a data packet|data packet|A packet is a small piece of data with the sender's and receiver's addresses. Files are split into many packets and put together at the other end.|Ang packet ay maliit na piraso ng datos na may address ng nagpadala at tatanggap. Hinahati ang file sa maraming packet at binubuo sa kabilang dulo.
~bandwidth and latency|bandwidth at latency|Bandwidth is how much data can pass per second. Latency is how long one trip takes. Downloads need bandwidth; games and calls need low latency.|Bandwidth ang dami ng datos bawat segundo. Latency ang tagal ng isang biyahe. Bandwidth ang kailangan ng download; mababang latency ang laro at tawag.|ping
~Mbps and MBps|Mbps at MBps|Mbps is megabits per second, used by internet plans. MBps is megabytes per second, used for files. Divide Mbps by 8: 100 Mbps is about 12.5 MBps.|Megabits per second ang Mbps, gamit sa internet plan. Megabytes per second ang MBps, gamit sa file. Hatiin sa 8 ang Mbps: mga 12.5 MBps ang 100 Mbps.|internet speed
ping|ping sa laro|Ping is the time a small message takes to reach a server and return, in milliseconds. Below about 50 ms feels smooth in games; above 100 ms you notice lag.|Ang ping ay tagal ng maliit na mensahe papunta sa server at pabalik, sa milliseconds. Makinis ang laro sa mababa sa mga 50 ms; ramdam ang lag sa lampas 100 ms.|latency;lag
jitter|jitter sa internet|Jitter is how much the ping jumps up and down. High jitter makes calls choppy even if the speed is good.|Ang jitter ay pagtaas-baba ng ping. Putol-putol ang tawag kapag mataas ito kahit mabilis ang internet.
packet loss|=|Packet loss is data that never arrives. A few percent already causes broken voice and game freezes. Loose cables and crowded Wi-Fi are common causes.|Ang packet loss ay datos na hindi nakararating. Ilang porsiyento lang ay putol na ang boses at nagfi-freeze ang laro. Karaniwang sanhi ang maluwag na kable at siksikang Wi-Fi.
~upload and download|upload at download|Download brings data from the internet to you, like watching video. Upload sends data out, like posting a photo or sharing your screen.|Papunta sa iyo ang datos sa download, gaya ng panonood ng video. Palabas sa upload, gaya ng pag-post ng larawan o share screen.
Wi-Fi|=|Wi-Fi is wireless networking by radio waves, based on the IEEE 802.11 standards. The name is a brand; it does not officially stand for wireless fidelity.|Ang Wi-Fi ay wireless na network gamit ang radio wave, batay sa IEEE 802.11. Tatak ang pangalan at hindi opisyal na wireless fidelity ang ibig sabihin.|802.11;WLAN
~2.4 GHz and 5 GHz Wi-Fi|2.4 GHz at 5 GHz na Wi-Fi|2.4 GHz reaches farther and goes through walls better but is slower and crowded. 5 GHz is faster with shorter range. Use 5 GHz when near the router.|Mas malayo at mas tumatagos sa pader ang 2.4 GHz pero mas mabagal at siksikan. Mas mabilis ang 5 GHz pero maikli ang abot. Gamitin ang 5 GHz kapag malapit sa router.|dual band
Wi-Fi 6|=|Wi-Fi 6, or 802.11ax, handles many devices better and is faster than Wi-Fi 5. Wi-Fi 6E adds the 6 GHz band, and Wi-Fi 7 goes further. The device and router must both support it.|Mas mahusay ang Wi-Fi 6 o 802.11ax sa maraming device at mas mabilis kaysa Wi-Fi 5. May 6 GHz ang Wi-Fi 6E at mas mataas pa ang Wi-Fi 7. Dapat suportado ng device at router.|802.11ax
a mesh Wi-Fi system|mesh Wi-Fi|Mesh Wi-Fi uses several units around the house as one network, so your device moves between them without changing Wi-Fi names. It suits large or many-floor homes.|Ilang unit sa bahay ang gamit ng mesh Wi-Fi bilang iisang network kaya hindi nagpapalit ng pangalan ng Wi-Fi. Bagay sa malaki o maraming palapag.
a Wi-Fi extender|Wi-Fi extender|An extender repeats the router's signal to reach farther. It is cheap but can cut the speed. Place it halfway, not in the dead spot.|Inuulit ng extender ang signal ng router para umabot sa malayo. Mura pero puwedeng bumagal. Ilagay sa gitna, hindi sa mismong walang signal.|repeater
an SSID|SSID|The SSID is the name of a Wi-Fi network you see on your device. Avoid names that show your address or router model.|SSID ang pangalan ng Wi-Fi na nakikita sa device. Iwasan ang pangalang nagpapakita ng address o modelo ng router.|Wi-Fi name
fiber internet|=|Fiber internet sends data as light through glass strands. It is faster and steadier than copper DSL and often gives equal upload and download.|Liwanag sa hiblang salamin ang gamit ng fiber internet. Mas mabilis at matatag kaysa copper na DSL at madalas pantay ang upload at download.|FTTH
~fiber and DSL|fiber at DSL|DSL uses copper phone lines and gets slower far from the exchange. Fiber uses light in glass, so it is much faster and not affected by electrical noise.|Copper na linya ng telepono ang DSL at bumabagal kapag malayo. Liwanag sa salamin ang fiber kaya mas mabilis at hindi apektado ng electrical noise.
satellite internet|=|Satellite internet reaches places without cables by using satellites. Low-orbit services such as Starlink have lower delay than older, very high satellites. Heavy rain can weaken it.|Naaabot ng satellite internet ang lugar na walang kable. Mas maikli ang delay ng low-orbit gaya ng Starlink kaysa lumang napakataas na satellite. Humihina sa malakas na ulan.|Starlink
an internet service provider|internet service provider|An internet service provider, or ISP, is the company that connects you to the internet. In the Philippines examples are PLDT, Globe, Converge and DITO.|Ang internet service provider o ISP ang kumpanyang nagkokonekta sa iyo sa internet. Sa Pilipinas, halimbawa ang PLDT, Globe, Converge at DITO.|ISP
submarine internet cables|submarine cable ng internet|Most data between continents travels through fiber cables on the sea floor, not satellites. When one breaks, traffic takes other routes and may slow down.|Sa fiber cable sa ilalim ng dagat dumadaan ang karamihan ng datos sa pagitan ng kontinente, hindi satellite. Kapag naputol ang isa, sa iba dumadaan at puwedeng bumagal.|undersea cable
~4G and 5G|4G at 5G|5G can be much faster than 4G, with lower delay and room for more devices. The fastest 5G has short range, so the signal bars and area matter.|Puwedeng mas mabilis ang 5G kaysa 4G, mas maikli ang delay at mas maraming device ang kaya. Maikli ang abot ng pinakamabilis na 5G.|LTE;mobile data
a mobile hotspot|mobile hotspot|A hotspot shares your phone's mobile data with other devices by Wi-Fi. Set a password, watch the data limit and plug in, because it uses a lot of battery.|Ibinabahagi ng hotspot ang mobile data ng phone sa ibang device sa Wi-Fi. Lagyan ng password, bantayan ang data at isaksak dahil malakas sa baterya.|tethering
a domain name|domain name|A domain name is a website's readable address, like example.com. It is rented yearly from a registrar.|Ang domain name ay madaling basahing address ng website, gaya ng example.com. Taunan itong nirerentahan sa registrar.|registrar
a URL|URL|A URL is the full address of a page: the scheme (https), the domain, the path and sometimes a query after a question mark.|Ang URL ay buong address ng pahina: scheme (https), domain, path at minsan query pagkatapos ng tandang pananong.|web address
~HTTP and HTTPS|HTTP at HTTPS|HTTP sends web pages in plain form that others on the network could read. HTTPS encrypts them with TLS. Never type passwords on a page without HTTPS.|Hindi naka-encrypt ang HTTP kaya puwedeng mabasa ng iba sa network. Naka-encrypt sa TLS ang HTTPS. Huwag mag-type ng password sa pahinang walang HTTPS.
an HTTP status code|HTTP status code|A status code is a three-digit reply from a web server. 2xx means success, 3xx moved, 4xx a problem with the request and 5xx a problem on the server.|Ang status code ay tatlong digit na sagot ng web server. 2xx tagumpay, 3xx nilipat, 4xx mali sa request at 5xx problema sa server.|404;500
~a client and a server|client at server|A client asks for something, like your browser. A server answers, like the computer that holds the website.|Client ang humihiling, gaya ng browser. Server ang sumasagot, gaya ng computer na may hawak ng website.
peer-to-peer|peer-to-peer network|In a peer-to-peer network each device both gives and takes data without a central server, as in torrents and some calls.|Sa peer-to-peer, bawat device ay nagbibigay at kumukuha ng datos nang walang sentrong server, gaya ng torrent at ilang tawag.|P2P
a subnet|subnet|A subnet is a smaller part of a network. A /24 subnet, mask 255.255.255.0, has 254 usable addresses.|Ang subnet ay mas maliit na bahagi ng network. May 254 na magagamit na address ang /24, mask na 255.255.255.0.|subnet mask;CIDR
network topology|topology ng network|Topology is the layout of a network. Common ones are star, bus, ring, mesh and tree. Most homes and offices use a star around a switch or router.|Ang topology ay ayos ng network. Karaniwan ang star, bus, ring, mesh at tree. Star sa paligid ng switch o router ang karamihan ng bahay at opisina.|star;bus;ring;mesh
@ te4 how computer_networking_bonaventure
slow internet|mabagal na internet|Test speed by cable first. If it is fine there, the Wi-Fi is the issue: move closer, use 5 GHz, restart the router and check who is downloading. If it is slow by cable too, call the provider.|Mag-speed test muna sa kable. Kung maayos, Wi-Fi ang problema: lumapit, gumamit ng 5 GHz, i-restart ang router at tingnan kung may nagda-download. Kung mabagal din, tumawag sa provider.|speed test
!Why is the internet slow and how do you speed it up?|Paano pabilisin ang mabagal na internet?
q Why is my internet slow? || Bakit mabagal ang internet?
placing a router|paglalagay ng router|Put it in the middle of the house, high and in the open. Keep it away from thick walls, metal, fish tanks and microwaves.|Ilagay sa gitna ng bahay, mataas at walang harang. Ilayo sa makapal na pader, metal, aquarium at microwave.|Wi-Fi signal
!Where is the best place to put a router?|Saan ang magandang puwesto ng router?
changing DNS settings|pagpalit ng DNS|In your network settings set DNS to manual and enter 1.1.1.1 or 8.8.8.8. It can help when names fail to load, but it does not raise your plan's speed.|Sa network settings, gawing manual ang DNS at ilagay ang 1.1.1.1 o 8.8.8.8. Nakatutulong kapag ayaw mag-load ng pangalan, pero hindi tumataas ang bilis ng plan.|Google DNS;Cloudflare DNS
!How do you change the DNS server?|Paano magpalit ng DNS server?
finding an IP address|paghanap ng IP address|On Windows run ipconfig. On Mac or Linux check network settings or run ip a. Searching "what is my IP" shows your public address.|Sa Windows, ipconfig. Sa Mac o Linux, network settings o ip a. Lalabas ang public address kapag nag-search ng "what is my IP".|ipconfig
!How do you find your IP address?|Paano malaman ang IP address?
"""

ACRONYMS = """
ISP|Internet Service Provider|the company that sells you internet|kumpanyang nagbebenta ng internet
LAN|Local Area Network|a network in one home, office or school|network sa iisang bahay, opisina o paaralan
WAN|Wide Area Network|a network that covers cities or countries|network na sumasakop sa mga lungsod o bansa
WLAN|Wireless Local Area Network|a local network by Wi-Fi|lokal na network sa Wi-Fi
MAN|Metropolitan Area Network|a network across one city|network sa buong lungsod
PAN network|Personal Area Network|a tiny network around one person, such as Bluetooth devices|maliit na network sa paligid ng tao, gaya ng Bluetooth
SAN storage|Storage Area Network|a fast network that links servers to shared storage|mabilis na network ng server at pinagsasaluhang storage
IP|Internet Protocol|the rules for addressing and routing data|tuntunin sa address at ruta ng datos
TCP|Transmission Control Protocol|reliable, ordered delivery of data|maaasahan at sunod-sunod na paghahatid ng datos
UDP|User Datagram Protocol|fast delivery without checking|mabilis na paghahatid nang walang pag-check
HTTP|HyperText Transfer Protocol|the rules browsers and web servers use|tuntunin ng browser at web server
HTTPS|HyperText Transfer Protocol Secure|HTTP protected by encryption|HTTP na may encryption
FTP|File Transfer Protocol|an old way to move files between computers|lumang paraan ng paglipat ng file sa pagitan ng computer
SFTP|SSH File Transfer Protocol|secure file transfer over SSH|ligtas na paglipat ng file sa SSH
SSH|Secure Shell|secure remote login to another computer|ligtas na pag-login sa ibang computer
SMTP|Simple Mail Transfer Protocol|the rules for sending email|tuntunin sa pagpapadala ng email
IMAP|Internet Message Access Protocol|reading email that stays on the server and syncs to all devices|pagbasa ng email na nananatili sa server at sync sa lahat ng device
POP3|Post Office Protocol version 3|downloading email to one device|pag-download ng email sa isang device
SNMP|Simple Network Management Protocol|checking routers and other network gear from one place|pagsuri ng router at iba pang network gear mula sa isang lugar
NTP|Network Time Protocol|keeping device clocks correct|pagpapanatiling tama ng orasan ng device
ICMP|Internet Control Message Protocol|the messages used by ping and error reports|mga mensaheng gamit ng ping at ulat ng mali
ARP|Address Resolution Protocol|finding the MAC address that matches an IP address|paghanap ng MAC address na tugma sa IP address
BGP|Border Gateway Protocol|how large networks tell each other which routes to use|paraan ng malalaking network sa pagsasabi ng ruta sa isa't isa
OSPF|Open Shortest Path First|a routing protocol inside one organization's network|routing protocol sa loob ng network ng organisasyon
VLAN|Virtual Local Area Network|splitting one switch into separate networks|paghahati ng isang switch sa hiwalay na network
QoS|Quality of Service|giving some traffic, like calls, a higher priority|pagbibigay ng priyoridad sa ilang trapiko, gaya ng tawag
CDN|Content Delivery Network|servers around the world that deliver files from the nearest one|mga server sa mundo na naghahatid mula sa pinakamalapit
URL|Uniform Resource Locator|the address of a page or file on the web|address ng pahina o file sa web
URI|Uniform Resource Identifier|a name or address that identifies something; every URL is one|pangalan o address na pagkakakilanlan; URI ang bawat URL
TLD|Top-Level Domain|the last part of a domain, like .com or .ph|huling bahagi ng domain, gaya ng .com o .ph
ICANN|Internet Corporation for Assigned Names and Numbers|the nonprofit that coordinates domain names and IP numbers|nonprofit na nag-uugnay ng domain name at IP number
IANA|Internet Assigned Numbers Authority|the group that keeps the lists of ports, IP blocks and top-level domains|grupong may hawak ng listahan ng port, IP at top-level domain
IETF|Internet Engineering Task Force|the open group that writes internet standards called RFCs|bukas na grupong sumusulat ng pamantayan ng internet na tinatawag na RFC
RFC|Request for Comments|a numbered document that defines internet standards|may numerong dokumento ng pamantayan ng internet
VoIP|Voice over Internet Protocol|phone calls carried by the internet|tawag na dumadaan sa internet
IPTV|Internet Protocol Television|TV delivered through internet lines|TV na dumadaan sa linya ng internet
LTE|Long-Term Evolution|the main 4G mobile technology|pangunahing teknolohiya ng 4G
VoLTE|Voice over LTE|clearer calls carried on 4G data|mas malinaw na tawag sa 4G
GSM|Global System for Mobile Communications|the 2G standard that spread worldwide|pamantayang 2G na kumalat sa mundo
SMS|Short Message Service|text messages of up to 160 basic characters each|text na hanggang 160 karaniwang karakter bawat isa
MMS|Multimedia Messaging Service|texts that carry pictures or sound|text na may larawan o tunog
APN sa phone|Access Point Name|the setting that connects a SIM to mobile data|setting na nagkokonekta ng SIM sa mobile data
DSL|Digital Subscriber Line|internet through copper phone lines|internet sa copper na linya ng telepono
FTTH|Fiber to the Home|fiber cable that reaches your house|fiber na umaabot sa bahay
ONT|Optical Network Terminal|the box that turns fiber light into internet for the router|kahong ginagawang internet ang liwanag ng fiber
CGNAT|Carrier-Grade Network Address Translation|when a provider shares one public IP among many homes|kapag iisang public IP ang gamit ng provider sa maraming bahay
DMZ sa network|Demilitarized Zone|a separate area for servers open to the internet|hiwalay na lugar para sa server na bukas sa internet
P2P|Peer-to-Peer|devices sharing directly with each other|direktang pagbabahagi ng mga device sa isa't isa
RSS|Really Simple Syndication|a feed that shows new posts from sites you follow|feed ng bagong post ng mga site na sinusundan
MQTT|Message Queuing Telemetry Transport|a light protocol for smart devices and sensors|magaan na protocol sa smart device at sensor
RTT|Round-Trip Time|the time for data to go and come back|tagal ng datos papunta at pabalik
MTU|Maximum Transmission Unit|the largest packet a link can carry, usually 1,500 bytes on Ethernet|pinakamalaking packet na kaya ng link, karaniwang 1,500 bytes sa Ethernet
TTL|Time To Live|a limit on how many hops a packet may take, or how long a DNS answer is kept|hangganan ng hop ng packet o tagal ng pag-iingat ng sagot ng DNS
CIDR|Classless Inter-Domain Routing|writing network sizes with a slash, like /24|pagsulat ng laki ng network gamit ang slash, gaya ng /24
SDN|Software-Defined Networking|controlling a network from central software|pagkontrol ng network mula sa sentrong software
PoE|Power over Ethernet|sending electricity and data through one network cable|kuryente at datos sa iisang network cable
WWW|World Wide Web|the pages and links opened in a browser|mga pahina at link na binubuksan sa browser
"""

PORTS = """
20|FTP data|moving the file data of FTP|paglipat ng datos ng FTP
21|FTP|controlling old-style file transfers|pagkontrol ng lumang paglipat ng file
22|SSH|secure remote login and SFTP|ligtas na remote login at SFTP
23|Telnet|old remote login without encryption; avoid it|lumang remote login na walang encryption; iwasan
25|SMTP|passing email between mail servers|pagpasa ng email sa pagitan ng mail server
53|DNS|looking up domain names|paghanap ng domain name
67|DHCP server|giving devices their IP addresses|pagbibigay ng IP address sa device
68|DHCP client|receiving an IP address from DHCP|pagtanggap ng IP address mula sa DHCP
69|TFTP|very simple file transfer, often for network gear|napakasimpleng paglipat ng file, madalas sa network gear
80|HTTP|web pages without encryption|web page na walang encryption
88|Kerberos|network login tickets in company systems|network login ticket sa system ng kumpanya
110|POP3|downloading email to one device|pag-download ng email sa isang device
123|NTP|setting clocks over the network|pag-set ng orasan sa network
143|IMAP|reading email kept on the server|pagbasa ng email na nasa server
161|SNMP|monitoring network devices|pagsubaybay ng network device
194|IRC|old internet chat|lumang internet chat
389|LDAP|looking up users in a company directory|paghanap ng user sa directory ng kumpanya
443|HTTPS|encrypted web pages|naka-encrypt na web page
445|SMB|Windows file and printer sharing; keep it off the internet|file at printer sharing ng Windows; huwag ilantad sa internet
465|SMTPS|sending email with encryption|pagpapadala ng email na may encryption
514|Syslog|collecting system logs|pangongolekta ng system log
587|SMTP submission|apps sending email to a mail server|pagpapadala ng email ng app sa mail server
631|IPP|printing over the network|pag-print sa network
636|LDAPS|encrypted directory lookups|naka-encrypt na directory
853|DNS over TLS|encrypted name lookups|naka-encrypt na paghanap ng pangalan
993|IMAPS|reading email with encryption|pagbasa ng email na may encryption
995|POP3S|downloading email with encryption|pag-download ng email na may encryption
1433|Microsoft SQL Server|the SQL Server database|database na SQL Server
1521|Oracle Database|the Oracle database|database na Oracle
1883|MQTT|messages of smart devices|mensahe ng smart device
3000|development servers|Node.js and React apps while testing; this is a habit, not a rule|Node.js at React habang tine-test; nakasanayan lang, hindi tuntunin
3306|MySQL|the MySQL database|database na MySQL
3389|RDP|Windows Remote Desktop; protect it with a VPN|Windows Remote Desktop; protektahan ng VPN
5000|development servers|Flask apps while testing; this is a habit, not a rule|Flask habang tine-test; nakasanayan lang, hindi tuntunin
5432|PostgreSQL|the PostgreSQL database|database na PostgreSQL
5672|AMQP|message queues such as RabbitMQ|message queue gaya ng RabbitMQ
5900|VNC|remote screen control|pagkontrol ng screen mula sa malayo
6379|Redis|the Redis in-memory store|imbakang Redis sa memory
8080|alternate HTTP|web servers and proxies under test|web server at proxy na tine-test
8443|alternate HTTPS|secure web servers on a second port|secure na web server sa pangalawang port
9092|Apache Kafka|streams of messages between systems|daloy ng mensahe sa pagitan ng system
27017|MongoDB|the MongoDB database|database na MongoDB
"""

HTTP = """
100|Continue|the server is ready for the rest of the request|handa ang server sa natitirang bahagi ng request
101|Switching Protocols|the server agrees to change protocol, as for WebSocket|pumapayag ang server na magpalit ng protocol, gaya ng WebSocket
200|OK|the request worked|gumana ang request
201|Created|something new was made, such as an account|may bagong nagawa, gaya ng account
202|Accepted|the request was taken but is not finished yet|tinanggap ang request pero hindi pa tapos
204|No Content|it worked and there is nothing to send back|gumana at walang ibabalik
206|Partial Content|only part of a file was sent, as when resuming a download|bahagi lang ng file ang ipinadala, gaya ng pagtuloy ng download
301|Moved Permanently|the page has a new permanent address|may bagong permanenteng address ang pahina
302|Found|the page is at another address for now|nasa ibang address muna ang pahina
303|See Other|get the answer from another address|kunin ang sagot sa ibang address
304|Not Modified|the copy saved in your browser is still good|ayos pa ang kopyang nasa browser
307|Temporary Redirect|repeat the same request at another address for now|ulitin muna ang request sa ibang address
308|Permanent Redirect|always use the new address with the same kind of request|laging gamitin ang bagong address sa parehong uri ng request
400|Bad Request|the server could not understand the request|hindi naintindihan ng server ang request
401|Unauthorized|you need to log in first|kailangan munang mag-login
402|Payment Required|reserved for payments and used by some services|nakalaan sa bayad at gamit ng ilang serbisyo
403|Forbidden|the server knows you or the page but does not allow access|alam ng server ang hinihingi pero hindi pinapayagan
404|Not Found|the page does not exist at that address|walang pahina sa address na iyon
405|Method Not Allowed|that kind of request is not accepted there|hindi tinatanggap doon ang ganoong uri ng request
406|Not Acceptable|the server cannot send the format you asked for|hindi maibigay ng server ang hinihinging format
408|Request Timeout|the browser took too long to send the request|natagalan ang browser sa pagpapadala ng request
409|Conflict|the request clashes with the present state, such as a duplicate|sumasalungat ang request sa kalagayan, gaya ng duplicate
410|Gone|the page was removed for good|tuluyang inalis ang pahina
413|Content Too Large|the upload is bigger than the server allows|mas malaki ang upload kaysa pinapayagan
414|URI Too Long|the address is too long|masyadong mahaba ang address
415|Unsupported Media Type|the file type is not accepted|hindi tinatanggap ang uri ng file
418|I'm a teapot|an April Fools' joke from 1998 that some servers still answer|biro noong April Fools 1998 na sinasagot pa ng ilang server
422|Unprocessable Content|the form is readable but has wrong values|nababasa ang form pero may maling laman
425|Too Early|the server will not risk a repeated early request|ayaw ng server na ipagsapalaran ang maagang request na puwedeng maulit
426|Upgrade Required|the client must use a newer protocol|dapat gumamit ng mas bagong protocol ang client
429|Too Many Requests|you sent too many requests; wait and try again|sobrang daming request; maghintay at subukan ulit
431|Request Header Fields Too Large|the headers or cookies are too big; clearing cookies may help|masyadong malaki ang header o cookie; puwedeng makatulong ang pag-clear
451|Unavailable For Legal Reasons|the page is blocked by law|hinarang ng batas ang pahina
500|Internal Server Error|something broke on the server, not on your side|may nasira sa server, hindi sa iyo
501|Not Implemented|the server does not support that feature|hindi suportado ng server ang feature
502|Bad Gateway|one server got a bad reply from another behind it|mali ang nakuhang sagot ng server mula sa isa pang server
503|Service Unavailable|the site is overloaded or under maintenance|puno o nasa maintenance ang site
504|Gateway Timeout|one server waited too long for another|natagalan ang server sa paghihintay sa isa pa
505|HTTP Version Not Supported|the server does not accept that HTTP version|hindi tinatanggap ng server ang bersyon ng HTTP
507|Insufficient Storage|the server has no space left to finish|wala nang espasyo ang server
511|Network Authentication Required|sign in to the network first, as in hotel Wi-Fi|mag-sign in muna sa network, gaya sa Wi-Fi ng hotel
"""

GTLD = """
com|commercial sites, now open to anyone; it is the most used ending|komersiyal na site, bukas na sa lahat; pinakaginagamit
org|organizations, often nonprofits, though anyone may register|organisasyon, madalas nonprofit, pero puwede kahit sino
net|networks at first, now open to anyone|network noong una, bukas na sa lahat
edu|accredited US colleges and universities|akreditadong kolehiyo at unibersidad sa US
gov|US government sites; the Philippines uses gov.ph|site ng gobyerno ng US; gov.ph ang sa Pilipinas
mil|the US military|militar ng US
int|international treaty organizations such as the WHO|pandaigdigang organisasyon gaya ng WHO
info|information sites, open to anyone|site ng impormasyon, bukas sa lahat
biz|businesses|negosyo
name|personal sites|personal na site
app|apps; Google runs it and it requires HTTPS|app; pinatatakbo ng Google at kailangan ng HTTPS
dev|developers and tech projects; it requires HTTPS|developer at tech project; kailangan ng HTTPS
xyz|any kind of site, popular because it is cheap|kahit anong site, sikat dahil mura
online|any kind of site|kahit anong site
site|any kind of site|kahit anong site
shop|online stores|online na tindahan
store|online stores|online na tindahan
blog|blogs|blog
tech|technology sites|site ng teknolohiya
cloud|cloud services|cloud na serbisyo
page|personal and company pages; it requires HTTPS|personal at pahina ng kumpanya; kailangan ng HTTPS
museum|museums|museo
arpa|the internet's own technical work, such as reverse DNS|teknikal na gawain ng internet, gaya ng reverse DNS
onion|hidden sites in the Tor network, not part of normal DNS|nakatagong site sa Tor, hindi bahagi ng karaniwang DNS
"""

CCTLD = """
ph|the Philippines|Pilipinas
us|the United States|Estados Unidos
uk|the United Kingdom|United Kingdom
ca|Canada|Canada
au|Australia|Australia
nz|New Zealand|New Zealand
jp|Japan|Japan
kr|South Korea|South Korea
kp|North Korea|North Korea
cn|China|Tsina
hk|Hong Kong|Hong Kong
mo|Macau|Macau
tw|Taiwan|Taiwan
sg|Singapore|Singapore
my|Malaysia|Malaysia
id|Indonesia|Indonesia
th|Thailand|Thailand
vn|Vietnam|Vietnam
kh|Cambodia|Cambodia
la|Laos|Laos
mm|Myanmar|Myanmar
bn|Brunei|Brunei
tl|Timor-Leste|Timor-Leste
in|India|India
pk|Pakistan|Pakistan
bd|Bangladesh|Bangladesh
lk|Sri Lanka|Sri Lanka
np|Nepal|Nepal
bt|Bhutan|Bhutan
mv|the Maldives|Maldives
af|Afghanistan|Afghanistan
mn|Mongolia|Mongolia
kz|Kazakhstan|Kazakhstan
uz|Uzbekistan|Uzbekistan
ae|the United Arab Emirates|United Arab Emirates
sa|Saudi Arabia|Saudi Arabia
qa|Qatar|Qatar
kw|Kuwait|Kuwait
bh|Bahrain|Bahrain
om|Oman|Oman
ye|Yemen|Yemen
ir|Iran|Iran
iq|Iraq|Iraq
il|Israel|Israel
jo|Jordan|Jordan
lb|Lebanon|Lebanon
sy|Syria|Syria
tr|Turkey|Turkey
cy|Cyprus|Cyprus
ge|Georgia|Georgia
az|Azerbaijan|Azerbaijan
de|Germany|Germany
fr|France|France
es|Spain|Espanya
it|Italy|Italy
pt|Portugal|Portugal
nl|the Netherlands|Netherlands
be|Belgium|Belgium
lu|Luxembourg|Luxembourg
ch|Switzerland|Switzerland
at|Austria|Austria
ie|Ireland|Ireland
dk|Denmark|Denmark
se|Sweden|Sweden
no|Norway|Norway
fi|Finland|Finland
is|Iceland|Iceland
pl|Poland|Poland
cz|the Czech Republic|Czech Republic
sk|Slovakia|Slovakia
hu|Hungary|Hungary
ro|Romania|Romania
bg|Bulgaria|Bulgaria
gr|Greece|Greece
hr|Croatia|Croatia
rs|Serbia|Serbia
si|Slovenia|Slovenia
ba|Bosnia and Herzegovina|Bosnia and Herzegovina
mk|North Macedonia|North Macedonia
al|Albania|Albania
ee|Estonia|Estonia
lv|Latvia|Latvia
lt|Lithuania|Lithuania
by|Belarus|Belarus
ua|Ukraine|Ukraine
ru|Russia|Russia
md|Moldova|Moldova
mt|Malta|Malta
mc|Monaco|Monaco
va|Vatican City|Vatican City
br|Brazil|Brazil
ar|Argentina|Argentina
cl|Chile|Chile
pe|Peru|Peru
ec|Ecuador|Ecuador
uy|Uruguay|Uruguay
py|Paraguay|Paraguay
bo|Bolivia|Bolivia
ve|Venezuela|Venezuela
mx|Mexico|Mexico
gt|Guatemala|Guatemala
cr|Costa Rica|Costa Rica
pa|Panama|Panama
cu|Cuba|Cuba
jm|Jamaica|Jamaica
do|the Dominican Republic|Dominican Republic
ht|Haiti|Haiti
za|South Africa|South Africa
ng|Nigeria|Nigeria
ke|Kenya|Kenya
gh|Ghana|Ghana
et|Ethiopia|Ethiopia
eg|Egypt|Egypt
ma|Morocco|Morocco
dz|Algeria|Algeria
tn|Tunisia|Tunisia
tz|Tanzania|Tanzania
ug|Uganda|Uganda
rw|Rwanda|Rwanda
sn|Senegal|Senegal
zw|Zimbabwe|Zimbabwe
fj|Fiji|Fiji
pg|Papua New Guinea|Papua New Guinea
pw|Palau|Palau
gu|Guam|Guam
eu|the European Union|European Union
tv|Tuvalu, but many video and TV sites rent it|Tuvalu, pero maraming video at TV site ang gumagamit
io|the British Indian Ocean Territory, but popular with tech startups|British Indian Ocean Territory, pero sikat sa tech startup
ai|Anguilla, but popular with artificial intelligence companies|Anguilla, pero sikat sa kumpanya ng AI
co|Colombia, but also used worldwide as short for company|Colombia, pero gamit din sa mundo bilang pinaikling company
me|Montenegro, but popular for personal sites|Montenegro, pero sikat sa personal na site
ly|Libya, but used in short links|Libya, pero gamit sa maiikling link
gg|Guernsey, but popular with gamers|Guernsey, pero sikat sa gamer
fm|the Federated States of Micronesia, but popular with radio and podcast sites|Micronesia, pero sikat sa radyo at podcast
to|Tonga, but often used for short names|Tonga, pero madalas gamit sa maiikling pangalan
cc|the Cocos (Keeling) Islands, but open to anyone|Cocos (Keeling) Islands, pero bukas sa lahat
"""

GLOSS = """
a network node|any device connected to a network|kahit anong device na nakakonekta sa network
a gateway in networks|the device that lets a network reach other networks, usually the router|device na daanan papunta sa ibang network, karaniwang router
a wireless access point|a device that gives Wi-Fi to a wired network|device na nagbibigay ng Wi-Fi mula sa wired na network
a network bridge|a device or setting that joins two parts of a network into one|device o setting na pinagdurugtong ang dalawang bahagi ng network
a repeater|a device that makes a weak signal strong again|device na pinalalakas muli ang mahinang signal
a load balancer|a system that spreads visitors across several servers|sistemang ipinapamahagi ang bisita sa ilang server
a reverse proxy|a server that receives visitors first and passes them to the right server behind it|server na unang tumatanggap ng bisita at ipinapasa sa tamang server sa likod
a patch panel|a board of network sockets that keeps office cabling tidy|board ng saksakan ng network para maayos ang kable sa opisina
a crossover cable|an Ethernet cable with swapped wires for joining two similar devices, rarely needed now|Ethernet cable na baligtad ang ilang wire para sa dalawang magkatulad na device, bihira nang kailangan
an RJ45 connector|the clear plastic plug at the end of an Ethernet cable|malinaw na plastic na plug sa dulo ng Ethernet cable
Cat5e cable|a network cable good for up to 1 Gbps|network cable na kaya hanggang 1 Gbps
Cat6 cable|a network cable good for 1 Gbps at 100 meters and 10 Gbps on shorter runs|network cable na kaya ang 1 Gbps sa 100 metro at 10 Gbps sa mas maikli
the 100-meter Ethernet limit|the longest standard length of a copper network cable before a switch is needed|pinakamahabang karaniwang haba ng copper na network cable bago mangailangan ng switch
a coaxial cable|a round shielded cable used for cable TV and internet|bilog na kableng may panangga na gamit sa cable TV at internet
twisted pair cable|cable whose wires are twisted to reduce interference|kableng nakapilipit ang wire para mabawasan ang interference
~single-mode and multimode fiber|two kinds of fiber: single-mode goes many kilometers, multimode suits short runs in buildings|dalawang uri ng fiber: maraming kilometro ang single-mode, maikling distansiya sa gusali ang multimode
~full duplex and half duplex|two ways to talk on a link: full duplex sends both ways at once, half duplex takes turns|dalawang paraan ng usapan: sabay ang full duplex, salitan ang half duplex
a broadcast in networks|a message sent to every device on the local network|mensaheng ipinapadala sa lahat ng device sa lokal na network
~unicast, multicast and broadcast|sending to one device, to a chosen group, or to everyone|pagpapadala sa isa, sa piling grupo o sa lahat
a routing table|a router's list of where to send packets for each network|listahan ng router kung saan ipapadala ang packet ng bawat network
a network hop|one step of a packet from router to router|isang hakbang ng packet mula router papunta sa router
traceroute|a tool that lists each hop between you and a site|gamit na naglilista ng bawat hop sa pagitan mo at ng site
nslookup|a command that asks DNS for the address of a name|utos na nagtatanong sa DNS ng address ng pangalan
netstat|a command that lists open connections and ports|utos na naglilista ng bukas na koneksyon at port
Wireshark|a free tool that shows packets on your own network for study and troubleshooting|libreng gamit na nagpapakita ng packet sa sariling network para sa pag-aaral at pag-aayos
localhost|the name a computer uses for itself, at address 127.0.0.1|pangalan ng computer para sa sarili nito, sa address na 127.0.0.1
the loopback address|127.0.0.1, which sends data back to the same computer|127.0.0.1 na ibinabalik ang datos sa parehong computer
an APIPA address|a 169.254.x.x address Windows gives itself when DHCP fails|address na 169.254.x.x na ibinibigay ng Windows sa sarili kapag pumalya ang DHCP
an IP conflict|a problem when two devices use the same IP address|problema kapag iisang IP address ang gamit ng dalawang device
port forwarding|a router rule that sends outside traffic to one device inside your network|tuntunin ng router na ipinapadala ang trapiko mula sa labas sa isang device sa loob
UPnP|a router feature that opens ports automatically for apps; turning it off is safer|feature ng router na kusang nagbubukas ng port para sa app; mas ligtas kung nakapatay
double NAT|two routers translating addresses one after the other, which can break games and calls|dalawang router na sunod na nagsasalin ng address, nakakasira sa laro at tawag
a DNS record|an entry that tells where a domain's site or email is|tala na nagsasabi kung nasaan ang site o email ng domain
an A record|the DNS entry that points a name to an IPv4 address|tala sa DNS na tumuturo sa IPv4 address
an AAAA record|the DNS entry that points a name to an IPv6 address|tala sa DNS na tumuturo sa IPv6 address
a CNAME record|the DNS entry that makes one name an alias of another|tala sa DNS na ginagawang alias ng isang pangalan ang iba
an MX record|the DNS entry that tells where a domain receives email|tala sa DNS kung saan tumatanggap ng email ang domain
a TXT record|the DNS entry that holds text, often to prove you own a domain|tala sa DNS na may teksto, madalas patunay na sa iyo ang domain
a DNS resolver|the server that finds the answer to your name lookup|server na humahanap ng sagot sa pangalan
the root name servers|the 13 named server addresses at the top of DNS, run by many machines worldwide|13 pinangalanang address ng server sa itaas ng DNS, pinatatakbo ng maraming makina sa mundo
DNS propagation|the wait, from minutes to about two days, for a DNS change to be seen everywhere|paghihintay, ilang minuto hanggang mga dalawang araw, bago makita ng lahat ang pagbabago sa DNS
DNSSEC|signatures that prove DNS answers were not changed|mga pirma na nagpapatunay na hindi nabago ang sagot ng DNS
DNS over HTTPS|name lookups hidden inside encrypted web traffic|paghanap ng pangalan na nakapaloob sa naka-encrypt na trapiko
a domain registrar|a company that sells and manages domain names|kumpanyang nagbebenta at namamahala ng domain name
WHOIS|a lookup that shows public details about who registered a domain|paghanap ng pampublikong detalye kung sino ang nagrehistro ng domain
a subdomain|a part added before a domain, like mail in mail.example.com|bahaging idinadagdag sa unahan ng domain, gaya ng mail sa mail.example.com
an internationalized domain|a domain written with non-English letters|domain na nakasulat sa ibang alpabeto
an Ethernet network|a wired network using the IEEE 802.3 standards|wired na network na IEEE 802.3 ang pamantayan
a network packet header|the part of a packet with addresses and control details|bahagi ng packet na may address at control na detalye
encapsulation in networking|wrapping data with a header at each layer on its way out|pagbabalot ng header sa datos sa bawat layer habang palabas
the physical layer|OSI layer 1: cables, radio and electrical signals|OSI layer 1: kable, radyo at electrical na signal
the data link layer|OSI layer 2: moving frames between devices on the same network with MAC addresses|OSI layer 2: paglipat ng frame sa parehong network gamit ang MAC address
the network layer|OSI layer 3: routing packets between networks with IP addresses|OSI layer 3: pagruruta ng packet sa pagitan ng network gamit ang IP address
the transport layer|OSI layer 4: end-to-end delivery with TCP or UDP|OSI layer 4: paghahatid mula dulo hanggang dulo gamit ang TCP o UDP
the session layer|OSI layer 5: opening, keeping and closing conversations|OSI layer 5: pagbukas, pagpapanatili at pagsara ng usapan
the presentation layer|OSI layer 6: changing data formats, encrypting and compressing|OSI layer 6: pagpapalit ng format, encryption at compression
the application layer|OSI layer 7: the protocols apps use, like HTTP and SMTP|OSI layer 7: protocol na gamit ng app, gaya ng HTTP at SMTP
flow control|slowing the sender so the receiver is not flooded|pagpapabagal ng nagpapadala para hindi malunod ang tumatanggap
congestion control|slowing traffic when the network is crowded, as TCP does|pagpapabagal ng trapiko kapag siksikan ang network, gaya ng ginagawa ng TCP
a network socket|an IP address plus a port number, one end of a connection|IP address at port number, isang dulo ng koneksyon
throughput|the data that really gets through per second, often less than the bandwidth|datos na talagang nakararating bawat segundo, madalas mas mababa sa bandwidth
a speed test|a check of your download, upload and ping, best done by cable and near the server|pagsukat ng download, upload at ping, mas tama sa kable at malapit na server
a data cap|a limit on data after which the internet is slowed or charged|hangganan ng data na pagkatapos ay bumabagal o may bayad
bandwidth throttling|a provider slowing certain traffic or heavy users on purpose|sinadyang pagpapabagal ng provider sa ilang trapiko o malakas gumamit
a fair use policy|terms that let a provider slow you after heavy use on an unlimited plan|kondisyong puwedeng pabagalin ng provider pagkatapos ng malakas na gamit kahit unlimited
net neutrality|the idea that providers should treat all internet traffic equally|ideyang dapat pantay ang trato ng provider sa lahat ng trapiko
an internet exchange point|a place where networks meet to swap traffic directly|lugar kung saan nagtatagpo ang mga network para direktang magpalitan ng trapiko
a backbone network|the high-capacity links that carry most internet traffic|mga link na malaki ang kapasidad na nagdadala ng karamihan ng trapiko
the last mile in internet|the final link from the provider to your home|huling link mula provider hanggang bahay
a cell tower|a mast with antennas that connects phones to a mobile network|toreng may antenna na nagkokonekta ng phone sa mobile network
roaming on phones|using another carrier's network when away; data roaming abroad can be costly|paggamit ng network ng iba kapag malayo; puwedeng mahal ang data roaming sa ibang bansa
signal strength in dBm|a negative number where closer to zero is stronger, such as -60 better than -90|negatibong numero na mas malakas kapag malapit sa zero, gaya ng -60 kaysa -90
a dead zone in Wi-Fi|a spot where the Wi-Fi signal does not reach|lugar na hindi naaabot ng Wi-Fi
a Wi-Fi channel|a slice of radio frequency; on 2.4 GHz use 1, 6 or 11 to avoid overlap|hati ng radio frequency; sa 2.4 GHz, 1, 6 o 11 para hindi magsapawan
band steering|a router feature that moves devices to the better band|feature ng router na inililipat ang device sa mas mabuting band
MU-MIMO|a router's ability to talk to several devices at the same time|kakayahan ng router na makipag-usap sa ilang device nang sabay
beamforming|aiming the Wi-Fi signal toward your device|pagtutok ng Wi-Fi signal sa device mo
a captive portal|the sign-in page of public Wi-Fi in hotels or malls|sign-in page ng public Wi-Fi sa hotel o mall
Wi-Fi calling|making phone calls through Wi-Fi when the signal is weak|pagtawag gamit ang Wi-Fi kapag mahina ang signal
Wi-Fi Direct|two devices connecting by Wi-Fi without a router|dalawang device na nagkokonekta sa Wi-Fi nang walang router
AirDrop|Apple's way to send files between nearby Apple devices|paraan ng Apple para magpadala ng file sa malapit na Apple device
Quick Share|Android's way to send files to nearby devices, formerly Nearby Share|paraan ng Android para magpadala ng file sa malapit, dating Nearby Share
Zigbee|a low-power wireless standard for smart home devices|low-power na wireless na pamantayan sa smart home
LoRaWAN radio|long-range, low-power radio for sensors, not to be confused with LoRA in AI|malayo ang abot at tipid na radyo para sa sensor, iba sa LoRA ng AI
Matter for smart homes|a shared standard that lets smart devices of different brands work together|pinagsasaluhang pamantayan para magkatugma ang smart device ng iba-ibang tatak
ARPANET|the US research network of 1969 that grew into the internet|network ng pananaliksik ng US noong 1969 na naging internet
packet switching|sending data in separate packets that may take different routes|pagpapadala ng datos sa hiwa-hiwalay na packet na puwedeng iba ang ruta
circuit switching|keeping one line open for a whole call, as in old telephones|pananatiling bukas ng isang linya sa buong tawag, gaya ng lumang telepono
dial-up internet|slow internet over a phone line, up to 56 kbps, famous for its sounds|mabagal na internet sa linya ng telepono, hanggang 56 kbps, kilala sa tunog
an intranet|a private network for people inside one organization|pribadong network para sa loob ng organisasyon
an extranet|part of a private network opened to partners or clients|bahagi ng pribadong network na bukas sa partner o kliyente
~the internet, an intranet and an extranet|three levels of access: open to all, only for staff, and shared with chosen outsiders|tatlong antas ng access: bukas sa lahat, para lang sa empleyado, at pinagsasaluhan sa piling taga-labas
the first internet connection of the Philippines|the 64 kbps link made on March 29, 1994 by the PHNet project|64 kbps na link na nagawa noong Marso 29, 1994 ng proyektong PHNet
dotPH|the registry that manages the .ph domain|registry na namamahala sa .ph domain
the DICT|the Department of Information and Communications Technology of the Philippines, created in 2016|Department of Information and Communications Technology ng Pilipinas, itinatag noong 2016
the NTC of the Philippines|the National Telecommunications Commission, which regulates telcos, radio and TV frequencies|National Telecommunications Commission na nangangasiwa sa telco, radyo at frequency ng TV
free public Wi-Fi in the Philippines|a government program under Republic Act 10929 of 2017 for schools, plazas, hospitals and other public places|programa ng gobyerno sa Republic Act 10929 ng 2017 para sa paaralan, plaza, ospital at ibang pampublikong lugar
mobile number portability|keeping your number when you change telcos, allowed by Republic Act 11202|pananatili ng numero kapag lumipat ng telco, pinapayagan ng Republic Act 11202
a prepaid SIM|a SIM you load with credit before use|SIM na nilo-load muna bago gamitin
~prepaid and postpaid plans|two ways to pay: prepaid is loaded first, postpaid is billed monthly, often with a lock-in|dalawang paraan ng bayad: nilo-load muna ang prepaid, buwanan ang singil ng postpaid na madalas may lock-in
a lock-in period|the months you must stay with a plan or pay a fee|mga buwan na dapat manatili sa plan o magbayad ng fee
an openline phone|a phone that accepts SIMs of any telco|phone na tumatanggap ng SIM ng kahit anong telco
a pocket Wi-Fi|a small battery router that turns a SIM's data into Wi-Fi|maliit na router na may baterya na ginagawang Wi-Fi ang data ng SIM
a network operations center|the team and room that watch a network day and night|grupo at silid na nagbabantay ng network araw at gabi
network redundancy|having backup links or devices so one failure does not stop everything|pagkakaroon ng backup na link o device para hindi tumigil ang lahat sa isang sira
failover|switching automatically to a backup when the main system fails|kusang paglipat sa backup kapag pumalya ang pangunahin
uptime|the share of time a service is working; 99.9% allows about 8.8 hours down a year|bahagi ng oras na gumagana ang serbisyo; mga 8.8 oras na patay bawat taon ang 99.9%
a service outage|a time when a service does not work|oras na hindi gumagana ang serbisyo
a maintenance window|a planned time for repairs and updates|planadong oras para sa ayos at update
a network diagram|a drawing of how devices are connected|guhit ng pagkakakonekta ng mga device
the CCNA certificate|Cisco's well-known certificate for networking basics and beyond|kilalang certificate ng Cisco sa networking
CompTIA Network+|a vendor-neutral certificate for networking basics|certificate sa batayan ng networking na hindi nakatali sa tatak
a torrent|a way to download a file in pieces from many people; the method is legal, sharing copyrighted files is not|paraan ng pag-download nang pira-piraso mula sa maraming tao; legal ang paraan, hindi ang pagbahagi ng may copyright
seeding a torrent|staying connected after a download so others can get the pieces|pananatiling konektado pagkatapos mag-download para makuha ng iba ang bahagi
streaming|playing audio or video while it is still being sent, without saving the full file|pag-play ng audio o video habang ipinapadala pa, nang hindi sine-save ang buong file
buffering in video|loading some video ahead so it plays smoothly; the spinning circle means it ran out|paunang pag-load ng video para makinis; naubos ito kapag umiikot ang bilog
adaptive streaming|changing video quality automatically to match your internet speed|kusang pagpalit ng kalidad ng video ayon sa bilis ng internet
a multiplayer game server|the computer that keeps all players' actions in step|computer na pinagsasabay ang kilos ng lahat ng manlalaro
lag in games|the delay between your action and the result, from the network or a slow device|pagkaantala ng kilos at resulta, mula sa network o mabagal na device
an email server|a computer that sends, receives and stores email|computer na nagpapadala, tumatanggap at nag-iimbak ng email
a DNS cache|saved name lookups that speed up browsing; clear it with ipconfig /flushdns on Windows|nakasave na paghanap ng pangalan na nagpapabilis; nililinis sa ipconfig /flushdns sa Windows
a network drive|a folder on another computer that appears like your own drive|folder sa ibang computer na parang sariling drive
Active Directory|Microsoft's system for managing users and computers in a company network|sistema ng Microsoft sa pamamahala ng user at computer sa network ng kumpanya
a workgroup in Windows|a small network where each computer manages its own users|maliit na network na bawat computer ang namamahala sa sariling user
the default gateway|the router address a device uses to reach other networks, often 192.168.1.1|address ng router na daanan ng device papunta sa ibang network, madalas 192.168.1.1
a DHCP lease|the time a device may keep its assigned IP address|tagal na puwedeng hawakan ng device ang ibinigay na IP address
a network protocol stack|the layers of protocols working together, like TCP/IP|mga patong ng protocol na nagtutulungan, gaya ng TCP/IP
QUIC|a newer transport protocol over UDP that makes HTTP/3 start faster|mas bagong transport protocol sa ibabaw ng UDP na nagpapabilis ng simula ng HTTP/3
HTTP/2|a 2015 version of HTTP that sends many files over one connection|bersyon ng HTTP noong 2015 na maraming file sa iisang koneksyon
HTTP/3|the HTTP version that runs on QUIC instead of TCP|bersyon ng HTTP na nasa QUIC sa halip na TCP
WebSocket|a connection that stays open so a site and server can talk both ways, as in chat|koneksyong nananatiling bukas para makapag-usap ang site at server, gaya sa chat
a webhook|a message one service sends to another automatically when something happens|mensaheng kusang ipinapadala ng serbisyo sa iba kapag may nangyari
an autonomous system|a large network under one operator, with its own number on the internet|malaking network sa ilalim ng iisang operator na may sariling numero sa internet
anycast|one IP address served from many places, with users sent to the nearest|iisang IP address na nasa maraming lugar at sa pinakamalapit napupunta ang user
"""

PEOPLE = """
vint_cerf|Vint Cerf|born 1943|is an American engineer who co-designed TCP/IP and is called one of the fathers of the internet|Amerikanong inhinyero na katuwang sa disenyo ng TCP/IP at tinatawag na isa sa mga ama ng internet|TCP/IP;father of the internet
bob_kahn|Bob Kahn|born 1938|is an American engineer who designed TCP/IP together with Vint Cerf|Amerikanong inhinyero na nagdisenyo ng TCP/IP kasama si Vint Cerf|TCP/IP
paul_baran|Paul Baran|1926–2011|was a Polish-American engineer who developed the idea of packet switching|Polish-American na inhinyero na bumuo ng ideya ng packet switching|packet switching
jon_postel|Jon Postel|1943–1998|was an American who edited the internet's RFC documents and managed its early numbers and names|Amerikanong editor ng mga RFC ng internet at namahala sa unang numero at pangalan nito|RFC;IANA
radia_perlman|Radia Perlman|born 1951|is an American engineer who invented the spanning tree protocol that keeps switched networks from looping|Amerikanang inhinyero na nag-imbento ng spanning tree protocol na pumipigil sa loop ng network|spanning tree
bob_metcalfe|Bob Metcalfe|born 1946|is an American engineer who co-invented Ethernet in 1973 and founded 3Com|Amerikanong inhinyero na katuwang sa pag-imbento ng Ethernet noong 1973 at nagtatag ng 3Com|Ethernet
paul_mockapetris|Paul Mockapetris|born 1948|is an American computer scientist who invented DNS in 1983|Amerikanong computer scientist na nag-imbento ng DNS noong 1983|DNS
martin_cooper|Martin Cooper|born 1928|is an American engineer who led the first handheld mobile phone and made the first public call on it in 1973|Amerikanong inhinyero na namuno sa unang handheld na mobile phone at unang tumawag gamit ito noong 1973|cellphone inventor
"""

INVENTIONS = """
arpanet|the ARPANET network|ARPANET|the US Defense Department's ARPA|ARPA ng US Defense Department|1969|The first message was meant to be LOGIN, but the system crashed after LO.|LOGIN sana ang unang mensahe pero nag-crash ang system pagkatapos ng LO.
email|email between computers|email|Ray Tomlinson|Ray Tomlinson|1971|He chose the @ sign to separate the user from the computer.|Pinili niya ang @ para paghiwalayin ang user at computer.
ethernet|Ethernet|Ethernet|Robert Metcalfe and David Boggs at Xerox PARC|Robert Metcalfe at David Boggs sa Xerox PARC|1973|It became the standard for wired networks.|Naging pamantayan ito ng wired na network.
dns_system|the Domain Name System|Domain Name System|Paul Mockapetris|Paul Mockapetris|1983|It replaced one shared text file of names.|Pinalitan nito ang iisang text file ng mga pangalan.
bluetooth|the Bluetooth standard|Bluetooth|Jaap Haartsen and colleagues at Ericsson|Jaap Haartsen at mga kasama sa Ericsson|1994|It is named after the Danish king Harald Bluetooth.|Ipinangalan ito sa haring Danish na si Harald Bluetooth.
wifi_standard|the first Wi-Fi standard|unang pamantayan ng Wi-Fi|the IEEE 802.11 group|grupong IEEE 802.11|1997|It ran at only 2 Mbps.|2 Mbps lang ang bilis nito.
irc|Internet Relay Chat|Internet Relay Chat|Jarkko Oikarinen|Jarkko Oikarinen|1988|It was a popular chat before messengers.|Sikat itong chat bago ang mga messenger.
mobile_phone_call|the handheld mobile phone|handheld na mobile phone|a Motorola team led by Martin Cooper|grupo ng Motorola sa pamumuno ni Martin Cooper|1973|The prototype weighed about 1.1 kg.|Mga 1.1 kg ang prototype.
"""

FACTS = """
wifi_connected_no_internet|why|Why is Wi-Fi connected but there is no internet? ; Connected without internet|Bakit konektado sa Wi-Fi pero walang internet? ; Connected, no internet|The link to the router works, but the router has no internet. Restart the modem and router, check the provider's lights and bill, then test another device.|Gumagana ang koneksyon sa router pero walang internet ang router. I-restart ang modem at router, tingnan ang ilaw at bill ng provider, saka sumubok ng ibang device.|no internet access
los_light_red|what|What does a red LOS light mean? ; Why is the LOS light red on my modem?|Ano ang ibig sabihin ng pulang LOS? ; Bakit umiilaw ng pula ang LOS?|LOS means loss of signal: the modem gets no light from the fiber. Check that the thin fiber cable is not bent or loose, then report it to your provider.|LOS ay loss of signal: walang liwanag na nakukuha ang modem sa fiber. Tingnan kung baluktot o maluwag ang manipis na kable, saka i-report sa provider.|fiber modem light
good_internet_speed|what|What is a good internet speed? ; How many Mbps do I need?|Ano ang magandang bilis ng internet? ; Ilang Mbps ang kailangan sa bahay?|About 25 Mbps suits one or two people, 50 to 100 Mbps a family that streams and studies. One 4K stream uses about 25 Mbps; a video call about 3.|Mga 25 Mbps sa isa o dalawang tao, 50 hanggang 100 Mbps sa pamilyang nanonood at nag-aaral. Mga 25 Mbps ang isang 4K na palabas; mga 3 ang video call.|internet plan
data_per_hour_video|how|How much data does one hour of video use? ; Data used by YouTube per hour|Gaano kalaki ang data ng isang oras na video? ; Ilang GB ang isang oras sa YouTube?|Roughly 0.5 GB at 480p, 1.5 GB at 720p, 3 GB at 1080p and 7 GB or more at 4K. Lower the quality in the app when on mobile data.|Mga 0.5 GB sa 480p, 1.5 GB sa 720p, 3 GB sa 1080p at 7 GB pataas sa 4K. Babaan ang kalidad sa app kapag mobile data.|data usage
restart_router_often|how|How often should you restart a router? ; Does restarting the router help?|Gaano kadalas dapat i-restart ang router? ; Nakatutulong ba ang restart ng router?|Restart it when the connection acts up. Wait about 30 seconds before turning it on again. If you must do it every day, the router or line needs checking.|I-restart kapag may problema ang koneksyon. Maghintay ng mga 30 segundo bago buksan ulit. Kung araw-araw kailangan, ipasuri ang router o linya.|reboot router
wired_or_wifi_gaming|compare|Is wired internet better than Wi-Fi for gaming? ; LAN cable or Wi-Fi for games|Mas maganda ba ang LAN cable kaysa Wi-Fi sa laro? ; Wired o Wi-Fi sa gaming?|Yes. A cable gives lower and steadier ping because it has no interference. If you must use Wi-Fi, choose 5 GHz and stay near the router.|Oo. Mas mababa at matatag ang ping sa kable dahil walang interference. Kung Wi-Fi, 5 GHz at malapit sa router.|gaming ping
rain_slow_internet|why|Why is the internet slow when it rains? ; Does rain affect internet?|Bakit mabagal ang internet kapag umuulan? ; Apektado ba ng ulan ang internet?|Fiber itself is not affected, but water in old copper lines, wireless and satellite links, power trouble and more people at home can slow it.|Hindi apektado ang mismong fiber, pero nakababagal ang tubig sa lumang copper, wireless at satellite, problema sa kuryente at mas maraming tao sa bahay.|rain fade
slow_at_night|why|Why is the internet slower at night? ; Internet slow in the evening|Bakit mabagal ang internet sa gabi? ; Bakit bumabagal ang internet tuwing gabi?|More people stream and play from about 7 to 11 PM, so shared lines get crowded. Download big files early in the morning.|Maraming nanonood at naglalaro mula mga 7 hanggang 11 PM kaya siksikan ang linya. Mag-download ng malaking file sa madaling araw.|peak hours
airplane_mode_wifi|what|Can you use Wi-Fi in airplane mode? ; Does airplane mode turn off Bluetooth?|Puwede bang mag-Wi-Fi kahit airplane mode? ; Napapatay ba ng airplane mode ang Bluetooth?|Airplane mode turns off mobile signal, Wi-Fi and Bluetooth, but you can switch Wi-Fi and Bluetooth back on by themselves.|Pinapatay ng airplane mode ang mobile signal, Wi-Fi at Bluetooth, pero puwedeng buksan ulit ang Wi-Fi at Bluetooth.|flight mode
bluetooth_range|how|How far does Bluetooth reach? ; Bluetooth range in meters|Gaano kalayo ang abot ng Bluetooth? ; Ilang metro ang abot ng Bluetooth?|Usually about 10 meters for phones and earbuds, less through walls and bodies. Some special devices reach 100 meters or more.|Karaniwang mga 10 metro sa phone at earbuds, mas maikli kapag may pader o katawan. May espesyal na device na 100 metro o higit.|pairing distance
why_dns_error|what|What does DNS server not responding mean? ; Fix DNS not responding|Ano ang ibig sabihin ng DNS server not responding? ; Paano ayusin ang DNS not responding?|Your device cannot turn site names into addresses. Restart the router, try 1.1.1.1 or 8.8.8.8 as DNS, and on Windows run ipconfig /flushdns.|Hindi maisalin ng device ang pangalan ng site. I-restart ang router, subukan ang 1.1.1.1 o 8.8.8.8 bilang DNS, at sa Windows, ipconfig /flushdns.|DNS error
website_down_check|how|How do you know if a website is down? ; Is the site down or is it me?|Paano malalaman kung down ang website? ; Ako lang ba ang hindi makapasok sa site?|Try it on mobile data or another device. If it fails there too, look at the service's status page or a site such as Downdetector.|Subukan sa mobile data o ibang device. Kung ayaw rin, tingnan ang status page ng serbisyo o ang Downdetector.|Downdetector
is_5g_harmful|what|Is 5G harmful to health? ; Does 5G cause sickness?|Delikado ba sa kalusugan ang 5G? ; Nagdudulot ba ng sakit ang 5G?|WHO says no health effect has been causally linked to wireless exposure below international limits. 5G uses non-ionizing radio waves. Claims that it caused COVID-19 are false.|Ayon sa WHO, walang epekto sa kalusugan na napatunayang dulot ng wireless sa ilalim ng pandaigdigang limit. Non-ionizing na radyo ang 5G. Mali na ito ang sanhi ng COVID-19.|radiation myth
who_owns_internet|who|Who owns the internet? ; Who controls the internet?|Sino ang may-ari ng internet? ; Sino ang kumokontrol sa internet?|No one owns all of it. Companies and governments own parts, while groups like ICANN and IETF coordinate names and standards.|Walang iisang may-ari. Pag-aari ng kumpanya at gobyerno ang mga bahagi, at mga grupong gaya ng ICANN at IETF ang nag-uugnay ng pangalan at pamantayan.|ICANN
reset_router|how|How do you factory reset a router? ; Forgot router admin password|Paano i-factory reset ang router? ; Nakalimutan ang admin password ng router|Hold the small reset button with a pin for about 10 seconds. All settings are erased, so keep the provider's setup details or ask them first.|Diinan ang maliit na reset button gamit ang karayom nang mga 10 segundo. Mabubura ang settings kaya itabi ang detalye ng provider o magtanong muna.|reset button
router_login|how|How do you open the router settings page? ; What is 192.168.1.1?|Paano buksan ang settings ng router? ; Ano ang 192.168.1.1?|Connect to the router, type 192.168.1.1 or 192.168.0.1 in the browser and log in with the details on its sticker. Change that default password.|Kumonekta sa router, i-type ang 192.168.1.1 o 192.168.0.1 sa browser at mag-login gamit ang nasa sticker. Palitan ang default password.|admin page
mobile_data_not_working|how|What do you do when mobile data is not working? ; Mobile data on but no internet|Ano ang gagawin kapag ayaw gumana ng mobile data? ; Bakit walang data kahit may load?|Toggle airplane mode, check your load or data balance, restart, make sure the APN is right and try the SIM in another phone.|I-on at i-off ang airplane mode, tingnan ang load o data balance, mag-restart, tiyakin ang APN at subukan ang SIM sa ibang phone.|no data;APN
how_many_devices_router|how|How many devices can connect to one router? ; Too many devices on Wi-Fi|Ilang device ang kaya ng isang router? ; Marami bang puwedeng kumonekta sa Wi-Fi?|The limit on paper is often over 200, but cheap routers slow down at around 15 to 30 active devices. Newer Wi-Fi 6 models cope better.|Lampas 200 madalas ang nakasulat na limit, pero bumabagal ang murang router sa mga 15 hanggang 30 aktibong device. Mas kaya ng Wi-Fi 6.|connected devices limit
incognito_isp|what|Can the Wi-Fi owner see what sites I visit? ; Can parents see my history through Wi-Fi?|Nakikita ba ng may-ari ng Wi-Fi ang mga site na binibisita? ; Makikita ba sa router ang history?|They may see site names and times, but not what you do inside pages that use HTTPS. Incognito does not hide this.|Puwedeng makita ang pangalan ng site at oras, pero hindi ang ginagawa sa loob ng HTTPS na pahina. Hindi ito natatago ng incognito.|router logs
"""

CCTLD += """tm|Turkmenistan|Turkmenistan
tj|Tajikistan|Tajikistan
kg|Kyrgyzstan|Kyrgyzstan
am|Armenia|Armenia
ps|Palestine|Palestine
sm|San Marino|San Marino
ad|Andorra|Andorra
li|Liechtenstein|Liechtenstein
hn|Honduras|Honduras
sv|El Salvador|El Salvador
ni|Nicaragua|Nicaragua
bz|Belize|Belize
gy|Guyana|Guyana
sr|Suriname|Suriname
bs|the Bahamas|Bahamas
bb|Barbados|Barbados
tt|Trinidad and Tobago|Trinidad and Tobago
gd|Grenada|Grenada
lc|Saint Lucia|Saint Lucia
vc|Saint Vincent and the Grenadines|Saint Vincent and the Grenadines
dm|Dominica|Dominica
ag|Antigua and Barbuda|Antigua and Barbuda
kn|Saint Kitts and Nevis|Saint Kitts and Nevis
sd|Sudan|Sudan
ss|South Sudan|South Sudan
so|Somalia|Somalia
dj|Djibouti|Djibouti
er|Eritrea|Eritrea
cd|the Democratic Republic of the Congo|Democratic Republic of the Congo
cg|the Republic of the Congo|Republic of the Congo
cm|Cameroon|Cameroon
ci|Ivory Coast|Ivory Coast
bf|Burkina Faso|Burkina Faso
ml|Mali|Mali
ne|Niger|Niger
td|Chad|Chad
tg|Togo|Togo
bj|Benin|Benin
gn|Guinea|Guinea
gw|Guinea-Bissau|Guinea-Bissau
gq|Equatorial Guinea|Equatorial Guinea
ga|Gabon|Gabon
gm|the Gambia|Gambia
sl|Sierra Leone|Sierra Leone
lr|Liberia|Liberia
mr|Mauritania|Mauritania
cv|Cape Verde|Cape Verde
st|Sao Tome and Principe|Sao Tome and Principe
ao|Angola|Angola
na|Namibia|Namibia
bw|Botswana|Botswana
zm|Zambia|Zambia
mw|Malawi|Malawi
mz|Mozambique|Mozambique
mg|Madagascar|Madagascar
mu|Mauritius|Mauritius
sc|Seychelles|Seychelles
km|Comoros|Comoros
ls|Lesotho|Lesotho
sz|Eswatini|Eswatini
bi|Burundi|Burundi
cf|the Central African Republic|Central African Republic
sb|the Solomon Islands|Solomon Islands
vu|Vanuatu|Vanuatu
ws|Samoa|Samoa
ki|Kiribati|Kiribati
nr|Nauru|Nauru
mh|the Marshall Islands|Marshall Islands
"""
