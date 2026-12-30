import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zoe_remind/ai/model_manager/brain_auto_download.dart';
import 'package:zoe_remind/core/widgets/zoe_bottom_nav.dart';
import 'package:zoe_remind/database/repositories/settings_repository.dart';
import 'package:zoe_remind/features/chat/models/chat_drafts.dart';
import 'package:zoe_remind/features/chat/screens/zoe_chat_screen.dart';
import 'package:zoe_remind/features/home/screens/home_screen.dart';
import 'package:zoe_remind/features/notes/screens/note_editor_screen.dart';
import 'package:zoe_remind/features/notes/screens/notes_screen.dart';
import 'package:zoe_remind/features/onboarding/screens/onboarding_screen.dart';
import 'package:zoe_remind/features/reminders/screens/reminder_form_screen.dart';
import 'package:zoe_remind/features/reminders/screens/reminder_ringing_screen.dart';
import 'package:zoe_remind/features/reminders/screens/reminder_setup_screen.dart';
import 'package:zoe_remind/features/settings/screens/chat_history_screen.dart';
import 'package:zoe_remind/features/settings/screens/developer_screen.dart';
import 'package:zoe_remind/features/settings/screens/settings_screen.dart';
import 'package:zoe_remind/features/statistics/screens/history_statistics_screen.dart';
import 'package:zoe_remind/features/tasks/screens/task_form_screen.dart';
import 'package:zoe_remind/features/tasks/screens/tasks_screen.dart';

/// True once onboarding is saved. Set in main.dart at startup;
/// the router listens to it and moves the user automatically.
final onboardingDone = ValueNotifier<bool>(false);

final _settings = SettingsRepository();

final appRouter = GoRouter(
  initialLocation: '/home',
  refreshListenable: onboardingDone,

  // New user → /onboarding. Finished user → never sees onboarding again.
  redirect: (context, state) {
    final atOnboarding = state.matchedLocation == '/onboarding';
    if (!onboardingDone.value) return atOnboarding ? null : '/onboarding';
    if (atOnboarding) return '/home';
    return null;
  },

  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => OnboardingScreen(
        onFinish: (result) async {
          try {
            await _settings.completeOnboarding(result);
          } catch (e) {
            // If saving fails, onboarding simply shows again next launch.
            debugPrint('Saving onboarding failed: $e');
          }
          onboardingDone.value = true; // redirect sends the user to /home
          // "Get my brain ready" → magsisimula na agad (sa Wi-Fi lang).
          if (result.downloadModel) BrainAutoDownload.instance.check(now: true);
        },
      ),
    ),

    // New / Edit Reminder — outside the shell → full screen, no bottom nav.
    // From the Home + button:   context.push('/reminders/new')
    // Tapping a reminder:       context.push('/reminders/edit/<id>')
    // Zoe chat card [Edit]:     context.push('/reminders/new', extra: ReminderDraft(...))
    GoRoute(
      path: '/reminders/new',
      builder: (context, state) {
        final extra = state.extra;
        return ReminderFormScreen(draft: extra is ReminderDraft ? extra : null);
      },
    ),
    GoRoute(
      path: '/reminders/edit/:id',
      // ?view=1 → read-only (history 🔒)
      builder: (context, state) => ReminderFormScreen(
        reminderId: int.tryParse(state.pathParameters['id'] ?? ''),
        readOnly: state.uri.queryParameters['view'] == '1',
      ),
    ),

    // Ringing reminder — full screen, no bottom nav.
    // Opened automatically by ReminderAlarmService when an alarm rings.
    GoRoute(
      path: '/ringing',
      redirect: (context, state) =>
          state.extra is AlarmSettings ? null : '/home', // walang alarm → Home
      builder: (context, state) =>
          ReminderRingingScreen(alarm: state.extra! as AlarmSettings),
    ),

    // New / Edit Task — also full screen, no bottom nav.
    // From the Tasks + button: context.push('/tasks/new')
    // Tapping a task:          context.push('/tasks/edit/<id>')
    // Zoe chat card [Edit]:    context.push('/tasks/new', extra: TaskDraft(...))
    GoRoute(
      path: '/tasks/new',
      builder: (context, state) {
        final extra = state.extra;
        return TaskFormScreen(draft: extra is TaskDraft ? extra : null);
      },
    ),
    GoRoute(
      path: '/tasks/edit/:id',
      builder: (context, state) =>
          TaskFormScreen(taskId: int.tryParse(state.pathParameters['id'] ?? '')),
    ),

    // New / Edit Note — full screen, no bottom nav.
    // From the Notes + button: context.push('/notes/new')
    // Tapping a note:          context.push('/notes/edit/<id>')
    GoRoute(
      path: '/notes/new',
      builder: (context, state) => const NoteEditorScreen(),
    ),
    GoRoute(
      path: '/notes/edit/:id',
      builder: (context, state) =>
          NoteEditorScreen(noteId: int.tryParse(state.pathParameters['id'] ?? '')),
    ),

    // Settings sub-screens — full screen, no bottom nav.
    GoRoute(
      path: '/reminders/setup',
      builder: (context, state) => const ReminderSetupScreen(),
    ),
    GoRoute(
      path: '/settings/chat-history',
      builder: (context, state) => const ChatHistoryScreen(),
    ),
    GoRoute(
      path: '/settings/chat-history/:id',
      builder: (context, state) => ChatConversationScreen(
        conversationId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/settings/developer',
      builder: (context, state) => const DeveloperScreen(),
    ),

    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        // No SafeArea here — each screen handles its own top inset,
        // so Home's gradient can sit behind the status bar.
        body: shell,
        bottomNavigationBar: ZoeBottomNav(
          currentIndex: shell.currentIndex,
          onTap: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      // Order MUST match ZoeBottomNav: Home, Zoe, Tasks, Notes, Settings
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/home',
            builder: (c, s) => const HomeScreen(),
            // "See all" sa Home → /home/history (nasa loob ng shell,
            // kaya nandoon pa rin ang bottom nav at naka-highlight ang Home).
            routes: [
              GoRoute(
                path: 'history',
                builder: (c, s) => const HistoryStatisticsScreen(),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [GoRoute(path: '/chat', builder: (c, s) => const ZoeChatScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/tasks', builder: (c, s) => const TasksScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/notes', builder: (c, s) => const NotesScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen())]),
      ],
    ),
  ],
);