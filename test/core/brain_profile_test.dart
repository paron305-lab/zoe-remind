import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/core/device/brain_profile.dart';

/// Takbuhin:  flutter test test/core/brain_profile_test.dart
///
/// Z1b: auto-detect ng phone → keyword lang o e5-small (pure, walang phone).
void main() {
  BrainProfile at(int? ram, {bool is64 = true, int fails = 0, UnderstandingOverride o = UnderstandingOverride.auto}) =>
      BrainProfile.decide(totalRamMb: ram, is64Bit: is64, failures: fails, override: o);

  group('decide', () {
    test('3 GB → keyword lang', () {
      final p = at(2900);
      expect(p.mode, UnderstandingMode.keyword);
      expect(p.reason, contains('Kulang ang RAM'));
    });

    test('4 / 6 / 8 / 12 GB → e5-small', () {
      for (final ram in [3700, 5600, 7618, 11500]) {
        expect(at(ram).mode, UnderstandingMode.e5, reason: '$ram MB');
      }
      expect(at(7618).reason, '8 GB RAM — e5-small');
    });

    test('hindi malaman ang RAM → keyword lang', () {
      expect(at(null).mode, UnderstandingMode.keyword);
    });

    test('32-bit → keyword lang kahit malaki ang RAM', () {
      expect(at(7618, is64: false).mode, UnderstandingMode.keyword);
    });

    test('pumalya ang load 2× → keyword lang; 1× → e5 pa rin', () {
      expect(at(7618, fails: 1).mode, UnderstandingMode.e5);
      final p = at(7618, fails: 2);
      expect(p.mode, UnderstandingMode.keyword);
      expect(p.reason, contains('Pumalya'));
    });

    test('Developer override: OFF / ON', () {
      expect(at(7618, o: UnderstandingOverride.off).mode, UnderstandingMode.keyword);
      expect(at(2900, o: UnderstandingOverride.on).mode, UnderstandingMode.e5);
      expect(at(null, fails: 5, o: UnderstandingOverride.on).mode, UnderstandingMode.e5);
    });

    test('override parse: hindi kilala → auto', () {
      expect(UnderstandingOverride.parse('on'), UnderstandingOverride.on);
      expect(UnderstandingOverride.parse('off'), UnderstandingOverride.off);
      expect(UnderstandingOverride.parse(null), UnderstandingOverride.auto);
      expect(UnderstandingOverride.parse('xyz'), UnderstandingOverride.auto);
    });
  });

  group('canLoadNow', () {
    test('lowMemory → hindi', () {
      expect(BrainProfile.canLoadNow(availRamMb: 4000, lowMemory: true), isFalse);
    });

    test('kulang ang libreng RAM → hindi; sapat → oo', () {
      const need = BrainProfile.e5RamMb + BrainProfile.headroomMb;
      expect(BrainProfile.canLoadNow(availRamMb: need - 1, lowMemory: false), isFalse);
      expect(BrainProfile.canLoadNow(availRamMb: need, lowMemory: false), isTrue);
      expect(BrainProfile.canLoadNow(availRamMb: 2000, lowMemory: false), isTrue); // phone ni AC
    });

    test('hindi malaman → oo (hindi iba-block)', () {
      expect(BrainProfile.canLoadNow(), isTrue);
    });
  });

  test('detect: binabasa ang override at fail count mula sa settings', () async {
    final settings = {BrainProfile.overrideKey: 'off', BrainProfile.failKey: '0'};
    final p = await BrainProfile.detect((k) async => settings[k]);
    expect(p.mode, UnderstandingMode.keyword);
    expect(p.reason, 'Developer: OFF');
  });
}