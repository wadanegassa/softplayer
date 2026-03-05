import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../screens/settings_screen.dart';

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
            Container(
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'SOFTPLAYER',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.5),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildDrawerItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    onTap: () => Navigator.pop(context),
                    primaryColor: primaryColor,
                    textColor: textColor,
                    isSelected: true,
                  ),
                  _buildDrawerItem(
                    icon: Icons.music_note_rounded,
                    label: 'Audio Library',
                    onTap: () {
                      // Handle navigation
                      Navigator.pop(context);
                    },
                    primaryColor: primaryColor,
                    textColor: textColor,
                  ),
                  _buildDrawerItem(
                    icon: Icons.videocam_rounded,
                    label: 'Video Library',
                    onTap: () {
                      // Handle navigation
                      Navigator.pop(context);
                    },
                    primaryColor: primaryColor,
                    textColor: textColor,
                  ),
                  _buildDrawerItem(
                    icon: Icons.playlist_play_rounded,
                    label: 'Playlists',
                    onTap: () {
                      // Handle navigation
                      Navigator.pop(context);
                    },
                    primaryColor: primaryColor,
                    textColor: textColor,
                  ),
                  _buildDrawerItem(
                    icon: Icons.favorite_rounded,
                    label: 'Favorites',
                    onTap: () {
                      // Handle navigation
                      Navigator.pop(context);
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
                    label: 'About',
                    onTap: () {
                      // Handle about
                      Navigator.pop(context);
                    },
                    primaryColor: primaryColor,
                    textColor: textColor,
                  ),
                ],
              ),
            ),

            // Bottom Section
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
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
                    onPressed: () => context.read<ThemeProvider>().toggleBrightness(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color primaryColor,
    required Color textColor,
    bool isSelected = false,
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
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
