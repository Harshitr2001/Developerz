import 'dart:typed_data';

import 'package:developerz/models/project.dart';
import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/services/project_service.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/utils/validators.dart';
import 'package:developerz/widgets/form_page.dart';
import 'package:developerz/widgets/link_field.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Adds a project, or edits [project] when it is given.
class ProjectFormScreen extends StatefulWidget {
  final Project? project;

  const ProjectFormScreen({super.key, this.project});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  late final _name = TextEditingController(text: widget.project?.name);
  late final _about = TextEditingController(text: widget.project?.about);
  late final _codeUrl = TextEditingController(text: widget.project?.codeUrl);
  late final _liveUrl = TextEditingController(text: widget.project?.liveUrl);
  late List<String> _techStack = widget.project?.techStacksUsed ?? const [];
  Uint8List? _picture;

  bool get _isNew => widget.project == null;

  @override
  void dispose() {
    for (final field in [_name, _about, _codeUrl, _liveUrl]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final recent = context.read<RecentProjects>();
    await context.read<ProjectService>().save(
      {
        'name': _name.text.trim(),
        'about': _about.text.trim(),
        'techStacksUsed': _techStack,
        'codeUrl': withHttps(_codeUrl.text),
        'liveUrl': withHttps(_liveUrl.text),
      },
      id: widget.project?.id,
      image: _picture,
    );
    await recent.load();
    if (!mounted) return;
    context.showMessage(_isNew ? 'Project added' : 'Project updated');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: _isNew ? 'Share your project' : 'Edit project',
    fields: [
      PictureField(
        picked: _picture,
        onPicked: (picture) => setState(() => _picture = picture),
        current: ProjectPicture(image: widget.project?.image ?? ''),
        label: _isNew ? 'Add a picture (optional)' : 'Change picture',
        size: const Size(288, 162),
        radius: 14,
      ),
      TextFormField(
        controller: _name,
        validator: validateRequired('Project name'),
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Project name', counterText: ''),
      ),
      TextFormField(
        controller: _about,
        validator: validateRequired('Description'),
        maxLength: 1000,
        minLines: 3,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true),
      ),
      TagInput(
        label: 'Add a technology',
        tags: _techStack,
        onChanged: (tags) => setState(() => _techStack = tags),
      ),
      LinkField(controller: _codeUrl, label: 'Source code link'),
      LinkField(controller: _liveUrl, label: 'Live link'),
    ],
    submitLabel: _isNew ? 'Add project' : 'Save project',
    onSubmit: _save,
  );
}
