import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/session/create_session_screen.dart';
import 'screens/session/join_session_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() {
  runApp(const NexusChatApp());
}

class NexusChatApp extends StatelessWidget {
  const NexusChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
        // AppRoutes.qrInvite and AppRoutes.chat are pushed directly with
        // MaterialPageRoute since they need a ChatSession argument that
        // doesn't exist until a session is actually created/joined.
      },
    );
  }
}
