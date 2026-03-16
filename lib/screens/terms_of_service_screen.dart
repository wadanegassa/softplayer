import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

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
        title: const Text('Terms of Service'),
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
              Icons.gavel_rounded,
              size: 48,
              color: primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              'Terms of Service',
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
              title: '1. Acceptance of Terms',
              content:
                  'By downloading, accessing, or using the SoftPlayer mobile application (the "App"), you signify your agreement to these Terms of Service ("Terms"). If you do not agree to these Terms, you may not access or use the App. These Terms constitute a legally binding agreement between you and the developers of SoftPlayer. SoftPlayer is provided as a utility to playback media files that you legally own or have the right to use.',
              textColor: textColor,
            ),
            _buildSection(
              title: '2. License to Use',
              content:
                  'We grant you a personal, worldwide, royalty-free, non-assignable, non-exclusive, revocable, and non-sublicensable license to access and use the App. This license is for the sole purpose of enabling you to use and enjoy the benefit of the App as provided by us, in the manner permitted by these Terms. \n\nYou may not:\n• Reverse engineer, decompile, or disassemble the App;\n• Modify or create derivative works based on the App;\n• Remove any copyright, trademark, or other proprietary notices from the App;\n• Transfer the App to a third party or rent, lease, or loan the App to anyone.',
              textColor: textColor,
            ),
            _buildSection(
              title: '3. Media Rights and Copyright',
              content:
                  'SoftPlayer is a media playback tool. It does not provide, host, or distribute any media content (audio or video files). You are entirely responsible for the media files you play using the App. You agree that you will only use SoftPlayer to play multimedia content that you have obtained legally and have the explicit right to use and reproduce. \n\nWe do not condone piracy or copyright infringement. SoftPlayer developers hold no responsibility for any intellectual property violations committed by a user through the deployment of unauthorized media files.',
              textColor: textColor,
            ),
            _buildSection(
              title: '4. Disclaimer of Warranties',
              content:
                  'The App is provided on an "AS-IS" and "AS-AVAILABLE" basis. To the maximum extent permitted by applicable law, we expressly disclaim all warranties, whether express, implied, statutory or otherwise, including but not limited to any implied warranties of merchantability, fitness for a particular purpose, title, and non-infringement. \n\nWe do not warrant that the App will meet your requirements, that operation will be uninterrupted, totally secure, or error-free, or that any defects or errors in the software will be corrected. Compatibility with all media formats is not guaranteed.',
              textColor: textColor,
            ),
            _buildSection(
              title: '5. Limitation of Liability',
              content:
                  'To the maximum extent permitted by applicable law, in no event shall SoftPlayer, its affiliates, directors, employees, agents, or licensors be liable for any direct, indirect, punitive, incidental, special, consequential, or exemplary damages. This includes, without limitation, damages for loss of profits, goodwill, use, data, or other intangible losses, arising out of or relating to the use of, or inability to use, this App. \n\nUnder no circumstances will we be responsible for any damage, loss, or injury resulting from hacking, tampering, or other unauthorized access or use of the App or the information contained therein.',
              textColor: textColor,
            ),
            _buildSection(
              title: '6. Modifications to the App',
              content:
                  'We reserve the right, at our sole discretion, to modify, suspend, or discontinue, temporarily or permanently, the App or any service to which it connects, with or without notice and without liability to you. We may also impose limits on certain features and services or restrict your access to parts or all of the App without notice or liability.',
              textColor: textColor,
            ),
            _buildSection(
              title: '7. Governing Law',
              content:
                  'These Terms shall be governed by and construed in accordance with the laws of the jurisdiction in which the core development team resides, without giving effect to any principles of conflicts of law. Any dispute arising from or relating to the subject matter of these Terms shall be subject to the exclusive jurisdiction of the courts located in that jurisdiction.',
              textColor: textColor,
            ),
            _buildSection(
              title: '8. Updates to Terms',
              content:
                  'We reserve the right to modify these Terms at any time. We will always post the most current version within the App. By continuing to access or use the App after any revisions become effective, you agree to be bound by the revised Terms.',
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
