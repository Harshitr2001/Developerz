import 'package:developerz/services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

extension ScreenActions on BuildContext {
  Future<T?> open<T>(Widget screen) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => screen));

  void showMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs [action] and shows its error, if any. Returns whether it succeeded.
  Future<bool> attempt(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on ApiException catch (error) {
      if (mounted) showMessage(error.message);
      return false;
    }
  }

  /// Opens a web link outside the app. Anything that is not http(s) is refused.
  Future<void> openLink(String link) async {
    final uri = Uri.tryParse(link);
    final isWeb = uri != null && (uri.isScheme('https') || uri.isScheme('http'));
    final opened = isWeb && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) showMessage('This link could not be opened');
  }
}
