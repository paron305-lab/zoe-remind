import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/ai/hope/bench/topic_bench_data.dart';
import 'package:zoe_remind/ai/hope/follow_up_rules.dart';

import 'follow_bench_data.dart';

/// Takbuhin:  flutter test test/hope/follow_up_rules_test.dart
///
/// ZoeHope H5d — bench ng FollowUpRules (685 mensahe + 1,260 ng topic bench):
///   dev  480 = mga pariralang inaprubahan ni AC sa H5c (dito ni-tune)
///   hold 120 = isinulat bago ang rules
///   none  85 = hindi dapat basahing kasunod / reopen
/// Ang "more" ay tama rin kapag null (hindi sigurado → makikinig si Zoe).
class FollowFloor {
  FollowFloor._();
  static const dev = 480;
  static const hold = 119;

  /// Mga bagong kuwento (topic bench) na nabasa bilang malakas na kasunod.
  static const maxTopicBench = 18;
}

void main() {
  final dev = <String, List<String>>{};

  setUpAll(() {
    final d = jsonDecode(File('assets_src/hope/phrases/follow_h5c.json').readAsStringSync()) as Map<String, dynamic>;
    (d['topics'] as Map<String, dynamic>).forEach((k, v) {
      dev[k.replaceFirst('follow.', '')] = [
        for (final l in (v as Map<String, dynamic>).values) ...(l as List).cast<String>(),
      ];
    });
  });

  bool right(String kind, String text) {
    if (kind == HopeFollow.reopen.key) return FollowUpRules.isReopen(text);
    final f = FollowUpRules.of(text);
    if (kind == HopeFollow.more.key) return f == null || f == HopeFollow.more;
    return f?.key == kind;
  }

  (int, List<String>) score(Map<String, List<String>> bank) {
    var ok = 0;
    final miss = <String>[];
    bank.forEach((kind, texts) {
      for (final t in texts) {
        if (right(kind, t)) {
          ok++;
        } else {
          miss.add('$kind → ${FollowUpRules.of(t)?.key}: $t');
        }
      }
    });
    return (ok, miss);
  }

  test('bench data: 8 uri, 480 dev + 120 hold-out, walang parehong mensahe', () {
    final keys = {for (final f in HopeFollow.values) f.key};
    expect(dev.keys.toSet(), keys);
    expect(followHold.keys.toSet(), keys);
    expect(dev.values.expand((x) => x).length, 480);
    expect(followHold.values.expand((x) => x).length, 120);
    final seen = {for (final t in dev.values.expand((x) => x)) FollowUpRules.clean(t)};
    for (final t in followHold.values.expand((x) => x)) {
      expect(seen.contains(FollowUpRules.clean(t)), isFalse, reason: t);
    }
  });

  test('dev ≥ ${FollowFloor.dev} / 480', () {
    final (ok, miss) = score(dev);
    expect(ok, greaterThanOrEqualTo(FollowFloor.dev), reason: miss.join('\n'));
  });

  test('hold-out ≥ ${FollowFloor.hold} / 120', () {
    final (ok, miss) = score(followHold);
    expect(ok, greaterThanOrEqualTo(FollowFloor.hold), reason: miss.join('\n'));
  });

  test('utos, small talk, ibang tanong, bagong kuwento → hindi malakas na kasunod', () {
    for (final t in followNone) {
      expect(FollowUpRules.of(t), anyOf(isNull, HopeFollow.more), reason: t);
    }
    for (final t in reopenNone) {
      expect(FollowUpRules.isReopen(t), isFalse, reason: t);
    }
  });

  test('topic bench (bagong kuwento): bihira lang ang nababasang kasunod', () {
    final all = [...topicBenchDev, ...topicBenchHold1, ...topicBenchHold2];
    final hit = [
      for (final c in all)
        if (FollowUpRules.of(c.text) != null && FollowUpRules.of(c.text) != HopeFollow.more) c.text,
    ];
    expect(hit.length, lessThanOrEqualTo(FollowFloor.maxTopicBench), reason: hit.join('\n'));
  });

  group('pagkakasunod', () {
    final cases = <String, HopeFollow?>{
      'what if things get worse?': HopeFollow.whatIf,
      'thanks, better na ako': HopeFollow.better,
      'hindi na ako kinakabahan': HopeFollow.better,
      'hindi na ako masyadong kinakabahan': HopeFollow.better,
      'okay na ako pero pagod pa rin sa trabaho': null,
      'okay na yung kapatid ko': null,
      'sana gumaan na': null,
      'lalo na kapag gabi': null, // "lalo na" = especially
      'mas masakit pala kaysa akala ko': null, // kuwento pa
      'ginawa ko na lahat': null,
      'sabi niya salamat daw': null,
      '': null,
      '💜': null,
    };
    cases.forEach((text, want) {
      test('"$text" → ${want?.key ?? 'hindi sigurado'}', () => expect(FollowUpRules.of(text), want));
    });

    test('mahabang kuwento → hindi maikling tugon (maliban sa "paano kung…")', () {
      const long = 'okay na ako sana kaso biglang tumawag yung office tapos pinabalik ako para ayusin yung report '
          'na ginawa ng iba naming kasama';
      expect(FollowUpRules.of(long), isNull);
      expect(FollowUpRules.of('paano kung tumawag ulit yung office tapos pabalikin ako para ayusin yung report na ginawa ng iba'),
          HopeFollow.whatIf);
    });
  });

  test('clean: iisang baybay, walang bantas / emoji', () {
    expect(FollowUpRules.clean("Hindi 'yon ang kailangan ko!! 😩"), 'di yun ang kailangan ko');
    expect(FollowUpRules.clean("Ano’ng gagawin ko?"), 'anong gagawin ko');
    expect(FollowUpRules.clean("I'm fine, really."), "i'm fine really");
    expect(FollowUpRules.clean('  '), '');
  });
}