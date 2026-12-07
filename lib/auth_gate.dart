import 'package:flutter/material.dart';

import 'app_services.dart';
import 'home_shell.dart';
import 'services/auth_service.dart';
import 'welcome_page.dart';

/// Shows the Welcome page when signed out and the app when signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: services.auth.authStateChanges(),
      initialData: services.auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return WelcomePage(auth: services.auth);
        return HomeShell(services: services, user: user);
      },
    );
  }
}
