import 'dart:typed_data';

import 'package:developerz/screens/login_screen.dart';
import 'package:developerz/screens/verify_email_screen.dart';
import 'package:developerz/services/auth_service.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Uint8List? _picture;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final email = _email.text.trim();
    await context.read<AuthService>().signUp(
      name: _name.text.trim(),
      email: email,
      password: _password.text,
      image: _picture,
    );
    if (mounted) await _replaceWith(VerifyEmailScreen(email: email));
  }

  Future<void> _replaceWith(Widget screen) =>
      Navigator.pushReplacement<void, void>(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Join Developerz',
    fields: [
      PictureField(
        picked: _picture,
        onPicked: (picture) => setState(() => _picture = picture),
        current: Image.asset('assets/images/developer.png', excludeFromSemantics: true),
        label: 'Add a picture (optional)',
        size: const Size.square(96),
        radius: 48,
      ),
      TextFormField(
        controller: _name,
        validator: validateRequired('Name'),
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        decoration: const InputDecoration(labelText: 'Name', counterText: ''),
      ),
      EmailField(controller: _email, validator: validateEmail),
      PasswordField(controller: _password, validator: validateNewPassword, isNew: true),
    ],
    submitLabel: 'Sign up',
    onSubmit: _signUp,
    footer: [
      TextButton(
        onPressed: () => _replaceWith(const LoginScreen()),
        child: const Text('Already have an account? Log in'),
      ),
    ],
  );
}
