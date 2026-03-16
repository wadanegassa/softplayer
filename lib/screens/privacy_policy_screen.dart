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
              'Privacy Policy',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: March 17, 2026',
              style: TextStyle(
                fontSize: 14,
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: '1. Introduction',
              content:
                  'Welcome to SoftPlayer. We are committed to protecting your privacy to the highest standards. This Privacy Policy describes how SoftPlayer ("we," "us," or "our") collects, uses, shares, and protects your information when you use our mobile application (the "App"). Because SoftPlayer is primarily an offline media player designed to index and play files located natively on your device, our interaction with your data is strictly minimal and focused solely on providing essential playback functionality.',
              textColor: textColor,
            ),
            _buildSection(
              title: '2. Information We Access and Collect',
              content:
                  'When you use SoftPlayer, we do not require you to create an account, log in, or provide any personally identifiable information (PII) such as your name, email address, or phone number. \n\n• Local Storage Access: To function correctly, SoftPlayer requests read access to the local storage of your device (e.g., internal memory or SD card). This access is strictly used to discover, list, and play audio and video media files that you command it to play.\n\n• App Preferences and Metadata: We store data related to the App’s configuration natively on your device. This includes user preferences (such as your chosen theme), custom playlists you create within the App, and playback history (such as recently played items and your current play queue or sleep timer settings). This data never leaves your device and is not transmitted to our servers.',
              textColor: textColor,
            ),
            _buildSection(
              title: '3. Data Transmission and External Services',
              content:
                  'SoftPlayer does not automatically transmit your media files, listening history, or viewing history to external servers, third-party analytics platforms, or advertising networks. All processing of your media—including equalizing, thumbnail generation, and sorting—is completely done locally on the hardware of your device. \n\nWe do not employ any tracking pixels, tracking cookies, or behavior-monitoring algorithms. We respect your autonomy and your digital footprint.',
              textColor: textColor,
            ),
            _buildSection(
              title: '4. Third-Party Links and Integrations',
              content:
                  'Our App may contain links to third-party websites or services (for example, if you use a "Share" feature that interfaces with the native sharing capacities of your OS). Please note that such external services are not governed by this Privacy Policy. We strongly advise you to read the privacy policies of any third-party app or site you interact with while using our sharing capabilities.',
              textColor: textColor,
            ),
            _buildSection(
              title: '5. Security of Your Information',
              content:
                  'The security of your personal data is important to us. Since SoftPlayer does not transmit any of your local media data over the internet, the security of your data is fundamentally tied to the security of your device itself. We recommend utilizing strong device-level protections—such as passcodes, biometric locks, and encrypted filesystems—to ensure that your files remain private. While we design the App using modern, secure frameworks (Flutter) to prevent unwarranted data leakage from the App sandbox, no local software environment is 100% impenetrable in the event that your device falls into malicious hands.',
              textColor: textColor,
            ),
            _buildSection(
              title: '6. Children\'s Privacy',
              content:
                  'Our App is general-audience software and does not knowingly collect personally identifiable information from anyone. As such, we comply fully with children\'s privacy protection laws in various jurisdictions (including COPPA in the USA and GDPR-K in Europe). If you are a parent and have concerns about how the App interacts with local device storage on a minor\'s device, you can revoke storage permissions at any time via your device\'s system settings.',
              textColor: textColor,
            ),
            _buildSection(
              title: '7. Changes to This Privacy Policy',
              content:
                  'We may update our Privacy Policy from time to time as the App evolves and new features are added. For example, if we introduce a cloud-sync feature in the future, we will thoroughly amend this document. Any changes will be reflected by the "Last updated" date at the top of this page. We encourage you to review this Privacy Policy periodically for any changes. Changes to this Privacy Policy are effective when they are posted on this page.',
              textColor: textColor,
            ),
            _buildSection(
              title: '8. Contact Us',
              content:
                  'If you have any questions, suggestions, or concerns regarding this Privacy Policy or our data practices, please do not hesitate to contact our development team through the official support channels listed in the app marketplace or on our community forums.',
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
