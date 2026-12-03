import 'package:flutter/material.dart';

import 'booking_form_page.dart';

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seaview Hotel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B2418),
          primary: const Color(0xFF3B2418),
          onPrimary: const Color(0xFFF2E8DA),
          primaryContainer: const Color(0xFF8EC5FF),
          onPrimaryContainer: const Color(0xFF3B2418),
          secondaryContainer: const Color(0xFF8EC5FF),
          onSecondaryContainer: const Color(0xFF3B2418),
        ),
        scaffoldBackgroundColor: const Color(0xFFF2E8DA),
      ),
      home: const BookingFormPage(),
    );
  }
}
