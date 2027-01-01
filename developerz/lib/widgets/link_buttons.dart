import 'package:developerz/models/developer.dart';
import 'package:developerz/models/project.dart';
import 'package:developerz/theme.dart';
import 'package:developerz/utils/actions.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

typedef _Link = ({String url, FaIconData icon, String label});

/// Icon buttons for the links that are filled in.
class LinkButtons extends StatelessWidget {
  final List<_Link> _links;

  LinkButtons.developer(Developer developer, {super.key})
    : _links = [
        (url: developer.github, icon: FontAwesomeIcons.github, label: 'GitHub'),
        (url: developer.linkedin, icon: FontAwesomeIcons.linkedinIn, label: 'LinkedIn'),
        (url: developer.twitter, icon: FontAwesomeIcons.twitter, label: 'Twitter'),
        (url: developer.website, icon: FontAwesomeIcons.link, label: 'Website'),
      ];

  LinkButtons.project(Project project, {super.key})
    : _links = [
        (url: project.codeUrl, icon: FontAwesomeIcons.github, label: 'Source code'),
        (url: project.liveUrl, icon: FontAwesomeIcons.link, label: 'Live project'),
      ];

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final link in _links)
        if (link.url.isNotEmpty)
          IconButton(
            tooltip: link.label,
            icon: FaIcon(link.icon, size: 20, color: AppColors.navy),
            onPressed: () => context.openLink(link.url),
          ),
    ],
  );
}
