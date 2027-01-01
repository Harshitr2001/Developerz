import 'package:developerz/models/developer.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/developer_profile_screen.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/async_view.dart';
import 'package:developerz/widgets/follow_button.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Lists followers or followed developers, each with a follow button.
Future<void> showPeopleSheet(
  BuildContext context, {
  required String title,
  required Future<List<Developer>> Function() load,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => FractionallySizedBox(
    heightFactor: 0.6,
    child: Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Expanded(
          child: AsyncView(
            load: load,
            builder: (context, people, reload) => people.isEmpty
                ? const CenteredMessage(icon: Icons.people_outline, message: 'Nobody here yet')
                : ListView.separated(
                    itemCount: people.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) =>
                        _PersonTile(developer: people[index], onChanged: reload),
                  ),
          ),
        ),
      ],
    ),
  ),
);

class _PersonTile extends StatelessWidget {
  final Developer developer;
  final Future<void> Function() onChanged;

  const _PersonTile({required this.developer, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isMe = context.select((SessionProvider session) => session.isMe(developer.id));
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Avatar(name: developer.name, image: developer.image, size: 44),
      title: Text(developer.name),
      subtitle: developer.bio.isEmpty
          ? null
          : Text(developer.bio, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: isMe ? null : FollowButton(developer: developer, onChanged: onChanged),
      onTap: () => context.open(DeveloperProfileScreen(id: developer.id)),
    );
  }
}
