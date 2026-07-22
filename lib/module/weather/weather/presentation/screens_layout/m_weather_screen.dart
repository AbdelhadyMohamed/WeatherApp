import 'package:flutter/material.dart';
import 'package:template/utilities/app_scaffold.dart';

import '../widgets/weather_body.dart';

// tablet layout -> sky fills the screen, content capped at 520
class MediumWeatherScreen extends StatelessWidget {
  const MediumWeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      enableResponsiveBody: false,
      body: WeatherBody(maxWidth: 520),
    );
  }
}
