import 'dart:async';

import 'package:developerz/services/developer_service.dart';
import 'package:developerz/widgets/async_view.dart';
import 'package:developerz/widgets/developer_card.dart';
import 'package:developerz/widgets/page_list.dart';
import 'package:developerz/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _controller = TextEditingController();
  Timer? _typingPause;
  String _query = '';

  @override
  void dispose() {
    _typingPause?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _searchSoon(String text) {
    _typingPause?.cancel();
    _typingPause = Timer(const Duration(milliseconds: 350), () => _search(text));
  }

  void _search(String text) {
    _typingPause?.cancel();
    setState(() => _query = text.trim());
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: TextField(
            controller: _controller,
            maxLength: 50,
            textInputAction: TextInputAction.search,
            onChanged: _searchSoon,
            onSubmitted: _search,
            decoration: const InputDecoration(
              labelText: 'Search developers and projects',
              hintText: 'A name, skill or technology',
              prefixIcon: Icon(Icons.search),
              counterText: '',
            ),
          ),
        ),
      ),
      Expanded(
        child: _query.isEmpty
            ? const CenteredMessage(
                icon: Icons.manage_search,
                message: 'Find people and projects by name, skill or technology',
              )
            : AsyncView(
                // A new query starts a new load, and late answers to older ones are dropped.
                key: ValueKey(_query),
                load: () => context.read<DeveloperService>().search(_query),
                builder: (context, results, reload) =>
                    _Results(query: _query, results: results, onChanged: reload),
              ),
      ),
    ],
  );
}

class _Results extends StatelessWidget {
  final String query;
  final SearchResults results;

  final VoidCallback onChanged;

  const _Results({required this.query, required this.results, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final (:developers, :projects) = results;
    final heading = Theme.of(context).textTheme.titleLarge;
    if (developers.isEmpty && projects.isEmpty) {
      return CenteredMessage(icon: Icons.search_off, message: 'Nothing found for "$query"');
    }
    return PageList(
      children: [
        if (projects.isNotEmpty) Text('Projects', style: heading),
        for (final project in projects) ProjectCard(project: project, onReturn: onChanged),
        if (developers.isNotEmpty) Text('Developers', style: heading),
        for (final developer in developers) DeveloperCard(developer: developer),
      ],
    );
  }
}
