import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/services/auth_service.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Finishes signing up, then logs the person in.
class VerifyEmailScreen extends StatefulWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final recent = context.read<RecentDevelopers>();
    await context.read<SessionProvider>().verifyEmail(widget.email, _code.text.trim());
    await recent.load(); // The new developer is now listed.
    if (mounted) Navigator.pop(context);
  }

  Future<void> _resend() async {
    final sent = await context.attempt(() => context.read<AuthService>().resendCode(widget.email));
    if (sent && mounted) context.showMessage('Check your inbox. New codes are sent once a minute.');
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Verify your email',
    hint: 'Enter the code we sent to ${widget.email}. It expires in 10 minutes.',
    fields: [CodeField(controller: _code, validator: validateCode)],
    submitLabel: 'Verify',
    onSubmit: _verify,
    footer: [TextButton(onPressed: _resend, child: const Text('Send a new code'))],
  );
}
