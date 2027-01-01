import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/login_screen.dart';
import 'package:developerz/screens/search_tab.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/app_drawer.dart';
import 'package:developerz/widgets/async_view.dart';
import 'package:developerz/widgets/developer_card.dart';
import 'package:developerz/widgets/page_list.dart';
import 'package:developerz/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The three tabs: developers, projects and search.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.select((SessionProvider session) => session.isLoggedIn);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developerz'),
        actions: [
          if (!isLoggedIn)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => context.open(const LoginScreen()),
              child: const Text('Log in'),
            ),
        ],
      ),
      drawer: const AppDrawer(),
      body: IndexedStack(
        index: _tab,
        children: [
          _RecentList<RecentDevelopers>(
            title: 'Recently joined developers',
            emptyMessage: 'No developers yet',
            buildCards: (recent) => [
              for (final developer in recent.items!) DeveloperCard(developer: developer),
            ],
          ),
          _RecentList<RecentProjects>(
            title: 'Recently added projects',
            emptyMessage: 'No projects yet',
            buildCards: (recent) => [
              for (final project in recent.items!)
                ProjectCard(project: project, onReturn: recent.load),
            ],
          ),
          const SearchTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Developers'),
          NavigationDestination(icon: Icon(Icons.code), label: 'Projects'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}

class _RecentList<T extends RecentItems<Object>> extends StatelessWidget {
  final String title;
  final String emptyMessage;
  final List<Widget> Function(T recent) buildCards;

  const _RecentList({required this.title, required this.emptyMessage, required this.buildCards});

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<T>();
    final items = recent.items;
    if (items == null) {
      final error = recent.error;
      return error == null
          ? const LoadingIndicator()
          : ErrorMessage(message: error, onRetry: recent.load);
    }
    return PageList(
      onRefresh: () async {
        await recent.load();
        final error = recent.error;
        if (error != null && context.mounted) context.showMessage(error);
      },
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (items.isEmpty)
          CenteredMessage(icon: Icons.inbox_outlined, message: emptyMessage)
        else
          ...buildCards(recent),
      ],
    );
  }
}
