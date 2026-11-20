import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/open_media_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // Skip the long splash when launched via Android "Open with".
    final delay = OpenMediaService.instance.openedFromExternal
        ? Duration.zero
        : const Duration(milliseconds: 2200);
    Future.delayed(delay, () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, _, _) => const HomeScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: Duration(
            milliseconds: OpenMediaService.instance.openedFromExternal ? 0 : 500,
          ),
        ),
      ).then((_) {
        OpenMediaService.instance.markUiReady();
      });
      // Also mark ready immediately — pushReplacement's future completes on pop.
      OpenMediaService.instance.markUiReady();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final onSurface = colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF15151A)
                    : const Color(0xFFE5DFD5),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  'assets/app_icon.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.play_circle_fill_rounded,
                    color: primary,
                    size: 70,
                  ),
                ),
              ),
            )
                .animate()
                .fade(duration: 700.ms, curve: Curves.easeOut)
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                  duration: 700.ms,
                  curve: Curves.easeOutBack,
                )
                .then(delay: 100.ms)
                .shimmer(duration: 1000.ms, color: Colors.white24),

            const SizedBox(height: 24),

            // App name
            Text(
              'SoftPlayer',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
                color: onSurface,
              ),
            )
                .animate()
                .fade(delay: 300.ms, duration: 600.ms)
                .slideY(
                  begin: 0.3,
                  end: 0.0,
                  delay: 300.ms,
                  duration: 600.ms,
                  curve: Curves.easeOutCubic,
                ),

            const SizedBox(height: 8),

            Text(
              'Aesthetics First Media Player',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.0,
                color: onSurface.withValues(alpha: 0.5),
              ),
            ).animate().fade(delay: 600.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
