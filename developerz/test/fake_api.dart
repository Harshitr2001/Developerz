import 'dart:convert';

import 'package:developerz/app.dart';
import 'package:developerz/services/api_client.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const baseUrl = 'http://api.test';

Map<String, dynamic> developerJson(String id, {String name = 'Asha Menon'}) => {
  'id': id,
  'name': name,
  'bio': 'Mobile developer',
  'skills': ['Flutter'],
};

Map<String, dynamic> projectJson({String developerId = 'asha', int upvotes = 2, String? myVote}) =>
    {
      'id': 'p1',
      'name': 'Trailmix',
      'about': 'A hiking log',
      'techStacksUsed': ['Dart'],
      'developer': {'id': developerId, 'name': 'Asha Menon'},
      'upvotes': upvotes,
      'downvotes': 0,
      'myVote': myVote,
    };

/// Answers requests from [routes], keyed by e.g. `GET /api/projects/p1`. Anything else is a 404.
class FakeApi {
  final Map<String, (int, Object)> routes = {
    'GET /api/developers': (200, [developerJson('asha')]),
    'GET /api/projects': (200, [projectJson()]),
    'GET /api/projects/p1': (200, projectJson()),
  };
  final List<http.Request> requests = [];

  late final client = ApiClient(MockClient(_answer), baseUrl: baseUrl);

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final (status, body) =
        routes['${request.method} ${request.url.path}'] ?? (404, {'message': 'Not found'});
    return http.Response(jsonEncode(body), status);
  }

  http.Request lastRequest(String method, String path) =>
      requests.lastWhere((request) => request.method == method && request.url.path == path);
}

/// Opens the app, logged in as [userId] when it is given.
Future<void> openApp(WidgetTester tester, FakeApi api, {String? userId}) async {
  tester.view
    ..physicalSize = const Size(390, 1000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FlutterSecureStorage.setMockInitialValues({'token': ?(userId == null ? null : 'saved-token')});
  if (userId != null) {
    api.routes['GET /api/me'] = (200, {...developerJson(userId), 'email': '$userId@example.com'});
  }
  await tester.pumpWidget(DeveloperzApp(api: api.client));
  await tester.pumpAndSettle();
}
