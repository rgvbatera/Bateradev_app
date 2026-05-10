import 'package:flutter/material.dart';
import 'package:bateradev_app/pages/splash/splash_screen.dart';
import 'package:bateradev_app/pages/auth/login_screen.dart';
import 'package:bateradev_app/pages/auth/register_screen.dart';
import 'package:bateradev_app/pages/main/main_screen.dart';
import 'package:bateradev_app/pages/dashboard/dashboard_screen.dart';
import 'package:bateradev_app/pages/feed/feed_screen.dart';
import 'package:bateradev_app/pages/profile/profile_screen.dart';
import 'package:bateradev_app/theme/matrix_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BateraDev App',
      debugShowCheckedModeBanner: false,
      theme: MatrixTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main': (context) => const MainScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/feed': (context) => const FeedScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
