import 'package:flutter/material.dart';
import 'package:template/utilities/app_scaffold.dart';

import '../widgets/weather_body.dart';

// phone layout -> content takes the full width
class SmallWeatherScreen extends StatelessWidget {
  const SmallWeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      // the body draws its own sky gradient + handles its own scrolling
      enableResponsiveBody: false,
      body: WeatherBody(),
    );
  }
}
