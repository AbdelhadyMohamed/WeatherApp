import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rush/responsive/responsive_layout.dart';

import '../cubit/weather_cubit.dart';
import 'screens_layout/l_weather_screen.dart';
import 'screens_layout/m_weather_screen.dart';
import 'screens_layout/s_weather_screen.dart';

class WeatherScreen extends StatelessWidget {
  static const routeName = '/weather';

  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // loadCachedWeather -> show the last saved result right away (offline support)
      create: (_) => WeatherCubit()..loadCachedWeather(),
      child: const RushWidget(
        smallScreen: SmallWeatherScreen(),
        mediumScreen: MediumWeatherScreen(),
        largeScreen: LargeWeatherScreen(),
      ),
    );
  }
}
