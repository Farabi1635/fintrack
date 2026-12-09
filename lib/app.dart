import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_page.dart';

class FintrackApp extends StatelessWidget {
  const FintrackApp({super.key});
  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    final font = context.select<AppState, String>((s) => s.fontFamily);
    return MaterialApp(
      title: 'FINTRACK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(font),
      darkTheme: AppTheme.dark(font),
      themeMode: mode,
      home: const SplashPage(),
    );
  }
}
