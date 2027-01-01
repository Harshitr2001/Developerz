import 'package:developerz/providers/recent_items.dart';
import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/home_screen.dart';
import 'package:developerz/screens/splash_screen.dart';
import 'package:developerz/services/api_client.dart';
import 'package:developerz/services/auth_service.dart';
import 'package:developerz/services/developer_service.dart';
import 'package:developerz/services/project_service.dart';
import 'package:developerz/services/token_store.dart';
import 'package:developerz/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DeveloperzApp extends StatelessWidget {
  final ApiClient api;

  const DeveloperzApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService(api);
    final developers = DeveloperService(api);
    final projects = ProjectService(api);

    return MultiProvider(
      providers: [
        Provider.value(value: api),
        Provider.value(value: auth),
        Provider.value(value: developers),
        Provider.value(value: projects),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => SessionProvider(api, auth, developers, const TokenStore())..restore(),
        ),
        ChangeNotifierProvider(create: (_) => RecentDevelopers(developers.recent)..load()),
        ChangeNotifierProvider(create: (_) => RecentProjects(projects.recent)..load()),
      ],
      child: MaterialApp(
        title: 'Developerz',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Selector<SessionProvider, bool>(
          selector: (_, session) => session.isRestoring,
          builder: (_, isRestoring, _) => isRestoring ? const SplashScreen() : const HomeScreen(),
        ),
      ),
    );
  }
}
