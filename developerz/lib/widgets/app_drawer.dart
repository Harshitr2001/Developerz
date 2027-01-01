import 'package:developerz/providers/session_provider.dart';
import 'package:developerz/screens/developer_profile_screen.dart';
import 'package:developerz/screens/login_screen.dart';
import 'package:developerz/screens/project_form_screen.dart';
import 'package:developerz/screens/signup_screen.dart';
import 'package:developerz/theme.dart';
import 'package:developerz/utils/actions.dart';
import 'package:developerz/widgets/pictures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.user;

    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
      iconColor: Colors.white,
      textColor: Colors.white,
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );

    return Drawer(
      backgroundColor: AppColors.navy,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                spacing: 10,
                children: [
                  if (user == null)
                    Image.asset(
                      'assets/images/logo.png',
                      width: 58,
                      color: Colors.white,
                      excludeFromSemantics: true,
                    )
                  else
                    Avatar(name: user.name, image: user.image, size: 84),
                  Text(
                    user?.name ?? 'Developerz',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  if (user != null)
                    Text(user.email, style: const TextStyle(color: AppColors.onNavyMuted)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFF24485D)),
            if (user == null) ...[
              item(Icons.login, 'Log in', () => context.open(const LoginScreen())),
              item(
                Icons.person_add_alt_outlined,
                'Create an account',
                () => context.open(const SignupScreen()),
              ),
            ] else ...[
              item(
                Icons.person_outline,
                'My profile',
                () => context.open(DeveloperProfileScreen(id: user.id)),
              ),
              item(Icons.add, 'Add a project', () => context.open(const ProjectFormScreen())),
              item(Icons.logout, 'Log out', session.logOut),
            ],
          ],
        ),
      ),
    );
  }
}
