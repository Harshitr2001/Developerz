import 'package:developerz/models/developer.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/login_screen.dart';
import 'package:developerz/services/developer_service.dart';
import 'package:developerz/utils/actions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FollowButton extends StatefulWidget {
  final Developer developer;

  /// Called after the server saved the change, to refresh the page.
  final Future<void> Function() onChanged;

  const FollowButton({super.key, required this.developer, required this.onChanged});

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  bool _isBusy = false;

  Future<void> _toggle() async {
    if (!context.read<SessionProvider>().isLoggedIn) {
      await context.open<void>(const LoginScreen());
      return;
    }
    final service = context.read<DeveloperService>();
    final Developer(:id, :isFollowing) = widget.developer;
    setState(() => _isBusy = true);
    await context.attempt(() async {
      await (isFollowing ? service.unfollow(id) : service.follow(id));
      await widget.onChanged();
    });
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _isBusy ? null : _toggle;
    return widget.developer.isFollowing
        ? OutlinedButton(
            onPressed: onPressed,
            child: const Text('Following', semanticsLabel: 'Following, tap to unfollow'),
          )
        : FilledButton(onPressed: onPressed, child: const Text('Follow'));
  }
}
