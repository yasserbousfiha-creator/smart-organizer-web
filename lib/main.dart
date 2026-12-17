import 'package:flutter/material.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'portal/supabase_config.dart';
import 'portal/portal_client.dart';
import 'theme/app_colors.dart';
import 'landing/landing_page.dart';
import 'prayers/prayer_gate_screen.dart';

void main() async {
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartOrganizerApp());
  try {
    await Supabase.initialize(
      url: PortalConfig.url,
      publishableKey: PortalConfig.anonKey,
    );
  } catch (_) {
    // Gated screens (portal/moon abaya) fall back to their login form
    // if the auth check below fails, so no user-facing handling needed here.
  } finally {
    markPortalReady();
  }
}

class SmartOrganizerApp extends StatelessWidget {
  const SmartOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Organizer',
      debugShowCheckedModeBanner: false,
      // Dark theme for the gated screens; the landing page paints its own
      // light palette (theme/site_colors.dart).
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bgDark,
        colorScheme: ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          error: AppColors.danger,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        textTheme: ThemeData.dark()
            .textTheme
            .apply(fontFamily: 'Tajawal', bodyColor: Colors.white),
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const LandingPage(),
      routes: {
        '/abdulrahman': (context) => const PrayerGateScreen(),
      },
      onUnknownRoute: (settings) =>
          MaterialPageRoute(builder: (_) => const LandingPage()),
    );
  }
}
