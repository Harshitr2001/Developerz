import 'package:developerz/theme.dart';
import 'package:flutter/material.dart';

/// Shown while the saved session is checked.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.navy,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Image(
            image: AssetImage('assets/images/logo.png'),
            width: 70,
            color: Colors.white,
            excludeFromSemantics: true,
          ),
          Text('Developerz', style: TextStyle(color: Colors.white, fontSize: 26)),
          Text(
            'A platform to connect with developers',
            style: TextStyle(color: AppColors.onNavyMuted),
          ),
        ],
      ),
    ),
  );
}
