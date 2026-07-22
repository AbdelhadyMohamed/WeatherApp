import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:rush/rush.dart';
import 'package:template/utilities/enum.dart';
import 'package:template/utilities/fast_dio_config.dart';
import 'core/font/app_font.dart';
import 'core/language/app_language.dart';
import 'core/language/locales.dart';
import 'core/theme/app_theme.dart';
import 'utilities/git_it.dart';
import 'utilities/router_config.dart';

const bool enableLargeScreens = true;
const bool enableMediumScreens = true;
const bool enableSmallScreens = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  RushSetup.init(
    largeScreens: RushScreenSize.large,
    mediumScreens: RushScreenSize.medium,
    smallScreens: RushScreenSize.small,
    startMediumSize: 600,
    startLargeSize: 1200,
  );

  await GitIt.initGitIt();
  FastDioConfig.init();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LanguageCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => FontCubit()),
      ],
      child: const EntryPoint(),
    ),
  );
}

class EntryPoint extends StatelessWidget {
  const EntryPoint({super.key});

  @override
  Widget build(BuildContext context) {
    final languageState = context.watch<LanguageCubit>().state;
    final themeCubit = context.watch<ThemeCubit>();
    final fontState = context.watch<FontCubit>().state;

    return LayoutBuilder(
      builder: (context, constraints) {
        final designSize = RushSetup.getSize(
          maxWidth: constraints.maxWidth,
          largeSize: const Size(1440, 1088),
          mediumSize: const Size(768, 1024),
          smallSize: const Size(375, 812),
        );

        return ScreenUtilPlusInit(
          designSize: designSize,
          builder: (_, child) => MaterialApp.router(
            scrollBehavior: AppScrollBehavior(),
            routerConfig: GoRouterConfig.router,
            debugShowCheckedModeBanner: false,
            title: 'App Name',
            locale: Locale(languageState.appLang.name),
            theme: themeCubit.appThemeMode,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(fontState.fontSizeScale),
              ),
              child: child ?? const SizedBox.shrink(),
            ),
            supportedLocales: Languages.values
                .map((e) => Locale(e.name))
                .toList(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              DefaultCupertinoLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
            ],
          ),
        );
      },
    );
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}
