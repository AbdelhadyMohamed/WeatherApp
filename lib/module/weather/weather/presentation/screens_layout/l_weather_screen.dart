import 'package:flutter/material.dart';
import 'package:template/utilities/app_scaffold.dart';

import '../widgets/weather_body.dart';

// desktop / web layout -> sky fills the screen, content capped at 640
class LargeWeatherScreen extends StatelessWidget {
  const LargeWeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      enableResponsiveBody: false,
      body: WeatherBody(maxWidth: 640),
    );
  }
}
