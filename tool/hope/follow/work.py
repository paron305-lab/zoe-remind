"""ZoeHope H5c — Follow-ups: gawain at trabaho.

overwhelmed · procrastination · work_tired · boss_coworker

Bawat uri ay 5 hilera ng (English, Tagalog, Taglish), ayon sa ayos na:
    default, default, malambing, diretso, diretso
"user" = halimbawa ng sinabi ng user (kung wala, shared.USER ang gamit).

Patakaran: boss_coworker → walang resign / legal / insulto / ganti.
"""

TOPICS = {
    "overwhelmed": {
        "user": {
            "more_1": ("and they added two more tasks today", "tapos nadagdagan pa ng dalawa ngayon", "tapos may dalawa pang na-add today"),
            "what_if": ("but what if I can't finish everything?", "eh paano kung hindi ko matapos lahat?", "eh what if di ko matapos lahat?"),
        },
        "more_1": [
            ("If one of those disappeared today, which one would free you up the most?", "Kung may isang mawawala diyan ngayon, alin ang pinakamagpapagaan sa'yo?", "Kung may isang mawawala diyan today, alin ang pinaka-relief para sa'yo?"),
            ("Is anyone sharing the load with you, or is it all on your shoulders?", "May katuwang ka ba diyan, o ikaw lahat?", "May ka-share ka ba sa load, o ikaw lahat?"),
            ("The pile keeps growing, doesn't it. Tell me about the newest one.", "Lumalaki pa ang tambak, 'no. Ikwento mo 'yung pinakabago.", "Lumalaki pa ang pile, 'no. Kwento mo 'yung pinaka-latest."),
            ("What got added today?", "Ano'ng nadagdag ngayon?", "Ano'ng na-add today?"),
            ("Which ones came from other people?", "Alin diyan ang galing sa iba?", "Alin diyan ang pinasa lang sa'yo?"),
        ],
        "more_2": [
            ("You've been keeping all of that in your head. No wonder there's no quiet in there.", "Lahat 'yan, hawak mo sa isip mo. Kaya pala walang katahimikan diyan.", "Lahat 'yan, nasa utak mo lang. No wonder walang peace diyan."),
            ("That's enough work for three people, and you're one person doing your best.", "Pantatlong tao na 'yan, at iisa ka lang na gumagawa ng makakaya mo.", "Good for three people na 'yan, at isa ka lang na doing your best."),
            ("You keep showing up for all of it. Let someone see how much that is.", "Hinaharap mo pa rin lahat. Sana may makakita kung gaano karami 'yan.", "Humaharap ka pa rin sa lahat. Sana may makakita kung gaano ka-dami 'yan."),
            ("Too much for one head.", "Sobra na 'yan para sa isang isip.", "Too much na 'yan for one brain."),
            ("The list is the problem, not you.", "Ang listahan ang problema, hindi ikaw.", "'Yung list ang problem, hindi ikaw."),
        ],
        "what_if": [
            ("If not everything gets done, we choose what can wait and who needs a heads-up.", "Kung hindi matapos lahat, pipili tayo ng pwedeng maghintay at kung sino ang sasabihan.", "Kung di matapos lahat, pili tayo ng pwedeng mag-wait at kung sino ang iche-chat."),
            ("Most lists never reach zero. Finishing the one that matters today already moves things.", "Bihirang maubos ang listahan. Kapag natapos ang mahalaga ngayon, umuusad ka na.", "Bihirang maging zero ang list. Pag natapos 'yung important today, moving ka na."),
            ("Unfinished doesn't mean you failed. It means there was a lot.", "Hindi pagkabigo ang hindi matapos. Ibig sabihin lang, marami talaga.", "Di ibig sabihing nag-fail ka pag di natapos. Marami lang talaga."),
            ("Then we move the rest.", "E 'di ililipat natin ang iba.", "Then i-move natin ang iba."),
            ("Ask for more time early.", "Humingi ng palugit nang maaga.", "Mag-ask ng extension nang maaga."),
        ],
        "didnt_help": [
            ("When the pile is this big, one tip won't shrink it. Let's come at it from another side.", "Kapag ganito kalaki ang tambak, hindi sapat ang isang payo. Iba naman ang pasukan natin.", "Pag ganito ka-laki ang pile, di enough ang isang tip. Ibang angle naman tayo."),
            ("Maybe sorting isn't what you need yet. Maybe it's a breather first.", "Baka hindi pa pag-aayos ang kailangan mo. Baka hinga muna.", "Baka di pa sorting ang need mo. Baka breather muna."),
            ("Still buried, huh. We'll try something smaller this time.", "Nakatabon pa rin, 'no. Mas maliit naman ang susubukan natin.", "Nakatambak pa rin, 'no. Something smaller naman tayo."),
            ("Pile's still there. New angle.", "Nandiyan pa ang tambak. Ibang anggulo.", "Nandiyan pa ang pile. New angle."),
            ("Too many steps? We'll cut them.", "Masyadong maraming hakbang? Babawasan natin.", "Too many steps? Bawasan natin."),
        ],
        "better": [
            ("The list didn't change much, but you're not under it anymore. That's a real shift.", "Halos pareho pa ang listahan, pero hindi ka na nakadagan sa ilalim nito. Malaking bagay 'yon.", "Halos same pa ang list, pero di ka na nasa ilalim nito. Big shift 'yon."),
            ("Now that there's space in your head, keep it. One task, then rest.", "Ngayong may puwang na sa isip mo, ingatan mo. Isang gawain, tapos pahinga.", "Ngayong may space na sa utak mo, protect mo. Isang task, then rest."),
            ("You put some of it down. That's all I hoped for.", "Naibaba mo ang iba. 'Yan lang ang inasam ko.", "Naibaba mo 'yung iba. 'Yan lang ang hope ko."),
            ("Head's clearer. Use it on one thing.", "Malinaw na ang isip. Isang bagay lang muna.", "Clear na ang utak. One thing lang muna."),
            ("Less noise now.", "Mas tahimik na ngayon.", "Less ingay na now."),
        ],
        "worse": [
            ("Looking at all of it made it bigger. Let's close the list for now.", "Lalong lumaki nang tingnan lahat. Isara muna natin ang listahan.", "Lalong lumaki nung tiningnan lahat. Close muna natin ang list."),
            ("Nothing on that list is worth more than you. What feels heaviest this minute?", "Walang nasa listahan na mas mahalaga sa'yo. Ano ang pinakamabigat sa minutong 'to?", "Walang nasa list na mas important sa'yo. Ano ang pinaka-heavy this minute?"),
            ("Put the whole pile on the floor. Sit next to me instead.", "Ilapag mo muna ang buong tambak. Dito ka muna sa tabi ko.", "Ilapag mo muna ang buong pile. Dito ka muna."),
            ("Close the list. Breathe.", "Isara ang listahan. Hinga.", "Close the list. Hinga muna."),
            ("No tasks right now. Just you.", "Walang gawain muna. Ikaw muna.", "No tasks muna. Ikaw muna."),
        ],
        "ask_opinion": [
            ("I'd look at what breaks if it's late. That one usually deserves the first hour.", "Titingnan ko kung alin ang may masisira kapag nahuli. 'Yon ang madalas na dapat sa unang oras.", "Titingnan ko kung alin ang may masisira pag na-late. 'Yon usually ang para sa first hour."),
            ("Pick the one you're avoiding or the one that's due. Which is louder?", "Pumili sa iniiwasan mo at sa malapit na ang deadline. Alin ang mas maingay?", "Pili between sa iniiwasan mo at sa due na. Alin ang mas maingay?"),
            ("I think some of those can be handed to someone else. Only you can tell which.", "Tingin ko may maipapasa ka diyan sa iba. Ikaw lang ang makakapagsabi kung alin.", "I think may mapapasa ka diyan sa iba. Ikaw ang makakapagsabi kung alin."),
            ("Due first goes first. Agree?", "Unang deadline, unang gagawin. Sang-ayon ka?", "First due, first gawin. Agree ka?"),
            ("Cut the list before you work it.", "Bawasan ang listahan bago trabahuhin.", "Bawasan ang list before mo trabahuhin."),
        ],
        "thanks": [
            ("The pile will still be there later. Go drink some water first.", "Nandiyan pa rin ang tambak mamaya. Uminom ka muna ng tubig.", "Nandiyan pa rin ang pile mamaya. Water ka muna."),
            ("Next time it all lands at once, tell me early and we'll split it up.", "Kapag nagsabay-sabay ulit, sabihan mo ako nang maaga at hahatiin natin.", "Pag nagsabay-sabay ulit, sabihan mo ako early para ma-split natin."),
            ("You carried a lot today. Leave some for tomorrow.", "Ang dami mong binuhat ngayon. Mag-iwan ka para bukas.", "Ang dami mong kinarry today. Iwan mo 'yung iba for tomorrow."),
            ("Eat something first.", "Kumain ka muna.", "Kain ka muna."),
            ("Send me the next pile.", "Ipasa mo sa akin ang susunod na tambak.", "Send mo sa akin ang next pile."),
        ],
        "reopen": [
            ("That long list from earlier. Did any of it move?", "'Yung mahabang listahan kanina. May nabawas ba kahit konti?", "'Yung mahabang list kanina. May nabawas ba kahit konti?"),
            ("Still a lot on your plate? Show me what's left.", "Marami pa rin bang gagawin? Ipakita mo ang natitira.", "Madami pa rin ba ang to-do? Show mo sa akin ang natitira."),
            ("The pile followed you back here. We'll look at it side by side.", "Sinundan ka ng tambak hanggang dito. Magkatabi nating titingnan.", "Sinundan ka ng pile hanggang dito. Sabay nating titingnan."),
            ("Is the pile smaller?", "Lumiit ba ang tambak?", "Lumiit ba ang pile?"),
            ("Did the first one get done?", "Natapos ba 'yung una?", "Na-done ba 'yung first?"),
        ],
    },
    "procrastination": {
        "user": {
            "more_1": ("I open it and then I close it again", "binubuksan ko tapos sinasara ko rin", "ino-open ko tapos close din agad"),
            "what_if": ("what if I start and it turns out bad?", "paano kung magsimula ako tapos pangit?", "what if mag-start ako tapos ang pangit?"),
        },
        "more_1": [
            ("What do you usually end up doing instead?", "Ano ang kadalasang nagagawa mo sa halip?", "Ano usually ang nagagawa mo instead?"),
            ("What happens in you the second you think of opening it?", "Ano'ng nangyayari sa loob mo kapag naisip mong buksan 'yan?", "Ano'ng nangyayari sa'yo pag naisip mong i-open 'yan?"),
            ("Is there something about it that feels a bit scary? You can tell me.", "May bahagi ba nito na medyo nakakatakot? Pwede mong sabihin.", "May part ba nito na medyo scary? Pwede mong i-share."),
            ("Where do you get stuck exactly?", "Saan ka mismo natitigil?", "Saan ka exactly nai-stuck?"),
            ("What were you doing just before this?", "Ano'ng ginagawa mo bago 'to?", "Ano'ng ginagawa mo right before this?"),
        ],
        "more_2": [
            ("Often it's the feeling around the task we avoid, more than the task.", "Madalas, 'yung pakiramdam sa gawain ang iniiwasan, hindi 'yung gawain mismo.", "Madalas, 'yung feeling around the task ang iniiwasan, di 'yung task mismo."),
            ("Delaying it doesn't rest you. It sits in the back of your mind the whole time.", "Hindi ka napapahinga ng pagpapaliban. Nasa likod lang 'yan ng isip mo buong oras.", "Di ka nakakapag-rest sa pag-delay. Nasa likod lang 'yan ng utak mo the whole time."),
            ("You noticed the pattern and said it without hiding. I like that about you.", "Napansin mo ang ugali mo at sinabi mo nang hindi nagtatago. Gusto ko 'yan sa'yo.", "Napansin mo ang pattern at sinabi mo nang di nagtatago. Gusto ko 'yan sa'yo."),
            ("Avoiding it costs energy too.", "Nakakapagod din ang umiwas.", "Nakaka-drain din ang umiwas."),
            ("You care about it. That's why it's hard.", "May pakialam ka. Kaya mahirap.", "May care ka. Kaya mahirap."),
        ],
        "what_if": [
            ("Then you'd have a bad first draft, which is easier to fix than a blank page.", "E 'di may pangit kang unang burador, at mas madaling ayusin 'yon kaysa sa blangko.", "Then may pangit kang first draft, mas madaling ayusin 'yon kaysa blank page."),
            ("If you stop after five minutes, you still know more about it than before.", "Kung huminto ka pagkatapos ng limang minuto, mas kilala mo na ang gawain kaysa kanina.", "Kung mag-stop ka after five minutes, mas gets mo na ang task kaysa kanina."),
            ("You're allowed to do it imperfectly. Nobody is watching the first try.", "Pwede kang gumawa nang hindi perpekto. Walang nanonood sa unang subok.", "Pwede kang gumawa nang di perfect. Walang nanonood sa first try."),
            ("Then you fix it later.", "Aayusin mo na lang mamaya.", "Then ayusin mo later."),
            ("Bad draft beats no draft.", "Mas mabuti ang pangit na burador kaysa wala.", "Mas okay ang bad draft kaysa wala."),
        ],
        "didnt_help": [
            ("So the small start didn't catch. Maybe the step was still too big.", "Hindi kumagat ang maliit na simula. Baka malaki pa rin ang hakbang.", "Di kumagat ang small start. Baka big pa rin 'yung step."),
            ("Some tasks don't need a trick. They need a better time of day.", "May mga gawaing hindi diskarte ang kailangan, kundi mas tamang oras.", "May tasks na di hack ang need, kundi mas tamang time."),
            ("Still stuck at the door. We can just stand here together for a minute.", "Nasa pinto ka pa rin. Pwedeng tumayo muna tayo rito saglit.", "Nasa door ka pa rin. Pwedeng tambay muna tayo rito saglit."),
            ("Make the step smaller.", "Paliitin pa ang hakbang.", "Paliitin pa ang step."),
            ("Change the time, or the place.", "Palitan ang oras, o ang lugar.", "Change ng time, o ng place."),
        ],
        "better": [
            ("The wall looks shorter now, doesn't it. Catch that feeling and start while it's here.", "Mas mababa na ang pader, 'no. Sabayan mo ang pakiramdam habang nandiyan.", "Mas mababa na ang wall, 'no. Sabayan mo ang feeling habang nandiyan."),
            ("Starting was the hard part, and you're past it or close to it.", "Ang pagsisimula ang mahirap, at lampas ka na o malapit na.", "'Yung pag-start ang mahirap, at lampas ka na o malapit na."),
            ("I can almost hear the task getting nervous. You're coming for it.", "Parang kinakabahan na ang gawain. Papunta ka na sa kaniya.", "Parang nervous na ang task. Papunta ka na sa kaniya."),
            ("Ride it. Start now.", "Sabayan mo. Simulan na.", "Ride mo lang. Start na."),
            ("Momentum's here.", "May bwelo na.", "May momentum na."),
        ],
        "worse": [
            ("Pushing made it tighter. Let the task wait and tell me what came up.", "Lalong humigpit nang pinilit. Hayaan muna ang gawain, at sabihin mo kung ano'ng lumabas.", "Lalong humigpit nung pinilit. Wait muna ang task, kwento mo kung ano'ng lumabas."),
            ("Are you being hard on yourself right now? We can put that down first.", "Nagiging mahigpit ka ba sa sarili mo ngayon? Ibaba muna natin 'yon.", "Hard ka ba sa sarili mo right now? Ibaba muna natin 'yon."),
            ("No starting, no timer. You come before the task.", "Walang simula, walang orasan. Mas una ka kaysa sa gawain.", "No start, no timer. Mas una ka kaysa sa task."),
            ("Leave the task. Talk.", "Iwan ang gawain. Usap tayo.", "Iwan ang task. Usap tayo."),
            ("No pushing today.", "Walang pilitan ngayon.", "No pilitan today."),
        ],
        "ask_opinion": [
            ("I'd ask one thing: does this still need to be done, or has it expired?", "Isa lang ang itatanong ko: kailangan pa ba 'to, o lipas na?", "Isa lang itatanong ko: need pa ba 'to, o expired na?"),
            ("It may be perfection holding the door shut. A rough version could open it.", "Baka ang pagiging perpekto ang pumipigil. Pwedeng magbukas ang magaspang na bersyon.", "Baka perfectionism ang humaharang. Pwedeng mag-open ang rough version."),
            ("Do it on the day's softest hour, whichever that is for you.", "Gawin mo sa pinakamagaang oras ng araw mo, kung alin man 'yon.", "Gawin mo sa pinaka-chill na oras ng day mo, kung alin man 'yon."),
            ("Two minutes. Then decide.", "Dalawang minuto. Saka magpasya.", "Two minutes. Then decide."),
            ("Do it, delay it, or drop it?", "Gawin, ilipat, o bitawan?", "Gawin, i-delay, o i-drop?"),
        ],
        "thanks": [
            ("Tell me when you've opened the file. That alone deserves a checkmark.", "Sabihan mo ako kapag nabuksan mo na ang file. Pang-checkmark na 'yon.", "Sabihan mo ako pag na-open mo na ang file. Pang-checkmark na 'yon."),
            ("\"Later\" and I are not friends, but you and I are.", "Hindi kami magkasundo ni \"mamaya na,\" pero tayo, oo.", "Di kami bati ni \"mamaya na,\" pero tayo, oo."),
            ("Whenever you start, I'll be quietly clapping.", "Kailan ka man magsimula, tahimik akong papalakpak.", "Kahit kailan ka mag-start, papalakpak ako nang quiet."),
            ("Go open it.", "Buksan mo na.", "Open mo na."),
            ("First step, then tell me.", "Unang hakbang, tapos sabihan mo ako.", "First step, then kwento mo."),
        ],
        "reopen": [
            ("That task from earlier. Is it still unopened, or did you peek?", "'Yung gawain kanina. Hindi pa ba nabubuksan, o sinilip mo na?", "'Yung task kanina. Unopened pa ba, o sinilip mo na?"),
            ("It's okay if you haven't started. We can try a different door.", "Okay lang kung hindi pa nasisimulan. Ibang pinto naman tayo.", "Okay lang kung di pa nai-start. Ibang door naman tayo."),
            ("It keeps tapping your shoulder, doesn't it. What would make it easier to face?", "Kinakalabit ka pa rin niya, 'no. Ano'ng magpapadali para harapin?", "Kinakalabit ka pa rin niya, 'no. Ano'ng magpapadali na harapin?"),
            ("Started, or still at zero?", "Nasimulan na, o wala pa?", "Na-start na, o zero pa?"),
            ("What stopped you this time?", "Ano'ng pumigil ngayon?", "Ano'ng nag-stop sa'yo now?"),
        ],
    },
    "work_tired": {
        "user": {
            "more_1": ("I didn't even get a proper lunch", "hindi man lang ako nakakain nang maayos", "di man lang ako nakapag-lunch nang maayos"),
            "what_if": ("what if tomorrow is just as bad?", "paano kung ganito ulit bukas?", "what if ganito ulit tomorrow?"),
        },
        "more_1": [
            ("Was there even one quiet minute in there for you?", "May isang tahimik na minuto ka man lang ba doon?", "May isang quiet minute ka man lang ba doon?"),
            ("Is it your body that's tired, your mind, or both?", "Katawan ba ang pagod, isip, o pareho?", "Katawan ba ang tired, utak, o both?"),
            ("Tell me what you were carrying when you walked out of there.", "Ikwento mo kung ano'ng dala-dala mo paglabas mo roon.", "Kwento mo kung ano'ng dala-dala mo pag-out mo."),
            ("Did you get a real break?", "Nakapagpahinga ka ba talaga?", "Naka-break ka ba talaga?"),
            ("What ate most of the day?", "Ano'ng umubos ng araw mo?", "Ano'ng kumain ng day mo?"),
        ],
        "more_2": [
            ("You gave that place your best hours. It's fair that little is left.", "Ibinigay mo roon ang pinakamagandang oras mo. Patas lang na kaunti ang natira.", "Binigay mo roon ang best hours mo. Fair lang na konti ang natira."),
            ("Being needed all day is its own kind of tired.", "May sariling klase ng pagod ang kailanganin ka buong araw.", "Ibang level ng pagod 'yung kailangan ka the whole day."),
            ("All that effort, and hardly anyone saw it. I'm glad you told me.", "Ang dami mong ginawa, at halos walang nakakita. Buti ikinwento mo.", "Ang dami mong effort, at halos walang naka-notice. Buti kinwento mo."),
            ("That's a full day and then some.", "Higit pa sa isang araw 'yan.", "More than one day na 'yan."),
            ("That's a lot of hours for one body.", "Ang daming oras niyan para sa isang katawan.", "Ang daming hours niyan for one body."),
        ],
        "what_if": [
            ("If it is, you'll meet it with whatever rest you get tonight. So let's protect tonight.", "Kung gano'n nga, haharapin mo 'yon dala ang pahinga ngayon. Kaya ingatan natin ang gabing 'to.", "Kung ganun nga, haharapin mo 'yon dala ang rest tonight. So protect natin ang gabing 'to."),
            ("One hard day doesn't decide the next. And if they keep lining up, that's worth saying to someone at work.", "Hindi sinasabi ng isang mahirap na araw ang susunod. Kung tuloy-tuloy, magandang sabihin sa trabaho.", "Di dine-decide ng isang hard day ang next. Kung tuloy-tuloy na, worth it i-raise sa work."),
            ("Tomorrow can knock when it's tomorrow. You're off the clock now.", "Kumatok na lang ang bukas kapag bukas na. Tapos na ang oras ng trabaho mo.", "Bukas na kumatok ang bukas. Off the clock ka na."),
            ("Then plan one break into it.", "E 'di maglagay ng isang pahinga roon.", "Then mag-plan ng isang break doon."),
            ("Rest now. That part is yours.", "Magpahinga ngayon. Sa'yo ang parteng 'yan.", "Rest now. Sa'yo ang part na 'yan."),
        ],
        "didnt_help": [
            ("Tired this deep doesn't lift with one tip. Let's keep it very simple.", "Hindi naaalis ng isang payo ang ganito kalalim na pagod. Simplehan na lang natin.", "Di nawawala sa isang tip ang ganito ka-deep na pagod. Simplehan natin."),
            ("Maybe you don't need an idea at all, only permission to stop.", "Baka hindi ideya ang kailangan mo, kundi pahintulot na huminto.", "Baka di idea ang need mo, kundi permission na mag-stop."),
            ("You're too tired for my suggestions, and that's allowed.", "Pagod ka na para sa mga mungkahi ko, at ayos lang 'yon.", "Too tired ka na for my suggestions, at okay lang 'yon."),
            ("No more tips. Just rest.", "Wala nang payo. Pahinga na.", "No more tips. Rest na."),
            ("Less talk, more sitting.", "Konting usap, mas maraming upo.", "Less talk, more upo."),
        ],
        "better": [
            ("Your shoulders can come down now. The workday is finished.", "Pwede nang ibaba ang balikat mo. Tapos na ang trabaho.", "Pwede mo nang i-relax ang shoulders mo. Tapos na ang workday."),
            ("That bit of energy is yours. You don't have to give it back to work.", "Sa'yo ang konting lakas na 'yan. Hindi mo kailangang ibalik sa trabaho.", "Sa'yo ang konting energy na 'yan. Di mo kailangang ibalik sa work."),
            ("There you are. Not the worker, just you.", "Ayan ka na. Hindi 'yung nagtatrabaho, ikaw lang.", "Ayan ka na. Di 'yung nagwo-work, ikaw lang."),
            ("Recharging. Keep going.", "Nagkakarga na. Ituloy.", "Charging na. Tuloy lang."),
            ("Work's done. Evening's yours.", "Tapos na ang trabaho. Sa'yo na ang oras.", "Done na ang work. Sa'yo na ang time."),
        ],
        "worse": [
            ("Talking about work brought it all back. Let's leave the office outside.", "Bumalik lahat nang pag-usapan ang trabaho. Iwan muna natin 'yon sa labas.", "Bumalik lahat nung napag-usapan ang work. Iwan muna natin 'yon sa labas."),
            ("When you're this drained, everything weighs double. Have you eaten anything?", "Kapag ganito kaubos, doble ang bigat ng lahat. Nakakain ka na ba?", "Pag ganito ka-drained, doble ang bigat ng lahat. Nakakain ka na ba?"),
            ("Lie down if you can. I'll keep it quiet here.", "Humiga ka kung kaya. Tatahimik lang ako rito.", "Higa ka muna kung kaya. Quiet lang ako rito."),
            ("Stop for tonight. Sit down.", "Tama na muna. Upo ka.", "Stop na muna. Upo ka."),
            ("Empty isn't failing.", "Hindi pagkabigo ang maubos.", "Di failure ang maubos."),
        ],
        "ask_opinion": [
            ("It sounds like rest comes before any decision about work. Tired minds choose differently.", "Mukhang pahinga muna bago anumang desisyon sa trabaho. Iba pumili ang pagod na isip.", "Mukhang rest muna bago any decision sa work. Iba mag-decide ang pagod na utak."),
            ("Is it this week that's heavy, or has it been months? The answer changes the next step.", "Ngayong linggo lang ba mabigat, o ilang buwan na? Doon nakasalalay ang susunod.", "This week lang ba heavy, o months na? Doon depende ang next step."),
            ("I think you've been generous with everyone but yourself.", "Tingin ko, mapagbigay ka sa lahat maliban sa sarili mo.", "I think generous ka sa lahat except sa sarili mo."),
            ("Rest first. Think after.", "Pahinga muna. Saka mag-isip.", "Rest muna. Think later."),
            ("What can you say no to tomorrow?", "Ano ang matatanggihan mo bukas?", "Ano ang pwede mong i-no tomorrow?"),
        ],
        "thanks": [
            ("Go get comfortable. The emails can talk to each other tonight.", "Magpakomportable ka na. Magkwentuhan muna ang mga email mo.", "Mag-comfy ka na. Mag-usap muna ang emails mo."),
            ("After a day like that, you still said thank you. That says a lot about you.", "Sa gano'ng araw, nagpasalamat ka pa. Ang ganda ng ugali mo.", "After a day like that, nag-thank you ka pa. Ang ganda ng ugali mo."),
            ("Rest those tired feet, okay?", "Ipahinga mo na ang pagod mong paa, ha?", "Rest mo na ang pagod mong feet, ha?"),
            ("Log off. Rest.", "Patayin na ang trabaho. Pahinga.", "Log off na. Rest."),
            ("Good work today.", "Mahusay ka ngayong araw.", "Good work today."),
        ],
        "reopen": [
            ("Still feeling that workday from earlier? I hope you got a little rest.", "Ramdam mo pa ba 'yung trabaho kanina? Nakapahinga ka ba kahit konti.", "Ramdam mo pa ba 'yung work kanina? Sana naka-rest ka kahit konti."),
            ("The tired didn't clock out with you. Let's see what's left of it.", "Hindi sumabay umuwi ang pagod. Tingnan natin kung ano ang natitira.", "Di nag-clock out ang pagod kasabay mo. Check natin kung ano'ng natira."),
            ("Sore from today, still? I saved you a quiet spot.", "Masakit pa ba ang pagod kanina? May tahimik na pwesto ka rito.", "Ramdam pa ba ang pagod kanina? May quiet spot ka rito."),
            ("Sitting down yet?", "Nakaupo ka na ba man lang?", "Naka-upo ka na ba at least?"),
            ("Still drained?", "Ubos pa rin?", "Drained pa rin?"),
        ],
    },
    "boss_coworker": {
        "user": {
            "more_1": ("and they said it in front of everyone", "tapos sinabi pa sa harap ng lahat", "tapos sinabi pa in front of everyone"),
            "what_if": ("what if it happens again tomorrow?", "paano kung maulit bukas?", "what if maulit tomorrow?"),
        },
        "more_1": [
            ("What did you want to say back but couldn't?", "Ano ang gusto mo sanang isagot pero hindi mo nasabi?", "Ano ang gusto mo sanang i-reply pero di mo nasabi?"),
            ("How did the rest of the day go after that?", "Kumusta ang natitirang araw mo pagkatapos noon?", "Kumusta ang rest ng day mo after nun?"),
            ("That must have burned. Tell me the part that still stings.", "Ang hapdi siguro noon. Ikwento mo 'yung masakit pa hanggang ngayon.", "Ang sakit siguro nun. Kwento mo 'yung part na ramdam pa rin."),
            ("What were their exact words?", "Ano'ng eksaktong sinabi?", "Ano'ng exact words?"),
            ("Did anyone back you up?", "May kumampi ba sa'yo?", "May nag-back up ba sa'yo?"),
        ],
        "more_2": [
            ("You wanted to be treated with respect. That's a basic thing to ask.", "Respeto lang ang gusto mo. Hindi 'yon kalabisan.", "Respect lang ang gusto mo. Basic lang 'yon."),
            ("It's hard when you have to stay polite while you're boiling inside.", "Ang hirap maging magalang kapag kumukulo ka na sa loob.", "Ang hirap maging polite pag kumukulo ka na sa loob."),
            ("You held yourself together in that room. You can let go of it here.", "Nagtimpi ka roon. Dito, pwede mo nang bitawan.", "Nagpigil ka doon. Dito, pwede mo nang i-let go."),
            ("That wasn't okay to go through.", "Hindi madaling danasin 'yon.", "Di okay na danasin 'yon."),
            ("Your anger makes sense.", "May dahilan ang inis mo.", "Valid ang inis mo."),
        ],
        "what_if": [
            ("If it repeats, you can prepare one calm sentence now and keep it in your pocket.", "Kung maulit, pwede kang maghanda ngayon ng isang kalmadong sagot.", "Kung maulit, pwede kang mag-ready now ng isang calm na reply."),
            ("If it keeps happening, writing down dates and words helps when you raise it with someone you trust at work.", "Kung paulit-ulit, makakatulong isulat ang petsa at sinabi, para may dala ka kapag nagsabi ka sa pinagkakatiwalaan mo roon.", "Kung paulit-ulit, helpful i-note ang dates at sinabi, para may dala ka pag nag-raise ka sa trusted mo sa work."),
            ("You don't have to rehearse every bad scene. One is enough, then rest.", "Hindi mo kailangang ensayuhin lahat ng masamang eksena. Isa lang, tapos pahinga.", "Di mo kailangang i-rehearse lahat ng bad scene. Isa lang, then rest."),
            ("Prepare one calm line.", "Maghanda ng isang kalmadong sagot.", "Mag-ready ng one calm line."),
            ("Note the date and the words.", "Isulat ang petsa at ang sinabi.", "I-note ang date at words."),
        ],
        "didnt_help": [
            ("Advice can feel useless when the other person is the one who should act differently.", "Parang walang silbi ang payo kapag ang kabila ang dapat mag-iba.", "Parang useless ang advice pag 'yung kabila ang dapat mag-iba."),
            ("Okay, no strategies for now. Would you rather just be angry for a bit?", "Sige, walang diskarte muna. Gusto mo bang mainis muna nang konti?", "Okay, no strategies muna. Gusto mo bang mainis muna for a bit?"),
            ("I moved to fixing too fast. You were still hurt.", "Ang bilis kong nag-ayos. Masakit pa pala sa'yo.", "Ang bilis kong nag-fix mode. Masakit pa pala sa'yo."),
            ("Skip the plan. Vent first.", "Laktaw ang plano. Maglabas muna.", "Skip the plan. Vent muna."),
            ("You can't control them. Noted.", "Hindi mo sila hawak. Gets ko.", "Di mo sila control. Gets ko."),
        ],
        "better": [
            ("They don't get the rest of your day. You took it back.", "Hindi nila makukuha ang natitira mong araw. Nabawi mo na.", "Di na nila makukuha ang rest ng day mo. Nabawi mo na."),
            ("Cooling down first was a strong move.", "Matibay 'yung nagpalamig ka muna.", "Strong move 'yung nag-cool down ka muna."),
            ("I'm glad it's not sitting on your chest anymore.", "Buti hindi na nakadagan sa dibdib mo.", "Buti di na siya nakadagan sa dibdib mo."),
            ("Cooler head now.", "Mas malamig na ang ulo.", "Cooler head na."),
            ("Their words, their problem.", "Salita nila, problema nila.", "Words nila, problem nila."),
        ],
        "worse": [
            ("It got hotter the more we looked at it. Let's step out of that room for now.", "Lalong uminit habang tinitingnan natin. Lumabas muna tayo sa eksenang 'yon.", "Lalong uminit habang tinitingnan natin. Labas muna tayo sa scene na 'yon."),
            ("What they said isn't a measure of you. Where does it hurt most?", "Hindi ka nasusukat ng sinabi nila. Saan ang pinakamasakit?", "Di ka nasusukat ng sinabi nila. Saan ang pinakamasakit?"),
            ("You don't have to be professional in here. Be as upset as you are.", "Hindi mo kailangang magpigil dito. Mainis ka kung gaano ka naiinis.", "Di mo kailangang maging professional dito. Mainis ka as much as you need."),
            ("Don't reply to them yet.", "Huwag mo muna silang sagutin.", "Wag ka munang mag-reply sa kanila."),
            ("Step away from it a bit.", "Lumayo ka muna nang konti.", "Step away ka muna nang konti."),
        ],
        "ask_opinion": [
            ("I only heard one side, so I won't judge them. But how it landed on you is real.", "Isang panig lang ang narinig ko, kaya hindi ko sila huhusgahan. Pero totoo ang epekto sa'yo.", "One side lang ang narinig ko, so di ko sila i-ju-judge. Pero real ang effect sa'yo."),
            ("What outcome would leave you at peace: an apology, a clear talk, or some distance?", "Ano ang magpapapanatag sa'yo: paumanhin, malinaw na usapan, o konting distansya?", "Ano ang magbibigay ng peace sa'yo: sorry, clear na usapan, o konting distance?"),
            ("Pick the answer you won't be ashamed of next week.", "Piliin ang sagot na hindi mo ikahihiya sa susunod na linggo.", "'Yung sagot na di mo ikakahiya next week, doon ka."),
            ("Talk when you're calm. Not before.", "Kumausap kapag kalmado na. Hindi bago.", "Talk pag calm na. Not before."),
            ("What do you want from that talk?", "Ano'ng gusto mong makuha sa usapan?", "Ano'ng gusto mong makuha sa talk?"),
        ],
        "thanks": [
            ("You stayed decent on a day that didn't make it easy.", "Nanatili kang maayos sa araw na hindi madali.", "Nag-stay kang decent sa day na di madali."),
            ("Leave them at the office. They don't live here.", "Iwan mo sila sa opisina. Hindi sila nakatira rito.", "Iwan mo sila sa office. Di sila nakatira dito."),
            ("Next time the day bites, come tell me.", "Kapag nangagat ulit ang araw, ikwento mo sa akin.", "Pag nangagat ulit ang day, kwento mo sa akin."),
            ("Clock out, for real.", "Uwi na, pati isip.", "Clock out na, pati utak."),
            ("You kept your cool.", "Nakapagpigil ka. Mahusay.", "Na-keep mo ang cool mo."),
        ],
        "reopen": [
            ("That thing at work from earlier. Did anything else happen?", "'Yung nangyari sa trabaho kanina. May nadagdag pa ba?", "'Yung nangyari sa work kanina. May nadagdag pa ba?"),
            ("Their words are still echoing, aren't they. We can turn the volume down together.", "Umaalingawngaw pa rin ang sinabi nila, 'no. Hinaan natin nang sabay.", "Nag-e-echo pa rin ang sinabi nila, 'no. Hinaan natin together."),
            ("Still stinging? Let me hear the rest of it.", "Mahapdi pa rin? Ikwento mo ang kasunod.", "Masakit pa rin? Kwento mo ang kasunod."),
            ("Did you talk to them?", "Nakausap mo na ba sila?", "Nakausap mo na ba sila, o not yet?"),
            ("Still mad, or calmer?", "Inis pa, o kalmado na?", "Inis pa, o calmer na?"),
        ],
    },
}