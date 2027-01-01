import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

class StrelemaApp extends StatelessWidget {
  const StrelemaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTypography.apply(AppTheme.lightTheme),
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
