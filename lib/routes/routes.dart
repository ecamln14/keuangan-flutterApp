import 'package:keuangan/Screens/home.dart';
import 'package:keuangan/Screens/start1.dart';
import 'package:keuangan/Screens/start.dart';
import 'package:keuangan/Screens/loading.dart';
import 'package:keuangan/Screens/splash1.dart';
import 'package:keuangan/Screens/splash2.dart';
import 'package:keuangan/Screens/welcome.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  // Nama route sesuai urutan Figma
  static const String start1 = '/';                    // Screen pertama
  static const String start = '/start';                // Screen kedua
  static const String loading1 = '/loading1';          // Loading pertama
  static const String splash1 = '/splash1';            // Splash 1
  static const String splash2 = '/splash2';            // Splash 2
  static const String loading2 = '/loading2';          // Loading kedua
  static const String welcome = '/welcome';            // Welcome/Main app
  static const String home = '/home';                  // Home Screen
  static const String main = '/saku';                  // Main app placeholder
  static const String target = '/target';              // Target Screen

  // Mapping route ke screen
  static Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    start1: (context) => const Start1Screen(),
    start: (context) => const StartScreen(),
    loading1: (context) => const LoadingScreen(nextRoute: splash1),
    splash1: (context) => const Splash1Screen(),
    splash2: (context) => const Splash2Screen(),
    loading2: (context) => const LoadingScreen(nextRoute: welcome),
    welcome: (context) => const WelcomeScreen(nextRoute: home),
    home: (context) => const HomeScreen(),
  };

  // Navigasi manual
  static void goToStart(BuildContext context) {
    Navigator.pushReplacementNamed(context, start);
  }

  static void goToLoading1(BuildContext context) {
    Navigator.pushReplacementNamed(context, loading1);
  }

  static void goToSplash1(BuildContext context) {
    Navigator.pushReplacementNamed(context, splash1);
  }

  static void goToSplash2(BuildContext context) {
    Navigator.pushReplacementNamed(context, splash2);
  }

  static void goToLoading2(BuildContext context) {
    Navigator.pushReplacementNamed(context, loading2);
  }

  static void goToWelcome(BuildContext context) {
    Navigator.pushReplacementNamed(context, welcome);
  }

  static void goToHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, home);
  }
}