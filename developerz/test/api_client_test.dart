import 'package:developerz/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_api.dart';

Matcher failsWith(String message, {String? code}) => throwsA(
  isA<ApiException>()
      .having((error) => error.message, 'message', message)
      .having((error) => error.code, 'code', code),
);

void main() {
  test('sends the token only while someone is logged in', () async {
    final api = FakeApi();
    await api.client.get('/projects');
    expect(api.requests.last.headers, isNot(contains('Authorization')));

    api.client.token = 'abc';
    await api.client.get('/projects');
    expect(api.requests.last.headers['Authorization'], 'Bearer abc');
  });

  test('passes on the message and code from the server', () {
    final api = FakeApi()
      ..routes['POST /api/auth/login'] = (403, {'message': 'Verify first', 'code': 'NOT_VERIFIED'});
    expect(api.client.post('/auth/login', {}), failsWith('Verify first', code: 'NOT_VERIFIED'));
  });

  test('explains a failed connection and an unreadable answer', () async {
    final offline = ApiClient(
      MockClient((_) => throw http.ClientException('offline')),
      baseUrl: baseUrl,
    );
    await expectLater(
      offline.get('/projects'),
      failsWith("Can't reach Developerz. Check your connection and try again."),
    );

    final broken = ApiClient(
      MockClient((_) async => http.Response('<html>', 502)),
      baseUrl: baseUrl,
    );
    await expectLater(
      broken.get('/projects'),
      failsWith('Something went wrong. Please try again.'),
    );
  });

  test('reports an ended session only when a token was sent', () async {
    var endings = 0;
    final api = FakeApi()
      ..routes['GET /api/me'] = (401, {'message': 'Please log in', 'code': 'NOT_LOGGED_IN'})
      ..client.onSessionEnded = (() => endings += 1);

    await expectLater(api.client.get('/me'), throwsA(isA<ApiException>()));
    expect(endings, 0);
    api.client.token = 'old';
    await expectLater(api.client.get('/me'), throwsA(isA<ApiException>()));
    expect(endings, 1);
  });

  test('completes the address of local uploads only', () {
    final client = FakeApi().client;
    expect(client.fileUrl('/uploads/a.png'), '$baseUrl/uploads/a.png');
    expect(client.fileUrl('https://cdn.test/a.png'), 'https://cdn.test/a.png');
  });
}
