import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rush/responsive/responsive_layout.dart';
import 'package:template/module/auth/splash/presentation/screens_layout/l_splash_screen.dart';
import 'package:template/module/auth/splash/presentation/screens_layout/m_splash_screen.dart';
import 'package:template/module/auth/splash/presentation/screens_layout/s_splash_screen.dart';
import 'package:template/module/weather/weather/presentation/weather_screen.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = "/Splash";

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Show the splash briefly, then move on to the weather screen.
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) context.go(WeatherScreen.routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const RushWidget(
      smallScreen: SmallSplashScreen(),
      mediumScreen: MediumSplashScreen(),
      largeScreen: LargeSplashScreen(),
    );
  }
}
