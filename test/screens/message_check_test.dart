import 'dart:async';

import 'package:app/models/message_intent.dart';
import 'package:app/providers/draft/draft_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Continue on the writing screens: the server checks the text for abuse first.
/// A fair email goes straight on; a doubtful one brings up a question the
/// resident can answer either way; a threat has to be changed.
void main() {
  late FakeApi api;

  setUp(() => api = FakeApi());

  const warning = {
    'outcome': 'warn',
    'message': 'Part of your message may read as abusive.',
    'flagged': ['You are vile.'],
  };
  const refusal = {
    'outcome': 'refuse',
    'message': "We can't send this message.",
    'flagged': ['I will kill you.'],
  };

  final onCouncilStep = find.textContaining('Select your council');
  final continueButton = find.widgetWithText(FilledButton, 'Continue');
  final editButton = find.widgetWithText(FilledButton, 'Edit my message');
  final keepButton = find.widgetWithText(TextButton, 'Keep it as it is');

  Future<ProviderContainer> openOwn(WidgetTester tester) =>
      openApp(tester, api, prepare: finishedOwnWordsEmail, path: '/craft/own');

  Future<void> pressContinue(WidgetTester tester) async {
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
  }

  testWidgets('a fair email is checked and goes straight on', (tester) async {
    await openOwn(tester);

    await pressContinue(tester);

    expect(onCouncilStep, findsOneWidget);
    expect(api.checkRequests.single, {
      'intent': 'own',
      'topics': ['custom'],
      'template_variants': <String, dynamic>{},
      'subject': 'My subject',
      'body': 'My message.',
      'sender_name': 'Sam Resident',
    });
  });

  testWidgets('the screen says that the message is checked, before it is', (tester) async {
    await openOwn(tester);

    expect(find.textContaining('checks your message for abuse and threats'), findsOneWidget);
    expect(api.checkRequests, isEmpty);
  });

  testWidgets('a warning shows what it is about, and does not go on', (tester) async {
    api.checkAnswer = warning;
    await openOwn(tester);

    await pressContinue(tester);

    expect(find.text('Part of your message may read as abusive.'), findsOneWidget);
    expect(find.textContaining('You are vile.'), findsOneWidget);
    expect(onCouncilStep, findsNothing);
  });

  testWidgets('the two answers to a warning sit side by side', (tester) async {
    api.checkAnswer = warning;
    await openOwn(tester);

    await pressContinue(tester);

    expect(tester.getCenter(keepButton).dy, tester.getCenter(editButton).dy);
    expect(tester.getRect(keepButton).right, lessThanOrEqualTo(tester.getRect(editButton).left));
  });

  testWidgets('after a warning the resident can go back and edit', (tester) async {
    api.checkAnswer = warning;
    final container = await openOwn(tester);
    await pressContinue(tester);

    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(onCouncilStep, findsNothing);
    expect(continueButton, findsOneWidget);
    expect(container.read(draftNotifierProvider).warningAccepted, isFalse);
  });

  testWidgets('after a warning the resident can keep the message and go on', (tester) async {
    api.checkAnswer = warning;
    final container = await openOwn(tester);
    await pressContinue(tester);

    await tester.tap(keepButton);
    await tester.pumpAndSettle();

    expect(onCouncilStep, findsOneWidget);
    expect(container.read(draftNotifierProvider).warningAccepted, isTrue);
  });

  testWidgets('having kept the message, coming back and continuing does not ask again', (tester) async {
    api.checkAnswer = warning;
    await openOwn(tester);
    await pressContinue(tester);
    await tester.tap(keepButton);
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    await pressContinue(tester);

    expect(onCouncilStep, findsOneWidget);
    expect(api.checkRequests, hasLength(1));
  });

  testWidgets('a message changed after it was kept is checked again', (tester) async {
    api.checkAnswer = warning;
    await openOwn(tester);
    await pressContinue(tester);
    await tester.tap(keepButton);
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), 'Something else.');
    await tester.pumpAndSettle();

    await pressContinue(tester);

    expect(api.checkRequests, hasLength(2));
    expect(keepButton, findsOneWidget);
  });

  testWidgets('a threat can only be edited, and says who to ask if the check is wrong', (tester) async {
    api.checkAnswer = refusal;
    await openOwn(tester);

    await pressContinue(tester);

    expect(find.text("We can't send this message."), findsOneWidget);
    expect(find.textContaining('I will kill you.'), findsOneWidget);
    expect(find.textContaining('contact@cbaengine.example'), findsOneWidget);
    expect(keepButton, findsNothing);

    await tester.tap(editButton);
    await tester.pumpAndSettle();
    expect(onCouncilStep, findsNothing);
  });

  testWidgets('closing the question by tapping outside it is not agreeing to it', (tester) async {
    api.checkAnswer = warning;
    await openOwn(tester);
    await pressContinue(tester);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(onCouncilStep, findsNothing);
  });

  testWidgets('when the check cannot be reached it says so and does not go on', (tester) async {
    api.checkFails = true;
    await openOwn(tester);

    await pressContinue(tester);

    expect(find.textContaining('Could not check your message'), findsOneWidget);
    expect(onCouncilStep, findsNothing);

    // Trying again works, and the message goes.
    api.checkFails = false;
    await pressContinue(tester);
    expect(onCouncilStep, findsOneWidget);
  });

  testWidgets('while it is checking it shows that, and cannot be pressed twice', (tester) async {
    final answer = Completer<void>();
    api.checkWaitsFor = answer.future;
    await openOwn(tester);

    await tester.tap(continueButton);
    await tester.pump();

    expect(find.text('Checking your message'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);

    answer.complete();
    await tester.pumpAndSettle();
    expect(onCouncilStep, findsOneWidget);
    expect(api.checkRequests, hasLength(1));
  });

  testWidgets('text typed while the check was running is not waved through', (tester) async {
    final answer = Completer<void>();
    api.checkWaitsFor = answer.future;
    await openOwn(tester);
    await tester.tap(continueButton);
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(2), 'Not what was checked.');
    answer.complete();
    await tester.pumpAndSettle();

    expect(onCouncilStep, findsNothing);
    expect(continueButton, findsOneWidget);
  });

  testWidgets('an issue email is checked with the wording it was made from', (tester) async {
    await openApp(tester, api, path: '/craft/issues');
    await walkToTheIssueEmail(tester);
    await tester.enterText(find.byType(TextField).at(0), 'Sam Resident');
    await tester.pumpAndSettle();

    await pressContinue(tester);

    expect(onCouncilStep, findsOneWidget);
    expect(api.checkRequests.single['intent'], 'issues');
    expect(api.checkRequests.single['topics'], ['housing-crisis']);
    expect((api.checkRequests.single['template_variants'] as Map)['housing-crisis'], 'direct');
  });

  testWidgets('a campaign email is checked too', (tester) async {
    api.checkAnswer = refusal;
    await openApp(tester, api, prepare: (draft) => draft.setIntent(MessageIntent.campaign), path: '/campaigns');
    await tester.tap(find.text("Save Stephen's Green"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Sam Resident');
    await tester.pumpAndSettle();

    await pressContinue(tester);

    expect(api.checkRequests.single['topics'], ['save-stephens-green']);
    expect(editButton, findsOneWidget);
  });
}
