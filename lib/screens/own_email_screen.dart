import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/check_and_continue.dart';
import '../widgets/email_editor.dart';
import '../widgets/step_page.dart';

/// Step 1, for an email in the resident's own words: their subject and
/// message, and a name for the sign-off. It is where to say what the issues
/// do not cover, including views that differ from them. Nothing here
/// needs the area, and there is no footer: nothing started from a template.
class OwnEmailScreen extends StatelessWidget {
  const OwnEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StepPage(
      step: 1,
      label: 'Write your message',
      action: const CheckAndContinue(),
      children: [
        Text(
          'Say what you think in your own words, including views the issues do not cover.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
        ),
        const SizedBox(height: 16),
        const EmailEditor(),
        const SizedBox(height: 16),
      ],
    );
  }
}
