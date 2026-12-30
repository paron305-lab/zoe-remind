import 'package:flutter/material.dart';
import 'package:zoe_remind/core/constants/zoe_language.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/features/companion/controllers/zoe_lines.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/home/widgets/zoe_avatar.dart';

/// Header ng Home: bati, "Hi, Aaron", bell, at isang linya ni Zoe.
/// English lagi (UI ito, hindi usapan sa chat).
class HomeHeader extends StatelessWidget {
  final String userName;
  final int total;
  final int done;

  /// Ilang reminder ngayong araw ang Missed (para sa gentle na linya).
  final int missed;

  /// Mood ni Zoe ngayon (MoodNow): gentle kapag may na-miss, proud kapag tapos
  /// lahat, tahimik sa gabi.
  final MoodState mood;

  final VoidCallback? onBellTap;

  /// Naka-ON ba ang reminders (green bell) o OFF (gray bell).
  final bool remindersOn;

  /// Para sa test: pwedeng ipasa ang oras imbes na DateTime.now().
  final DateTime? now;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.total,
    required this.done,
    this.missed = 0,
    this.mood = MoodState.content,
    this.onBellTap,
    this.remindersOn = true,
    this.now,
  });

  static const _lang = ZoeLanguage.english;

  String _greeting() => ZoeLines.stable(_lang, ZoeLines.homeGreetingFor((now ?? DateTime.now()).hour));

  /// "Free day today!" / "You have 3 things today!"
  String _title() => total == 0
      ? ZoeLines.stable(_lang, ZoeSituation.homeFreeDay)
      : ZoeLines.stable(_lang, ZoeSituation.homeHasItems, {'count': '$total', 's': total == 1 ? '' : 's'});

  /// Ayon sa progress ng araw at sa mood ni Zoe.
  String _subtitle() {
    final situation = ZoeLines.homeBannerFor(total: total, done: done, missed: missed, mood: mood);
    if (situation == ZoeSituation.homeFreeDay) return 'Tap + to plan something.';
    // stable = laging parehong linya kaya hindi kumikislap kapag nag-rebuild.
    return ZoeLines.stable(_lang, situation, {'done': '$done'});
  }

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    return Container(
      width: double.infinity,
      // Malaki ang ibaba: doon pumapatong ang board.
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 12, 52),
      decoration: const BoxDecoration(gradient: HomeColors.headerGradient, borderRadius: ZoeRadius.header),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting(), style: ZoeText.label.copyWith(color: white)),
                    Text(
                      'Hi, $userName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ZoeText.display.copyWith(color: white),
                    ),
                  ],
                ),
              ),
              ZoeIconButton(
                icon: remindersOn ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                label: remindersOn ? 'Reminders are on. Tap to turn off' : 'Reminders are off. Tap to turn on',
                onTap: onBellTap,
                color: white,
                fill: remindersOn ? HomeColors.mint : _offGray,
                border: Border.all(color: white.withValues(alpha: 0.6), width: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: white.withValues(alpha: 0.9), shape: BoxShape.circle),
                child: const Center(child: ZoeAvatar(size: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_title(), style: ZoeText.title.copyWith(color: white)),
                    Text(_subtitle(), style: ZoeText.label.copyWith(color: white, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ],
      ),
    );
  }

  static const _offGray = Color(0xFF9E9CAE);
}