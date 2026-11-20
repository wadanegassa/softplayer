import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/glass_container.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // The same paths used by PlaylistProvider._performDeepScan
  static const List<String> _scannedPaths = [
    '/storage/emulated/0/Download',
    '/storage/emulated/0/Music',
    '/storage/emulated/0/Movies',
    '/storage/emulated/0/DCIM',
    '/storage/emulated/0/Pictures',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Video',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio',
    '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Video',
    '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Audio',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 120,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: const SizedBox.shrink(),
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      'Settings',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  ),
                ),

                SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Appearance ──────────────────────────────────────
                    _buildSectionHeader('Appearance', subColor),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: isDark ? 'Enabled' : 'Disabled',
                      onTap: () =>
                          context.read<ThemeProvider>().toggleBrightness(),
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) =>
                            context.read<ThemeProvider>().toggleBrightness(),
                        activeThumbColor: colorScheme.primary,
                      ),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.palette_outlined,
                      title: 'Theme Color',
                      subtitle: 'Cycle accent color',
                      onTap: () {
                        const colors = [
                          Color(0xFFFF3B30),
                          Colors.blueAccent,
                          Colors.purpleAccent,
                          Colors.orangeAccent,
                          Colors.pinkAccent,
                        ];
                        final current = theme.primaryColor.toARGB32();
                        final idx = colors.indexWhere(
                            (c) => c.toARGB32() == current);
                        final next = colors[(idx + 1) % colors.length];
                        context.read<ThemeProvider>().setPrimaryColor(next);
                      },
                      trailing: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.restore_rounded,
                      title: 'Reset Appearance',
                      subtitle: 'Restore default theme and color',
                      onTap: () {
                        context
                            .read<ThemeProvider>()
                            .setPrimaryColor(const Color(0xFFFF3B30));
                        if (!isDark) {
                          context.read<ThemeProvider>().toggleBrightness();
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Appearance reset to default'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // ── Library ─────────────────────────────────────────
                    _buildSectionHeader('Library', subColor),
                    Selector<PlaylistProvider, bool>(
                      selector: (_, p) => p.isScanning,
                      builder: (context, scanning, _) {
                        return _buildSettingTile(
                          context,
                          isDark: isDark,
                          icon: Icons.refresh_rounded,
                          title: 'Scan Media',
                          subtitle: scanning
                              ? 'Scanning your device…'
                              : 'Refresh your library',
                          onTap: scanning
                              ? null
                              : () => context
                                  .read<PlaylistProvider>()
                                  .scanMedia(),
                          trailing: scanning
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        colorScheme.primary),
                                  ),
                                )
                              : Icon(Icons.refresh,
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.5)),
                        );
                      },
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.folder_open_outlined,
                      title: 'Media Folders',
                      subtitle: 'View scanned locations',
                      onTap: () => _showMediaFoldersDialog(context),
                    ),

                    const SizedBox(height: 24),

                    // ── Playback ─────────────────────────────────────────
                    _buildSectionHeader('Playback', subColor),
                    Selector<PlayerProvider, bool>(
                      selector: (_, p) => p.gaplessEnabled,
                      builder: (context, gapless, _) {
                        return _buildSettingTile(
                          context,
                          isDark: isDark,
                          icon: Icons.queue_music_rounded,
                          title: 'Gapless Playback',
                          subtitle: gapless
                              ? 'Tracks transition without silence'
                              : 'Disabled',
                          onTap: () => context
                              .read<PlayerProvider>()
                              .setGaplessEnabled(!gapless),
                          trailing: Switch(
                            value: gapless,
                            onChanged: (v) => context
                                .read<PlayerProvider>()
                                .setGaplessEnabled(v),
                            activeThumbColor: colorScheme.primary,
                          ),
                        );
                      },
                    ),
                    Selector<PlayerProvider, (bool, int)>(
                      selector: (_, p) => (p.crossfadeEnabled, p.crossfadeSeconds),
                      builder: (context, value, _) {
                        final enabled = value.$1;
                        final seconds = value.$2;
                        return _buildSettingTile(
                          context,
                          isDark: isDark,
                          icon: Icons.graphic_eq_rounded,
                          title: 'Crossfade',
                          subtitle: enabled
                              ? 'Fade between tracks ($seconds sec)'
                              : 'Disabled',
                          onTap: () => context
                              .read<PlayerProvider>()
                              .setCrossfadeEnabled(!enabled),
                          trailing: Switch(
                            value: enabled,
                            onChanged: (v) => context
                                .read<PlayerProvider>()
                                .setCrossfadeEnabled(v),
                            activeThumbColor: colorScheme.primary,
                          ),
                        );
                      },
                    ),
                    Selector<PlayerProvider, int>(
                      selector: (_, p) => p.crossfadeSeconds,
                      builder: (context, seconds, _) {
                        return _buildSettingTile(
                          context,
                          isDark: isDark,
                          icon: Icons.timelapse_rounded,
                          title: 'Crossfade Length',
                          subtitle: '$seconds seconds',
                          onTap: () {
                            final next = seconds >= 8 ? 2 : seconds + 1;
                            context
                                .read<PlayerProvider>()
                                .setCrossfadeSeconds(next);
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // ── About ────────────────────────────────────────────
                    _buildSectionHeader('About', subColor),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.info_outline_rounded,
                      title: 'About SoftPlayer',
                      subtitle:
                          'Offline-first, aesthetics-first media player',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AboutScreen()),
                      ),
                    ),

                    const SizedBox(height: 100),
                  ]),
                ),
              ],
            ),
          ),

          // Close button
          Positioned(
            top: 10,
            right: 10,
            child: SafeArea(
              child: IconButton(
                icon: Icon(Icons.close, color: textColor, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMediaFoldersDialog(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Scanned Folders',
            style:
                TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SoftPlayer scans the following locations on your device:',
                style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: 13),
              ),
              const SizedBox(height: 16),
              ..._scannedPaths.map((path) => _FolderItem(path: path)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Done',
                style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassContainer(
        padding: EdgeInsets.zero,
        borderRadius: 15,
        child: ListTile(
          leading: Icon(icon, color: textColor.withValues(alpha: 0.7)),
          title: Text(title,
              style: TextStyle(
                  color: textColor, fontWeight: FontWeight.normal)),
          subtitle: Text(subtitle,
              style: TextStyle(color: subColor, fontSize: 12)),
          trailing: trailing ??
              Icon(Icons.arrow_forward_ios, color: subColor, size: 14),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _FolderItem extends StatelessWidget {
  final String path;
  const _FolderItem({required this.path});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.folder_rounded,
              size: 18, color: color.primary.withValues(alpha: 0.8)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              path,
              style: TextStyle(
                  fontSize: 12,
                  color: color.onSurface.withValues(alpha: 0.7)),
            ),
          ),
        ],
      ),
    );
  }
}
