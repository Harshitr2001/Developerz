import 'package:developerz/services/api_client.dart';
import 'package:flutter/material.dart';

/// Loads something, then builds with it. Handles the loading and error states.
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;

  /// [reload] fetches again while the current content stays visible.
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  const AsyncView({super.key, required this.load, required this.builder});

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return ErrorMessage(
        message: error,
        onRetry: () {
          setState(() => _error = null);
          _load();
        },
      );
    }
    final data = _data;
    return data == null ? const LoadingIndicator() : widget.builder(context, data, _load);
  }
}

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(40),
      child: CircularProgressIndicator(semanticsLabel: 'Loading'),
    ),
  );
}

class ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorMessage({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => CenteredMessage(
    icon: Icons.cloud_off_outlined,
    message: message,
    action: OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
  );
}

/// Used for empty lists and errors.
class CenteredMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final Widget? action;

  const CenteredMessage({super.key, required this.icon, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
          Text(message, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    ),
  );
}
