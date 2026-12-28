import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/session_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/session/create_session_screen.dart';
import 'screens/session/join_session_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/telemetry/telemetry_screen.dart';

void main() {
  runApp(const NexusChatApp());
}

class NexusChatApp extends StatelessWidget {
  final SessionProvider? sessionProvider;

  const NexusChatApp({super.key, this.sessionProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SessionProvider>(
      create: (_) => (sessionProvider ?? SessionProvider())..init(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.createSession: (_) => const CreateSessionScreen(),
          AppRoutes.joinSession: (_) => const JoinSessionScreen(),
          AppRoutes.settings: (_) => const SettingsScreen(),
          AppRoutes.telemetry: (_) => const TelemetryScreen(),
        },
      ),
    );
  }
}

