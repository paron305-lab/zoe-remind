// ZoeHope H5d — bench ng FollowUpRules at MoodMatrix (test lang, wala sa app).
//
// Ang dev set ay ang mga pariralang inaprubahan ni AC sa H5b / H5c
// (assets_src/hope/phrases/{follow_h5c,mood_h5b1,mood_h5b2}.json) — doon
// ni-tune ang rules. Ang nasa file na ito ay isinulat BAGO ang rules (hold-out)
// + mga hindi dapat tumama (negatives).

/// kind (HopeFollow.key) → mga mensahe na hindi nakita habang ginagawa ang rules.
const followHold = <String, List<String>>{
  'more': [
    'and my sister keeps asking about it too', 'then I just sat there for an hour', 'I never told my mom',
    'it keeps happening every week', "they didn't even say sorry",
    'tapos umuwi na lang ako', 'kasi lagi na lang ako ang sinisisi', 'ilang buwan ko na itong tinitiis',
    'hindi rin ako kinausap ng kapatid ko', 'ang dami kong hindi nasabi',
    'tapos nag-send pa siya ng email', 'kasi di man lang nila ako tinanong', 'almost a month na yung ganito',
    'and then di na ako nag-reply', 'nakaka-drain din kasi yung group chat',
  ],
  'what_if': [
    'what if they say no?', 'what if I make it worse?', 'and what if I get sick?', 'what if it all falls apart?',
    "what happens if I don't pass?",
    'paano kung tanggihan nila ako?', 'paano kung hindi umabot?', 'eh paano kung mapagod ulit ako?',
    'paano kung wala akong masabi?', 'ano ang mangyayari kung hindi ako pumasa?',
    'what if di nila magustuhan?', 'paano kung ma-late ako?', 'eh what if mag-no siya?', 'paano pag di ko kinaya?',
    'what if di ako ma-hire?',
  ],
  'didnt_help': [
    "it didn't do anything", "that's not helping", 'I tried it and it failed', "doesn't work on me",
    'can we try something else?',
    'wala pa ring nangyayari', 'hindi siya nakatulong', 'sinubukan ko na pero wala', 'hindi ko kaya gawin yan',
    'may iba ka pa bang paraan?',
    'di siya nakatulong eh', 'na-try ko na pero waley', 'same pa rin yung feeling', 'ibang idea naman',
    'di effective sa akin',
  ],
  'better': [
    "I'm feeling a lot better", 'okay I feel lighter', 'that really helped', "I'm good now", 'my chest feels lighter',
    'mas okay na ang pakiramdam ko', 'gumaan ang loob ko', 'nakatulong ka talaga', 'maayos na ako', 'nabawasan na ang bigat',
    'mas okay na ako now', 'gumaan na yung feeling ko', 'nakatulong siya ha', 'good na ako', 'kumalma na rin ako',
  ],
  'worse': [
    'I feel even worse now', "it's only getting heavier", 'now I feel more anxious', 'this is making it worse',
    "I'm even sadder now",
    'mas lumala ang pakiramdam ko', 'lalo akong nainis', 'lalo lang bumigat', 'mas malungkot na ako ngayon',
    'sumama lalo ang loob ko',
    'mas naging heavy siya', 'lalo akong na-sad', 'mas worried na ako ngayon', 'lalo lang akong napagod', 'worse na siya ngayon',
  ],
  'ask_opinion': [
    'what would you suggest?', 'any tips?', 'what do I do now?', 'which one should I pick?', 'am I being unreasonable?',
    'ano ang maipapayo mo?', 'ano ba ang dapat kong gawin?', 'tama ba ako?', 'sa tingin mo tama ba yun?',
    'ano kaya ang mas mabuti?',
    'ano masusuggest mo?', 'any tips ba?', 'tama lang ba ginawa ko?', 'anong dapat kong gawin now?', 'kung ikaw sa akin?',
  ],
  'thanks': [
    'thanks so much for this', 'thank you Zoe, really', 'appreciate you', "thanks, you're a good listener", 'thanks a bunch',
    'salamat ha', 'salamat at nakinig ka', 'maraming salamat sa oras mo', 'salamat talaga Zoe', 'nagpapasalamat ako sa iyo',
    'thanks ha', 'thank you sa time', 'salamat sa advice', 'ang bait mo talaga', 'super thanks Zoe',
  ],
  'reopen': [
    "I'm still thinking about what we talked about", 'it happened again, the thing from earlier', 'can we go back to earlier?',
    "I'm still not over what happened earlier", 'about that thing I told you',
    'yung kinuwento ko kanina', 'iniisip ko pa rin yung kanina', 'pwede bang ituloy natin yung usapan kanina?',
    'nangyari na naman yung sinabi ko kanina', 'hindi pa rin okay yung kanina',
    'yung problem ko kanina', 'bumalik na naman yung kanina', 'tuloy natin yung kanina', 'yung kinwento ko sayo kanina, ganun pa rin',
    'di pa rin naaayos yung kanina',
  ],
};

/// Hindi dapat basahin bilang what_if / didnt_help / better / worse /
/// ask_opinion / thanks (null o "more" lang ang pwede).
const followNone = <String>[
  // utos / listahan
  'remind me tomorrow at 7 PM to review', 'add task buy groceries', 'i-note mo: wifi password ay zoe123',
  'set alarm 6am', 'ano gagawin ko today?', 'ano gagawin ko bukas?', 'what should I do today?', 'ano mga task ko?',
  'ano na-miss ko?', 'ano ginawa ko kahapon?', 'remind me to say thank you to mom tomorrow', 'ano wifi password ko?',
  // small talk
  'kumusta ka?', 'good night zoe', 'bye zoe', 'may joke ka?', 'sino ka?', 'hi zoe',
  // ibang tanong
  'ano ang capital ng france?', 'sino ang presidente ng Pilipinas?', 'what is photosynthesis?', 'magkano ang dolyar ngayon?',
  // kuwento / bagong nararamdaman
  'pagod na pagod ako galing trabaho', 'ang dami kong gagawin', 'nagalit sa akin yung boss ko', 'hindi ako okay',
  "I'm not okay", "I'm not fine", 'di pa ako okay', 'hindi pa ako okay ngayon', 'gusto kong gumaan ang loob ko',
  'sana gumaan na', 'I want to feel better', 'I wish I felt better', 'she said thank you but she was mad',
  'hindi niya ako tinulungan', 'nobody helped me', 'he told me it was the worst report', 'mas magaling siya sa akin',
  'everyone is doing better than me', 'mas pagod pa siya kaysa sa akin', 'wala akong magawa kanina kundi umupo',
  'okay na yung kapatid ko pero ako hindi', 'okay lang daw sabi niya', 'kinausap ko si boss kanina',
  'nag-away kami ng kuya ko', 'I finished the report but my boss hated it', 'umalis na lang ako', 'ang tagal ko nang ganito',
  'gusto ko lang magkuwento', 'ewan ko basta mabigat', 'kailangan ko ng tulog', 'ang hirap ng exam kanina',
  'I used to be better at this', 'they said I should do more', 'sinabi niya na mali ako', 'feeling ko mag-isa ako',
  'hindi ako nakatulog kagabi', 'nakakapagod makisama', 'he thinks I should quit', 'umulan kanina pag-uwi ko',
];

/// Hindi dapat "reopen" (walang naunang usapan na tinutukoy).
const reopenNone = <String>[
  'pagod ako kanina', 'nag-away kami kanina', 'kumain ako kanina', 'may nangyari kanina sa office', 'ang dami kong gagawin',
  'I had a fight with my mom earlier', 'I woke up earlier than usual', 'remind me later', 'ulit ulit ang trabaho ko',
  'back to school na bukas', 'kumusta ka?', 'hi zoe', 'nakita ko siya kanina', 'pagod na naman ako', 'nag-exam ako kaninang umaga',
  'same shirt lang kami', 'still at work', 'bumalik ako sa gym', 'gusto ko bumalik sa pag-aaral', 'ano ginawa ko kanina?',
  'remember to buy milk', 'ituloy ko ang project bukas', 'hindi pa ako kumakain', 'hindi pa tapos ang report ko',
];

/// sitwasyon (zoe_hope.db section "mood") → mga mensaheng hindi nakita habang
/// ginagawa ang MoodMatrix (galing sa salita lang — walang oras / mood ni Zoe).
const moodHold = <String, List<String>>{
  'vent_general': ['today really sucked', 'ang sama ng araw ko', 'gusto ko lang may mapaglabasan', 'worst day ever', 'ang hirap ng day ko'],
  'masking': ["don't mind me", 'okay lang ako, promise', 'wala lang to', "I'm fine, really", 'ayos lang ako, wag mo na isipin'],
  'mixed': ['happy but scared', 'masaya ako pero kinakabahan din', 'excited na may halong takot', "I'm happy and sad", 'proud pero pagod'],
  'unwell': ['I have a fever', 'sumasakit ang ulo ko', 'nasusuka ako', 'I caught a cold', 'ang sama ng pakiramdam ko'],
  'bored': ['so bored right now', 'wala akong ginagawa, boring', 'bored na ako dito', 'inip na inip na ako', "there's nothing to do today"],
  'excited': ["I'm super excited", 'excited na excited ako bukas', 'hindi na ako makapag-antay', "can't wait for this", 'sobrang excited ko'],
  'nervous': ['my hands are shaking', 'kabang-kaba ako', "I'm really anxious right now", 'sobrang kabado ko', 'di ako mapalagay'],
  'self_blame': ["I'm the worst", 'ako kasi ang may kasalanan', 'ang tanga-tanga ko', 'I messed everything up', 'sana hindi ko na lang ginawa, kasalanan ko'],
  'missing_someone': ['I really miss my lola', 'miss na miss ko na siya', 'nakaka-miss ang pamilya ko', 'I miss him', 'miss ko na ang nanay ko'],
  'grateful': ['feeling grateful today', 'sobrang blessed ko', 'I have so much to be thankful for', 'ang swerte ko talaga', 'nagpapasalamat ako sa mga kaibigan ko'],
  'calm': ['just relaxing at home', 'chill day lang', 'tahimik lang dito', 'okay naman ang araw ko', 'all good here'],
  'done_but_tired': ['natapos ko rin, pero pagod na pagod ako', 'I finally finished but I have no energy left', 'tapos na ang exam, drained ako', 'nagawa ko na lahat pero malungkot pa rin', 'done with the report, so exhausted'],
  'short_sigh': ['hayyy', 'ughhh', 'hay nako', 'haaaay', 'sighhh'],
  'crying': ["I'm sobbing", 'naiyak ako bigla', 'kanina pa ako umiiyak', 'I started crying at work', 'hindi ako tumitigil sa pag-iyak'],
};

/// Walang sitwasyon na galing sa salita (null): tanong, utos, balita, o tungkol
/// sa ibang tao.
const moodNone = <String>[
  'ano ang capital ng france?', 'nanood ako ng sine kanina', 'kumain na ako', 'nagluto ako ng adobo', 'my mom is sick',
  'umiiyak yung kapatid ko', 'may sakit si papa', 'wala naman akong kasama', 'wala lang akong gana', 'she was crying', 'naiyak ako sa tuwa', 'tears of joy',
  'naiiyak ako sa saya', 'miss universe na bukas', 'Miss Santos ang teacher ko', 'I missed the bus', 'na-miss ko yung meeting',
  'sino nanalo sa laro?', 'bumili ako ng bagong phone', 'the movie was boring', 'ang sakit ng ngipin ng anak ko',
  'grateful siya sa akin', 'he is so excited', 'is it okay to eat rice at night?', 'fine dining tayo', 'tapos na ba ang meeting?',
];