import 'package:developerz/models/developer.dart';
import 'package:developerz/models/project.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/edit_profile_screen.dart';
import 'package:developerz/services/developer_service.dart';
import 'package:developerz/services/project_service.dart';
import 'package:developerz/theme.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/async_view.dart';
import 'package:developerz/widgets/follow_button.dart';
import 'package:developerz/widgets/link_buttons.dart';
import 'package:developerz/widgets/page_list.dart';
import 'package:developerz/widgets/people_sheet.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/project_card.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Any developer's profile, including the logged-in one's own.
class DeveloperProfileScreen extends StatelessWidget {
  final String id;

  const DeveloperProfileScreen({super.key, required this.id});

  Future<(Developer, List<Project>)> _load(BuildContext context) async {
    final [developer, projects] = await Future.wait<Object>([
      context.read<DeveloperService>().byId(id),
      context.read<ProjectService>().byDeveloper(id),
    ]);
    return (developer as Developer, projects as List<Project>);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.select((SessionProvider session) => session.user?.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Developerz')),
      body: AsyncView(
        key: ValueKey(userId),
        load: () => _load(context),
        builder: (context, data, reload) {
          final (developer, projects) = data;
          return PageList(
            onRefresh: reload,
            children: [
              _Header(developer: developer, projectCount: projects.length, onChanged: reload),
              Text('Projects', style: Theme.of(context).textTheme.titleLarge),
              if (projects.isEmpty)
                const CenteredMessage(icon: Icons.code_off, message: 'No projects yet')
              else
                for (final project in projects) ProjectCard(project: project, onReturn: reload),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Developer developer;
  final int projectCount;
  final Future<void> Function() onChanged;

  const _Header({required this.developer, required this.projectCount, required this.onChanged});

  Future<void> _showPeople(
    BuildContext context,
    String title,
    Future<List<Developer>> Function() load,
  ) async {
    await showPeopleSheet(context, title: title, load: load);
    await onChanged();
  }

  Future<void> _edit(BuildContext context) async {
    final isSaved = await context.open<bool>(const EditProfileScreen());
    if (isSaved ?? false) await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<DeveloperService>();
    final isMe = context.select((SessionProvider session) => session.isMe(developer.id));
    return Column(
      spacing: 14,
      children: [
        Avatar(name: developer.name, image: developer.image, size: 104),
        Column(
          children: [
            Text(
              developer.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (developer.bio.isNotEmpty)
              Text(
                developer.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
          ],
        ),
        if (developer.skills.isNotEmpty)
          TagList(tags: developer.skills, alignment: WrapAlignment.center),
        LinkButtons.developer(developer),
        Row(
          spacing: 10,
          children: [
            _Stat(
              label: 'Followers',
              value: developer.followers,
              onTap: () => _showPeople(context, 'Followers', () => service.followers(developer.id)),
            ),
            _Stat(label: 'Projects', value: projectCount),
            _Stat(
              label: 'Following',
              value: developer.following,
              onTap: () => _showPeople(context, 'Following', () => service.following(developer.id)),
            ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: isMe
              ? OutlinedButton(onPressed: () => _edit(context), child: const Text('Edit profile'))
              : FollowButton(developer: developer, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onTap;

  const _Stat({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Material(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(label, style: const TextStyle(color: AppColors.onNavyMuted, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
