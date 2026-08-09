import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/navigation/app_navigator.dart';
import 'core/services/ad_service.dart';
import 'core/services/storage_service.dart';
import 'providers/settings_provider.dart';
import 'providers/shift_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'widgets/coin_reward_listener.dart';

late final ThemeProvider appThemeProvider;
late final SettingsProvider appSettingsProvider;
late final ShiftProvider appShiftProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();
  await AdService.instance.init();

  appThemeProvider = ThemeProvider();
  await appThemeProvider.init();

  appSettingsProvider = SettingsProvider();
  appShiftProvider = ShiftProvider();

  await Future.wait([
    appSettingsProvider.init(),
    appShiftProvider.init(),
  ]);

  runApp(const WorkHoursApp());
}

class WorkHoursApp extends StatelessWidget {
  const WorkHoursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appThemeProvider),
        ChangeNotifierProvider.value(value: appSettingsProvider),
        ChangeNotifierProvider.value(value: appShiftProvider),
        ChangeNotifierProvider(create: (_) => ShopProvider()..init()),
      ],
      child: Consumer2<ThemeProvider, ShopProvider>(
        builder: (context, theme, shop, _) {
          final preset = shop.activeTheme;
          final isDark = theme.isDarkMode;

          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: isDark ? preset.darkBackground : preset.background,
            systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          ));

          return MaterialApp(
            navigatorKey: rootNavigatorKey,
            title: 'Work Hours',
            debugShowCheckedModeBanner: false,
            theme: preset.lightTheme(),
            darkTheme: preset.darkTheme(),
            themeMode: theme.themeMode,
            locale: const Locale('en'),
            builder: (context, child) => CoinRewardListener(child: child ?? const SizedBox.shrink()),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('vi')],
            home: SplashScreen(onboardingComplete: appSettingsProvider.settings.onboardingComplete),
          );
        },
      ),
    );
  }
}
