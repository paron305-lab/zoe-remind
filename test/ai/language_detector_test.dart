import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/parser/language_detector.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';

/// Takbuhin:  flutter test test/ai/language_detector_test.dart
///
/// Mga totoong uri ng mensahe sa Zoe Chat, kasama ang text-speak.
const _en = ZoeLanguage.english, _tl = ZoeLanguage.tagalog, _mix = ZoeLanguage.both;

const _bank = <(String, ZoeLanguage?)>[
  // ── English
  ('What do I have today?', _en), ('what did i miss yesterday', _en), ('Remind me tomorrow at 7 PM to review my thesis', _en),
  ('remind me to call mom at 8pm', _en), ('pls rmnd me 2mrw at 9 to pay rent', _en), ('add a task: buy groceries', _en),
  ("I'm so tired today", _en), ('i feel like giving up on this project', _en), ('can you help me plan my week?', _en),
  ('Save a note: wifi password is 12345', _en), ('delete that', _en), ('move it to friday', _en), ('what is photosynthesis', _en),
  ('who was the first president of the united states', _en), ('how many countries are there in asia', _en), ('20% of 1500', null),
  ('what is 15 percent of 2400', _en), ('tell me a joke', _en), ('do you have feelings', _en), ('are you human?', _en),
  ("I can't sleep", _en), ('my boss is so annoying', _en), ('I passed my exam!', _en), ('we broke up last night', _en),
  ('it may rain later', _en), ('I may go to the gym', _en), ('what happened in 2010', _en), ('never mind', _en),
  ('u r so helpful', _en), ('wats the capital of japan', _en), ('y is the sky blue', _en), ('how r u', _en),
  ('I ate too much', _en), ('my ate is visiting on Sunday', _en), ('what does mahal mean in english', _en),
  ('I cooked sinigang for my family', _en), ('trip to Hong Kong on May 5', _en), ('what is the population of Pakistan', _en),
  ('buy a magazine and a magnet', _en), ('the naked truth about managing money', _en), ('Did I finish my tasks this week?', _en),
  ('yes please', _en), ('no thanks, later', _en), ('that is not what I meant', _en), ('cancel the reminder', _en), ('change the time to 6', _en),
  ('who are you', _en), ('good morning! what should I do first?', _en), ('I need to drink more water', _en), ('she said she loves me', _en),
  ('why do i feel so empty', _en), ('explain inflation simply', _en), ('every monday at 8 am, water the plants', _en),
  ('note that the meeting moved to Tuesday', _en), ("what's next?", _en), ('is it going to be okay?', _en), ('lets go', _en),
  ('open my notes', _en), ('I finished everything', _en), ('idk what to do', _en), ('thank you, you are so kind', _en),
  // ── Tagalog
  ('Ano ang gagawin ko ngayon?', _tl), ('ano na ang hindi ko nagawa kahapon', _tl), ('paalalahanan mo ako bukas ng umaga', _tl),
  ('pagod na pagod na ako', _tl), ('gusto ko nang umuwi', _tl), ('kumusta ka', _tl), ('kamusta naman ang araw mo', _tl),
  ('ang hirap ng buhay', _tl), ('hindi ako makatulog', _tl), ('may lakad ako mamaya', _tl), ('may bibilhin ako', _tl),
  ('bakit ganito', _tl), ('ano to', _tl), ('ano ba to?', _tl), ('saan ko nilagay yung susi', _tl), ('sino si Jose Rizal', _tl),
  ('ilan ang pulo ng Pilipinas', _tl), ('magkano ang utang ko', _tl), ('nakakapagod', null), ('nakakainis siya', _tl),
  ('bibili ako ng gatas at itlog', _tl), ('tandaan mo na ayaw ko ng ampalaya', _tl), ('burahin mo yan', _tl),
  ('ilipat mo sa biyernes', _tl), ('oo sige', _tl), ('hindi yan', _tl), ('wag na pala', _tl), ('salamat ha', _tl),
  ('salamat', null), ('umuulan na naman', _tl), ('miss ko na siya', _tl), ('iniwan niya ako', _tl), ('ang saya ko ngayon', _tl),
  ('anu gagawin q ngaun', _tl), ('wla aq gnagawa', _tl), ('d q alam', _tl), ('bkit ganun', _tl), ('pno ba magluto ng kanin', _tl),
  ('nkalimutan ko n nmn', _tl), ('ksi ayaw nya', _tl), ('anong oras na', _tl), ('ikwento mo naman', _tl), ('hay naku', _tl),
  ('magbabayad ako ng kuryente sa lunes', _tl), ('natatakot ako', _tl), ('kinakabahan ako para bukas', _tl), ('ano ang ibig sabihin ng gravity', _tl),
  ('uminom ng gamot tuwing alas otso', _tl), ('nagluluto ako', _tl), ('natapos ko na', _tl), ('ipaalala mo yung kasal ni Joy', _tl),
  ('sana makapasa ako', _tl), ('gutom na ako', _tl), ('tulungan mo ako', _tl), ('ano ang kabisera ng Hapon', _tl), ('dumating na si papa', _tl),
  // ── Taglish
  ('Ano gagawin ko today?', _mix), ('Remind me bukas ng 7 PM to review', _mix), ('may meeting ako bukas ng 9am', _mix),
  ('i-remind mo ako sa deadline ko', _mix), ('na-miss ko ba yung task ko', _mix), ('pa remind nmn aq tomorrow at 7 PM', _mix),
  ('ang stressful ng work ko', _mix), ('nag-exam kami kanina, I think bagsak ako', _mix), ('I-note mo: password ng wifi', _mix),
  ('done na ako sa project', _mix), ('sobrang tired ko na', _mix), ('gusto ko mag-gym every monday', _mix), ('add mo sa tasks yung laundry', _mix),
  ('cancel mo na yung reminder', _mix), ('what time ba yung meeting ko', _mix), ('hindi ko feel pumasok today', _mix), ('miss ko na yung friends ko', _mix),
  ('my boss kasi ang kulit', _mix), ('okay lang ba if I rest muna', _mix), ('kailangan ko bumili ng groceries', _mix), ('paki save naman ng note', _mix),
  ('ano ang difference ng rent at mortgage', _mix), ('happy ako kasi nakapasa ako sa exam', _mix), ('kakauwi ko lang from work', _mix),
  ('wala akong plans this weekend', _mix), ('good morning, ano meron today', _mix), ('nakakastress yung thesis ko', _tl), ('pwede bang i-move sa friday', _mix),
  ('sama ako sa inyo later', _mix), ('hirap mag-focus lately', _mix), ('may date kami ni Jen on Saturday', _mix), ('na-late ako sa class', _mix),
  // ── Hindi tiyak → ituloy ang huling wika
  ('ok', null), ('okay', null), ('7 PM', null), ('7:30', null), ('haha', null), ('hello zoe', null), ('hi', null), ('thanks', null), ('thank you', null),
  ('👍', null), ('😭😭', null), ('good morning', null), ('Good night Zoe', null), ('gym', null), ('Jen', null), ('wow', null), ('k', null), ('sorry', null),
];

void main() {
  test('bangko ng mensahe: tama ang wika', () {
    final fails = <String>[];
    for (final (text, want) in _bank) {
      final got = LanguageDetector.detect(text);
      if (got != want) fails.add('"$text" → ${got?.name ?? 'hindi tiyak'} (dapat ${want?.name ?? 'hindi tiyak'})');
    }
    expect(fails, isEmpty, reason: '${fails.length}/${_bank.length}\n${fails.join('\n')}');
  });

  test('hindi kailanman napagbabaliktad ang purong English at purong Tagalog', () {
    for (final (text, want) in _bank) {
      final got = LanguageDetector.detect(text);
      if (want == _en) expect(got, isNot(_tl), reason: text);
      if (want == _tl) expect(got, isNot(_en), reason: text);
    }
  });
}
