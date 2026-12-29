import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/abuse_check.dart';
import '../theme/app_theme.dart';

/// Shows the resident what the abuse check found, with the sentences it is
/// about. For a warning they choose between editing and keeping the message;
/// a refused one can only be edited, and says who to write to if the check got
/// it wrong. Returns true only when they chose to keep it: closing the dialog
/// any other way means going back to the text.
Future<bool> showAbuseCheck(BuildContext context, AbuseCheck check) async {
  final refused = check.outcome == AbuseOutcome.refuse;
  final keep = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(refused ? 'Please change your message' : 'Before you continue'),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(check.message),
            for (final sentence in check.flagged) ...[const SizedBox(height: 12), _Quoted(sentence)],
            if (refused) ...[
              const SizedBox(height: 16),
              Text(
                'Our automatic check can be wrong. If you think it is, email $privacyContactEmail.',
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (!refused)
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Keep it as it is')),
        FilledButton(
          // The app's buttons are as wide as they can be, which would put this one on a line of its own.
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Edit my message'),
        ),
      ],
    ),
  );
  return keep ?? false;
}

/// A sentence from the resident's own text, set apart from ours.
class _Quoted extends StatelessWidget {
  const _Quoted(this.sentence);

  final String sentence;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.mist,
        border: Border(left: BorderSide(color: AppColors.primaryGreen, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text('“$sentence”', maxLines: 4, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
