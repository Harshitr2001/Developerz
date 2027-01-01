import 'package:developerz/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds https:// to links typed without it', () {
    expect(withHttps(' example.com/me '), 'https://example.com/me');
    expect(withHttps('http://example.com'), 'http://example.com');
    expect(withHttps('  '), '');
  });

  test('accepts only web links', () {
    for (final link in ['', 'example.com', 'https://example.com/me']) {
      expect(validateLink(link), isNull, reason: link);
    }
    for (final link in ['example', 'ftp://example.com', 'javascript:alert(1)']) {
      expect(validateLink(link), isNotNull, reason: link);
    }
  });

  test('checks codes and emails', () {
    expect(validateCode('012345'), isNull);
    expect(validateCode('12345'), isNotNull);
    expect(validateEmail('asha@example.com'), isNull);
    expect(validateEmail('asha@example'), isNotNull);
  });
}
