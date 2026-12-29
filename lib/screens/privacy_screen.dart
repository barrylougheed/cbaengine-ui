import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/content_list.dart';

/// The privacy notice (GDPR Articles 12–14), linked from the home screen
/// and from the consent line above Review's "Connect email and send" button.
///
/// Written to describe the service as it will run at go-live. A few
/// statements depend on work still on CBA/TODO.md — deleting message text
/// once sent, and the monitoring mailbox's move to Google Workspace with a
/// 60-day retention rule — and the contact address is a placeholder.
/// Review the whole notice against reality before launch.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const _sections = <(String, List<String>)>[
    (
      'Who is responsible',
      [
        'CBAEngine is responsible for your information (the "data controller"). For any question or '
            'request about your data, email $privacyContactEmail.',
      ],
    ),
    (
      'Finding your area',
      [
        'If you use "Find your area", the town, village or suburb you type is sent to our server to find '
            'the matching area. It is not stored and not kept in our logs, and it is not shared. Please type '
            'only a place name, not your full address.',
      ],
    ),
    (
      'Checking for abuse',
      [
        'When you finish writing, your message and your name are sent to our server, where an automatic '
            'check looks for insults and threats. The check runs on our own server: it does not pass your '
            'message to anyone else, and it does not store or log it.',
        'If part of your message may be abusive, we show you which part, and you can change it or keep it. If '
            'part of it reads as a threat of violence, you have to change it before you can send it. The check '
            'can be wrong: to have a person look at it, email $privacyContactEmail. We count how often this '
            'happens, but not who it happened to.',
      ],
    ),
    (
      'What happens when you send a message',
      [
        'Your message is sent from your own email account to each councillor for the area you chose, '
            'as a separate email to each one. Each starts with the councillor\'s name and ends with the name '
            'you typed. If you started from a topic, the email says so at the end.',
        'You are copied on every email, and so is CBAEngine\'s monitoring mailbox. Councillors can see '
            'both addresses, and their replies go to both.',
        'We use the monitoring mailbox only to see whether and when councillors reply.',
      ],
    ),
    (
      'What we keep, and for how long',
      [
        'Your email address, the area and topics you chose, which councillors were emailed, when, and '
            'whether they replied: 400 days. After that we keep only anonymous totals, plus an archive copy '
            'without your message for 90 more days, which is then deleted.',
        'We also count how many messages each email address has sent, to see how many people use CBAEngine '
            'and how often. Only the CBAEngine team sees this count, it covers the same 400 days, and it is '
            'not shared. It never includes what you wrote, your topics or which councillors you contacted.',
        'The text of your message and the name you sign it with: deleted from our systems as soon as it has '
            'been sent. The subject line is '
            'kept a little longer, until our next check for replies (usually within a week), because it is '
            'used to recognise our copy of your email. Copies in the monitoring mailbox are deleted after '
            '60 days.',
        'The copies you and the councillors receive stay in your and their own mailboxes, which we don\'t '
            'control.',
      ],
    ),
    (
      'Sensitive information',
      [
        'Messages about health, housing or other personal matters, and any political views you express, '
            'can be sensitive. By pressing "Connect email and send", you give your explicit consent for us '
            'to process your message to send it and to track replies. Please include only the personal '
            'detail you need to.',
      ],
    ),
    (
      'Your email connection',
      [
        'When you connect your email, Google or Microsoft asks you to let CBAEngine send email on your '
            'behalf. That is the only permission we ask for: we cannot read your inbox. The connection is '
            'used to send this one message and expires after 5 minutes.',
      ],
    ),
    (
      'Why we are allowed to use your information',
      [
        'Sending your message: because you asked us to.',
        'Sensitive information in your message: your explicit consent.',
        'Limiting each email address to one message a day, checking messages for abuse and threats, and '
            'measuring how councillors respond: our legitimate interests in preventing abuse and in holding '
            'elected representatives to account.',
      ],
    ),
    (
      'Who else handles your information',
      [
        'Your email provider (Google or Microsoft), which sends your message.',
        'Google, which hosts our monitoring mailbox under a data processing agreement.',
        'Our hosting provider, which runs the CBAEngine service.',
      ],
    ),
    (
      'Councillors',
      [
        'We record which councillors reply to residents\' emails and how quickly, and we publish '
            'councillors\' response rates. They count only email replies that reach our monitoring mailbox, '
            'so a reply by phone or from a different address isn\'t counted.',
        'Councillors\' names, parties and official email addresses come from their councils\' public '
            'listings. Councillors can email $privacyContactEmail to query their figures or object.',
      ],
    ),
    (
      'Your device',
      [
        'While you connect your email, your draft and a one-time security code are saved in your browser, '
            'only so they survive the sign-in page. They are cleared once your message is sent.',
      ],
    ),
    (
      'Your rights',
      [
        'You can ask for a copy of the information we hold about you, ask us to correct or erase it, '
            'object to how we use it, or withdraw your consent, by emailing $privacyContactEmail. Erasing '
            'removes your email address and message from our records; anonymous totals are kept.',
        'You can also complain to Ireland\'s Data Protection Commission at www.dataprotection.ie.',
      ],
    ),
    ('Age', ['CBAEngine is for people aged 16 and over.']),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Set as an article: a page heading, an introduction, then each section
    // under its own heading, in the same reading column as the rest of the flow.
    return Scaffold(
      appBar: const AppHeader(),
      body: SafeArea(
        child: ContentList(
          verticalPadding: 32,
          // Without the link to this page.
          footer: const AppFooter(showPrivacyLink: false),
          children: [
            Text('Privacy notice', style: textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(
              'CBAEngine helps you email your local councillors, and measures how often councillors reply. '
              'This notice explains what happens to your information.',
              style: textTheme.bodyLarge?.copyWith(color: AppColors.mutedText),
            ),
            for (final (heading, paragraphs) in _sections) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 24),
              Text(heading, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              for (final paragraph in paragraphs) ...[
                const SizedBox(height: 8),
                Text(paragraph, style: textTheme.bodyMedium),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
