/// Anong klaseng mabigat na balita.
enum HardNewsKind {
  /// "naaksidente ako", "I got into an accident" → tanong kung may nasaktan + 911.
  accident,

  /// Ospital, malubhang sakit, nawalan ng trabaho, ninakawan, hiwalayan,
  /// nasunugan, binaha, nakunan…
  other,
}

/// chat-1 — Mabigat na BALITA na walang salitang damdamin. PURE.
///
///   "naospital si papa", "my dad has cancer", "natanggal ako sa trabaho",
///   "we broke up", "nanakawan kami"
///
/// Walang tono ang mga ito kaya hindi nahuhuli ng ToneDetector; kung sa
/// karaniwang usapan mapunta, "Okay! May gusto ka pa bang idagdag?" ang sagot.
/// Ang may namatay ay sa LossRules; ang emergency ay sa MedicalGuard.
class HardNews {
  HardNews._();

  static const _who = r"(?:i|we|he|she|they|my \w+|our \w+|ako|kami|siya|sya|si \w+|my|our|ko|namin)";

  static final _accident = RegExp(
    r"\b(?:got|was|were|been|had) (?:in(?:to|volved in)? )?(?:a |an )?(?:car |motor(?:cycle)? |bike |bad )?(?:accident|car crash|crash)\b"
    r'|\b(?:naaksidente|na-?aksidente|nabangga|nabundol|nasagasaan|sumemplang|nahulog sa hagdan)\b',
  );

  static final _other = <RegExp>[
    // Ospital at malubhang sakit
    RegExp(r"\b(?:in|to|at|from) (?:the )?(?:hospital|icu|er|emergency room)\b|\bhospitali[sz]ed\b|\b(?:has|have|had|got|diagnosed with|with) (?:\w+ )?(?:cancer|a tumor|leukemia|dementia|a stroke|kidney failure|a heart condition)\b"),
    RegExp(r"\b(?:naospital|na-?ospital|na-?confine|naka-?confine|nasa (?:ospital|icu)|isinugod|sinugod|ooperahan|inoperahan)\b|\bmay (?:cancer|kanser|tumor|taning)\b|\bmalubha\b"),
    RegExp(r"\b(?:had|having|have) (?:a )?miscarriage\b|\blost (?:the|our|my) baby\b|\bnakunan (?:ako|kami|siya|sya|si|ang|yung)\b"),
    // Trabaho
    RegExp(r"\b(?:lost|losing) (?:my|his|her|their) job\b|\b(?:i|we|he|she|they|i'm|i was|got|been)\b.{0,12}\b(?:fired|laid off|let go|retrenched|terminated)\b|\b(?:natanggal|tinanggal|nasisante|na-?lay ?off|na-?retrench|na-?terminate|nawalan)\b.{0,16}\b(?:trabaho|work)\b|\b(?:nasisante|na-?lay ?off|na-?retrench) (?:ako|kami|siya|si)\b"),
    // Krimen at sakuna
    RegExp(r"\b(?:was|were|got|been) (?:robbed|scammed|mugged|hacked|held up|evicted)\b|\b(?:nanakawan|ninakawan|naholdap|hinoldap|na-?scam|na-?hack|naloko|napalayas|nasunugan|binaha|nabaha|nilindol)\b"),
    RegExp(r"\b(?:our|my) (?:house|home|store|shop) (?:burned|burnt|was flooded|got flooded|flooded|caught fire)\b|\b(?:nasunog|binaha|nalubog)\b.{0,8}\b(?:bahay|tindahan)\b"),
    // Hiwalayan
    RegExp(r"\b(?:we|they|my parents|i and my \w+|me and my \w+|my \w+ and i) (?:just |have |finally |are |'re )*(?:broke up|broken up|split up|separated|separating|divorced|getting divorced|getting a divorce)\b|\b(?:he|she|my (?:boyfriend|girlfriend|bf|gf|ex|husband|wife|partner)) (?:just )?(?:broke up with me|left me|dumped me|cheated on me)\b"),
    RegExp(r"\b(?:naghiwalay|maghihiwalay|naghihiwalay|nag-?break|hiwalay) (?:na )?(?:kami|sila|ang (?:magulang|parents))\b|\b(?:iniwan|niloko|hiniwalayan) (?:na )?(?:ako|niya ako|nya ako)\b"),
  ];

  static final _not = RegExp(
    r"\?\s*$|^(?:what|who|how|why|when|where|which|is|are|do|does|did|can|ano|anong|sino|paano|pano|bakit|kailan|saan|magkano|ilan)\b"
    r"|\b(?:movie|film|series|episode|game|laro|palabas|pelikula|character|bida|haha\w*|lol|joke|almost|muntik\w*|remind|paalala\w*|work(?:s|ed|ing)? (?:at|in|for|sa)|nagtatrabaho|duty|visit|dalaw|bisita|check-?up|appointment)\b",
  );

  /// Mabigat na balita ba ang [text]? null = hindi.
  static HardNewsKind? read(String text) {
    final t = text.toLowerCase().replaceAll(RegExp('[’‘`´]'), "'").replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || t.length > 200 || _not.hasMatch(t)) return null;
    if (!RegExp('\\b$_who\\b').hasMatch(t)) return null;
    if (_accident.hasMatch(t)) return HardNewsKind.accident;
    return _other.any((p) => p.hasMatch(t)) ? HardNewsKind.other : null;
  }
}
