import 'package:developerz/utils/validators.dart';
import 'package:flutter/material.dart';

/// An optional web address.
class LinkField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const LinkField({super.key, required this.controller, required this.label});

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validateLink,
    keyboardType: TextInputType.url,
    textInputAction: TextInputAction.next,
    autocorrect: false,
    decoration: InputDecoration(labelText: label),
  );
}
