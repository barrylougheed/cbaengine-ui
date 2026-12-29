import 'package:app/models/council.dart';
import 'package:app/models/councillor_preview.dart';
import 'package:app/models/lea.dart';
import 'package:app/models/oauth_result.dart';
import 'package:app/providers/core_providers.dart';
import 'package:app/services/oauth_client_state_store.dart';
import 'package:app/services/oauth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Connecting the email account and sending: the draft is saved before the
/// sign-in page and read back after it, so what was decided while writing has to
/// survive the trip.
class _InstantSignIn implements OAuthService {
  _InstantSignIn(this._states);

  final OAuthClientStateStore _states;

  @override
  Future<OAuthResult> connect({required String provider}) async => OAuthSuccess(
    token: 'the-token',
    email: 'resident@example.com',
    provider: provider,
    clientState: await _states.create(),
  );
}

void main() {
  late FakeApi api;

  setUp(() => api = FakeApi());

  Future<void> connectAndSend(WidgetTester tester, {bool warningAccepted = false}) async {
    await openApp(
      tester,
      api,
      prepare: (draft) {
        finishedOwnWordsEmail(draft);
        if (warningAccepted) draft.acceptWarning();
        draft
          ..selectCouncil(const Council(id: 'fingal-county-council', name: 'Fingal County Council'))
          ..selectLea(
            const Lea(
              id: 'fingal-balbriggan',
              name: 'Balbriggan',
              council: 'Fingal County Council',
              councillors: [CouncillorPreview(name: 'Ann One', party: 'Fine Gael')],
            ),
          );
      },
      path: '/connect',
      overrides: [oauthServiceProvider.overrideWith((ref) => _InstantSignIn(ref.watch(oauthClientStateStoreProvider)))],
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Connect email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google'));
    await tester.pumpAndSettle();
  }

  testWidgets('says when the resident kept a message they were warned about', (tester) async {
    await connectAndSend(tester, warningAccepted: true);

    expect(api.messageRequests.single['warning_accepted'], isTrue);
    expect(api.messageRequests.single['body'], 'My message.');
  });

  testWidgets('does not claim a warning that was never shown', (tester) async {
    await connectAndSend(tester);

    expect(api.messageRequests.single['warning_accepted'], isFalse);
  });

  testWidgets('a message the server refuses is reported in its own words', (tester) async {
    api.createRefusal = "We can't send this message because part of it reads as a threat of violence.";

    await connectAndSend(tester);

    expect(find.textContaining('reads as a threat of violence'), findsOneWidget);
  });
}
