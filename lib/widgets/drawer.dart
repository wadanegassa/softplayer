import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../screens/settings_screen.dart';
import '../screens/recent_library_screen.dart';
import '../screens/about_screen.dart';
import '../screens/terms_of_service_screen.dart';
import '../screens/privacy_policy_screen.dart';
import '../models/media_model.dart';
import 'sleep_timer_sheet.dart';
import 'equalizer_sheet.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = colorScheme.primary;
    final textColor = colorScheme.onSurface;

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor.withValues(alpha: 0.95),
      child: RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: colorScheme.onSurface.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              // Drawer Header with Gradient
              // Drawer Header with Dynamic Info
              Selector<PlayerProvider, MediaModel?>(
                selector: (_, p) => p.currentMedia,
                builder: (context, currentMedia, child) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(
                      top: 60,
                      bottom: 30,
                      left: 30,
                      right: 30,
                    ),
                    decoration: BoxDecoration(
                      gradient: context.select<ThemeProvider, LinearGradient>(
                        (t) => t.backgroundGradient,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark
                                    ? const Color(0xFF15151A)
                                    : const Color(0xFFE5DFD5),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : Colors.black.withValues(alpha: 0.05),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryColor.withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Card(
                                elevation: 0,
                                shape: const CircleBorder(),
                                clipBehavior: Clip.antiAlias,
                                color: Colors.transparent,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Image.asset(
                                    'assets/app_icon.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        currentMedia != null
                                            ? Icons.music_note_rounded
                                            : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SOFTPLAYER',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  Text(
                                    currentMedia != null
                                        ? 'Currently Playing'
                                        : 'Ready to Play',
                                    style: TextStyle(
                                      color: textColor.withValues(alpha: 0.6),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (currentMedia != null) ...[
                          const SizedBox(height: 20),
                          Text(
                            currentMedia.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            currentMedia.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor.withValues(alpha: 0.7),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Navigation Items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildDrawerItem(
                      icon: Icons.history_rounded,
                      label: 'Recently Played',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RecentLibraryScreen(),
                          ),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                    _buildSleepTimerItem(context, primaryColor, textColor),
                    _buildEqualizerItem(context, primaryColor, textColor),
                    _buildDrawerItem(
                      icon: Icons.refresh_rounded,
                      label: 'Scan Media',
                      onTap: () {
                        context.read<PlaylistProvider>().scanMedia();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Scanning library...')),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Divider(
                        color: colorScheme.onSurface.withValues(alpha: 0.1),
                        indent: 10,
                        endIndent: 10,
                      ),
                    ),

                    _buildDrawerItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                    _buildDrawerItem(
                      icon: Icons.info_outline_rounded,
                      label: 'About SoftPlayer',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AboutScreen(),
                          ),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                    _buildDrawerItem(
                      icon: Icons.gavel_rounded,
                      label: 'Terms of Service',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TermsOfServiceScreen(),
                          ),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                    _buildDrawerItem(
                      icon: Icons.privacy_tip_rounded,
                      label: 'Privacy Policy',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyScreen(),
                          ),
                        );
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                    _buildDrawerItem(
                      icon: isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      label: isDark ? 'Light Mode' : 'Dark Mode',
                      onTap: () {
                        context.read<ThemeProvider>().toggleBrightness();
                      },
                      primaryColor: primaryColor,
                      textColor: textColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  

  Widget _buildSleepTimerItem(
    BuildContext context,
    Color primaryColor,
    Color textColor,
  ) {
    return Selector<PlayerProvider, Duration?>(
      selector: (_, p) => p.sleepTimerRemaining,
      builder: (context, remaining, child) {
        final isActive = remaining != null;

        return _buildDrawerItem(
          icon: Icons.timer_outlined,
          label: isActive
              ? 'Timer: ${remaining.inMinutes}m left'
              : 'Sleep Timer',
          onTap: () {
            _showSleepTimerDialog(context, context.read<PlayerProvider>());
          },
          primaryColor: primaryColor,
          textColor: textColor,
          trailing: isActive
              ? Icon(
                  Icons.stop_circle_outlined,
                  color: Colors.redAccent,
                  size: 20,
                )
              : null,
        );
      },
    );
  }

  Widget _buildEqualizerItem(
    BuildContext context,
    Color primaryColor,
    Color textColor,
  ) {
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.eqEnabled,
      builder: (context, eqEnabled, child) {
        return _buildDrawerItem(
          icon: Icons.tune_rounded,
          label: eqEnabled ? 'Equalizer (On)' : 'Equalizer',
          onTap: () {
            Navigator.pop(context);
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => const EqualizerSheet(),
            );
          },
          primaryColor: primaryColor,
          textColor: textColor,
          trailing: eqEnabled
              ? Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context, PlayerProvider player) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const SleepTimerSheet(),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color primaryColor,
    required Color textColor,
    bool isSelected = false,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? primaryColor.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? primaryColor : textColor.withValues(alpha: 0.7),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? textColor : textColor.withValues(alpha: 0.8),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
        trailing: trailing,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
