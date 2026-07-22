import 'package:flutter/material.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/module/auth/splash/presentation/widgets/splash_body.dart';
import 'package:template/utilities/app_scaffold.dart';

class LargeSplashScreen extends StatelessWidget {
  const LargeSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      
      backgroundColor: appTheme(context).backGroundColor,
      body: const SplashBody(),
    );
  }
}
