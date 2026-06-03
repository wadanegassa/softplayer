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
                                currentMedia != null
                                    ? Icons.music_note_rounded
                                    : Icons.play_arrow_rounded,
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
                  ],
                ),
              ),

              // Bottom Section (Profile)
              InkWell(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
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

  void _showSleepTimerDialog(BuildContext context, PlayerProvider player) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        double selectedMinutes = 30.0;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final remaining = player.sleepTimerRemaining;
            final isActive = remaining != null;

            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.timer_outlined, color: colorScheme.primary, size: 28),
                          const SizedBox(width: 12),
                          Text(
                            'Sleep Timer',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Active',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (isActive) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : colorScheme.primary.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Player will stop in',
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(alpha: 0.5),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${remaining.inMinutes}m left',
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    'Set Duration: ${selectedMinutes.toInt()} Minutes',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                      fontSize: 14,
                    ),
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      activeTrackColor: colorScheme.primary,
                      inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.1),
                      thumbColor: colorScheme.primary,
                    ),
                    child: Slider(
                      value: selectedMinutes,
                      min: 5.0,
                      max: 120.0,
                      divisions: 23,
                      onChanged: (val) {
                        setSheetState(() {
                          selectedMinutes = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [15, 30, 45, 60, 90, 120].map((mins) {
                        final isSelected = selectedMinutes.toInt() == mins;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            showCheckmark: false,
                            label: Text('$mins min'),
                            selected: isSelected,
                            selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                            backgroundColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                            side: BorderSide(
                              color: isSelected 
                                  ? colorScheme.primary 
                                  : (isDark ? Colors.white.withValues(alpha: 0.05) : colorScheme.primary.withValues(alpha: 0.08)),
                            ),
                            labelStyle: TextStyle(
                              color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) {
                              setSheetState(() {
                                selectedMinutes = mins.toDouble();
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      if (isActive) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              player.setSleepTimer(null);
                              Navigator.pop(context);
                              Navigator.pop(context); // Close drawer too
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.redAccent),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text('Turn Off', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            player.setSleepTimer(Duration(minutes: selectedMinutes.toInt()));
                            Navigator.pop(context);
                            Navigator.pop(context); // Close drawer too
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: Text(
                            isActive ? 'Update Timer' : 'Start Timer',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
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
