import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api/api_exceptions.dart';
import '../models/abuse_check.dart';
import '../models/draft.dart';
import '../providers/core_providers.dart';
import '../providers/draft/draft_notifier.dart';
import '../theme/app_theme.dart';
import 'abuse_check_dialog.dart';

/// The Continue button of the three writing screens (issues, own words, a
/// campaign). Before moving on to the council step it asks the server to check
/// the text for abuse, so the resident hears about a problem while they are
/// still writing, not after connecting their email. (The server checks again
/// when the message is created.)
///
/// It says so above the button: pressing it is what sends the text to the server.
class CheckAndContinue extends ConsumerStatefulWidget {
  const CheckAndContinue({super.key});

  @override
  ConsumerState<CheckAndContinue> createState() => _CheckAndContinueState();
}

class _CheckAndContinueState extends ConsumerState<CheckAndContinue> {
  bool _checking = false;
  String? _error;

  Future<void> _check(Draft draft) async {
    // They have already been asked about exactly this text and chose to keep it.
    if (draft.warningAccepted) {
      context.push('/council');
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });
    AbuseCheck? check;
    String? error;
    try {
      check = await ref
          .read(apiClientProvider)
          .checkMessage(
            intent: draft.intent,
            topics: draft.apiTopics,
            subject: draft.subject,
            body: draft.body,
            senderName: draft.senderName.trim(),
            templateVariants: draft.variantsInUse,
          );
    } on NetworkException {
      error = 'Could not check your message. Please check your connection and try again.';
    } on ApiException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _error = error;
    });
    if (check == null) return;

    // The text was changed while the server was reading it: this answer is
    // about something else, so stay here and let them press Continue again.
    if (ref.read(draftNotifierProvider) != draft) return;

    if (check.outcome != AbuseOutcome.ok) {
      final keep = await showAbuseCheck(context, check);
      if (!keep || !mounted) return;
      ref.read(draftNotifierProvider.notifier).acceptWarning();
    }
    context.push('/council');
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(draftNotifierProvider);
    final small = Theme.of(context).textTheme.bodySmall;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Text(_error!, style: small?.copyWith(color: Theme.of(context).colorScheme.error))
        else
          Text(
            'Continue checks your message for abuse and threats, on our own server. The check keeps no copy of it.',
            style: small?.copyWith(color: AppColors.mutedText),
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: draft.isContentReady && !_checking ? () => _check(draft) : null,
          child: Text(_checking ? 'Checking your message' : 'Continue'),
        ),
      ],
    );
  }
}
