/// Isang bahagi ng Terms & Privacy Policy sa loob ng app.
class PolicySection {
  const PolicySection(this.title, this.body);

  final String title;
  final String body;
}

/// Terms & Privacy Policy ni Zoe. Lumalabas sa onboarding at sa Settings.
///
/// PAALALA: dapat tugma ito sa TOTOONG ginagawa ng app, sa privacy policy na
/// nasa web, at sa Data safety form ng Play Store. Kapag may bagong
/// ipinapadala ang app (tingnan ang lib/supabase/), baguhin muna ito.
class ZoePolicy {
  ZoePolicy._();

  /// Palitan tuwing nagbabago ang teksto. Naka-save sa database kung aling
  /// bersyon ang sinang-ayunan ng gumagamit.
  static const version = '2026-12-29';

  static const minAge = 13;
  static const maxAge = 120;

  /// ILAGAY ANG EMAIL NA PARA SA MGA GUMAGAMIT bago mag-release (hal. support
  /// email ng Brixen AI). Habang walang laman, hindi lumalabas ang "Contact us".
  static const contactEmail = '';

  static const sections = [
    PolicySection(
      'The short version',
      'Zoe-Remind is made by Brixen AI. There is no account, no ads and no tracking. '
          'What you write stays on this phone. The only exception is an AI reply that you '
          'choose to report.',
    ),
    PolicySection(
      'What stays on this phone',
      'Your name, age, tasks, reminders, notes, chats, memories, mood log and settings are '
          "saved in Zoe's database on this phone. Brixen AI can't see them. "
          'The mood log only counts moods and clears after 7 days.',
    ),
    PolicySection(
      'When you report a reply',
      'If you tap Report and then Send, these are sent to Brixen AI: your message, '
          "Zoe's reply, the reason you picked, your optional note, the AI model, the app version "
          'and the language. Your name, age and other chats are not included. '
          'If you are offline, the report waits on this phone and is sent later. '
          'Reports are used only to make Zoe safer and more accurate.',
    ),
    PolicySection(
      'When Zoe uses the internet',
      'Zoe goes online to check which AI model to use, to download it, and to send a report '
          'you chose to send. As with any internet connection, the services that host these '
          '(Supabase and Hugging Face) can see your IP address. Your chats, notes and reminders are '
          'not part of these requests.',
    ),
    PolicySection(
      'Permissions',
      'Notifications, exact alarms, full-screen alerts, display over other apps and battery '
          "settings are used only so your reminders ring on time. You can turn them off in your "
          "phone's settings, but reminders may then be late or silent.",
    ),
    PolicySection(
      'Deleting your data',
      'Settings › Delete all data removes your tasks, reminders, notes, chats, memories, moods '
          'and history, and any report still waiting to be sent. Uninstalling the app removes '
          "everything. Reports already sent don't carry your name, so they can't be traced back "
          'to you.',
    ),
    PolicySection(
      'AI can be wrong',
      "Zoe's replies are made by an AI on your phone and may be wrong. Check anything important "
          'yourself. Zoe is not a doctor, a therapist or an emergency service. In an emergency, '
          'call your local emergency number.',
    ),
    PolicySection(
      'Using Zoe',
      'You need to be at least $minAge years old. Reminders depend on your phone being on, charged '
          "and allowed to ring, so don't rely on Zoe alone for medicine or anything critical. "
          'Zoe is provided as is.',
    ),
    PolicySection(
      'Changes',
      'If this policy changes, the new text appears here with a new version date.',
    ),
    if (contactEmail != '')
      PolicySection('Contact us', 'Questions about privacy? Email $contactEmail.'),
  ];
}