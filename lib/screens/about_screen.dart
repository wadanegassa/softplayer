import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'privacy_policy_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.6);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('About SoftPlayer',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.2),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    'assets/app_icon.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.play_circle_fill_rounded,
                      color: primary,
                      size: 60,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'SoftPlayer',
              style: TextStyle(
                color: textColor,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 32),

            // Description card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: colorScheme.onSurface.withValues(alpha: 0.06)),
              ),
              child: Text(
                'SoftPlayer is a premium, offline-first local media player built for Android. '
                'It plays your music and videos directly from your device — no internet required, '
                'no ads, no tracking of any kind.\n\n'
                'The player dynamically extracts dominant colors from your album artwork to create '
                'a personalized ambient theme for every track. It supports high-fidelity audio formats, '
                'a multi-band hardware equalizer, gesture-based video controls, folder-based library '
                'organization, smart playlists, favorites, and Picture-in-Picture video mode.\n\n'
                'Designed with an aesthetics-first philosophy — every detail is crafted to feel '
                'smooth, beautiful, and completely in your control.',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  height: 1.65,
                ),
                textAlign: TextAlign.left,
              ),
            ),

            const SizedBox(height: 24),

            // Links
            _LinkTile(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy Policy',
              color: primary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen()),
              ),
            ),

            const SizedBox(height: 40),

            Text(
              '© ${DateTime.now().year} SoftPlayer · Built with Flutter',
              style: TextStyle(color: subColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _LinkTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: colorScheme.onSurface.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
            ),
            Icon(Icons.open_in_new_rounded,
                color: colorScheme.onSurface.withValues(alpha: 0.3), size: 16),
          ],
        ),
      ),
    );
  }
}
