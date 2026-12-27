"""H6+1 — Tech & IT: operating system at files (te2). Binabasa ng gen_tech.py.

FILES:     ext|buong pangalan ('' = wala)|kahulugan EN|kahulugan TL|binubuksan ng
SHORTCUTS: keys|saan|gawain EN (pandiwa)|gawain TL (pandiwa)
COMMANDS:  utos|system|gawain EN (-s)|gawain TL (nag-/…)|halimbawa
"""

FILES = """
txt||plain text with no formatting|simpleng tekstong walang format|Notepad or any text editor
docx||a Microsoft Word document|dokumento ng Microsoft Word|Word, Google Docs or LibreOffice
doc||an older Microsoft Word document, from before 2007|lumang dokumento ng Word, bago mag-2007|Word or LibreOffice
xlsx||a Microsoft Excel spreadsheet|spreadsheet ng Microsoft Excel|Excel, Google Sheets or LibreOffice
xls||an older Excel spreadsheet, from before 2007|lumang spreadsheet ng Excel, bago mag-2007|Excel or LibreOffice
xlsm||an Excel workbook that contains macros; open only from people you trust|Excel workbook na may macro; buksan lang kung galing sa pinagkakatiwalaan|Excel
pptx||a PowerPoint presentation|presentation ng PowerPoint|PowerPoint, Google Slides or LibreOffice
odt|OpenDocument Text|an open-format text document|dokumentong teksto na open format|LibreOffice Writer or Word
rtf|Rich Text Format|text with basic formatting that most word processors can read|tekstong may simpleng format na nababasa ng karamihan|WordPad, Word or LibreOffice
pdf|Portable Document Format|a document that looks the same on every device|dokumentong pareho ang itsura sa lahat ng device|a browser or PDF reader
csv|Comma-Separated Values|a plain table where commas separate the columns|simpleng table na kuwit ang naghihiwalay sa column|Excel, Google Sheets or a text editor
tsv|Tab-Separated Values|a plain table where tabs separate the columns|simpleng table na tab ang naghihiwalay sa column|Excel or a text editor
json|JavaScript Object Notation|structured text used by apps to store and send data|tekstong may istruktura na gamit ng app sa pag-store at pagpapadala ng datos|a text or code editor
xml|Extensible Markup Language|structured text that marks data with tags|tekstong may istruktura na tag ang nagmamarka sa datos|a browser or text editor
yaml||a readable settings file that uses indentation|madaling basahing settings file na indentation ang gamit|a text or code editor
ini||a simple settings file for a program|simpleng settings file ng programa|a text editor
log||a record of what a program or system did|tala ng ginawa ng programa o system|a text editor
md|Markdown|text with simple marks for headings, lists and bold|tekstong may simpleng marka para sa heading, listahan at bold|a text editor or Markdown viewer
epub|Electronic Publication|an e-book that adjusts to the screen size|e-book na umaangkop sa laki ng screen|an e-reader or e-book app
mobi||an older Kindle e-book|lumang e-book ng Kindle|the Kindle app or Calibre
jpg|Joint Photographic Experts Group|a compressed photo, small in size but with some lost detail|larawang siniksik, maliit pero may nabawas na detalye|any photo viewer
png|Portable Network Graphics|a lossless image that can have a transparent background|larawang walang bawas ang kalidad at puwedeng transparent ang background|any photo viewer
gif|Graphics Interchange Format|an image of up to 256 colors that can be animated|larawang hanggang 256 kulay na puwedeng gumalaw|a browser or photo viewer
webp||a small web image from Google that can replace JPG and PNG|maliit na larawang pang-web mula sa Google na puwedeng kapalit ng JPG at PNG|a browser or photo viewer
heic|High Efficiency Image Container|the iPhone's space-saving photo format|format ng larawan ng iPhone na tipid sa espasyo|Photos, or convert it to JPG
bmp|Bitmap|an old uncompressed image, large in size|lumang larawang hindi siniksik, malaki ang laki|Paint or any photo viewer
tiff|Tagged Image File Format|a high-quality image used in scanning and printing|mataas na kalidad na larawan para sa scan at print|a photo editor
svg|Scalable Vector Graphics|an image made of shapes that stays sharp at any size|larawang gawa sa hugis na malinaw sa anumang laki|a browser or Inkscape
raw||unprocessed data from a camera sensor, good for editing|hindi pa naprosesong datos mula sa sensor ng camera, maganda sa editing|Lightroom, RawTherapee or similar
psd|Photoshop Document|an image with layers from Adobe Photoshop|larawang may layer mula sa Adobe Photoshop|Photoshop, GIMP or Photopea
ai file|Adobe Illustrator|a vector drawing from Adobe Illustrator|vector na drawing mula sa Adobe Illustrator|Illustrator or Inkscape
ico|Icon|a small icon image used by Windows programs and websites|maliit na icon na gamit ng Windows program at website|a photo or icon editor
mp3|MPEG Audio Layer III|compressed music, small but slightly reduced in quality|siniksik na musika, maliit pero bahagyang bawas ang kalidad|any music player
wav|Waveform Audio File Format|uncompressed sound, high in quality and large in size|tunog na hindi siniksik, mataas ang kalidad at malaki|any music player
flac|Free Lossless Audio Codec|compressed music with no loss of quality|siniksik na musikang walang bawas ang kalidad|VLC and many players
aac|Advanced Audio Coding|compressed audio, usually better than MP3 at the same size|siniksik na audio na karaniwang mas maganda sa MP3 sa parehong laki|most music players
ogg||a free and open audio format|libre at open na audio format|VLC and many players
m4a||audio in an MPEG-4 container, common on Apple devices|audio sa MPEG-4 container, karaniwan sa Apple|most music players
mp4|MPEG-4 Part 14|the most common video format, playable almost everywhere|pinakakaraniwang video format, halos lahat ay kayang i-play|any video player
mkv|Matroska Video|a video that can hold several audio tracks and subtitles|video na kayang maglaman ng ilang audio at subtitle|VLC or MPV
avi|Audio Video Interleave|an old Microsoft video format, often large|lumang video format ng Microsoft, madalas malaki|VLC
mov||Apple's QuickTime video format|video format na QuickTime ng Apple|QuickTime or VLC
webm||an open video format for the web|open na video format para sa web|a browser or VLC
srt|SubRip Subtitle|subtitle text with times for each line|subtitle na may oras bawat linya|a video player or text editor
zip||a compressed package that holds one or more files|siniksik na paketeng may isa o higit pang file|Windows, macOS and most phones
rar|Roshal Archive|a compressed package made by WinRAR|siniksik na pakete ng WinRAR|WinRAR or 7-Zip
7z||a tightly compressed package from 7-Zip|mas siksik na pakete ng 7-Zip|7-Zip
tar|Tape Archive|many files joined into one, common on Linux|maraming file na pinagsama sa isa, karaniwan sa Linux|the tar command or 7-Zip
gz|gzip|a file compressed with gzip, often seen as .tar.gz|file na siniksik ng gzip, madalas .tar.gz|gunzip, tar or 7-Zip
iso||an exact copy of a disc, used to install systems|eksaktong kopya ng disc, gamit sa pag-install ng system|Windows, or Rufus to write it to USB
exe|Executable|a Windows program; run only ones from a source you trust|programa ng Windows; patakbuhin lang kung mapagkakatiwalaan ang pinagmulan|Windows itself
msi|Microsoft Installer|a Windows installation package|pang-install na pakete ng Windows|Windows Installer
bat|Batch|a list of Windows commands run in order|listahan ng utos ng Windows na sunod-sunod na pinatatakbo|Command Prompt
ps1|PowerShell script|a script of PowerShell commands|script ng mga utos ng PowerShell|PowerShell
sh|Shell script|a list of Linux or macOS commands run in order|listahan ng utos ng Linux o macOS na sunod-sunod|a terminal such as Bash
dll|Dynamic Link Library|shared code that Windows programs load; never get missing ones from random sites|code na pinagsasaluhan ng Windows program; huwag kumuha ng nawawala sa kung saang site|Windows programs, not by hand
sys||a Windows driver or system file; leave it alone|driver o system file ng Windows; huwag galawin|Windows itself
reg||changes for the Windows Registry; a wrong one can harm the system|mga pagbabago sa Windows Registry; nakakasira ang maling laman|Registry Editor
apk|Android Package|an Android app installer|pang-install ng Android app|Android, from sources you trust
aab|Android App Bundle|the package developers upload to Google Play, which then makes APKs for each phone|paketeng ina-upload ng developer sa Google Play, na gumagawa ng APK para sa bawat phone|Google Play, not phones directly
ipa|iOS App Store Package|an iPhone or iPad app package|pakete ng app sa iPhone o iPad|iOS through the App Store
dmg|Disk Image|a macOS disk image used to install apps|disk image ng macOS na pang-install ng app|macOS
deb|Debian package|an installer for Debian and Ubuntu Linux|pang-install sa Debian at Ubuntu Linux|apt or dpkg
rpm|RPM Package Manager|an installer for Red Hat, Fedora and similar Linux|pang-install sa Red Hat, Fedora at katulad na Linux|dnf or rpm
jar|Java Archive|a packaged Java program or library|naka-paketeng Java program o library|Java
html|HyperText Markup Language|a web page|isang web page|any browser
css|Cascading Style Sheets|the colors, sizes and layout rules of a web page|mga tuntunin sa kulay, laki at ayos ng web page|a code editor
js|JavaScript|code that makes web pages interactive|code na nagpapagalaw sa web page|a browser or code editor
ts file|TypeScript|JavaScript code with types added|JavaScript na may dagdag na type|a code editor
php||code that runs on a web server to build pages|code na tumatakbo sa web server para bumuo ng pahina|a web server or code editor
py|Python|a Python program|programang Python|Python or a code editor
ipynb|Interactive Python Notebook|a Jupyter notebook that mixes code, text and results|Jupyter notebook na may code, teksto at resulta|Jupyter, VS Code or Google Colab
java||Java source code|source code na Java|a code editor
cpp|C Plus Plus|C++ source code|source code na C++|a code editor
dart||Dart source code, used in Flutter apps|source code na Dart, gamit sa Flutter app|a code editor
kt|Kotlin|Kotlin source code, used in Android apps|source code na Kotlin, gamit sa Android app|Android Studio or a code editor
sql|Structured Query Language|database commands saved as text|mga utos sa database na nakasave bilang teksto|a database tool or text editor
db||a database, often SQLite, used by an app|database, madalas SQLite, na gamit ng app|a database viewer
sqlite||a whole SQL database kept in one file|buong SQL database na nasa iisang file|DB Browser for SQLite
bak||a backup copy made by a program|backup na kopyang ginawa ng programa|the program that made it
tmp|Temporary|short-term data of a program, usually safe to clear when the program is closed|pansamantalang datos ng programa, karaniwang ligtas alisin kapag sarado ito|no one; it is for the program
torrent||a small file that tells a torrent app where to get pieces of a larger one|maliit na file na nagsasabi sa torrent app kung saan kukunin ang mga bahagi|a torrent app
ttf|TrueType Font|a font you can install|font na puwedeng i-install|the system's font installer
otf|OpenType Font|a font with extra typographic features|font na may dagdag na typographic feature|the system's font installer
ics|iCalendar|calendar events you can import|mga event sa kalendaryo na puwedeng i-import|Google Calendar, Outlook or Apple Calendar
vcf|Virtual Contact File|saved contacts, or vCards|mga nakasave na contact o vCard|a contacts app
eml||one saved email|isang nakasave na email|an email app
stl|Stereolithography|a 3D model for printing|3D model na pang-print|a slicer or 3D viewer
dwg|Drawing|an AutoCAD drawing|drawing ng AutoCAD|AutoCAD or a DWG viewer
gguf||an AI language model packed to run on ordinary computers and phones|AI language model na nakahandang tumakbo sa karaniwang computer at phone|llama.cpp and similar apps
env||settings and secret keys of a program; keep it out of public code|settings at lihim na key ng programa; huwag isama sa pampublikong code|a text editor
gitignore||a list of files Git should not track|listahan ng file na hindi dapat sundan ng Git|a text editor
lnk|Link|a Windows shortcut that points to another file|shortcut ng Windows na tumuturo sa ibang file|Windows itself
"""

SHORTCUTS = """
Ctrl+C|Windows|copy the selected item|kopyahin ang napili
Ctrl+X|Windows|cut the selected item|i-cut ang napili
Ctrl+V|Windows|paste|mag-paste
Ctrl+Z|Windows|undo the last action|i-undo ang huling ginawa
Ctrl+Y|Windows|redo an undone action|i-redo ang in-undo
Ctrl+A|Windows|select everything|piliin lahat
Ctrl+S|Windows|save a file|mag-save ng file
Ctrl+P|Windows|print|mag-print
Ctrl+F|Windows|search for text on a page|maghanap ng salita sa pahina
Ctrl+N|Windows|open a new window or document|magbukas ng bagong window o dokumento
Ctrl+O|Windows|open an existing file in a program|magbukas ng dating file sa programa
Ctrl+Shift+Esc|Windows|open Task Manager|buksan ang Task Manager
Ctrl+Alt+Delete|Windows|open the security screen|buksan ang security screen
Ctrl+Shift+V|Windows|paste without formatting in many apps|mag-paste nang walang format sa maraming app
Ctrl+Shift+N|File Explorer|make a new folder|gumawa ng bagong folder
Alt+Tab|Windows|switch between open windows|lumipat sa pagitan ng bukas na window
Alt+F4|Windows|close the active window|isara ang aktibong window
Alt+Enter|File Explorer|show an item's properties|ipakita ang properties ng item
Windows+D|Windows|show the desktop|ipakita ang desktop
Windows+E|Windows|open File Explorer|buksan ang File Explorer
Windows+L|Windows|lock the computer|i-lock ang computer
Windows+I|Windows|open Windows Settings|buksan ang Windows Settings
Windows+R|Windows|open the Run box|buksan ang Run box
Windows+V|Windows|show clipboard history|ipakita ang clipboard history
Windows+Shift+S|Windows|take a screenshot of part of the screen|mag-screenshot ng bahagi ng screen
Windows+Print Screen|Windows|save a full screenshot to Pictures|i-save ang buong screenshot sa Pictures
Windows+P|Windows|choose how to use a second screen|piliin ang gamit ng pangalawang screen
Windows+K|Windows|cast to a wireless display|mag-cast sa wireless display
Windows+Tab|Windows|open Task View|buksan ang Task View
Windows+Ctrl+D|Windows|add a virtual desktop|magdagdag ng virtual desktop
Windows+Left Arrow|Windows|snap a window to the left half|ilagay ang window sa kaliwang kalahati
Windows+Up Arrow|Windows|maximize a window|palakihin nang buo ang window
Windows+M|Windows|minimize all windows|i-minimize lahat ng window
Windows+Period|Windows|open the emoji panel|buksan ang emoji panel
Windows+H|Windows|start voice typing|simulan ang voice typing
Windows+Plus|Windows|zoom in with Magnifier|mag-zoom gamit ang Magnifier
Windows+X|Windows|open the quick link menu|buksan ang quick link menu
Windows+A|Windows 11|open Quick Settings|buksan ang Quick Settings
Windows+Space|Windows|switch keyboard language|magpalit ng wika ng keyboard
Windows+G|Windows|open the Game Bar|buksan ang Game Bar
F2|Windows|rename a selected file|palitan ang pangalan ng napiling file
F5|Windows|refresh the page or folder|i-refresh ang pahina o folder
F11|Windows|enter or leave full screen in a browser|pumasok o lumabas sa full screen ng browser
Shift+Delete|Windows|delete a file without the Recycle Bin|alisin ang file nang hindi dumadaan sa Recycle Bin
Ctrl+T|browser|open a new tab|magbukas ng bagong tab
Ctrl+W|browser|close the tab|isara ang tab
Ctrl+Shift+T|browser|reopen a closed tab|ibalik ang naisarang tab
Ctrl+Tab|browser|go to the next tab|lumipat sa susunod na tab
Ctrl+L|browser|jump to the address bar|pumunta sa address bar
Ctrl+D|browser|bookmark a page|i-bookmark ang pahina
Ctrl+H|browser|open browsing history|buksan ang browsing history
Ctrl+J|browser|open the downloads list|buksan ang listahan ng download
Ctrl+Shift+N|Chrome|open an incognito window|magbukas ng incognito window
Ctrl+Shift+Delete|browser|open the clear browsing data box|buksan ang clear browsing data
Ctrl+F5|browser|reload a page and skip the cache|i-reload ang pahina nang walang cache
Ctrl+Plus|browser|zoom in on a page|palakihin ang pahina
Ctrl+0|browser|reset page zoom to 100%|ibalik sa 100% ang zoom ng pahina
Ctrl+U|Chrome or Firefox|view a page's source code|tingnan ang source code ng pahina
F12|browser|open developer tools|buksan ang developer tools
Ctrl+B|Word|make text bold|gawing bold ang teksto
Ctrl+I|Word|make text italic|gawing italic ang teksto
Ctrl+U in Word|Word|underline text|lagyan ng salungguhit ang teksto
Ctrl+E|Word|center a paragraph|i-center ang talata
Ctrl+J in Word|Word|justify a paragraph|i-justify ang talata
Ctrl+L in Word|Word|align a paragraph left|ihanay sa kaliwa ang talata
Ctrl+R in Word|Word|align a paragraph right|ihanay sa kanan ang talata
Ctrl+K|Word|insert a link|maglagay ng link
Ctrl+H in Word|Word or Excel|find and replace text|maghanap at magpalit ng teksto
Ctrl+Enter|Word|insert a page break|maglagay ng page break
Ctrl+Shift+Plus|Word|type superscript|mag-type ng superscript
Shift+F3|Word|change letter case|palitan ang laki ng letra
F7|Word|check spelling and grammar|i-check ang spelling at grammar
F4 in Excel|Excel|switch a cell reference between relative and absolute|palitan ang cell reference kung relative o absolute
F2 in Excel|Excel|edit the active cell|i-edit ang napiling cell
Ctrl+Semicolon|Excel|enter today's date|ilagay ang petsa ng araw na ito
Ctrl+Shift+L|Excel|turn filters on or off|buksan o patayin ang filter
Ctrl+T in Excel|Excel|turn a range into a table|gawing table ang range
Ctrl+1 in Excel|Excel|open Format Cells|buksan ang Format Cells
Alt+=|Excel|insert a SUM formula|maglagay ng SUM formula
Ctrl+Arrow|Excel|jump to the edge of the data|tumalon sa dulo ng datos
Ctrl+Shift+Arrow|Excel|select to the edge of the data|piliin hanggang dulo ng datos
Ctrl+D in Excel|Excel|copy the cell above downward|kopyahin pababa ang cell sa itaas
Alt+Enter in Excel|Excel|start a new line inside a cell|magbagong linya sa loob ng cell
Ctrl+Page Down|Excel|go to the next sheet|lumipat sa susunod na sheet
Ctrl+Space|Excel|select a whole column|piliin ang buong column
Shift+Space|Excel|select a whole row|piliin ang buong row
F5 in PowerPoint|PowerPoint|start the slide show from the beginning|simulan ang slide show mula sa una
Shift+F5|PowerPoint|start the slide show from the current slide|simulan ang slide show sa slide na nakabukas
Ctrl+M|PowerPoint|add a new slide|magdagdag ng bagong slide
Cmd+C|Mac|copy on a Mac|mag-copy sa Mac
Cmd+Space|Mac|open Spotlight search|buksan ang Spotlight
Cmd+Shift+4|Mac|take a screenshot of part of a Mac screen|mag-screenshot ng bahagi ng screen sa Mac
Cmd+Shift+3|Mac|take a full screenshot on a Mac|mag-screenshot ng buong screen sa Mac
Cmd+Option+Esc|Mac|force an app to quit on a Mac|piliting isara ang app sa Mac
Cmd+Tab|Mac|switch apps on a Mac|lumipat ng app sa Mac
Cmd+Q|Mac|quit an app on a Mac|isara nang tuluyan ang app sa Mac
Ctrl+Slash|VS Code|comment out a line of code|gawing comment ang linya ng code
Ctrl+Shift+P|VS Code|open the command palette|buksan ang command palette
Ctrl+Backtick|VS Code|open the terminal in VS Code|buksan ang terminal sa VS Code
"""

COMMANDS = """
ls|Linux|lists the files in a folder|naglilista ng mga file sa folder|ls -l
cd|Linux and Windows|changes the current folder|lumilipat ng folder|cd Documents
pwd|Linux|prints the current folder's path|ipinapakita ang path ng folder na kinaroroonan|pwd
mkdir|Linux and Windows|makes a new folder|gumagawa ng bagong folder|mkdir photos
rmdir|Linux and Windows|removes an empty folder|nag-aalis ng bakanteng folder|rmdir old
cp|Linux|copies files|kumokopya ng file|cp a.txt b.txt
mv|Linux|moves or renames files|naglilipat o nagpapalit ng pangalan ng file|mv old.txt new.txt
rm|Linux|removes files permanently, with no recycle bin|permanenteng nag-aalis ng file, walang recycle bin|rm notes.txt
touch|Linux|makes an empty file or updates its time|gumagawa ng bakanteng file o ina-update ang oras nito|touch new.txt
cat|Linux|shows the contents of a file|ipinapakita ang laman ng file|cat notes.txt
less|Linux|shows a long file one screen at a time|ipinapakita ang mahabang file nang isa-isang screen|less log.txt
head|Linux|shows the first lines of a file|ipinapakita ang unang mga linya ng file|head -n 5 log.txt
tail|Linux|shows the last lines of a file|ipinapakita ang huling mga linya ng file|tail -f log.txt
grep|Linux|finds lines that contain some text|naghahanap ng linyang may tiyak na teksto|grep error log.txt
find|Linux|looks for files by name, size or date|naghahanap ng file ayon sa pangalan, laki o petsa|find . -name "*.txt"
echo|Linux and Windows|prints text on the screen|naglalabas ng teksto sa screen|echo hello
man|Linux|opens the manual of a command|binubuksan ang manual ng utos|man ls
sudo|Linux|runs a command with administrator rights|nagpapatakbo ng utos bilang administrator|sudo apt update
chmod|Linux|changes who can read, write or run a file|binabago kung sino ang puwedeng magbasa, magsulat o magpatakbo ng file|chmod +x run.sh
chown|Linux|changes the owner of a file|binabago ang may-ari ng file|sudo chown ana file.txt
ps|Linux|lists running processes|naglilista ng tumatakbong process|ps aux
top|Linux|shows live CPU and memory use|ipinapakita nang live ang gamit ng CPU at memory|top
kill|Linux|stops a process by its number|pinahihinto ang process gamit ang numero nito|kill 1234
df|Linux|shows free space on drives|ipinapakita ang bakanteng espasyo ng drive|df -h
du|Linux|shows how much space folders use|ipinapakita kung gaano kalaki ang mga folder|du -sh *
free|Linux|shows used and free memory|ipinapakita ang gamit at bakanteng memory|free -h
uname|Linux|shows the kernel and system name|ipinapakita ang kernel at pangalan ng system|uname -a
whoami|Linux and Windows|shows the current user's name|ipinapakita ang pangalan ng naka-login na user|whoami
passwd|Linux|changes your password|nagpapalit ng password|passwd
useradd|Linux|creates a new user|gumagawa ng bagong user|sudo useradd ana
apt|Debian and Ubuntu|installs and updates software|nag-i-install at nag-a-update ng software|sudo apt install vlc
dnf|Fedora and Red Hat|installs and updates software|nag-i-install at nag-a-update ng software|sudo dnf install vlc
systemctl|Linux|starts, stops and checks services|nagsisimula, humihinto at sumusuri ng service|systemctl status ssh
journalctl|Linux|reads system logs|nagbabasa ng system log|journalctl -xe
tar command|Linux|joins files into an archive or opens one|pinagsasama ang file sa archive o binubuksan ito|tar -xzf a.tar.gz
wget|Linux|downloads a file from a web address|nagda-download ng file mula sa web address|wget https://example.com/a.zip
curl|Linux and Windows|sends web requests and shows the reply|nagpapadala ng web request at ipinapakita ang sagot|curl https://example.com
ssh|Linux and Windows|opens a secure session on another computer|nagbubukas ng ligtas na session sa ibang computer|ssh ana@server
scp|Linux and Windows|copies files over a secure connection|kumokopya ng file sa ligtas na koneksyon|scp a.txt ana@server:/tmp
rsync|Linux|syncs folders and copies only what changed|pinagsasabay ang folder at kinokopya lang ang nabago|rsync -av src/ backup/
history|Linux|lists commands you typed before|naglilista ng mga utos na na-type mo na|history
alias|Linux|makes a short name for a longer command|gumagawa ng maikling pangalan para sa mahabang utos|alias ll="ls -l"
wc|Linux|counts lines, words and bytes|nagbibilang ng linya, salita at byte|wc -l list.txt
sort|Linux and Windows|puts lines in order|inaayos ang pagkakasunod ng linya|sort names.txt
uniq|Linux|removes repeated neighboring lines|nag-aalis ng magkasunod na magkaparehong linya|uniq sorted.txt
sed|Linux|edits text as it passes through|nag-e-edit ng teksto habang dumadaan|sed 's/old/new/' a.txt
awk|Linux|picks and works on columns of text|pumipili at nagpoproseso ng column ng teksto|awk '{print $1}' a.txt
diff|Linux|shows differences between two files|ipinapakita ang pagkakaiba ng dalawang file|diff a.txt b.txt
ln|Linux|makes a link to a file|gumagawa ng link sa file|ln -s target link
mount|Linux|attaches a drive to a folder|ikinakabit ang drive sa folder|sudo mount /dev/sdb1 /mnt
nano|Linux|opens a simple text editor in the terminal|nagbubukas ng simpleng text editor sa terminal|nano notes.txt
vim|Linux|opens a powerful keyboard-only text editor; type :q! to leave without saving|nagbubukas ng malakas na text editor na puro keyboard; :q! para lumabas nang hindi nagse-save|vim notes.txt
crontab|Linux|sets commands to run on a schedule|nagtatakda ng utos na tatakbo sa iskedyul|crontab -e
which|Linux|shows where a command's program is|ipinapakita kung nasaan ang programa ng utos|which python3
clear|Linux|clears the terminal screen|nililinis ang screen ng terminal|clear
exit|Linux and Windows|closes the terminal session|isinasara ang terminal|exit
dir|Windows|lists the files in a folder|naglilista ng mga file sa folder|dir
cls|Windows|clears the Command Prompt screen|nililinis ang screen ng Command Prompt|cls
copy command|Windows|copies files in Command Prompt|kumokopya ng file sa Command Prompt|copy a.txt b.txt
xcopy|Windows|copies folders with their contents|kumokopya ng folder pati laman|xcopy src dst /E
robocopy|Windows|copies large folders reliably and can resume|maaasahang kumokopya ng malaking folder at kayang magpatuloy|robocopy src dst /E
del|Windows|removes files without the Recycle Bin|nag-aalis ng file nang walang Recycle Bin|del old.txt
ren|Windows|renames a file|nagpapalit ng pangalan ng file|ren a.txt b.txt
tasklist|Windows|lists running programs|naglilista ng tumatakbong programa|tasklist
taskkill|Windows|ends a running program|isinasara ang tumatakbong programa|taskkill /IM notepad.exe
sfc|Windows|checks and repairs Windows system files|sinusuri at inaayos ang system file ng Windows|sfc /scannow
chkdsk|Windows|checks a drive for errors|sinusuri ang drive kung may mali|chkdsk C:
dism|Windows|repairs the Windows image that sfc uses|inaayos ang Windows image na gamit ng sfc|DISM /Online /Cleanup-Image /RestoreHealth
ipconfig|Windows|shows the computer's IP addresses|ipinapakita ang IP address ng computer|ipconfig /all
systeminfo|Windows|shows details of the computer and Windows|ipinapakita ang detalye ng computer at Windows|systeminfo
shutdown|Windows|turns off or restarts the computer|pinapatay o nire-restart ang computer|shutdown /r /t 0
winver|Windows|shows the Windows version|ipinapakita ang bersyon ng Windows|winver
msconfig|Windows|opens startup and boot settings|binubuksan ang startup at boot settings|msconfig
regedit|Windows|opens the Registry Editor; change it only if you know the entry|binubuksan ang Registry Editor; galawin lang kung alam ang entry|regedit
diskpart|Windows|manages partitions; a wrong choice can erase a drive|namamahala ng partition; mabubura ang drive sa maling pili|diskpart
gpupdate|Windows|applies new group policy settings|inilalapat ang bagong group policy|gpupdate /force
winget|Windows|installs and updates apps from the command line|nag-i-install at nag-a-update ng app sa command line|winget install vlc
"""

ACRONYMS = """
OS|Operating System|the main software that runs a device|pangunahing software na nagpapatakbo sa device
GUI|Graphical User Interface|a screen with windows, icons and buttons|screen na may window, icon at button
CLI|Command-Line Interface|controlling a computer by typing commands|pagkontrol sa computer sa pag-type ng utos
API|Application Programming Interface|a set way for one program to ask another for data or work|takdang paraan ng programa para humingi ng datos o gawa sa iba
SDK|Software Development Kit|tools for making apps for a system|mga gamit sa paggawa ng app para sa isang system
IDE|Integrated Development Environment|one program for writing, running and debugging code|iisang programa para magsulat, magpatakbo at mag-debug ng code
NTFS|New Technology File System|the usual file system of Windows drives|karaniwang file system ng Windows
FAT32|File Allocation Table 32|an old, widely supported file system that cannot hold a file over 4 GB|luma at malawak na suportadong file system na hindi kaya ang file na lampas 4 GB
exFAT|Extensible File Allocation Table|a file system for flash drives that Windows and Mac can both use, with large files|file system ng flash drive na gamit ng Windows at Mac at kaya ang malalaking file
APFS|Apple File System|the file system of modern Macs and iPhones|file system ng modernong Mac at iPhone
ext4|Fourth Extended File System|the common file system of Linux|karaniwang file system ng Linux
WSL|Windows Subsystem for Linux|a way to run Linux inside Windows|paraan para magpatakbo ng Linux sa loob ng Windows
VM|Virtual Machine|a computer made of software inside another computer|computer na gawa sa software sa loob ng ibang computer
BSOD|Blue Screen of Death|the Windows crash screen shown after a serious error|screen ng Windows kapag nag-crash dahil sa malubhang mali
AOSP|Android Open Source Project|the open code that Android is built from|open na code na pinagmulan ng Android
OTA update|Over-the-Air update|a system update downloaded wirelessly|system update na wireless ang download
LTS|Long-Term Support|a version that gets updates for years|bersyong ilang taon ang update
UAC|User Account Control|the Windows prompt that asks before big changes|tanong ng Windows bago ang malaking pagbabago
RTOS|Real-Time Operating System|a system that must react within an exact time, as in cars and medical devices|system na dapat tumugon sa eksaktong oras, gaya sa kotse at medical device
WYSIWYG|What You See Is What You Get|an editor that shows the page as it will look|editor na ipinapakita ang magiging itsura ng pahina
FOSS|Free and Open Source Software|software whose code anyone may use, study and change|software na puwedeng gamitin, pag-aralan at baguhin ang code
GNU|GNU's Not Unix|the free software project whose tools are used with the Linux kernel|proyektong free software na ang mga gamit ay kasama ng Linux kernel
POSIX|Portable Operating System Interface|a standard that keeps Unix-like systems compatible|pamantayan para magkatugma ang mga system na parang Unix
EULA|End-User License Agreement|the terms you accept when you install software|kasunduang tinatanggap kapag nag-install ng software
"""

TERMS = """
@ te2 define openstax_cs
Windows|Microsoft Windows|Windows is Microsoft's operating system and the most used on desktops. It began in 1985; Windows 11 came out in 2021.|Windows ang operating system ng Microsoft at pinakaginagamit sa desktop. Nagsimula noong 1985; lumabas ang Windows 11 noong 2021.|Microsoft
macOS|=|macOS is Apple's operating system for Mac computers. It is built on Unix and works closely with the iPhone and iPad.|macOS ang operating system ng Apple para sa Mac. Nakabatay sa Unix at dikit sa iPhone at iPad.|Mac OS X
Linux|=|Linux is a free, open-source kernel started by Linus Torvalds in 1991. Systems built on it run most web servers, all top supercomputers and Android phones.|Ang Linux ay libre at open-source na kernel na sinimulan ni Linus Torvalds noong 1991. Dito tumatakbo ang karamihan ng web server, mga nangungunang supercomputer at Android.|open source
Android|Android operating system|Android is Google's mobile operating system, built on the Linux kernel. Many brands use it, so looks and update speed differ by phone.|Android ang mobile operating system ng Google na nakabatay sa Linux kernel. Maraming tatak ang gumagamit kaya iba-iba ang itsura at bilis ng update.|Google
iOS|=|iOS is the operating system of the iPhone. Only Apple devices use it, and apps come mainly from the App Store.|iOS ang operating system ng iPhone. Apple lang ang gumagamit, at pangunahing galing sa App Store ang app.|iPhone;Apple
Unix|=|Unix is an operating system made at Bell Labs around 1969. Its ideas, such as small tools and everything as a file, shaped Linux and macOS.|Ang Unix ay operating system na gawa sa Bell Labs noong mga 1969. Humubog sa Linux at macOS ang ideya nitong maliliit na tool at lahat ay file.|Bell Labs
Ubuntu|Ubuntu Linux|Ubuntu is a popular, beginner-friendly Linux distribution based on Debian. A version with long support comes out every two years.|Ang Ubuntu ay sikat na Linux distribution na bagay sa baguhan at nakabatay sa Debian. Bawat dalawang taon ang bersyong may mahabang suporta.|Linux distro
a Linux distribution|Linux distribution|A distribution, or distro, packs the Linux kernel with tools, a desktop and an installer. Examples are Ubuntu, Fedora, Debian, Mint and Red Hat Enterprise Linux.|Ang distribution o distro ay Linux kernel na may kasamang tool, desktop at installer. Halimbawa: Ubuntu, Fedora, Debian, Mint at Red Hat Enterprise Linux.|distro;RHEL
MS-DOS|=|MS-DOS was Microsoft's text-only system for early PCs, launched in 1981. Users typed commands; the first Windows versions ran on top of it.|Ang MS-DOS ay text-only na system ng Microsoft para sa unang PC, inilabas noong 1981. Nagta-type ng utos; dito tumakbo ang unang Windows.|DOS
a kernel|kernel ng operating system|The kernel is the core of an operating system. It shares out the CPU and memory and lets programs talk to the hardware.|Ang kernel ang pinakapuso ng operating system. Ito ang naghahati ng CPU at memory at nag-uugnay ng programa sa hardware.
a shell|shell sa computer|A shell is a program that takes your commands and runs them, like Bash, Zsh or PowerShell. The terminal is the window; the shell is what answers inside.|Ang shell ay programang tumatanggap at nagpapatakbo ng utos, gaya ng Bash, Zsh o PowerShell. Terminal ang bintana; shell ang sumasagot sa loob.|Bash;command line
a terminal|terminal sa computer|A terminal is a window where you type commands instead of clicking. It is quick for repeated work and for controlling servers.|Ang terminal ay window kung saan nagta-type ng utos kaysa mag-click. Mabilis ito sa paulit-ulit na gawa at sa server.|command line;console
~Command Prompt and PowerShell|Command Prompt at PowerShell|Command Prompt is the old Windows command window. PowerShell is newer, passes objects instead of plain text and is made for automating tasks.|Command Prompt ang lumang command window ng Windows. Mas bago ang PowerShell, object ang ipinapasa sa halip na teksto, at para sa automation.|cmd
a device driver|device driver|A driver is software that lets the operating system use a piece of hardware. A missing or old one can stop sound, Wi-Fi or a printer from working.|Ang driver ay software para magamit ng operating system ang hardware. Puwedeng hindi gumana ang tunog, Wi-Fi o printer kapag kulang o luma ito.|driver update
a process in computing|process sa computer|A process is a program that is running, with its own memory. One app may use several processes.|Ang process ay programang tumatakbo na may sariling memory. Puwedeng ilang process ang isang app.
~a process and a thread|process at thread|A process has its own memory. Threads are smaller lines of work inside a process that share its memory, so they are lighter but can interfere with each other.|May sariling memory ang process. Mas maliit na linya ng gawa ang thread sa loob nito at nagsasalo sa memory, kaya mas magaan pero puwedeng magsagabalan.
multitasking|multitasking ng computer|Multitasking is running many programs at once. The system switches the CPU among them so fast that they seem to run together.|Ang multitasking ay pagpapatakbo ng maraming programa. Napakabilis magpalipat-lipat ng CPU kaya parang sabay-sabay.
a deadlock|deadlock|A deadlock happens when two programs each wait for something the other holds, so neither can go on. It is like two cars blocking each other on a one-lane bridge.|May deadlock kapag naghihintayan ang dalawang programa sa hawak ng isa't isa kaya walang umuusad. Parang dalawang kotseng nagkaharangan sa tulay na isahan.
virtual memory|=|Virtual memory gives each program its own private view of memory and can use storage when RAM runs out. Heavy use of storage this way makes a PC slow.|Binibigyan ng virtual memory ang bawat programa ng sariling tingin sa memory at puwedeng gumamit ng storage kapag kulang ang RAM. Bumabagal ang PC kapag sobra ang gamit nito.|page file;paging
a file system|file system|A file system is how a drive arranges files and folders. Windows uses NTFS, Macs use APFS and Linux often uses ext4.|Ang file system ay paraan ng drive sa pag-aayos ng file at folder. NTFS sa Windows, APFS sa Mac at madalas ext4 sa Linux.
a file extension|file extension|A file extension is the letters after the last dot, like .pdf. It tells the system which program to use. Changing it does not convert the file.|Ang file extension ay mga letra pagkatapos ng huling tuldok, gaya ng .pdf. Sinasabi nito kung anong programa ang gagamitin. Hindi nako-convert ang file kapag pinalitan lang ito.
~a file and a folder|file at folder|A file holds data, like a photo or document. A folder, also called a directory, holds files and other folders so they stay organized.|Datos ang laman ng file, gaya ng larawan o dokumento. File at ibang folder ang laman ng folder o directory para maayos.
a file path|file path|A path is a file's address, such as C:\\Users\\Ana\\notes.txt or /home/ana/notes.txt. An absolute path starts at the top; a relative one starts where you are.|Ang path ay address ng file, gaya ng C:\\Users\\Ana\\notes.txt o /home/ana/notes.txt. Mula sa itaas ang absolute; mula sa kinaroroonan ang relative.|directory
the root directory|root directory|The root directory is the top folder that holds everything else: / on Linux and Mac, and C:\\ on most Windows drives.|Ang root directory ang pinakaitaas na folder na may hawak ng lahat: / sa Linux at Mac, at C:\\ sa karamihan ng Windows.
the root user|root user sa Linux|Root is the Linux account that can do anything on the system. Use a normal account and call sudo only when needed.|Root ang account sa Linux na kayang gawin ang lahat. Gumamit ng karaniwang account at mag-sudo lang kung kailangan.|superuser;admin
rooting an Android phone|pag-root ng Android|Rooting gives full control of an Android phone. It can void the warranty, break bank apps and weaken security, so most people do not need it.|Buong kontrol sa Android ang bigay ng rooting. Puwedeng mawala ang warranty, ayaw gumana ng bank app at humina ang seguridad, kaya hindi ito kailangan ng karamihan.|rooted phone
file permissions|file permission sa Linux|Linux gives each file read, write and execute rights for the owner, group and others. In numbers, 755 means the owner can do all and others can read and run.|May read, write at execute ang bawat file sa Linux para sa owner, group at iba. Sa numero, 755 ay lahat sa owner at basa't takbo sa iba.|755;644;chmod
a hidden file|hidden file|A hidden file is kept out of normal view so it is not changed by accident. On Linux and Mac its name starts with a dot; on Windows it is a setting.|Hindi ipinapakita ang hidden file para hindi magalaw. Nagsisimula sa tuldok ang pangalan sa Linux at Mac; setting ito sa Windows.
a shortcut icon|shortcut icon|A shortcut is a small file that points to an app or file. Removing the shortcut does not remove the real thing.|Ang shortcut ay maliit na file na tumuturo sa app o file. Hindi natatanggal ang totoong file kapag inalis ang shortcut.
the Recycle Bin|Recycle Bin|The Recycle Bin keeps deleted files so you can restore them until you empty it. Files removed from a USB drive usually skip it.|Nasa Recycle Bin ang inalis na file at naibabalik hangga't hindi ito nililinis. Karaniwang hindi dumadaan dito ang galing sa USB.|Trash;restore
the Windows Registry|Windows Registry|The Registry is a database of settings for Windows and its programs. Registry cleaners rarely help and wrong edits can break the system.|Ang Registry ay database ng settings ng Windows at mga programa. Bihirang makatulong ang registry cleaner at nakakasira ang maling edit.
Task Manager|=|Task Manager shows running programs and their CPU, memory and disk use. Use it to end stuck apps and choose what starts with Windows.|Ipinapakita ng Task Manager ang tumatakbong programa at gamit nito sa CPU, memory at disk. Pang-end ng na-stuck na app at pamili ng kusang bumubukas.|Ctrl+Shift+Esc
Safe Mode|=|Safe Mode starts Windows or Android with only the basics. If a problem goes away there, an added app or driver is the likely cause.|Batayan lang ang binubuksan ng Windows o Android sa Safe Mode. Kung nawala ang problema roon, malamang app o driver ang sanhi.|troubleshoot
System Restore|=|System Restore takes Windows system files and settings back to an earlier point. It does not touch your documents, but newer programs may be removed.|Ibinabalik ng System Restore ang system file at settings ng Windows sa mas naunang punto. Hindi ginagalaw ang dokumento, pero puwedeng mawala ang bagong programa.|restore point
a factory reset|factory reset|A factory reset wipes a device back to how it came from the store. Back up photos, contacts and chats first.|Ibinabalik ng factory reset ang device sa dating kalagayan mula sa tindahan. Mag-backup muna ng larawan, contact at chat.|reset phone
a virtual machine|virtual machine|A virtual machine is a whole computer simulated in software. You can run Linux in a window on Windows, or test risky software away from your real system.|Ang virtual machine ay buong computer na gawa sa software. Puwedeng Linux sa loob ng Windows, o subukan ang delikadong software nang hiwalay.|VirtualBox;VMware
a hypervisor|hypervisor|A hypervisor is the software that creates and runs virtual machines and shares the hardware among them.|Ang hypervisor ang software na gumagawa at nagpapatakbo ng virtual machine at naghahati ng hardware.
dual boot|dual boot|Dual boot means two operating systems on one computer, and you pick one at startup. Back up before changing partitions.|Ang dual boot ay dalawang operating system sa iisang computer at pinipili sa startup. Mag-backup bago baguhin ang partition.
an emulator|emulator|An emulator imitates one device on another, such as an Android phone on a PC or an old game console on a phone.|Ginagaya ng emulator ang isang device sa iba, gaya ng Android sa PC o lumang game console sa phone.
~a software update and an upgrade|software update at upgrade|An update repairs bugs and security holes in the version you have. An upgrade moves you to a new major version with bigger changes.|Inaayos ng update ang bug at butas sa seguridad ng gamit na bersyon. Paglipat sa bagong malaking bersyon ang upgrade.|patch
~system software and application software|system software at application software|System software runs the computer itself, like Windows and drivers. Application software helps you do tasks, like Word, games and browsers.|Nagpapatakbo sa mismong computer ang system software, gaya ng Windows at driver. Tumutulong sa gawain ang application software, gaya ng Word, laro at browser.
open-source software|=|Open-source software lets anyone see, use and change its code under a license. Examples are Linux, Firefox, VLC and LibreOffice.|Puwedeng makita, gamitin at baguhin ng kahit sino ang code ng open-source software ayon sa lisensiya. Halimbawa: Linux, Firefox, VLC at LibreOffice.
~freeware and shareware|freeware at shareware|Freeware is free to use but its code is closed. Shareware is a trial you pay for later.|Libre gamitin ang freeware pero sarado ang code. Pansubok ang shareware na babayaran kalaunan.|trial
bloatware|=|Bloatware is unneeded apps that come with a new device. Uninstall or disable them to save space.|Ang bloatware ay hindi kailangang app na kasama sa bagong device. I-uninstall o i-disable para tipid sa espasyo.|pre-installed apps
the clipboard|clipboard ng computer|The clipboard is a short-term place for what you copy or cut. Copying again replaces it, unless clipboard history is on.|Ang clipboard ay pansamantalang lagayan ng kinopya o kinat. Napapalitan ito sa bagong copy maliban kung bukas ang clipboard history.|copy paste
a ZIP file|ZIP file|A ZIP packs files together and makes them smaller. On Windows, right-click it and choose Extract All to open it properly.|Pinagsasama at pinaliliit ng ZIP ang mga file. Sa Windows, i-right-click at piliin ang Extract All.|compress;unzip
the 3-2-1 backup rule|3-2-1 na tuntunin sa backup|Keep 3 copies of important data, on 2 kinds of storage, with 1 in another place such as the cloud.|Magtabi ng 3 kopya ng mahalagang datos, sa 2 uri ng storage, at 1 sa ibang lugar gaya ng cloud.|backup
~full, incremental and differential backups|full, incremental at differential backup|A full backup copies everything. An incremental one copies changes since the last backup, a differential one changes since the last full backup.|Lahat ang kopya sa full. Nabago mula sa huling backup ang incremental, at mula sa huling full ang differential.
a scheduled task on a computer|scheduled task sa computer|A scheduled task runs a program at a set time. Windows uses Task Scheduler and Linux uses cron.|Pinatatakbo ng scheduled task ang programa sa takdang oras. Task Scheduler sa Windows at cron sa Linux.|cron
a cron expression|cron expression|A cron expression has five fields: minute, hour, day of month, month and day of week. 0 9 * * 1 means 9:00 AM every Monday.|May limang bahagi ang cron expression: minuto, oras, araw ng buwan, buwan at araw ng linggo. 0 9 * * 1 ay 9:00 AM tuwing Lunes.|crontab
an environment variable|environment variable|An environment variable is a named setting that programs can read, such as PATH or HOME.|Ang environment variable ay may pangalang setting na nababasa ng programa, gaya ng PATH o HOME.
the PATH variable|PATH variable|PATH is the list of folders the system searches when you type a command. A "command not found" error often means the folder is not on it.|PATH ang listahan ng folder na hinahanapan ng system kapag nag-type ka ng utos. Kapag "command not found", madalas wala rito ang folder.
@ te2 how openstax_cs
taking a screenshot|pag-screenshot|On Windows press Windows+Shift+S. On a Mac press Cmd+Shift+4. On most Android phones and newer iPhones press Power or Side with a Volume key.|Sa Windows, Windows+Shift+S. Sa Mac, Cmd+Shift+4. Sa karamihan ng Android at bagong iPhone, sabay ang Power o Side at Volume.|capture screen
!How do you take a screenshot?|Paano mag-screenshot?
q How to screenshot on a laptop || Paano mag-screenshot sa laptop?
recovering a deleted file|pagbawi ng nabura na file|Look in the Recycle Bin or Trash, then in cloud version history or backups. If it is not there, stop using the drive and try a recovery tool; new data can overwrite it.|Tingnan ang Recycle Bin o Trash, saka version history sa cloud o backup. Kung wala, itigil ang gamit ng drive at sumubok ng recovery tool; puwedeng mapatungan ito.|undelete
!How do you recover a deleted file?|Paano ibalik ang nabura na file?
uninstalling a program on Windows|pag-uninstall ng programa sa Windows|Open Settings, Apps, Installed apps, find the program, choose the three dots, then Uninstall. Deleting its shortcut is not enough.|Buksan ang Settings, Apps, Installed apps, hanapin ang programa, pindutin ang tatlong tuldok, saka Uninstall. Hindi sapat na alisin ang shortcut.|remove app
!How do you uninstall a program on Windows?|Paano mag-uninstall ng programa sa Windows?
checking a computer's specs|pagtingin ng specs ng computer|On Windows open Settings, System, About for the processor and RAM; Task Manager's Performance tab shows more. On a Mac choose Apple menu, About This Mac.|Sa Windows, Settings, System, About para sa processor at RAM; mas marami sa Performance tab ng Task Manager. Sa Mac, Apple menu, About This Mac.|system information
!How do you check a computer's specs?|Paano tingnan ang specs ng computer?
converting a Word file to PDF|pag-convert ng Word sa PDF|In Word choose File, Save As or Export, and pick PDF. In Google Docs choose File, Download, PDF Document.|Sa Word, File, Save As o Export, at piliin ang PDF. Sa Google Docs, File, Download, PDF Document.|docx to pdf
!How do you convert a Word file to PDF?|Paano gawing PDF ang Word file?
showing file extensions on Windows|pagpapakita ng file extension sa Windows|In File Explorer choose View, Show, File name extensions. Seeing them helps you notice fakes like photo.jpg.exe.|Sa File Explorer, View, Show, File name extensions. Mapapansin mo rito ang peke gaya ng photo.jpg.exe.|hidden extension
!How do you show file extensions on Windows?|Paano ipakita ang file extension sa Windows?
naming files well|maayos na pangalan ng file|Use short clear names with the date first, like 2026-03-15-budget, avoid symbols such as / : * ?, and keep one style. Dates written year first sort in order.|Maikli at malinaw, petsa muna gaya ng 2026-03-15-budget, iwasan ang / : * ?, at iisang estilo. Nasusunod-sunod ang petsang taon ang una.|organize files
!How should you name and organize files?|Paano pangalanan at ayusin ang mga file?
blue screen errors|blue screen sa Windows|Note the stop code and restart. If it repeats, undo recent hardware or driver changes, update Windows, run sfc /scannow and test the RAM.|Itala ang stop code at mag-restart. Kung umuulit, ibalik ang bagong hardware o driver, i-update ang Windows, patakbuhin ang sfc /scannow at i-test ang RAM.|BSOD;stop code
!What do you do about a Windows blue screen?|Ano ang gagawin sa blue screen ng Windows?
installing Linux|pag-install ng Linux|Download an ISO from the official site, write it to a USB with a tool like Rufus, start the PC from it, try it live, then install. Back up first.|Mag-download ng ISO sa opisyal na site, isulat sa USB gamit ang Rufus, i-boot ang PC mula rito, subukan nang live, saka i-install. Mag-backup muna.|bootable USB
!How do you install Linux on a computer?|Paano mag-install ng Linux sa computer?
stopping startup programs|pagpatay ng startup program|On Windows open Task Manager, go to Startup apps, and disable the ones you do not need right away.|Sa Windows, buksan ang Task Manager, pumunta sa Startup apps, at i-disable ang hindi agad kailangan.|slow startup
!How do you stop programs from starting with Windows?|Paano patayin ang mga programang kusang bumubukas sa Windows?
"""

GLOSS = """
a desktop environment|the windows, menus and icons of a Linux system, such as GNOME or KDE|mga window, menu at icon ng Linux, gaya ng GNOME o KDE
a package manager|a tool that installs, updates and removes software, like apt, dnf or winget|gamit sa pag-install, update at alis ng software, gaya ng apt, dnf o winget
a repository of software|a trusted online store of packages for a system|mapagkakatiwalaang online na imbakan ng package ng system
a daemon|a program that runs in the background on Unix-like systems|programang tumatakbo sa likod sa mga system na parang Unix
a Windows service|a program that runs in the background without a window|programang tumatakbo sa likod nang walang window
a bootloader|a small program that starts the operating system|maliit na programang nagsisimula ng operating system
GRUB|the menu many Linux systems use to choose what to start|menu ng maraming Linux para piliin kung ano ang bubuksan
an operating system scheduler|the part of a system that decides which process uses the CPU next|bahagi ng system na nagpapasya kung aling process ang susunod sa CPU
context switching|saving one process's state and loading another's so the CPU can move between them|pag-save ng kalagayan ng isang process at pag-load ng iba para makalipat ang CPU
a race condition|a bug where the result depends on which task happens to finish first|bug na nakasalalay ang resulta kung alin ang mauunang matapos
a mutex|a lock that lets only one thread use something at a time|kandadong isang thread lang ang pinagagamit sa isang pagkakataon
a semaphore|a counter that limits how many threads can use a resource|counter na naglilimita kung ilang thread ang puwedeng gumamit
paging in memory|splitting memory into equal blocks so the system can place them anywhere|paghahati ng memory sa magkakapantay na bloke para mailagay kahit saan
a page fault|what happens when a program needs memory that is not yet in RAM|nangyayari kapag kailangan ng programa ang memory na wala pa sa RAM
thrashing in an operating system|when a system spends more time swapping memory than working|kapag mas maraming oras sa pagpapalit ng memory kaysa sa trabaho
a system call|a request from a program for the kernel to do something|hiling ng programa sa kernel na may gawin
an interrupt|a signal that makes the CPU stop and handle something urgent, like a key press|signal na nagpapahinto sa CPU para asikasuhin ang agaran, gaya ng pindot ng key
~user mode and kernel mode|two CPU levels: apps run in limited user mode, the system core in full kernel mode|dalawang antas ng CPU: limitado ang user mode ng app, buo ang kernel mode ng system
a zombie process|a finished process whose entry has not yet been cleaned up by its parent|tapos nang process na hindi pa nalilinis ng parent ang entry
a symbolic link|a file that points to another file or folder by its path|file na tumuturo sa ibang file o folder gamit ang path
an inode|the Linux record that stores a file's details and where its data is|tala sa Linux ng detalye ng file at kung nasaan ang datos
a journaling file system|a file system that logs changes first so it can recover after a crash|file system na itinatala muna ang pagbabago para makabawi pagkatapos ng crash
a mount point|the folder where a drive's contents appear|folder kung saan lumalabas ang laman ng drive
the home folder|the folder that holds one user's own files|folder ng sariling file ng isang user
the AppData folder|a hidden Windows folder where programs keep a user's settings|nakatagong folder ng Windows para sa settings ng programa ng user
the Program Files folder|the Windows folder where programs are normally installed|folder ng Windows kung saan karaniwang naka-install ang programa
the System32 folder|a folder of key Windows files; deleting it breaks the system|folder ng mahahalagang file ng Windows; masisira ang system kapag inalis
the Control Panel|the older place for Windows settings|mas lumang lugar ng settings ng Windows
Device Manager|the Windows tool for viewing hardware and drivers|gamit ng Windows para makita ang hardware at driver
Disk Management|the Windows tool for viewing and changing partitions|gamit ng Windows para makita at baguhin ang partition
Event Viewer|the Windows tool that shows system and app logs|gamit ng Windows na nagpapakita ng log ng system at app
File Explorer|the Windows app for browsing files and folders|app ng Windows para sa file at folder
Finder on a Mac|the Mac app for browsing files and folders|app ng Mac para sa file at folder
Spotlight on a Mac|the Mac's quick search for apps, files and answers|mabilis na search ng Mac para sa app, file at sagot
Time Machine on a Mac|Apple's built-in backup tool for Macs|kasamang backup tool ng Apple para sa Mac
Windows Update|the Windows service that downloads fixes and new features|service ng Windows na nagda-download ng ayos at bagong feature
the Microsoft Store|Microsoft's shop for Windows apps|tindahan ng Microsoft para sa Windows app
Notepad|the simple text editor that comes with Windows|simpleng text editor na kasama ng Windows
a word processor|a program for writing and formatting documents, like Word or Google Docs|programa sa pagsulat at pag-format ng dokumento, gaya ng Word o Google Docs
a spreadsheet|a program with rows and columns for numbers and formulas|programang may row at column para sa numero at formula
presentation software|a program for making slides, like PowerPoint or Google Slides|programa sa paggawa ng slides, gaya ng PowerPoint o Google Slides
a cell in a spreadsheet|the box where a row and column meet, named like B3|kahong pinagtatagpuan ng row at column, pinapangalanang gaya ng B3
a pivot table|a tool that groups and totals a big table by dragging fields|gamit na naggugrupo at nagto-total ng malaking table sa pag-drag ng field
VLOOKUP|an Excel function that finds a value in the first column of a table and returns one from the same row|function ng Excel na hinahanap ang value sa unang column at ibinabalik ang nasa parehong row
XLOOKUP|a newer Excel lookup that can search in any direction and set a not-found reply|mas bagong lookup ng Excel na kahit saang direksiyon at may sagot kapag wala
the IF function in Excel|a formula that gives one result if a test is true and another if false, like =IF(A1>=75,"Pass","Fail")|formula na may isang resulta kung totoo at iba kung hindi, gaya ng =IF(A1>=75,"Pass","Fail")
SUMIF in Excel|a function that adds only the cells that meet a condition|function na dinadagdag lang ang cell na pasok sa kondisyon
COUNTIF in Excel|a function that counts the cells that meet a condition|function na binibilang ang cell na pasok sa kondisyon
an absolute cell reference|a reference like $A$1 that does not change when a formula is copied|reference gaya ng $A$1 na hindi nagbabago kapag kinopya ang formula
conditional formatting|coloring cells automatically based on their values|kusang pagkulay ng cell ayon sa laman
data validation in Excel|a rule that limits what can be typed in a cell, such as a dropdown list|tuntuning naglilimita sa puwedeng i-type sa cell, gaya ng dropdown
freeze panes|keeping top rows or left columns in view while you scroll|pananatili ng itaas na row o kaliwang column habang nag-scroll
the #REF! error in Excel|an error meaning a formula points to a cell that no longer exists|error na tumuturo ang formula sa cell na wala na
the #DIV/0! error in Excel|an error that appears when a formula divides by zero or a blank cell|error kapag nagda-divide ang formula sa zero o blangkong cell
the #N/A error in Excel|an error meaning a lookup did not find the value|error na hindi nakita ng lookup ang value
the ##### display in Excel|a sign that the column is too narrow; widen it to see the number|tandang masikip ang column; luwagan para makita ang numero
a macro in Excel|recorded or written steps that repeat a task; only enable ones you trust|nai-record o naisulat na hakbang na umuulit ng gawain; i-enable lang ang pinagkakatiwalaan
mail merge|making many personalized letters from one template and a list|paggawa ng maraming personal na sulat mula sa isang template at listahan
a template|a ready-made file you start from so you do not begin with a blank page|nakahandang file na panimula para hindi blangko
a font|a design of letters, such as Arial or Times New Roman|disenyo ng letra, gaya ng Arial o Times New Roman
~serif and sans-serif fonts|two font groups: serif letters have small strokes at the ends, sans-serif do not|dalawang grupo ng font: may maliit na guhit sa dulo ang serif, wala ang sans-serif
file metadata|details about a file, such as its date, size, author or a photo's location|detalye tungkol sa file, gaya ng petsa, laki, may-akda o lokasyon ng larawan
file compression|making files smaller for storage or sending|pagpapaliit ng file para sa storage o pagpapadala
a wildcard in file search|a symbol such as * that stands for any characters, as in *.pdf|simbolong gaya ng * na kahit anong karakter, gaya ng *.pdf
piping commands|sending one command's output into the next with the vertical bar symbol|pagpasa ng output ng isang utos sa kasunod gamit ang patayong guhit na simbolo
output redirection|sending a command's output to a file with > or adding to it with >>|paglagay ng output ng utos sa file gamit ang > o pagdagdag gamit ang >>
a shell script|a text file of commands that run in order|text file ng mga utos na sunod-sunod tumatakbo
standard output|the default place where a program prints its results, usually the screen|karaniwang labasan ng resulta ng programa, kadalasan ang screen
an exit code|a number a program returns when it ends; 0 usually means success|numerong ibinabalik ng programa sa dulo; karaniwang tagumpay ang 0
a background app|an app still running while you use another|app na tumatakbo pa habang iba ang gamit mo
app cache|temporary files an app keeps to open faster; clearing it does not remove your account|pansamantalang file ng app para bumilis; hindi nawawala ang account kapag nilinis
clear data on an Android app|an option that resets the app as if newly installed, including its logins|opsyong nagre-reset ng app na parang bagong install, pati login
Developer options on Android|hidden settings for testing, opened by tapping Build number seven times|nakatagong settings para sa testing, nabubuksan sa pitong tap sa Build number
USB debugging|an Android setting that lets a computer control and test the phone; keep it off when unused|setting ng Android na nakokontrol at nate-test ng computer ang phone; patayin kung hindi gamit
sideloading an app|installing it from outside the official store, which carries more risk|pag-install mula sa labas ng opisyal na store, na mas delikado
~app permissions|what an app may access, like camera, location or contacts|mga puwedeng i-access ng app, gaya ng camera, lokasyon o contact
airplane mode|a setting that turns off a phone's radios at once|setting na sabay pinapatay ang mga radyo ng phone
do not disturb mode|a setting that silences calls and alerts, except those you allow|setting na pinatatahimik ang tawag at alert, maliban sa pinayagan mo
dark mode|a dark background with light text; it saves battery mainly on OLED screens|madilim na background na may maliwanag na teksto; tipid sa baterya lalo sa OLED
a launcher on Android|the app that shows the home screen and app list|app na nagpapakita ng home screen at listahan ng app
a widget|a small panel on the home screen that shows an app's information|maliit na panel sa home screen na may impormasyon ng app
split screen|using two apps side by side on one display|paggamit ng dalawang app nang magkatabi sa iisang display
an accessibility feature|a tool that helps people with disabilities use a device, like a screen reader|gamit na tumutulong sa may kapansanan, gaya ng screen reader
a screen reader|software that reads the screen aloud, such as TalkBack, VoiceOver or NVDA|software na binabasa nang malakas ang screen, gaya ng TalkBack, VoiceOver o NVDA
a software license|the terms for how you may use a program|kondisyon kung paano mo puwedeng gamitin ang programa
the GPL license|an open-source license that requires shared changes to stay open|open-source na lisensiyang dapat manatiling bukas ang ibinahaging pagbabago
the MIT license|a short open-source license that lets you do almost anything if you keep the notice|maikling open-source na lisensiya na halos lahat puwede basta nananatili ang notice
a software version number|a label such as 2.4.1, often major, minor and patch|tatak gaya ng 2.4.1, madalas major, minor at patch
a beta version|a test version given to users before the final release|bersyong pansubok bago ang huling labas
a software patch|a small update that repairs a problem|maliit na update na nag-aayos ng problema
end of life for software|the date a maker stops giving updates, after which it becomes riskier to use|petsang wala nang update mula sa gumawa, kaya mas delikado nang gamitin
backward compatibility|when a new system still works with older files or programs|kapag gumagana pa ang bagong system sa lumang file o programa
cross-platform software|software that runs on several systems, like Windows, Android and iOS|software na tumatakbo sa ilang system, gaya ng Windows, Android at iOS
a portable app|a program that runs without being installed, even from a USB drive|programang tumatakbo nang hindi ini-install, kahit mula sa USB
a crash dump|a file of what was in memory when a program crashed, used to find the cause|file ng laman ng memory noong nag-crash, gamit para hanapin ang sanhi
the page file in Windows|storage space Windows uses as extra memory|espasyo sa storage na ginagamit ng Windows bilang dagdag na memory
Fast Startup in Windows|a feature that saves part of the system to storage so the PC starts sooner|feature na sine-save ang bahagi ng system para mas mabilis bumukas ang PC
ReadyBoost|an old Windows feature that used a flash drive to help slow PCs|lumang feature ng Windows na gumagamit ng flash drive para sa mabagal na PC
a user account on a computer|a login with its own files, settings and rights|login na may sariling file, settings at karapatan
~administrator and standard accounts|two Windows account types: administrators can change the whole system, standard users cannot|dalawang uri ng account sa Windows: nababago ng administrator ang buong system, hindi ng standard
a login screen|the screen that asks who you are before you can use a device|screen na nagtatanong kung sino ka bago magamit ang device
remote desktop|using a computer from another one over a network|paggamit ng computer mula sa ibang computer sa network
SELinux|a Linux security system that limits what each program may do|security system ng Linux na naglilimita sa puwedeng gawin ng bawat programa
Red Hat Enterprise Linux|a paid Linux for companies with long support|Linux na may bayad para sa kumpanya at mahabang suporta
Debian|a stable community Linux that Ubuntu is based on|matatag na Linux ng komunidad na pinagbatayan ng Ubuntu
Fedora|a Linux with newer features, sponsored by Red Hat|Linux na may mas bagong feature, suportado ng Red Hat
Linux Mint|an easy Linux whose desktop feels familiar to Windows users|madaling Linux na pamilyar sa sanay sa Windows
Arch Linux|a do-it-yourself Linux with constant updates, for experienced users|Linux na ikaw ang bubuo at tuloy ang update, para sa sanay
Kali Linux|a Linux with tools for authorized security testing|Linux na may gamit para sa awtorisadong security testing
Tux|the penguin mascot of Linux|penguin na mascot ng Linux
HarmonyOS|Huawei's operating system for phones and other devices|operating system ng Huawei para sa phone at ibang device
Symbian|the system on many Nokia phones before Android and the iPhone|system ng maraming Nokia bago ang Android at iPhone
BlackBerry OS|the system of BlackBerry phones, famous for keyboards and secure email|system ng BlackBerry, kilala sa keyboard at ligtas na email
Windows XP|a 2001 Windows version loved for years; support ended in 2014|bersyon ng Windows noong 2001 na matagal minahal; natapos ang suporta noong 2014
Windows 7|a 2009 Windows version whose support ended in January 2020|bersyon ng Windows noong 2009 na natapos ang suporta noong Enero 2020
Windows 10|a 2015 Windows version whose regular support ended on October 14, 2025|bersyon ng Windows noong 2015 na natapos ang karaniwang suporta noong Oktubre 14, 2025
Windows 95|the 1995 Windows that introduced the Start menu and taskbar|Windows noong 1995 na nagpakilala ng Start menu at taskbar
the Start menu|the Windows menu for apps, settings and power options|menu ng Windows para sa app, settings at power
the taskbar|the bar on the Windows desktop with open apps and the clock|bar sa desktop ng Windows na may bukas na app at orasan
a wallpaper on a device|the background picture of a home or lock screen|larawang background ng home o lock screen
a screensaver|a moving picture shown when a computer is idle, first made to prevent burn-in|gumagalaw na larawan kapag walang gumagamit, unang ginawa laban sa burn-in
"""

# Praktikal na tanong: slug|type|tanong EN ; …|tanong TL ; …|sagot EN|sagot TL|keywords
FACTS = """
type_enye|how|How do you type ñ on a computer? ; Alt code for ñ|Paano mag-type ng ñ sa computer? ; Ano ang alt code ng ñ?|On Windows hold Alt and type 0241 on the number pad for ñ, or 0209 for Ñ. In Word press Ctrl+Shift+~ then n. On a phone hold the n key.|Sa Windows, diinan ang Alt at i-type ang 0241 sa number pad para sa ñ, o 0209 para sa Ñ. Sa Word, Ctrl+Shift+~ saka n. Sa phone, diinan ang n.|enye;Alt+0241
type_peso_sign|how|How do you type the peso sign? ; Alt code for peso sign|Paano mag-type ng peso sign? ; Ano ang shortcut ng ₱?|In Word type 20B1 then press Alt+X to get ₱. On a phone, hold the dollar or currency key. You can also copy ₱ from a web page.|Sa Word, i-type ang 20B1 saka pindutin ang Alt+X para sa ₱. Sa phone, diinan ang dollar o currency key. Puwede ring kopyahin ang ₱ sa web.|₱;U+20B1
type_degree_symbol|how|How do you type the degree symbol? ; Alt code for degree|Paano mag-type ng degree symbol? ; Ano ang alt code ng degree?|On Windows hold Alt and type 0176 on the number pad for °. On a Mac press Option+Shift+8. On a phone hold the zero key.|Sa Windows, diinan ang Alt at i-type ang 0176 sa number pad para sa °. Sa Mac, Option+Shift+8. Sa phone, diinan ang zero.|°
file_wont_open|why|Why will a file not open? ; File cannot be opened|Bakit ayaw bumukas ng file? ; Ano ang gagawin kapag ayaw bumukas ang file?|You may lack the right app, the download may be incomplete, or the file may be damaged. Check the extension, download it again, then try another program.|Baka wala ang tamang app, kulang ang download o sira ang file. Tingnan ang extension, i-download ulit, saka sumubok ng ibang programa.|corrupted file
file_in_use|why|Why does Windows say a file is in use? ; Cannot move a file because it is open|Bakit sinasabing in use ang file? ; Bakit hindi mailipat ang file?|A program still has it open. Close the program or its preview pane, or end it in Task Manager. A restart also releases it.|May programang nakabukas pa nito. Isara ang programa o preview pane, o tapusin sa Task Manager. Nakakakawala rin ang restart.|locked file
send_large_file|how|How do you send a large file? ; File too big for email|Paano magpadala ng malaking file? ; Masyadong malaki ang file sa email|Email usually stops near 25 MB. Upload the file to Google Drive, OneDrive or Dropbox and send the link, and check who is allowed to open it.|Mga 25 MB lang karaniwan sa email. I-upload sa Google Drive, OneDrive o Dropbox at ipadala ang link, at tingnan kung sino ang puwedeng magbukas.|file sharing
reduce_pdf_size|how|How do you make a PDF smaller? ; Compress a PDF|Paano paliitin ang PDF? ; Paano i-compress ang PDF?|Export it again with a smaller size or lower image quality. Online compressors work too, but do not upload IDs or private papers to them.|I-export ulit sa mas maliit na size o mas mababang kalidad ng larawan. Gumagana ang online compressor, pero huwag i-upload ang ID o pribadong papel.|compress PDF
merge_pdf|how|How do you combine PDF files? ; Merge PDFs into one|Paano pagsamahin ang mga PDF? ; Paano mag-merge ng PDF?|On a Mac use Preview and drag pages in. On Windows use a trusted tool such as PDFsam Basic. Avoid online tools for private papers.|Sa Mac, gamitin ang Preview at i-drag ang mga pahina. Sa Windows, PDFsam Basic o katulad na mapagkakatiwalaan. Iwasan ang online tool sa pribadong papel.|join PDF
password_protect_file|how|How do you put a password on a Word file? ; Password protect a document|Paano lagyan ng password ang Word file? ; Paano i-lock ang dokumento?|In Word or Excel choose File, Info, Protect, then Encrypt with Password. Save the password well; Microsoft cannot recover it.|Sa Word o Excel, File, Info, Protect, saka Encrypt with Password. Itabi nang mabuti; hindi ito maibabalik ng Microsoft.|encrypt document
unsaved_word_file|how|How do you recover an unsaved Word document? ; Word closed without saving|Paano ibalik ang hindi na-save na Word file? ; Nagsara ang Word nang hindi na-save|Open Word and choose File, Info, Manage Document, Recover Unsaved Documents. Turn on AutoSave with OneDrive so this does not happen again.|Buksan ang Word, File, Info, Manage Document, Recover Unsaved Documents. Buksan ang AutoSave sa OneDrive para hindi maulit.|AutoRecover
print_to_pdf|how|How do you save a web page as PDF? ; Print to PDF|Paano i-save ang web page bilang PDF? ; Paano mag-print to PDF?|Press Ctrl+P and choose Save as PDF or Microsoft Print to PDF as the printer. On phones use Share, then Print.|Pindutin ang Ctrl+P at piliin ang Save as PDF o Microsoft Print to PDF. Sa phone, Share saka Print.|webpage to PDF
screen_record|how|How do you record the screen? ; Screen recording on Windows|Paano mag-screen record? ; Paano i-record ang screen ng laptop?|Windows 11's Snipping Tool can record video. Windows+Alt+R records a game or app. On phones, look for Screen Record in quick settings.|Kayang mag-record ng Snipping Tool ng Windows 11. Windows+Alt+R para sa laro o app. Sa phone, hanapin ang Screen Record sa quick settings.|screen recorder
change_wallpaper|how|How do you change the wallpaper on Windows? ; Change desktop background|Paano magpalit ng wallpaper sa Windows? ; Paano palitan ang background ng desktop?|Right-click the desktop and choose Personalize, then Background. Or right-click any picture file and choose Set as desktop background.|I-right-click ang desktop, Personalize, saka Background. O i-right-click ang larawan at piliin ang Set as desktop background.|desktop background
check_windows_version|how|How do you check the Windows version? ; Which Windows do I have|Paano malaman ang version ng Windows? ; Anong Windows ang gamit ko?|Press Windows+R, type winver and press Enter. Settings, System, About shows the same details.|Pindutin ang Windows+R, i-type ang winver at Enter. Nasa Settings, System, About din ang detalye.|winver
windows_10_end|what|Is Windows 10 still supported? ; When did Windows 10 support end?|Suportado pa ba ang Windows 10? ; Kailan natapos ang suporta sa Windows 10?|Regular support ended on October 14, 2025. It still runs. Home users who enroll in Extended Security Updates get security patches until October 12, 2027. Otherwise move to Windows 11 or Linux.|Natapos ang karaniwang suporta noong Oktubre 14, 2025. Tumatakbo pa ito. May security patch hanggang Oktubre 12, 2027 ang home user na nag-enroll sa Extended Security Updates. Kung hindi, lumipat sa Windows 11 o Linux.|end of support;ESU|as_of=2026-12
windows_11_requirements|what|What are the requirements for Windows 11? ; Can my PC run Windows 11?|Ano ang requirements ng Windows 11? ; Kaya ba ng PC ang Windows 11?|A supported 64-bit CPU, 4 GB RAM, 64 GB storage, UEFI with Secure Boot and TPM 2.0. Microsoft's PC Health Check app tests your computer.|Suportadong 64-bit CPU, 4 GB RAM, 64 GB storage, UEFI na may Secure Boot at TPM 2.0. PC Health Check ng Microsoft ang pang-test.|TPM 2.0
update_android|how|How do you update an Android phone? ; Check for Android updates|Paano i-update ang Android phone? ; Saan makikita ang update ng Android?|Open Settings, then System or About phone, and Software update. Use Wi-Fi, charge above 50% and back up first. The maker decides how long updates last.|Settings, saka System o About phone, at Software update. Gumamit ng Wi-Fi, lampas 50% ang baterya at mag-backup muna. Gumawa ng phone ang nagpapasya kung hanggang kailan.|software update
app_keeps_crashing|how|What do you do when an app keeps crashing? ; Why does an app keep closing?|Bakit nagsasara ang app? ; Ano ang gagawin kapag laging nagka-crash ang app?|Update the app, restart the phone, clear the app's cache and check free storage. If it still fails, reinstall it after making sure your data is backed up.|I-update ang app, i-restart ang phone, i-clear ang cache at tingnan ang bakanteng storage. Kung ayaw pa rin, i-reinstall kapag naka-backup na ang datos.|app crash
excel_not_calculating|why|Why is an Excel formula not calculating? ; Excel shows the formula instead of the answer|Bakit ayaw mag-compute ng Excel? ; Bakit formula ang lumalabas at hindi sagot?|The cell may be set as Text, or calculation may be manual. Change the format to General and press Enter again, or choose Formulas, Calculation Options, Automatic.|Baka Text ang format ng cell o manual ang calculation. Gawing General at mag-Enter ulit, o Formulas, Calculation Options, Automatic.|Excel formula problem
remove_duplicates_excel|how|How do you remove duplicates in Excel? ; Delete duplicate rows in Excel|Paano alisin ang duplicate sa Excel? ; Paano tanggalin ang magkaparehong row sa Excel?|Select the data, open the Data tab and choose Remove Duplicates, then pick the columns to compare. Work on a copy because rows are deleted.|Piliin ang datos, Data tab, Remove Duplicates, saka piliin ang ihahambing na column. Gumawa muna ng kopya dahil natatanggal ang row.|duplicate rows
leading_zero_excel|how|How do you keep leading zeros in Excel? ; Excel removes the zero at the start|Paano panatilihin ang zero sa unahan sa Excel? ; Bakit nawawala ang zero sa Excel?|Format the cells as Text before typing, or type an apostrophe first, like '0917. For fixed lengths use a custom format such as 00000.|Gawing Text ang format bago mag-type, o maglagay ng kudlit sa unahan, gaya ng '0917. Kung takda ang haba, custom format gaya ng 00000.|mobile numbers
sum_column_excel|how|How do you sum a column in Excel? ; Total a column in Excel|Paano i-total ang column sa Excel? ; Paano mag-sum sa Excel?|Click the cell below the numbers and press Alt+=, or type =SUM(A1:A10). Press Enter to see the total.|I-click ang cell sa ilalim ng numero at pindutin ang Alt+=, o i-type ang =SUM(A1:A10). Mag-Enter para makita ang total.|SUM formula
split_text_excel|how|How do you split text into columns in Excel? ; Separate first and last names in Excel|Paano hatiin ang teksto sa column sa Excel? ; Paano paghiwalayin ang pangalan at apelyido sa Excel?|Select the column, choose Data, Text to Columns, Delimited, and pick the space or comma. Newer Excel also has =TEXTSPLIT(A1," ").|Piliin ang column, Data, Text to Columns, Delimited, at piliin ang space o kuwit. May =TEXTSPLIT(A1," ") din ang bagong Excel.|Text to Columns
excel_date_wrong|why|Why does Excel show a number instead of a date? ; Excel date shows 45000|Bakit numero ang lumalabas sa halip na petsa sa Excel? ; Bakit 45000 ang date sa Excel?|Excel stores dates as days counted from January 1, 1900. Change the cell format to Date and the number turns back into a date.|Bilang ng araw mula Enero 1, 1900 ang tago ng Excel sa petsa. Gawing Date ang format ng cell at babalik ito sa petsa.|date format
exit_vim|how|How do you exit vim? ; Quit vim without saving|Paano lumabas sa vim? ; Paano mag-exit sa vim?|Press Esc, type :q! and Enter to leave without saving, or :wq and Enter to save and leave.|Pindutin ang Esc, i-type ang :q! at Enter para lumabas nang hindi nagse-save, o :wq at Enter para mag-save at lumabas.|vi editor
permission_denied_linux|why|Why does Linux say permission denied? ; Fix permission denied in Linux|Bakit permission denied sa Linux? ; Ano ang gagawin sa permission denied?|Your account lacks the right to that file. Check with ls -l. For a script add chmod +x; use sudo only when you know what the command does.|Walang karapatan ang account mo sa file. Tingnan sa ls -l. Sa script, chmod +x; mag-sudo lang kung alam ang gagawin ng utos.|chmod
linux_vs_windows|compare|Is Linux better than Windows? ; Linux vs Windows|Mas maganda ba ang Linux sa Windows? ; Ano ang pinagkaiba ng Linux at Windows?|Linux is free, light and strong for servers and coding. Windows runs more games and office programs without extra work. The better one depends on your apps.|Libre, magaan at malakas sa server at coding ang Linux. Mas maraming laro at office program ang diretso sa Windows. Depende sa app na kailangan mo.|choose operating system
free_office_apps|what|What are free alternatives to Microsoft Office? ; Free Word and Excel|Ano ang libreng kapalit ng Microsoft Office? ; May libre bang Word at Excel?|Google Docs and Sheets, LibreOffice, WPS Office and the web version of Microsoft 365 are free to use, some with limits or ads.|Libre ang Google Docs at Sheets, LibreOffice, WPS Office at web version ng Microsoft 365, may limit o ads ang ilan.|LibreOffice
"""
