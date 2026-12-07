import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_services.dart';
import 'auth_gate.dart';
import 'brand.dart';
import 'firebase_options.dart';
import 'services/firebase_ai_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_stores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    HotelApp(
      services: AppServices(
        auth: FirebaseAuthService(),
        hotels: FirestoreHotelStore(),
        reservations: FirestoreReservationStore(),
        ai: FirebaseAiService(),
      ),
    ),
  );
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seaview Hotel',
      debugShowCheckedModeBanner: false,
      theme: seaviewTheme,
      home: AuthGate(services: services),
    );
  }
}

final seaviewTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: brandBrown,
    primary: brandBrown,
    onPrimary: brandCream,
    primaryContainer: brandBlue,
    onPrimaryContainer: brandBrown,
    secondaryContainer: brandBlue,
    onSecondaryContainer: brandBrown,
  ),
  scaffoldBackgroundColor: brandCream,
);
