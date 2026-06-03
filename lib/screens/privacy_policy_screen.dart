import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final primaryColor = colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: const Text('Privacy Policy'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.privacy_tip_rounded,
              size: 48,
              color: primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              'Privacy & Security Policy',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: June 2, 2026',
              style: TextStyle(
                fontSize: 14,
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: '1. Introduction',
              content:
                  'Welcome to SoftPlayer. We are committed to protecting your privacy to the highest standards. SoftPlayer is designed from the ground up as an offline-first local media player. This document details our strict security measures, offline operation philosophy, and the explicit justifications for every permission requested by the App on your device.',
              textColor: textColor,
            ),
            _buildSection(
              title: '2. Permissions & Why We Ask for Them',
              content:
                  'To discover and play your local files, SoftPlayer requests specific system permissions. We process all data locally on your device; we do not collect, monitor, or upload any files.\n\n'
                  '🤖 Android Permissions:\n'
                  '• READ_EXTERNAL_STORAGE & WRITE_EXTERNAL_STORAGE:\n'
                  '  Required on Android 12 and below to scan your local storage directories for audio/video media and support file-deletion features.\n'
                  '• READ_MEDIA_AUDIO & READ_MEDIA_VIDEO:\n'
                  '  Required on Android 13+ to separate access and target audio tracks/video clips from your media libraries.\n'
                  '• READ_MEDIA_IMAGES:\n'
                  '  Required on Android 13+ to load embedded album art and custom cover images from your folders.\n'
                  '• FOREGROUND_SERVICE & FOREGROUND_SERVICE_MEDIA_PLAYBACK:\n'
                  '  Required on Android 14+ to display a media notification controller and maintain high-fidelity audio playback when your screen is turned off or you leave the app.\n'
                  '• WAKE_LOCK:\n'
                  '  Allows the app to prevent the CPU from entering low-power sleep mode during background playback, preventing audio stuttering.\n'
                  '• INTERNET:\n'
                  '  Allows you to play remote URLs (network streams) if you input them manually. The app does not run background analytic web requests.\n\n'
                  '🍎 iOS Permissions:\n'
                  '• NSAppleMusicUsageDescription (Media Library):\n'
                  '  Allows SoftPlayer to access your local music directory to scan, categorize, and play local songs.\n'
                  '• NSPhotoLibraryUsageDescription (Photos):\n'
                  '  Allows SoftPlayer to access local video files stored in your camera roll and system folders.',
              textColor: textColor,
            ),
            _buildSection(
              title: '3. Data Storage & Encryption',
              content:
                  '• Offline Preferences: App settings, playlist records, theme colors, equalizer gains, and sleep timer configurations are stored locally on your device using Hive (a lightweight, secure NoSQL database).\n'
                  '• Cache Model: Generated video/audio thumbnails are stored in the app\'s secure, private sandbox folder. They are not visible to other apps and can be deleted at any time by choosing "Clear Cache" in the Settings screen.\n'
                  '• Zero Server Collection: SoftPlayer does not transmit telemetry data, playback statistics, or personal parameters to external servers.',
              textColor: textColor,
            ),
            _buildSection(
              title: '4. Third-Party Integrations & Sharing',
              content:
                  'The App includes native sharing interfaces. When you choose to share a media track via the share option, the App passes the local file reference to your operating system\'s native share controller. Any data processing after this handoff is governed by the privacy policies of the selected sharing destination (e.g., messaging apps or social networks).',
              textColor: textColor,
            ),
            _buildSection(
              title: '5. Children\'s Privacy',
              content:
                  'SoftPlayer is compliant with COPPA and GDPR-K regulations. Since the App is entirely local and does not collect any user profiles or online identifiers, we do not monitor or harvest child usage statistics. Media discovery is restricted strictly to files already present on the physical device.',
              textColor: textColor,
            ),
            _buildSection(
              title: '6. User Rights & Permission Revocation',
              content:
                  'You hold absolute control over your data. You can revoke storage, image, or media library permissions for SoftPlayer at any time in your device\'s system settings. Doing so will disable media discovery features, but all preference files will remain securely isolated on your device until the App is uninstalled.',
              textColor: textColor,
            ),
            _buildSection(
              title: '7. Policy Changes',
              content:
                  'This policy may change if cloud sync features are introduced. In such cases, we will issue an in-app notice prompting you to review the updated policies before any data transmission takes place.',
              textColor: textColor,
            ),
            _buildSection(
              title: '8. Support',
              content:
                  'If you have questions regarding permission usage, security models, or store compliance, contact us through our official support channel.',
              textColor: textColor,
            ),
            const SizedBox(height: 48),
            Center(
              child: Text(
                '© 2026 SoftPlayer. All rights reserved.',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.4),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: textColor.withValues(alpha: 0.8),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
