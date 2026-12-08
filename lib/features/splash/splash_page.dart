import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/logo.dart';
import '../home/home_shell.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return Scaffold(
      backgroundColor: dark ? C.darkBg : C.mint,
      body: Center(
        child: FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(fade),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const FintrackMark(size: 120),
              const SizedBox(height: 22),
              Text('FINTRACK',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 4, color: dark ? C.cream : C.charcoal)),
              const SizedBox(height: 6),
              Text('Manage Money, Live Better.', style: TextStyle(fontSize: 14, color: dark ? C.sage : C.forest)),
            ]),
          ),
        ),
      ),
    );
  }
}
