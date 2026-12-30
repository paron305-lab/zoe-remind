import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/ai/model_manager/brain_bundle.dart';
import 'package:zoe_remind/core/constants/model_tier.dart';
import 'package:zoe_remind/core/constants/policy.dart';
import 'package:zoe_remind/core/theme/app_shadows.dart';
import 'package:zoe_remind/core/theme/colors.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/onboarding/controllers/onboarding_permissions.dart';
import 'package:zoe_remind/features/onboarding/models/onboarding_result.dart';
import 'package:zoe_remind/features/onboarding/widgets/floating_logo.dart';
import 'package:zoe_remind/features/onboarding/widgets/onboarding_background.dart';
import 'package:zoe_remind/features/onboarding/widgets/page_dots.dart';
import 'package:zoe_remind/features/onboarding/widgets/permissions_page.dart';
import 'package:zoe_remind/features/onboarding/widgets/profile_page.dart';
import 'package:zoe_remind/features/onboarding/widgets/welcome_page.dart';

/// First-launch flow:
/// Welcome → Permissions + AI choice → Profile (name, age, policy).
///
/// Steps move only by buttons (no swiping), so nothing can be skipped.
/// Android back goes to the previous step.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
    this.permissions = const OnboardingPermissions(),
  });

  /// Called once, with what the user chose. Save it and go to Home.
  final ValueChanged<OnboardingResult> onFinish;
  final OnboardingPermissions permissions;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 3;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  late final AppLifecycleListener _lifecycle;

  int _page = 0;
  bool _notificationsGranted = false;
  bool _exactAlarmGranted = false;
  bool _downloadModel = false;
  bool _policyAccepted = false;
  bool _finished = false;

  /// Laki ng Zoe Lite sa phone na ito (Qwen + e5 kung kaya).
  int _brainBytes = BrainBundle.total(BrainBundle.files(ModelTier.lite, understands: true));

  @override
  void initState() {
    super.initState();
    // Exact alarms are granted in system Settings; re-check on return.
    _lifecycle = AppLifecycleListener(onResume: _refreshPermissions);
    _refreshPermissions();
    _loadBrainSize();
    _nameController.addListener(_onFormChanged);
    _ageController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadBrainSize() async {
    final understands = await BrainBundle.understands();
    if (!mounted) return;
    setState(() {
      _brainBytes = BrainBundle.total(BrainBundle.files(ModelTier.lite, understands: understands));
    });
  }

  // ---------- Profile validation ----------

  void _onFormChanged() => setState(() {});

  String get _name => _nameController.text.trim();
  int? get _age => int.tryParse(_ageController.text);

  /// Shown under the age field. Null = no error (or not typed yet).
  String? get _ageError {
    if (_ageController.text.isEmpty) return null;
    final age = _age;
    if (age == null || age < 1 || age > ZoePolicy.maxAge) {
      return 'Please enter a valid age.';
    }
    if (age < ZoePolicy.minAge) {
      return 'You need to be at least ${ZoePolicy.minAge} to use Zoe.';
    }
    return null;
  }

  bool get _profileValid =>
      _name.isNotEmpty &&
      _ageController.text.isNotEmpty &&
      _ageError == null &&
      _policyAccepted;

  // ---------- Permissions ----------

  Future<void> _refreshPermissions() async {
    final notifications = await widget.permissions.notificationsGranted();
    final exactAlarm = await widget.permissions.exactAlarmGranted();
    if (!mounted) return;
    setState(() {
      _notificationsGranted = notifications;
      _exactAlarmGranted = exactAlarm;
    });
  }

  Future<void> _requestNotifications() async {
    final granted = await widget.permissions.requestNotifications();
    if (mounted) setState(() => _notificationsGranted = granted);
  }

  Future<void> _requestExactAlarm() async {
    final granted = await widget.permissions.requestExactAlarm();
    if (mounted) setState(() => _exactAlarmGranted = granted);
  }

  // ---------- Navigation ----------

  void _goTo(int page) {
    if (page < 0 || page >= _pageCount) return;
    FocusManager.instance.primaryFocus?.unfocus(); // close the keyboard
    setState(() => _page = page);
  }

  /// Both AI buttons record the choice, then go to the profile step.
  void _chooseDownload(bool download) {
    _downloadModel = download;
    _goTo(2);
  }

  void _finish() {
    if (_finished || !_profileValid) return; // ignore double taps
    _finished = true;
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onFinish(
      OnboardingResult(
        downloadModel: _downloadModel,
        name: _name,
        age: _age!,
        policyVersion: ZoePolicy.version,
      ),
    );
  }

  Widget _content() => switch (_page) {
        0 => const WelcomePage(),
        1 => PermissionsPage(
            notificationsGranted: _notificationsGranted,
            exactAlarmGranted: _exactAlarmGranted,
            showExactAlarm: widget.permissions.isAndroid,
            onAllowNotifications: _requestNotifications,
            onAllowExactAlarm: _requestExactAlarm,
          ),
        _ => ProfilePage(
            nameController: _nameController,
            ageController: _ageController,
            ageError: _ageError,
            policyAccepted: _policyAccepted,
            onPolicyChanged: (v) => setState(() => _policyAccepted = v),
          ),
      };

  List<Widget> _buttons() => switch (_page) {
        0 => [
            ZoeButton(label: 'Get started', onTap: () => _goTo(1)),
            const SizedBox(height: 16),
          ],
        1 => [
            ZoeButton(label: 'Get my brain ready', icon: Icons.download_rounded, onTap: () => _chooseDownload(true)),
            const SizedBox(height: 6),
            Text('${BrainBundle.size(_brainBytes)} · Wi-Fi recommended',
                textAlign: TextAlign.center, style: ZoeText.caption),
            ZoeButton(label: 'Maybe later', kind: ZoeButtonKind.text, onTap: () => _chooseDownload(false)),
          ],
        _ => [
            ZoeButton(label: 'Start using Zoe', onTap: _profileValid ? _finish : null),
            ZoeButton(label: 'Back', kind: ZoeButtonKind.text, onTap: () => _goTo(1)),
          ],
      };

  @override
  Widget build(BuildContext context) {
    // Habang nagta-type: tago si Zoe at ang mga tuldok, para may lugar ang form.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: PopScope(
        canPop: _page == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _goTo(_page - 1);
        },
        child: Scaffold(
          backgroundColor: ZoeColors.lavender,
          body: OnboardingBackground(
            child: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  children: [
                    Expanded(child: typing ? const SizedBox() : _Hero(size: _page == 0 ? 256 : 158)),
                    // Hindi lalampas ang sheet: may natitira para kay Zoe, at
                    // puwedeng i-scroll ang laman kapag maliit ang phone.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight - (typing ? 8 : 96)),
                      child: _sheet(typing),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet(bool typing) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: HomeColors.cream,
          borderRadius: ZoeRadius.sheet,
          boxShadow: ZoeShadow.sheet,
        ),
        child: SafeArea(
          top: false,
          child: AnimatedSize(
            duration: ZoeMotion.sheet,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    key: ValueKey(_page),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                    child: _content(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!typing) ...[
                        PageDots(count: _pageCount, index: _page),
                        const SizedBox(height: 14),
                      ],
                      ..._buttons(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Si Zoe sa loob ng malabong bilog; lumiliit kapag kulang ang lugar.
class _Hero extends StatelessWidget {
  final double size;
  const _Hero({required this.size});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.55), shape: BoxShape.circle),
              child: FloatingLogo(size: size * 0.74),
            ),
          ),
        ),
      );
}