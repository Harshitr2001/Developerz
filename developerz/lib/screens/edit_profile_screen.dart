import 'dart:typed_data';

import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/services/api_client.dart';
import 'package:developerz/services/developer_service.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:developerz/widgets/link_field.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Returns true when the profile was saved.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _user = context.read<SessionProvider>().user!;
  late final _name = TextEditingController(text: _user.name);
  late final _bio = TextEditingController(text: _user.bio);
  late final _github = TextEditingController(text: _user.github);
  late final _linkedin = TextEditingController(text: _user.linkedin);
  late final _twitter = TextEditingController(text: _user.twitter);
  late final _website = TextEditingController(text: _user.website);
  late List<String> _skills = _user.skills;
  List<String> _suggestions = const [];
  Uint8List? _picture;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  @override
  void dispose() {
    for (final field in [_name, _bio, _github, _linkedin, _twitter, _website]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    try {
      final skills = await context.read<DeveloperService>().skills();
      if (mounted) setState(() => _suggestions = skills);
    } on ApiException {
      // Suggestions are only a shortcut, so the form works without them.
    }
  }

  Future<void> _save() async {
    final recent = context.read<RecentDevelopers>();
    await context.read<SessionProvider>().updateProfile({
      'name': _name.text.trim(),
      'bio': _bio.text.trim(),
      'skills': _skills,
      'github': withHttps(_github.text),
      'linkedin': withHttps(_linkedin.text),
      'twitter': withHttps(_twitter.text),
      'website': withHttps(_website.text),
    }, image: _picture);
    await recent.load();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Edit profile',
    fields: [
      PictureField(
        picked: _picture,
        onPicked: (picture) => setState(() => _picture = picture),
        current: Avatar(name: _user.name, image: _user.image, size: 96),
        label: 'Change picture',
        size: const Size.square(96),
        radius: 48,
      ),
      TextFormField(
        controller: _name,
        validator: validateRequired('Name'),
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Name', counterText: ''),
      ),
      TextFormField(
        controller: _bio,
        maxLength: 200,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Short bio', alignLabelWithHint: true),
      ),
      TagInput(
        label: 'Add a skill',
        tags: _skills,
        suggestions: _suggestions,
        onChanged: (skills) => setState(() => _skills = skills),
      ),
      LinkField(controller: _github, label: 'GitHub link'),
      LinkField(controller: _linkedin, label: 'LinkedIn link'),
      LinkField(controller: _twitter, label: 'Twitter link'),
      LinkField(controller: _website, label: 'Website link'),
    ],
    submitLabel: 'Save profile',
    onSubmit: _save,
  );
}
