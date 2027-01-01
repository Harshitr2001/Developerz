import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/reset_password_screen.dart';
import 'package:developerz/screens/signup_screen.dart';
import 'package:developerz/screens/verify_email_screen.dart';
import 'package:developerz/services/api_client.dart';
import 'package:developerz/services/auth_service.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Closes itself once someone is logged in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final email = _email.text.trim();
    try {
      await context.read<SessionProvider>().logIn(email, _password.text);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (error.code != 'EMAIL_NOT_VERIFIED' || !mounted) rethrow;
      await context.read<AuthService>().resendCode(email);
      if (mounted) await _replaceWith(VerifyEmailScreen(email: email));
    }
  }

  Future<void> _replaceWith(Widget screen) =>
      Navigator.pushReplacement<void, void>(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => FormPage(
    header: Image.asset('assets/images/developer.png', height: 92, excludeFromSemantics: true),
    title: 'Log in to Developerz',
    fields: [
      EmailField(controller: _email, validator: validateEmail),
      PasswordField(controller: _password, validator: validateRequired('Password')),
    ],
    submitLabel: 'Log in',
    onSubmit: _logIn,
    footer: [
      TextButton(
        onPressed: () => context.open(ResetPasswordScreen(email: _email.text.trim())),
        child: const Text('Forgot your password?'),
      ),
      OutlinedButton(
        onPressed: () => _replaceWith(const SignupScreen()),
        child: const Text('Create an account'),
      ),
    ],
  );
}
