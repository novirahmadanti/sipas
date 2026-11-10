import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/constants/colors.dart';
import 'features/auth/login_screen.dart';
import 'features/citizen/citizen_home_screen.dart';
import 'features/officer/officer_home_screen.dart';

void main() {
  runApp(const SipasApp());
}

class SipasApp extends StatelessWidget {
  const SipasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIPAS Kota Bandar Lampung',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: SipasColors.primary,
          primary: SipasColors.primary,
          onPrimary: SipasColors.onPrimary,
          surface: SipasColors.surface,
          error: SipasColors.error,
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme).copyWith(
          titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          headlineMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          labelLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: SipasColors.surfaceContainerLowest,
          elevation: 0,
          scrolledUnderElevation: 1,
          iconTheme: IconThemeData(color: SipasColors.primary),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/citizen_home': (context) => const CitizenHomeScreen(),
        '/officer_home': (context) => const OfficerHomeScreen(),
      },
    );
  }
}
