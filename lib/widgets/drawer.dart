import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../screens/settings_screen.dart';
import '../screens/recent_library_screen.dart';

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
            Consumer<PlayerProvider>(
              builder: (context, player, child) {
                final currentMedia = player.currentMedia;
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(
                    top: 60,
                    bottom: 30,
                    left: 30,
                    right: 30,
                  ),
                  decoration: BoxDecoration(
                    gradient: context.watch<ThemeProvider>().backgroundGradient,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Icon(
                              currentMedia != null ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                              color: Colors.black,
                              size: 28,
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
                                  currentMedia != null ? 'Currently Playing' : 'Ready to Play',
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
                  _buildDrawerItem(
                    icon: Icons.equalizer_rounded,
                    label: 'Sound Settings',
                    onTap: () {
                      Navigator.pop(context);
                      _showSoundSettingsDialog(context, primaryColor, textColor);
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
                      _showAboutDialog(context, primaryColor, textColor);
                    },
                    primaryColor: primaryColor,
                    textColor: textColor,
                  ),
                ],
              ),
            ),

            // Bottom Section (Profile)
            InkWell(
              onTap: () => _showProfileDialog(context, primaryColor, textColor),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          colorScheme.onSurface.withValues(alpha: 0.1),
                      child: Icon(Icons.person, color: textColor),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest User',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Sign in for cloud sync',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                      onPressed: () =>
                          context.read<ThemeProvider>().toggleBrightness(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSoundSettingsDialog(BuildContext context, Color primaryColor, Color textColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sound Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.music_note),
              title: const Text('Recently Played'),
              subtitle: const Text('Manage audio frequencies'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                 Navigator.pop(context);
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('Equalizer coming in v1.1')),
                 );
              },
            ),
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: const Text('Bass Boost'),
              subtitle: const Text('Enhance low-end sound'),
              trailing: Switch(value: false, onChanged: (v) {}),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, Color primaryColor, Color textColor) {
    showAboutDialog(
      context: context,
      applicationName: 'SoftPlayer',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(Icons.play_circle_fill, color: primaryColor, size: 48),
      children: [
        const Text('A ultra-modern, high-performance media player built with Flutter.'),
        const SizedBox(height: 10),
        const Text('Features:'),
        const Text('• Folder-based navigation'),
        const Text('• Deep scan for all media types'),
        const Text('• Stylized glassmorphism UI'),
        const Text('• High-performance video clustering'),
      ],
    );
  }

  void _showProfileDialog(BuildContext context, Color primaryColor, Color textColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guest Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            const SizedBox(height: 16),
            const Text('Guest User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Text('Local playback only'),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cloud sync coming soon!')),
                );
              },
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepTimerItem(BuildContext context, Color primaryColor, Color textColor) {
    return Consumer<PlayerProvider>(
      builder: (context, player, child) {
        final remaining = player.sleepTimerRemaining;
        final isActive = remaining != null;

        return _buildDrawerItem(
          icon: Icons.timer_outlined,
          label: isActive 
              ? 'Timer: ${remaining.inMinutes}m left' 
              : 'Sleep Timer',
          onTap: () {
            _showSleepTimerDialog(context, player);
          },
          primaryColor: primaryColor,
          textColor: textColor,
          trailing: isActive 
              ? Icon(Icons.stop_circle_outlined, color: Colors.redAccent, size: 20)
              : null,
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context, PlayerProvider player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sleep Timer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sleepTimerOption(context, player, 'Off', null),
            _sleepTimerOption(context, player, '15 Minutes', const Duration(minutes: 15)),
            _sleepTimerOption(context, player, '30 Minutes', const Duration(minutes: 30)),
            _sleepTimerOption(context, player, '60 Minutes', const Duration(minutes: 60)),
          ],
        ),
      ),
    );
  }

  Widget _sleepTimerOption(BuildContext context, PlayerProvider player, String label, Duration? duration) {
    return ListTile(
      title: Text(label),
      onTap: () {
        player.setSleepTimer(duration);
        Navigator.pop(context);
        Navigator.pop(context); // Close drawer too
      },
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
