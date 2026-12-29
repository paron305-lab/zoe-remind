/// Polish 2 — Hihintayin ba si Qwen bago sumagot si Zoe? PURE (RAM lang).
///
/// Isang sagot lang ang lumalabas sa chat; hindi na ito pinapalitan pagkatapos.
/// Kaya may dalawang pagpipilian lang bawat mensahe:
///   • hintayin si Qwen ("typing…") hanggang sa limit, o
///   • script line agad.
/// Kapag [maxMisses] na magkasunod na inabot ng limit si Qwen, mabagal ang
/// phone para sa limit na iyon → script agad hanggang isara ang app. Kapag
/// nakasagot siya nang mabilis, bukas ulit.
class SpeakGate {
  SpeakGate();

  /// Ang ginagamit ng app (iisa kahit isara at buksan ang chat).
  static final instance = SpeakGate();

  static const maxMisses = 2;

  final _misses = <Duration, int>{};

  /// Hintayin pa ba si Qwen kapag [limit] ang pinakamatagal na hintay?
  bool open(Duration limit) => (_misses[limit] ?? 0) < maxMisses;

  /// Itala ang isang hintay: gaano katagal ([took]) at kung inabot ang [limit].
  void record(Duration limit, {required Duration took, required bool timedOut}) {
    if (timedOut) {
      _misses[limit] = (_misses[limit] ?? 0) + 1;
    } else {
      _misses.removeWhere((l, _) => took <= l);
    }
  }

  void reset() => _misses.clear();
}
