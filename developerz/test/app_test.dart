import 'dart:convert';

import 'package:developerz/app.dart';
import 'package:developerz/services/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

Future<void> openProject(WidgetTester tester) async {
  await tester.tap(find.text('Projects'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Trailmix'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi());

  testWidgets('a guest can browse, and is asked to log in to vote', (tester) async {
    await openApp(tester, api);
    expect(find.text('Asha Menon'), findsOneWidget);

    await openProject(tester);
    expect(find.text('A hiking log'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);

    await tester.tap(find.text('Upvote  2'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to Developerz'), findsOneWidget);
    expect(api.requests.where((request) => request.method == 'PUT'), isEmpty);
  });

  testWidgets('a vote is sent once and the new count is shown', (tester) async {
    await openApp(tester, api, userId: 'rohan');
    await openProject(tester);
    final updated = projectJson(upvotes: 3, myVote: 'up');
    api.routes['PUT /api/projects/p1/vote'] = (200, updated);
    api.routes['GET /api/projects/p1'] = (200, updated);

    await tester.tap(find.text('Upvote  2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upvote  3'));
    await tester.pumpAndSettle();

    final votes = api.requests.where((request) => request.method == 'PUT').toList();
    expect(votes, hasLength(1));
    expect(jsonDecode(votes.single.body), {'vote': 'up'});
  });

  testWidgets('only the owner can edit or delete, after confirming', (tester) async {
    await openApp(tester, api, userId: 'asha');
    await openProject(tester);
    api.routes['DELETE /api/projects/p1'] = (200, {});

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.requests.where((request) => request.method == 'DELETE'), isEmpty);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(api.lastRequest('DELETE', '/api/projects/p1').headers['Authorization'], isNotNull);
    expect(find.text('Project deleted'), findsOneWidget);
  });

  testWidgets('an unverified login leads to the code page, then logs in', (tester) async {
    api.routes['POST /api/auth/login'] = (
      403,
      {'message': 'Verify your email', 'code': 'EMAIL_NOT_VERIFIED'},
    );
    api.routes['POST /api/auth/resend-code'] = (200, {'message': 'ok'});
    api.routes['POST /api/auth/verify-email'] = (
      200,
      {'token': 'new-token', 'user': developerJson('asha')},
    );
    await openApp(tester, api);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'asha@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret-pass');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Recently joined developers'), findsOneWidget);
    expect(find.text('Log in'), findsNothing);
    expect(await const TokenStore().read(), 'new-token');
  });

  testWidgets('an expired session is cleared at startup', (tester) async {
    await openApp(tester, api, userId: 'asha');
    expect(find.text('Log in'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    final expired = FakeApi()
      ..routes['GET /api/me'] = (401, {'message': 'Log in', 'code': 'NOT_LOGGED_IN'});
    await tester.pumpWidget(DeveloperzApp(api: expired.client));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
    expect(await const TokenStore().read(), isNull);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    final working = api.routes['GET /api/developers']!;
    api.routes['GET /api/developers'] = (500, {'message': 'Something went wrong'});
    await openApp(tester, api);
    expect(find.text('Something went wrong'), findsOneWidget);

    api.routes['GET /api/developers'] = working;
    await tester.tap(find.text('Try again').first);
    await tester.pumpAndSettle();
    expect(find.text('Asha Menon'), findsOneWidget);
  });

  testWidgets('a new project sends its tags and completed links', (tester) async {
    api.routes['POST /api/projects'] = (201, projectJson());
    await openApp(tester, api, userId: 'asha');
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a project'));
    await tester.pumpAndSettle();

    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextField, label), text);
    await type('Project name', 'Trailmix');
    await type('Description', 'A hiking log');
    await type('Add a technology', 'Flutter,');
    await type('Add a technology', 'Dart');
    await type('Source code link', 'example.com/code');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add project'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add project'));
    await tester.pumpAndSettle();

    final body = api.lastRequest('POST', '/api/projects').body;
    expect(body, contains('["Flutter","Dart"]'));
    expect(body, contains('https://example.com/code'));
    expect(find.text('Project added'), findsOneWidget);
  });

  testWidgets('a search can be changed after opening a result', (tester) async {
    api.routes['GET /api/search'] = (
      200,
      {
        'developers': <Object>[],
        'projects': [projectJson()],
      },
    );
    await openApp(tester, api);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'trail');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('by Asha Menon'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    api.routes['GET /api/search'] = (200, {'developers': <Object>[], 'projects': <Object>[]});
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Nothing found for "zzzz"'), findsOneWidget);
    expect(api.lastRequest('GET', '/api/search').url.queryParameters, {'q': 'zzzz'});
  });
}
