import 'package:developerz/models/developer.dart';
import 'package:developerz/screens/developer_profile_screen.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/link_buttons.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';

class DeveloperCard extends StatelessWidget {
  final Developer developer;

  const DeveloperCard({super.key, required this.developer});

  bool get _hasLinks => [
    developer.github,
    developer.linkedin,
    developer.twitter,
    developer.website,
  ].any((link) => link.isNotEmpty);

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.open(DeveloperProfileScreen(id: developer.id)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, _hasLinks ? 6 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 14,
              children: [
                Avatar(name: developer.name, image: developer.image),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(developer.name, style: Theme.of(context).textTheme.titleMedium),
                      if (developer.bio.isNotEmpty)
                        Text(
                          developer.bio,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (developer.skills.isNotEmpty) TagList(tags: developer.skills),
            if (_hasLinks)
              Transform.translate(
                offset: const Offset(-12, -4),
                child: LinkButtons.developer(developer),
              ),
          ],
        ),
      ),
    ),
  );
}
