import 'package:flutter/material.dart';

import 'brand.dart';
import 'services/auth_service.dart';

/// Shows the signed in user and the Sign out button.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.auth, required this.user});

  final AuthService auth;
  final AppUser user;

  String _date(BuildContext context, DateTime? date) {
    if (date == null) return '-';
    final local = MaterialLocalizations.of(context);
    return '${local.formatShortDate(date)} '
        '${local.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: brandAppBar('My Profile'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: brandBlue,
                  child: Icon(Icons.person, size: 40, color: brandBrown),
                ),
                const SizedBox(height: 8),
                Text(
                  user.email,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('User UID'),
                  subtitle: Text(user.uid),
                ),
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('Created'),
                  subtitle: Text(_date(context, user.createdAt)),
                ),
                ListTile(
                  leading: const Icon(Icons.login),
                  title: const Text('Last sign in'),
                  subtitle: Text(_date(context, user.lastSignInAt)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: auth.signOut,
          ),
        ],
      ),
    );
  }
}
