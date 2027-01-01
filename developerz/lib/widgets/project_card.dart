import 'package:developerz/models/project.dart';
import 'package:developerz/screens/project_detail_screen.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/link_buttons.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';

class ProjectCard extends StatelessWidget {
  final Project project;

  /// Called when the person comes back, since they may have voted or changed it.
  final VoidCallback? onReturn;

  const ProjectCard({super.key, required this.project, this.onReturn});

  Future<void> _open(BuildContext context) async {
    await context.open<void>(ProjectDetailScreen(id: project.id));
    onReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: () => _open(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjectPicture(image: project.image),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name, style: text.titleMedium),
                  if (project.developerName.isNotEmpty)
                    Text('by ${project.developerName}', style: text.bodySmall),
                  const SizedBox(height: 6),
                  Text(project.about, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (project.techStacksUsed.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    TagList(tags: project.techStacksUsed),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(height: 48, child: VoteCounts(project: project)),
                      ),
                      LinkButtons.project(project),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VoteCounts extends StatelessWidget {
  final Project project;

  const VoteCounts({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      label: '${project.upvotes} upvotes, ${project.downvotes} downvotes',
      excludeSemantics: true,
      child: Row(
        spacing: 6,
        children: [
          Icon(Icons.thumb_up_outlined, size: 17, color: color),
          Text('${project.upvotes}'),
          const SizedBox(width: 8),
          Icon(Icons.thumb_down_outlined, size: 17, color: color),
          Text('${project.downvotes}'),
        ],
      ),
    );
  }
}
