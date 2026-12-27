"""H6+3 — Tech & IT: Git at software development (te10). Binabasa ng gen_tech.py."""

CODE = """
Git|git init|turns a folder into a Git repository|ginagawang Git repository ang folder|git init
Git|git clone|copies a repository from a server to your computer|kinokopya ang repository mula sa server papunta sa computer|git clone https://github.com/user/app.git
Git|git status|shows changed files and what is staged|ipinapakita ang nabagong file at ang naka-stage|git status
Git|git add|puts changes in the staging area for the next commit|inilalagay ang pagbabago sa staging area para sa susunod na commit|git add main.py
Git|git commit|saves staged changes with a message|sine-save ang naka-stage na pagbabago na may mensahe|git commit -m "Fix login"
Git|git push|sends your commits to the remote repository|ipinapadala ang commit sa remote repository|git push origin main
Git|git pull|downloads new commits and merges them into your branch|dina-download ang bagong commit at mine-merge sa branch mo|git pull
Git|git fetch|downloads new commits without changing your files|dina-download ang bagong commit nang hindi binabago ang file mo|git fetch origin
Git|git branch|lists, makes or deletes branches|naglilista, gumagawa o nagbubura ng branch|git branch new-login
Git|git checkout|switches branches or restores files|lumilipat ng branch o ibinabalik ang file|git checkout main
Git|git switch|moves you to another branch|inililipat ka sa ibang branch|git switch -c new-login
Git|git restore|throws away unstaged changes in a file|itinatapon ang pagbabagong hindi naka-stage sa file|git restore main.py
Git|git merge|joins another branch into the current one|isinasama ang ibang branch sa kasalukuyan|git merge new-login
Git|git rebase|replays your commits on top of another branch for a straight history|inuulit ang commit mo sa ibabaw ng ibang branch para tuwid ang history|git rebase main
Git|git log|lists past commits|inililista ang nakaraang commit|git log --oneline
Git|git diff|shows line-by-line changes|ipinapakita ang pagbabago nang linya por linya|git diff main.py
Git|git stash|puts unfinished changes aside so you can switch tasks|itinatabi muna ang hindi tapos na pagbabago|git stash, later git stash pop
Git|git reset|moves the branch back to an older commit|ibinabalik ang branch sa mas lumang commit|git reset --soft HEAD~1
Git|git revert|makes a new commit that undoes an older one|gumagawa ng bagong commit na bumabawi sa luma|git revert a1b2c3d
Git|git tag|marks a commit with a name such as a version|nilalagyan ng pangalan ang commit, gaya ng version|git tag v1.0
Git|git remote|lists or changes linked servers|naglilista o nagbabago ng nakaugnay na server|git remote -v
Git|git blame|shows who last changed each line|ipinapakita kung sino ang huling nagbago ng bawat linya|git blame main.py
Git|git cherry-pick|copies one chosen commit to the current branch|kinokopya ang isang piling commit sa branch|git cherry-pick a1b2c3d
Git|git bisect|finds the commit that caused a bug by halving the history|hinahanap ang commit na sanhi ng bug sa paghahati ng history|git bisect start
Git|git config|sets your name, email and options|itinatakda ang pangalan, email at option|git config --global user.name "Ana"
Git|git rm|deletes a file and stages the deletion|binubura ang file at sini-stage ang pagbura|git rm old.txt
Git|git reflog|lists where HEAD has been, useful for finding lost commits|inililista ang dinaanan ng HEAD, tulong sa nawalang commit|git reflog
Git|git clean|removes files Git does not track; try -n first to preview|inaalis ang file na hindi tina-track; subukan muna ang -n|git clean -n
"""

HOWTO = """
Git|undo the last commit but keep the changes|bawiin ang huling commit pero itira ang pagbabago|git reset --soft HEAD~1
Git|change the last commit message|palitan ang mensahe ng huling commit|git commit --amend -m "New message"; avoid it after pushing
Git|ignore a file|huwag isama ang file|write its name in .gitignore, for example .env
Git|stop tracking a file but keep it|itigil ang pag-track ng file pero itira|git rm --cached secret.txt
Git|delete a branch|magbura ng branch|git branch -d old-branch
Git|unstage a file|alisin sa staging ang file|git restore --staged main.py
Git|recover a deleted branch|ibalik ang nabura na branch|find its commit in git reflog, then git branch name <commit>
Git|see changes before committing|tingnan ang pagbabago bago mag-commit|git diff --staged
Git|connect a folder to GitHub|ikonekta ang folder sa GitHub|git remote add origin <url>; git push -u origin main
"""

GLOSS = """
Git|a free tool that records the history of files so changes can be tracked and undone|libreng gamit na nagtatala ng history ng file para masubaybayan at mabawi ang pagbabago
~Git and GitHub|a tool and a website: Git tracks versions on your computer, GitHub hosts repositories online|gamit at website: Git ang nagbabantay ng version sa computer, GitHub ang nagho-host ng repository online
version control|keeping every version of files so teams can work together and go back|pag-iingat ng bawat version ng file para makapagtulungan at makabalik
a repository|a project folder whose history is tracked|folder ng project na tina-track ang history
a commit in Git|a saved snapshot of changes with a message|naka-save na snapshot ng pagbabago na may mensahe
a branch in Git|a separate line of work that does not disturb the main code|hiwalay na linya ng gawain na hindi nakakagulo sa pangunahing code
the main branch|the branch that holds the official version of a project|branch na may opisyal na version ng project
the staging area|the place where you gather changes for the next commit|lugar kung saan iniipon ang pagbabago para sa susunod na commit
HEAD in Git|a pointer to the commit you are working on|pointer sa commit na pinagtatrabahuhan
the origin remote|the usual name for the server a repository was cloned from|karaniwang pangalan ng server na pinag-clone-an
a merge conflict|when two changes touch the same lines and a person must choose|kapag parehong linya ang binago ng dalawa at tao ang pipili
~merge and rebase|two ways to combine work: merge keeps both histories, rebase rewrites yours into a straight line|dalawang pagsasama ng gawa: iniingatan ng merge ang parehong history, isinusulat muli ng rebase nang tuwid
~git fetch and git pull|two downloads: fetch only gets the commits, pull also merges them|dalawang download: kinukuha lang ng fetch ang commit, mine-merge din ng pull
~git reset and git revert|two ways back: reset moves the branch and rewrites history, revert adds an undo commit and is safer when shared|dalawang pagbabalik: binabago ng reset ang history, nagdadagdag ng pambawing commit ang revert at mas ligtas kapag shared
a pull request|a request to review and merge a branch|paghiling na suriin at i-merge ang branch
a fork on GitHub|your own copy of someone else's repository|sarili mong kopya ng repository ng iba
a gitignore file|a list of files Git should not track|listahan ng file na hindi dapat i-track ng Git
a README file|the page that explains what a project is and how to run it|pahinang nagpapaliwanag kung ano ang project at paano patakbuhin
a force push|a push that overwrites the remote history; it can erase teammates' work|push na pumapalit sa remote history; puwedeng mabura ang gawa ng iba
a commit hash|the long code that identifies one commit|mahabang code na pagkakakilanlan ng isang commit
an issue on GitHub|a note about a bug, idea or task in a project|tala tungkol sa bug, ideya o gawain sa project
GitLab|a site like GitHub with built-in testing and deployment|site na gaya ng GitHub na may testing at deployment
Bitbucket|Atlassian's site for Git repositories|site ng Atlassian para sa Git repository
GitHub Actions|GitHub's service that runs tests and builds automatically|serbisyo ng GitHub na kusang nagpapatakbo ng test at build
semantic versioning|numbering versions as major.minor.patch, such as 2.4.1|pagnunumero ng version bilang major.minor.patch, gaya ng 2.4.1
a code review|another person reading changes before they are merged|pagbasa ng ibang tao sa pagbabago bago i-merge
continuous integration|merging small changes often and testing each one automatically|madalas na pag-merge ng maliit na pagbabago at awtomatikong pag-test
continuous deployment|sending every change that passes tests to users automatically|awtomatikong paglabas sa user ng bawat pagbabagong pasado sa test
the software development life cycle|planning, design, building, testing, release and upkeep|pagpaplano, disenyo, paggawa, testing, paglabas at pag-aalaga
the waterfall model|finishing each stage before the next one starts|pagtapos ng bawat yugto bago ang susunod
Agile development|building in short rounds and adjusting to feedback|paggawa sa maiikling yugto at pag-aangkop sa feedback
Scrum|an Agile method with short sprints, set roles and regular meetings|Agile na paraan na may maikling sprint, takdang papel at regular na pulong
~Scrum and Kanban|two Agile styles: Scrum works in fixed sprints, Kanban moves cards in a steady flow|dalawang istilong Agile: takdang sprint sa Scrum, tuloy-tuloy na daloy ng card sa Kanban
a sprint in Scrum|a fixed period, often two weeks, to finish chosen work|takdang panahon, madalas dalawang linggo, para tapusin ang piling gawain
a product backlog|the ordered list of work still to be done|nakaayos na listahan ng gawaing hindi pa tapos
a user story|a short request from the user's side: as a user, I want this so that|maikling hiling mula sa user: bilang user, gusto ko ito para
a daily standup|a short daily meeting about progress and blockers|maikling araw-araw na pulong tungkol sa progreso at hadlang
a Kanban board|columns such as To Do, Doing and Done that show work as cards|mga column gaya ng To Do, Doing at Done na card ang gawain
a minimum viable product|the smallest version that lets real users try the main idea|pinakamaliit na version na masusubukan ng totoong user ang ideya
technical debt|the extra work caused later by quick shortcuts now|dagdag na gawain sa hinaharap dahil sa shortcut
unit testing|testing one small piece of code by itself|pag-test ng isang maliit na bahagi ng code nang mag-isa
integration testing|testing whether parts work together|pag-test kung magkakasundo ang mga bahagi
end-to-end testing|testing an app the way a user would, from start to finish|pag-test ng app gaya ng user, mula simula hanggang dulo
regression testing|testing again to be sure old features still work|muling pag-test para matiyak na gumagana pa ang luma
test-driven development|writing a failing test first, then the code that passes it|pagsulat muna ng test na pumapalya, saka ang code na papasa
code coverage|the share of code that tests actually run|bahagi ng code na napapatakbo ng test
a mock object|a stand-in for a real part during tests|pamalit sa totoong bahagi habang nagte-test
a flaky test|a test that sometimes passes and sometimes fails with no code change|test na minsan pasado, minsan hindi, kahit walang nabago
a staging environment|a copy of the live system for final checks|kopya ng live na system para sa huling pagsusuri
a production environment|the live system real users use|live na system na gamit ng totoong user
a hotfix|a small urgent repair to live software|maliit at madaliang ayos sa live na software
a rollback in software|going back to the previous working version|pagbalik sa dating gumaganang version
a feature flag|a switch that turns a feature on or off without a new release|switch na nagbubukas o nagsasara ng feature nang walang bagong release
a canary release|giving a new version to a few users first|pagbibigay ng bagong version sa ilang user muna
~alpha and beta versions|two early versions: alpha is for inside testing, beta goes to outside testers|dalawang maagang version: alpha sa loob, beta sa testers sa labas
a changelog|a list of what changed in each version|listahan ng nabago sa bawat version
a legacy system|old software still in use and hard to replace|lumang software na gamit pa at mahirap palitan
DevOps|a way of working that joins building software and running it|paraan ng trabahong pinagsasama ang paggawa at pagpapatakbo ng software
pair programming|two people writing code together at one computer|dalawang taong sabay na nagko-code sa isang computer
open-source software|software whose source code anyone may read, use and improve|software na nababasa, nagagamit at napapahusay ng sinuman ang source code
"""

FACTS = """
made_git|who|Who created Git? ; When was Git made?|Sino ang gumawa ng Git? ; Kailan ginawa ang Git?|Linus Torvalds, the creator of Linux, wrote Git in 2005 to manage the Linux kernel's code.|Ginawa ni Linus Torvalds, ang lumikha ng Linux, ang Git noong 2005 para sa code ng Linux kernel.|Linus Torvalds
fix_merge_conflict|how|How do I fix a merge conflict? ; What do I do when Git says conflict?|Paano ayusin ang merge conflict? ; Ano ang gagawin kapag may conflict sa Git?|Open the marked file, find the lines between <<<<<<< and >>>>>>>, keep the right version and delete the marks. Then git add the file and commit.|Buksan ang file, hanapin ang nasa pagitan ng <<<<<<< at >>>>>>>, itira ang tama at burahin ang tanda. Saka i-git add ang file at mag-commit.|resolve conflict
commit_message|how|How do I write a good commit message?|Paano magsulat ng magandang commit message?|Use one short line that says what the change does, like Fix login crash on slow network. Add a blank line and the reason if it needs explaining.|Isang maikling linya na nagsasabi ng ginagawa ng pagbabago, gaya ng Fix login crash on slow network. Magdagdag ng dahilan sa ibaba kung kailangan.|commit message tips
pushed_secret|what|What should I do if I pushed a password or API key to GitHub?|Ano ang gagawin kapag na-push ang password o API key sa GitHub?|Cancel or change the key right away; deleting the line is not enough because history keeps it. Then remove it from the code, use an environment variable, and check for misuse.|Kanselahin o palitan agad ang key; hindi sapat na burahin ang linya dahil nasa history pa. Alisin sa code, gumamit ng environment variable, at tingnan kung may gumamit.|leaked key
how_often_commit|how|How often should I commit in Git?|Gaano kadalas dapat mag-commit sa Git?|Commit each time one small, complete step works. Small commits are easier to review and undo.|Mag-commit sa bawat maliit at buong hakbang na gumagana. Mas madaling suriin at bawiin ang maliliit.|commit often
git_push_rejected|why|Why was my git push rejected?|Bakit na-reject ang git push?|Usually the remote has commits you do not have. Run git pull, fix any conflict, and push again. It can also be missing permission or a protected branch.|Karaniwan, may commit sa remote na wala sa iyo. Mag-git pull, ayusin ang conflict, at mag-push muli. Puwede ring walang pahintulot o protected ang branch.|non-fast-forward
"""

ACRONYMS = """
CI/CD|Continuous Integration and Continuous Delivery|testing and releasing changes automatically|awtomatikong pag-test at paglabas ng pagbabago
SDLC|Software Development Life Cycle|the stages of making software|mga yugto ng paggawa ng software
MVP sa software|Minimum Viable Product|the smallest version worth testing with users|pinakamaliit na version na masusubukan ng user
TDD|Test-Driven Development|writing the test before the code|pagsulat ng test bago ang code
QA|Quality Assurance|checking that a product works well before release|pagsuri kung maayos ang produkto bago ilabas
PR sa GitHub|Pull Request|a request to merge changes|paghiling na i-merge ang pagbabago
UAT|User Acceptance Testing|final testing by the people who will use the system|huling testing ng gagamit ng system
"""
