import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/chargespot_service.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(ChargeSpotApp());
}

class ChargeSpotApp extends StatelessWidget {
  final ChargeSpotService service = ChargeSpotService();

  ChargeSpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'ChargeSpot',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B1120),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF151F32),
        ),
        textTheme: baseTheme.textTheme.apply(
          fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF151F32),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0F172A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF00E676), width: 1.5),
          ),
        ),
      ),
      home: LoginScreen(service: service),
    );
  }
}