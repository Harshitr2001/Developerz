import 'package:flutter/foundation.dart';

const _configuredUrl = String.fromEnvironment('API_URL');

/// Address of the Developerz API, without a trailing slash.
///
/// Set it with `--dart-define=API_URL=...`. Debug builds fall back to the local
/// server, which an Android emulator reaches through 10.0.2.2.
final String apiUrl = _findApiUrl();

String _findApiUrl() {
  if (_configuredUrl.isNotEmpty) {
    return _configuredUrl.replaceFirst(RegExp(r'/+$'), '');
  }
  if (kReleaseMode) {
    throw StateError('Build the app with --dart-define=API_URL=<server address>');
  }
  final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  return isAndroid ? 'http://10.0.2.2:4211' : 'http://localhost:4211';
}
