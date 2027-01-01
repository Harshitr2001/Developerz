import 'package:developerz/utils/actions.dart';
import 'package:flutter/material.dart';

/// A page with one form: a scrolling column, a submit button and optional links below it.
class FormPage extends StatefulWidget {
  final String title;

  /// A line under the title, for instructions.
  final String? hint;
  final Widget? header;
  final List<Widget> fields;
  final String submitLabel;

  /// Runs once the fields are valid. Errors from the API are shown to the user.
  final Future<void> Function() onSubmit;
  final List<Widget> footer;

  const FormPage({
    super.key,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.hint,
    this.header,
    this.footer = const [],
  });

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isBusy = false;

  Future<void> _submit() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    await context.attempt(widget.onSubmit);
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Developerz')),
    body: SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    ?widget.header,
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (widget.hint case final hint?)
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    const SizedBox(height: 4),
                    ...widget.fields,
                    const SizedBox(height: 4),
                    FilledButton(
                      onPressed: _isBusy ? null : _submit,
                      child: _isBusy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                semanticsLabel: 'Please wait',
                              ),
                            )
                          : Text(widget.submitLabel),
                    ),
                    ...widget.footer,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final bool isNew;

  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Password',
    this.isNew = false,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: widget.validator,
    obscureText: _isHidden,
    autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.isNew ? 'At least 8 characters' : null,
      suffixIcon: IconButton(
        tooltip: _isHidden ? 'Show password' : 'Hide password',
        icon: Icon(_isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        onPressed: () => setState(() => _isHidden = !_isHidden),
      ),
    ),
  );
}

class EmailField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?) validator;

  const EmailField({super.key, required this.controller, required this.validator});

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: TextInputType.emailAddress,
    textInputAction: TextInputAction.next,
    autocorrect: false,
    autofillHints: const [AutofillHints.email],
    decoration: const InputDecoration(labelText: 'Email'),
  );
}

class CodeField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?) validator;

  const CodeField({super.key, required this.controller, required this.validator});

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    decoration: const InputDecoration(labelText: '6-digit code'),
  );
}
