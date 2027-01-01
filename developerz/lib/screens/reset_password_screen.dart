import 'package:developerz/services/auth_service.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Asks for the email first, then for the emailed code and a new password.
class ResetPasswordScreen extends StatefulWidget {
  /// Filled in already if it was typed on the login page.
  final String email;

  const ResetPasswordScreen({super.key, this.email = ''});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _isCodeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    await context.read<AuthService>().forgotPassword(_email.text.trim());
    if (mounted) setState(() => _isCodeSent = true);
  }

  Future<void> _resetPassword() async {
    await context.read<AuthService>().resetPassword(
      email: _email.text.trim(),
      code: _code.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    context.showMessage('Password changed. You can log in now.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => _isCodeSent
      ? FormPage(
          key: const ValueKey('new password'),
          title: 'Choose a new password',
          hint: 'If ${_email.text.trim()} has an account, we sent it a code.',
          fields: [
            CodeField(controller: _code, validator: validateCode),
            PasswordField(
              controller: _password,
              label: 'New password',
              validator: validateNewPassword,
              isNew: true,
            ),
            PasswordField(
              controller: _confirmation,
              label: 'Repeat new password',
              validator: (value) =>
                  value == _password.text ? null : 'The passwords are not the same',
            ),
          ],
          submitLabel: 'Change password',
          onSubmit: _resetPassword,
          footer: [
            TextButton(
              onPressed: () => setState(() => _isCodeSent = false),
              child: const Text('Use another email'),
            ),
          ],
        )
      : FormPage(
          key: const ValueKey('email'),
          title: 'Reset your password',
          hint: 'We will email you a code.',
          fields: [EmailField(controller: _email, validator: validateEmail)],
          submitLabel: 'Send code',
          onSubmit: _sendCode,
        );
}
