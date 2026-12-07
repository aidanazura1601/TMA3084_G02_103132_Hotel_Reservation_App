import 'package:flutter/material.dart';

import 'ai_page.dart';
import 'app_services.dart';
import 'booking_form_page.dart';
import 'hotels_page.dart';
import 'map_page.dart';
import 'profile_page.dart';
import 'services/auth_service.dart';

/// The signed in app: four tabs at the bottom.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services, required this.user});

  final AppServices services;
  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          BookingFormPage(
            reservations: services.reservations,
            userId: widget.user.uid,
          ),
          HotelsPage(store: services.hotels),
          MapPage(
            store: services.hotels,
            location: services.location,
            mapTilerKey: services.mapTilerKey,
          ),
          AiPage(service: services.ai),
          ProfilePage(auth: services.auth, user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event_available), label: 'Book'),
          NavigationDestination(icon: Icon(Icons.apartment), label: 'Hotels'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Ask AI'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
