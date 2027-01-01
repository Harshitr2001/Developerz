import 'package:developerz/models/project.dart';
import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/developer_profile_screen.dart';
import 'package:developerz/screens/login_screen.dart';
import 'package:developerz/screens/project_form_screen.dart';
import 'package:developerz/services/project_service.dart';
import 'package:developerz/theme.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/async_view.dart';
import 'package:developerz/widgets/link_buttons.dart';
import 'package:developerz/widgets/page_list.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:developerz/widgets/tags.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String id;

  const ProjectDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final userId = context.select((SessionProvider session) => session.user?.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Developerz')),
      body: AsyncView(
        key: ValueKey(userId),
        load: () => context.read<ProjectService>().byId(id),
        builder: (context, project, reload) => PageList(
          onRefresh: reload,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ProjectPicture(image: project.image),
            ),
            _Title(project: project),
            Text(project.about),
            if (project.techStacksUsed.isNotEmpty) TagList(tags: project.techStacksUsed),
            _Votes(project: project, onChanged: reload),
            if (userId != null && userId == project.developerId)
              _OwnerActions(project: project, onChanged: reload),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final Project project;

  const _Title({required this.project});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(project.name, style: Theme.of(context).textTheme.headlineSmall),
            if (project.developerId case final developerId?)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.open(DeveloperProfileScreen(id: developerId)),
                child: Text('by ${project.developerName}'),
              ),
          ],
        ),
      ),
      LinkButtons.project(project),
    ],
  );
}

class _Votes extends StatefulWidget {
  final Project project;
  final Future<void> Function() onChanged;

  const _Votes({required this.project, required this.onChanged});

  @override
  State<_Votes> createState() => _VotesState();
}

class _VotesState extends State<_Votes> {
  bool _isBusy = false;

  Future<void> _vote(Vote vote) async {
    if (!context.read<SessionProvider>().isLoggedIn) {
      await context.open<void>(const LoginScreen());
      return;
    }
    if (_isBusy || widget.project.myVote == vote) return;
    setState(() => _isBusy = true);
    await context.attempt(() async {
      await context.read<ProjectService>().vote(widget.project.id, vote);
      await widget.onChanged();
    });
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final Project(:upvotes, :downvotes, :myVote) = widget.project;
    return Row(
      spacing: 12,
      children: [
        _VoteButton(
          label: 'Upvote',
          count: upvotes,
          icon: Icons.thumb_up,
          isSelected: myVote == Vote.up,
          onPressed: () => _vote(Vote.up),
        ),
        _VoteButton(
          label: 'Downvote',
          count: downvotes,
          icon: Icons.thumb_down,
          isSelected: myVote == Vote.down,
          onPressed: () => _vote(Vote.down),
        ),
      ],
    );
  }
}

class _VoteButton extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onPressed;

  const _VoteButton({
    required this.label,
    required this.count,
    required this.icon,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      selected: isSelected,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.teal : Colors.white,
          foregroundColor: isSelected ? Colors.white : AppColors.tealInk,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text('$label  $count'),
      ),
    ),
  );
}

class _OwnerActions extends StatelessWidget {
  final Project project;
  final Future<void> Function() onChanged;

  const _OwnerActions({required this.project, required this.onChanged});

  Future<void> _edit(BuildContext context) async {
    await context.open<void>(ProjectFormScreen(project: project));
    await onChanged();
  }

  Future<void> _delete(BuildContext context) async {
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${project.name}?'),
        content: const Text('The project and its votes will be removed for everyone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!(isSure ?? false) || !context.mounted) return;

    final service = context.read<ProjectService>();
    final recent = context.read<RecentProjects>();
    final isDeleted = await context.attempt(() => service.delete(project.id));
    if (!isDeleted) return;
    await recent.load();
    if (!context.mounted) return;
    context.showMessage('Project deleted');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit'),
        ),
      ),
      Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.danger),
          ),
          onPressed: () => _delete(context),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Delete'),
        ),
      ),
    ],
  );
}
