import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/ai/model_manager/model_downloader.dart';
import 'package:zoe_remind/app/app_config.dart';
import 'package:zoe_remind/core/constants/ai_constants.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/device/device_memory.dart';
import 'package:zoe_remind/core/device/net_status.dart';
import 'package:zoe_remind/core/theme/zoe_theme.dart';
import 'package:zoe_remind/core/services/data_wipe.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/core/widgets/zoe_snackbar.dart';
import 'package:zoe_remind/database/models/model_info.dart';
import 'package:zoe_remind/database/repositories/chat_history_repository.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/companion/controllers/mood_log.dart';
import 'package:zoe_remind/features/companion/models/mood_week.dart';
import 'package:zoe_remind/features/companion/models/user_tone.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/onboarding/widgets/profile_page.dart' show showPolicySheet;
import 'package:zoe_remind/features/reminders/services/reminder_alarm_service.dart';
import 'package:zoe_remind/features/reminders/services/reminder_permissions.dart';
import 'package:zoe_remind/features/settings/brain_download_flow.dart';
import 'package:zoe_remind/features/settings/widgets/brain_card.dart';
import 'package:zoe_remind/features/settings/widgets/profile_card.dart';
import 'package:zoe_remind/features/settings/widgets/settings_dialogs.dart';
import 'package:zoe_remind/features/settings/widgets/settings_tiles.dart';
import 'package:zoe_remind/supabase/model_config_service.dart';

/// Settings tab (Screen 09).
/// Profile · Zoe's Brain · Reminders · Privacy & Memory ·
/// Appearance · About · Developer (hidden — 7 taps sa app version).
/// Lahat ng value ay galing / sine-save sa zoe.db (settings, user_profile,
/// model_state, ai_messages, memories, mood_log).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  final _settings = SettingsRepository();
  final _chats = ChatHistoryRepository();
  final _alarms = ReminderAlarmService.instance;
  final _downloader = ModelDownloader.instance;
  final _moodLog = MoodLog.instance;

  bool _loading = true;
  bool _busy = false;

  UserProfile? _profile;

  /// Estado ng bawat model sa phone (model_state).
  Map<ModelTier, ModelInfo> _models = const {};

  /// Polish 3a: kulang na kasamang file (e5 / Zoe Voice) ng bawat brain na nasa phone.
  Map<ModelTier, int> _missing = const {};

  /// Kaya ba ng phone ang e5 (matalinong paghahanap)?
  bool _understands = true;

  /// Info ng bawat model galing sa Supabase. Walang laman kapag offline.
  Map<ModelTier, ModelConfig> _configs = const {};

  /// Kusang pagtatanong ulit sa server hangga't wala pang sagot, para hindi na
  /// kailangang i-reload ng user ang Settings.
  StreamSubscription<NetKind>? _netSub;
  Timer? _configRetry;
  int _configTries = 0;
  bool _askingServer = false;
  static const _configWaits = [3, 8, 20]; // segundo

  /// Ang piniling model ng user (settings: active_model).
  ModelTier _activeTier = ModelTier.lite;

  /// RAM ng phone sa MB. null = hindi pa alam / hindi nalaman.
  int? _ramMb;

  SetupStatus? _setup;
  int _chatCount = 0;
  bool _longTermMemory = true;
  bool _developer = false;

  /// Mood log (7 araw): bilang ng pagod / stressed… ngayong linggo.
  MoodWeek _moodWeek = MoodWeek.empty;

  /// 7 taps sa app version → lalabas ang Developer.
  int _versionTaps = 0;
  static const _tapsToUnlock = 7;

  bool get _darkMode => ZoeTheme.isDark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ChatHistoryRepository.changes.addListener(_loadCounts);
    _moodLog.changes.addListener(_loadCounts);
    // Bell sa Home → sabay ang switch dito.
    _alarms.enabled.addListener(_rebuild);
    _alarms.sound.addListener(_rebuild);
    _alarms.vibrate.addListener(_rebuild);
    _alarms.defaultSnooze.addListener(_rebuild);
    _downloader.progress.addListener(_onDownloadProgress);
    _netSub = NetStatus.changes.listen(
      (net) {
        if (net != NetKind.none) _askServerAgain();
      },
      onError: (Object e) => debugPrint('[Settings] connectivity: $e'),
    );
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ChatHistoryRepository.changes.removeListener(_loadCounts);
    _moodLog.changes.removeListener(_loadCounts);
    _alarms.enabled.removeListener(_rebuild);
    _alarms.sound.removeListener(_rebuild);
    _alarms.vibrate.removeListener(_rebuild);
    _alarms.defaultSnooze.removeListener(_rebuild);
    _downloader.progress.removeListener(_onDownloadProgress);
    _netSub?.cancel();
    _configRetry?.cancel();
    super.dispose();
  }

  // Pagbalik galing sa phone Settings → i-check ulit ang permissions.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _loadSetup();
    _askServerAgain();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  // ───────────────────────── data ─────────────────────────

  Future<void> _load() async {
    try {
      await _alarms.loadPrefs();
      await _alarms.loadEnabled();
      final results = await Future.wait([
        _settings.getProfile(),
        _settings.getAllModels(),
        _settings.isLongTermMemoryOn(),
        _settings.isDeveloperUnlocked(),
        _settings.getActiveTier(),
        DeviceMemory.totalRamMb(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as UserProfile?;
        _models = results[1] as Map<ModelTier, ModelInfo>;
        _longTermMemory = results[2] as bool;
        _developer = results[3] as bool;
        _activeTier = results[4] as ModelTier;
        _ramMb = results[5] as int?;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Loading settings failed: $e');
      if (mounted) setState(() => _loading = false);
    }
    await Future.wait([_loadCounts(), _loadSetup(), _loadConfigs(), _loadFiles()]);
  }

  Future<void> _loadCounts() async {
    try {
      final chats = await _chats.messageCount();
      final week = await _moodLog.week();
      if (!mounted) return;
      setState(() {
        _chatCount = chats;
        _moodWeek = week;
      });
    } catch (e) {
      debugPrint('Loading chat/memory counts failed: $e');
    }
  }

  Future<void> _loadSetup() async {
    try {
      final s = await ReminderPermissions.instance.check();
      if (mounted) setState(() => _setup = s);
    } catch (e) {
      debugPrint('Checking reminder setup failed: $e');
    }
  }

  /// Estado ng mga model sa phone + alin ang pinili.
  Future<void> _loadModels() async {
    final models = await _settings.getAllModels();
    final active = await _settings.getActiveTier();
    if (!mounted) return;
    setState(() {
      _models = models;
      _activeTier = active;
    });
    await _loadFiles();
  }

  /// Kumpleto ba ang mga file ng bawat brain sa phone?
  Future<void> _loadFiles() async {
    final understands = await BrainBundle.understands();
    final missing = <ModelTier, int>{
      for (final tier in ModelTier.values)
        tier: _info(tier).isReady ? (await BrainBundle.missing(tier)).length : 0,
    };
    if (!mounted) return;
    setState(() {
      _understands = understands;
      _missing = missing;
    });
  }

  /// Listahan ng models sa Supabase (pangalan, size, min RAM). Kita na ang
  /// dalawang card bago pa ito sumagot. Kapag offline, hindi binubura ang dati.
  Future<void> _loadConfigs() async {
    if (_askingServer) return;
    _askingServer = true;
    _configRetry?.cancel();
    var configs = const <ModelConfig>[];
    try {
      configs = await ModelConfigService.fetchAll();
      debugPrint('[Settings] models sa server: ${configs.length}');
    } catch (e) {
      debugPrint('Loading brain info failed: $e');
    } finally {
      _askingServer = false;
    }
    if (!mounted) return;
    if (configs.isNotEmpty) {
      setState(() => _configs = {for (final c in configs) c.tier: c});
    } else if (_configs.isEmpty && _configTries < _configWaits.length) {
      _configRetry = Timer(Duration(seconds: _configWaits[_configTries++]), _loadConfigs);
    }
  }

  /// Nagka-internet, o bumalik sa app: magtanong ulit kung wala pang sagot.
  void _askServerAgain() {
    if (!mounted || _configs.isNotEmpty) return;
    _configTries = 0;
    _loadConfigs();
  }

  /// Patakbuhin ang [action]; kapag pumalya, error snackbar.
  Future<void> _save(Future<void> Function() action, {String? ok}) async {
    try {
      await action();
      if (ok != null && mounted) ZoeSnack.show(context, ok);
    } catch (e) {
      debugPrint('Saving setting failed: $e');
      if (mounted) ZoeSnack.show(context, "Couldn't save that setting.", error: true);
      _load();
    }
  }

  // ───────────────────────── Profile ─────────────────────────

  Future<void> _editName() async {
    final name = await showEditNameDialog(context, _profile?.name ?? '');
    if (name == null || name == _profile?.name || !mounted) return;
    await _save(() async {
      await _settings.setUserName(name);
      final profile = await _settings.getProfile();
      if (mounted) setState(() => _profile = profile);
    }, ok: 'Hi, $name! ✨');
  }

  // ───────────────────────── Zoe's Brain ─────────────────────────

  ModelInfo _info(ModelTier tier) => _models[tier] ?? ModelInfo.empty(tier);

  /// Pangalang pinapakita: galing sa Supabase, o fallback kapag offline.
  String _name(ModelTier tier) =>
      _configs[tier]?.displayName ?? AiConstants.fallbackName(tier);

  /// Ang model na talagang gamit ni Zoe: ang pinili kung ready,
  /// kung hindi ay ang isa pa kung ready. null = walang ready.
  ModelTier? get _inUse {
    if (_info(_activeTier).isReady) return _activeTier;
    final other = _activeTier.other;
    return _info(other).isReady ? other : null;
  }

  /// Hindi null = naka-lock ang card (kulang ang RAM, lumang app, o pinatay sa
  /// server). Kita pa rin ng user ang brain at ang dahilan.
  String? _lockedNote(ModelTier tier) => BrainBundle.lockedNote(
        tier,
        config: _configs[tier],
        answered: _configs.isNotEmpty,
        ramMb: _ramMb,
        appBuild: AppConfig.build,
        ready: _info(tier).isReady,
      );

  /// Bawat update ng ModelDownloader: i-refresh ang card; snackbar sa dulo.
  void _onDownloadProgress() {
    if (!mounted) return;
    final pr = _downloader.progress.value;
    setState(() {});
    switch (pr.phase) {
      case DownloadPhase.done:
        _loadModels();
        if (pr.filesLeft == 0) {
          ZoeSnack.show(context, '${_name(pr.tier)} is ready ✨');
        } else {
          ZoeSnack.show(context, "Zoe can chat now. One file didn't finish, so tap Retry on Wi-Fi.");
        }
      case DownloadPhase.failed:
        _loadModels();
        ZoeSnack.show(context, pr.message ?? 'Download failed', error: true);
      case DownloadPhase.cancelled:
        _loadModels();
        ZoeSnack.show(context, 'Download paused. Tap Resume anytime.');
      default:
        break;
    }
  }

  /// [Download] / [Resume]: iisang daan sa Settings at Zoe Chat.
  Future<void> _downloadModel(ModelTier tier) async {
    setState(() => _busy = true);
    try {
      await BrainDownloadFlow.start(context, tier);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// [Retry]: tapusin ang kulang na file (e5 / Zoe Voice).
  Future<void> _retryExtras(ModelTier tier) => BrainDownloadFlow.retry(context, tier);

  void _cancelDownload() => _downloader.cancel();

  /// [Update]: ikumpara ang naka-install sa active model sa Supabase.
  Future<void> _updateModel(ModelTier tier) async {
    if (_downloader.isRunning) {
      ZoeSnack.show(context, 'A download is already running. Please wait for it to finish.');
      return;
    }
    setState(() => _busy = true);
    try {
      final config = await _downloader.latestConfig(tier);
      if (!mounted) return;
      if (config == null) {
        ZoeSnack.show(context, "Couldn't check for updates. Try again later.", error: true);
        return;
      }
      if (config.version == _info(tier).version) {
        ZoeSnack.show(context, '${config.displayName} is up to date (v${config.version})');
        return;
      }
      final ok = await showZoeConfirm(
        context,
        title: 'Update to v${config.version}?',
        message: 'The new version (${BrainBundle.size(config.sizeBytes)}) will replace the old one. '
            'Wi-Fi is recommended.',
        confirm: 'Update',
      );
      if (!ok || !mounted) return;
      // deleteModel() ay lumilipat sa kabilang model kapag ito ang pinili;
      // ibalik ang pili para ito pa rin ang gamit pagkatapos ng update.
      final wasChosen = _activeTier == tier;
      await _settings.deleteModel(tier);
      if (wasChosen) await _settings.setActiveTier(tier);
      await _downloader.clearPartials(config.modelName);
      await _loadModels();
      _downloader.start(tier);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteModel(ModelTier tier) async {
    final name = _name(tier);
    final other = tier.other;
    final otherReady = _info(other).isReady;
    final String message;
    if (otherReady) {
      final switching =
          _inUse == tier ? 'Zoe will switch to ${_name(other)}. ' : '';
      message = '$name will be removed from this phone. $switching'
          'Your tasks, reminders and notes stay.';
    } else {
      message = "Zoe's brain will be removed from this phone. Her replies will be simpler "
          'until you download it again. Your tasks, reminders and notes stay.';
    }
    final ok = await showZoeConfirm(
      context,
      title: 'Delete $name?',
      message: message,
      confirm: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    var freed = 0;
    // .part ng model na ito lang ang buburahin.
    final fileName = _configs[tier]?.modelName ?? _info(tier).modelName;
    await _save(() async {
      freed = await _settings.deleteModel(tier);
      await _downloader.clearPartials(fileName);
      // Kasama ring binubura ang Zoe Voice (Plus), at ang e5 kapag wala nang
      // ibang brain sa phone (dati ay naiiwan ang 126 MB).
      freed += await BrainBundle.removeExtras(tier, otherInstalled: otherReady);
    });
    await _loadModels();
    if (!mounted) return;
    setState(() => _busy = false);
    ZoeSnack.show(context,
        freed > 0 ? 'Deleted. ${BrainBundle.size(freed)} freed' : '$name removed');
  }

  /// [Use]: piliin ang model na ito bilang gamit ni Zoe.
  Future<void> _useModel(ModelTier tier) async {
    if (!_info(tier).isReady) return;
    await _save(() => _settings.setActiveTier(tier),
        ok: 'Zoe is now using ${_name(tier)} ✨');
    await _loadModels();
  }

  // ───────────────────────── Reminders ─────────────────────────

  Future<void> _setRemindersOn(bool on) async {
    HapticFeedback.lightImpact();
    await _save(() => _alarms.setEnabled(on),
        ok: on ? 'Reminders are on' : 'Reminders are off. Nothing will ring.');
  }

  Future<void> _pickSound() async {
    final s = await showSoundPicker(context, _alarms.sound.value);
    if (s == null || s == _alarms.sound.value) return;
    await _save(() => _alarms.setSound(s), ok: 'Alarm sound: ${s.label}');
  }

  Future<void> _setVibrate(bool on) =>
      _save(() => _alarms.setVibrate(on), ok: on ? 'Vibration is on' : 'Vibration is off');

  Future<void> _pickSnooze() async {
    final m = await showSnoozePicker(context, _alarms.defaultSnooze.value);
    if (m == null || m == _alarms.defaultSnooze.value) return;
    await _save(() => _alarms.setDefaultSnooze(m), ok: 'Default snooze: $m minutes');
  }

  Future<void> _openReminderSetup() async {
    await context.push('/reminders/setup');
    await _loadSetup();
  }

  // ───────────────────────── Privacy & Memory ─────────────────────────

  Future<void> _clearChats() async {
    final ok = await showZoeConfirm(
      context,
      title: 'Clear chat history?',
      message: "All your chats with Zoe will be deleted. This can't be undone. "
          'Your tasks, reminders and notes stay.',
      confirm: 'Clear',
      danger: true,
    );
    if (!ok) return;
    await _save(_chats.clearAll, ok: 'Chat history cleared');
  }

  Future<void> _setLongTermMemory(bool on) async {
    setState(() => _longTermMemory = on);
    await _save(() => _settings.setLongTermMemory(on),
        ok: on ? 'Zoe will remember what you tell her' : "Zoe won't save new memories");
  }

  /// ON → magbibilang si Zoe. OFF → titigil at buburahin ang laman (may confirm).
  Future<void> _setMoodLog(bool on) async {
    if (!on) {
      final ok = await showZoeConfirm(
        context,
        title: 'Turn off the mood log?',
        message: 'Zoe will stop counting moods, and what she has now will be deleted. '
            'You can turn it back on anytime.',
        confirm: 'Turn off',
        danger: true,
      );
      if (!ok || !mounted) return;
    }
    await _save(() => _moodLog.setEnabled(on),
        ok: on ? 'Mood log is on. It stays on this phone.' : 'Mood log is off and cleared');
    if (mounted) setState(() {});
    await _loadCounts();
  }

  Future<void> _clearMoodLog() async {
    final ok = await showZoeConfirm(
      context,
      title: "Clear this week's mood?",
      message: "The moods counted in the last 7 days will be deleted. This can't be undone.",
      confirm: 'Clear',
      danger: true,
    );
    if (!ok) return;
    await _save(_moodLog.clearAll, ok: 'Mood log cleared');
  }

  /// Iisang "Delete all data" (DataWipe). Isang tanong lang —
  /// malinaw ang mabubura at hindi mababawi. Pagkatapos: dito pa rin sa app.
  Future<void> _wipeAll() async {
    final ok0 = await showZoeConfirm(
      context,
      title: 'Delete all data?',
      message: 'Your tasks, reminders, alarms, notes, chats, memories, moods and history '
          "will be deleted. This can't be undone.\n\n"
          "Zoe keeps your name, your settings and her downloaded brain.",
      confirm: 'Delete all',
      danger: true,
    );
    if (!ok0 || !mounted) return;

    setState(() => _busy = true);
    final ok = await DataWipe.instance.wipeAll();
    if (!mounted) return;
    setState(() => _busy = false);
    ZoeSnack.show(
      context,
      ok ? 'All data deleted. Fresh start 🌱' : "Couldn't delete everything. Please try again.",
      error: !ok,
    );
    await _load();
  }

  /// "Tired 2 · Stressed 1 · Happy 3"
  String _moodWeekSubtitle() {
    if (!_moodLog.enabled.value) return 'The mood log is off';
    if (_moodWeek.isEmpty) return 'Nothing in the last 7 days';
    const order = [
      (UserTone.tired, 'Tired'),
      (UserTone.stressed, 'Stressed'),
      (UserTone.sad, 'Sad'),
      (UserTone.upset, 'Upset'),
      (UserTone.worried, 'Worried'),
      (UserTone.happy, 'Happy'),
    ];
    return [
      for (final (tone, label) in order)
        if (_moodWeek.count(tone) > 0) '$label ${_moodWeek.count(tone)}',
    ].join(' · ');
  }

  // ───────────────────────── Appearance ─────────────────────────

  Future<void> _setDarkMode(bool on) async {
    // Buong app ang lilipat (ZoeApp ang nagre-rebuild).
    await _save(() => ZoeTheme.setDark(on));
  }

  // ───────────────────────── About / Developer ─────────────────────────

  Future<void> _tapVersion() async {
    if (_developer) {
      ZoeSnack.show(context, 'Developer options are already on');
      return;
    }
    _versionTaps++;
    final left = _tapsToUnlock - _versionTaps;
    if (left <= 0) {
      _versionTaps = 0;
      await _save(() => _settings.setDeveloperUnlocked(true), ok: 'Developer options are on');
      if (mounted) setState(() => _developer = true);
    } else if (left <= 3) {
      ZoeSnack.show(context, '$left more ${left == 1 ? 'tap' : 'taps'} to developer options');
    }
  }

  Future<void> _openDeveloper() async {
    final result = await context.push<String>('/settings/developer');
    if (result == 'hidden' && mounted) {
      setState(() => _developer = false);
      ZoeSnack.show(context, 'Developer options hidden');
    }
  }

  // ───────────────────────── UI ─────────────────────────

  String _setupSubtitle() {
    final s = _setup;
    if (s == null) return 'Checking…';
    if (s.allOk) return 'All set · ${s.readyCount} of ${s.items.length} ready';
    if (!s.criticalOk) return 'Needs setup. Reminders may not ring.';
    return '${s.readyCount} of ${s.items.length} ready · tap to finish';
  }

  Color? _setupColor() {
    final s = _setup;
    if (s == null) return null;
    if (s.allOk) return HomeColors.mint;
    return s.criticalOk ? HomeColors.amber : HomeColors.coral;
  }

  String _count(int n, String one, String many) => n == 0
      ? 'Empty'
      : '$n ${n == 1 ? one : many}';

  @override
  Widget build(BuildContext context) {
    final remindersOn = _alarms.enabled.value;
    final inUse = _inUse;
    final runningTier = _downloader.runningTier;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_darkMode ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: HomeColors.cream,
        body: SafeArea(
          bottom: false,
          child: _loading
              ? Center(child: CircularProgressIndicator(color: HomeColors.lavender))
              : RefreshIndicator(
                  color: HomeColors.lavender,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(ZoeSpace.screen, 12, ZoeSpace.screen, 32),
                    children: [
                      Semantics(header: true, child: Text('Settings', style: ZoeText.h1)),
                      const SizedBox(height: 12),

                      // 1. Profile
                      ProfileCard(
                        name: _profile?.name ?? '',
                        since: _profile?.createdAt,
                        onEdit: _editName,
                      ),

                      // 2. Zoe's Brain — laging kita ang dalawang card
                      const ZoeSection("Zoe's brain"),
                      for (final tier in ModelTier.values) ...[
                          if (tier != ModelTier.lite) const SizedBox(height: ZoeSpace.gap),
                          BrainCard(
                            tier: tier,
                            title: _name(tier),
                            description: _configs[tier]?.description ?? AiConstants.fallbackDescription(tier),
                            info: _info(tier),
                            progress: _downloader.progress.value,
                            busy: _busy,
                            active: inUse == tier,
                            lockedNote: _lockedNote(tier),
                            otherBusy: runningTier != null && runningTier != tier,
                            files: BrainBundle.files(
                              tier,
                              chatBytes: _info(tier).sizeBytes ?? _configs[tier]?.sizeBytes,
                              understands: _understands,
                            ),
                            filesLeft: _missing[tier] ?? 0,
                            onDownload: () => _downloadModel(tier),
                            onCancel: _cancelDownload,
                            onUpdate: () => _updateModel(tier),
                            onDelete: () => _deleteModel(tier),
                            onUse: () => _useModel(tier),
                            onRetry: () => _retryExtras(tier),
                          ),
                        ],

                      // 3. Reminders
                      const ZoeSection('Reminders'),
                      ZoeCardList(
                        children: [
                          SettingsRow.toggle(
                            icon: remindersOn
                                ? Icons.notifications_active_outlined
                                : Icons.notifications_off_outlined,
                            title: 'Reminders',
                            caption: remindersOn
                                ? 'Zoe will ring for your reminders'
                                : 'Off. No reminder will ring.',
                            value: remindersOn,
                            onChanged: _setRemindersOn,
                          ),
                          SettingsRow.nav(
                            icon: Icons.music_note_outlined,
                            title: 'Alarm sound',
                            caption: _alarms.sound.value.label,
                            onTap: _pickSound,
                          ),
                          SettingsRow.toggle(
                            icon: Icons.vibration_rounded,
                            title: 'Vibration',
                            caption: 'Vibrate while a reminder rings',
                            value: _alarms.vibrate.value,
                            onChanged: _setVibrate,
                          ),
                          SettingsRow.nav(
                            icon: Icons.snooze_rounded,
                            title: 'Default snooze',
                            caption: '${_alarms.defaultSnooze.value} minutes',
                            onTap: _pickSnooze,
                          ),
                          SettingsRow.nav(
                            icon: Icons.tune_rounded,
                            title: 'Reminder setup',
                            caption: _setupSubtitle(),
                            captionColor: _setupColor(),
                            onTap: _openReminderSetup,
                          ),
                        ],
                      ),

                      // 4. Privacy & Memory
                      const ZoeSection('Privacy & memory'),
                      const _PrivacyBanner(),
                      const SizedBox(height: ZoeSpace.gap),
                      ZoeCardList(
                        children: [
                          SettingsRow(
                            icon: Icons.forum_outlined,
                            title: 'Chat history',
                            caption: _count(_chatCount, 'message', 'messages'),
                            onTap: () => context.push('/settings/chat-history'),
                            trailing: _chatCount == 0 ? null : ZoeLink('Clear', onTap: _clearChats),
                          ),
                          SettingsRow.toggle(
                            icon: Icons.psychology_outlined,
                            title: 'Long-term memory',
                            // Auto-save: natututunan ni Zoe ang sinasabi mo (walang tanong).
                            // Hindi ipinapakita ang listahan ng memories — ON/OFF lang.
                            caption: _longTermMemory
                                ? 'Zoe remembers what you tell her'
                                : "Zoe won't save new memories",
                            value: _longTermMemory,
                            onChanged: _setLongTermMemory,
                          ),
                          SettingsRow.toggle(
                            icon: Icons.insights_outlined,
                            title: 'Mood log',
                            caption: _moodLog.enabled.value
                                ? 'Counts moods like tired or stressed. Clears after 7 days.'
                                : "Off. Zoe isn't counting moods.",
                            value: _moodLog.enabled.value,
                            onChanged: _setMoodLog,
                          ),
                          SettingsRow(
                            icon: Icons.calendar_view_week_outlined,
                            title: "This week's mood",
                            caption: _moodWeekSubtitle(),
                            trailing: _moodWeek.isEmpty ? null : ZoeLink('Clear', onTap: _clearMoodLog),
                          ),
                        ],
                      ),
                      const SizedBox(height: ZoeSpace.gap),
                      // Hiwalay na card para hindi mapindot nang di sinasadya.
                      ZoeCardList(
                        children: [
                          SettingsRow(
                            icon: Icons.delete_forever_outlined,
                            iconColor: HomeColors.coral,
                            title: 'Delete all data',
                            caption: "Keeps your name, settings and Zoe's brain.",
                            trailing: ZoeButton.small(
                              label: 'Delete',
                              kind: ZoeButtonKind.danger,
                              onTap: _busy ? null : _wipeAll,
                            ),
                          ),
                        ],
                      ),

                      // 5. Appearance
                      const ZoeSection('Appearance'),
                      ZoeCardList(
                        children: [
                          SettingsRow.toggle(
                            icon: Icons.dark_mode_outlined,
                            title: 'Dark mode',
                            caption: 'Easier on the eyes at night',
                            value: _darkMode,
                            onChanged: _setDarkMode,
                          ),
                        ],
                      ),

                      // 6. About (+ 7. Developer kapag na-unlock)
                      const ZoeSection('About'),
                      ZoeCardList(
                        children: [
                          SettingsRow(
                            icon: Icons.info_outline_rounded,
                            title: 'App version',
                            caption: '${AppConfig.version} (build ${AppConfig.build})',
                            onTap: AppConfig.devTools ? _tapVersion : null,
                          ),
                          SettingsRow(
                            icon: Icons.favorite_outline_rounded,
                            title: AppConfig.appName,
                            caption: 'Made by ${AppConfig.company}',
                          ),
                          SettingsRow.nav(
                            icon: Icons.shield_outlined,
                            title: 'Terms & privacy',
                            caption: 'How Zoe keeps your data safe',
                            onTap: () => showPolicySheet(context),
                          ),
                          if (AppConfig.devTools && _developer)
                            SettingsRow.nav(
                              icon: Icons.build_outlined,
                              iconColor: HomeColors.amber,
                              title: 'Developer',
                              caption: 'Alarm check and debug tools',
                              onTap: _openDeveloper,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// "Your data stays on this phone" — tapat: may exception ang Report.
class _PrivacyBanner extends StatelessWidget {
  const _PrivacyBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: ZoeBox.tint(HomeColors.mintLight),
        child: Row(
          children: [
            const Icon(Icons.lock_outline_rounded, color: HomeColors.mint, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your data stays on this phone', style: ZoeText.title),
                  const SizedBox(height: 2),
                  Text('No account. A reply is sent only if you choose to report it.', style: ZoeText.caption),
                ],
              ),
            ),
          ],
        ),
      );
}