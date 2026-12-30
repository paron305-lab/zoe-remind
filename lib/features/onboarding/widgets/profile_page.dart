import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zoe_remind/core/constants/policy.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/core/widgets/zoe_switch.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/onboarding/widgets/onboarding_note.dart';

/// Hakbang 3 — pangalan, edad, at pagsang-ayon sa Terms & Privacy Policy.
/// Nasa OnboardingScreen ang mga controller para hindi mawala ang na-type
/// kapag bumalik.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.nameController,
    required this.ageController,
    required this.ageError,
    required this.policyAccepted,
    required this.onPolicyChanged,
  });

  final TextEditingController nameController;
  final TextEditingController ageController;
  final String? ageError;
  final bool policyAccepted;
  final ValueChanged<bool> onPolicyChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: OnboardingTitle("Let's get to know you", 'So I can greet you properly.')),
          const ZoeFieldLabel('Your name', top: 14),
          ZoeField(
            controller: nameController,
            hint: 'e.g. Juan',
            capitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            formatters: [LengthLimitingTextInputFormatter(40)],
          ),
          const ZoeFieldLabel('Your age', top: 12),
          ZoeField(
            controller: ageController,
            hint: 'e.g. 24',
            errorText: ageError,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          ),
          const SizedBox(height: 6),
          // 48 ang napipindot sa kahon; iniusog para pantay sa gilid ng mga field.
          Transform.translate(
            offset: const Offset(-(ZoeSize.tap - ZoeSize.check) / 2, 0),
            child: Row(
              children: [
                ZoeCheck(
                  value: policyAccepted,
                  onChanged: onPolicyChanged,
                  label: "I agree to Zoe's Terms & Privacy Policy",
                ),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ExcludeSemantics(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPolicyChanged(!policyAccepted),
                          child: Text("I agree to Zoe's ", style: ZoeText.label.copyWith(fontWeight: FontWeight.w400)),
                        ),
                      ),
                      ZoeLink('Terms & Privacy Policy', onTap: () => showPolicySheet(context)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          const OnboardingNote('Saved only on this phone.'),
        ],
      );
}

/// Buong teksto ng policy (ZoePolicy). Gamit din sa Settings.
void showPolicySheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: HomeColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: ZoeRadius.sheet),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scroll) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              children: [
                Semantics(header: true, child: Text('Terms & Privacy Policy', style: ZoeText.h1)),
                Text('Version ${ZoePolicy.version}', style: ZoeText.caption),
                for (final section in ZoePolicy.sections) ...[
                  const SizedBox(height: 16),
                  Semantics(header: true, child: Text(section.title, style: ZoeText.title)),
                  const SizedBox(height: 4),
                  Text(section.body, style: ZoeText.body.copyWith(height: 1.5)),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: ZoeButton(label: 'Got it', onTap: () => Navigator.of(context).pop()),
            ),
          ),
        ],
      ),
    ),
  );
}