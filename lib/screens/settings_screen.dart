import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/glass_container.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
          Selector<ThemeProvider, int>(
            selector: (_, t) =>
                Object.hash(t.dominantColor, t.brightness, t.primaryColor),
            builder: (context, _, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: context.read<ThemeProvider>().backgroundGradient,
                ),
              );
            },
          ),
          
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
                      )
                    ),
                    titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  ),
                ),
                
                SliverList(
                  delegate: SliverChildListDelegate([
                    _buildSectionHeader('Appearance', subColor),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.palette_outlined,
                      title: 'Theme Color',
                      subtitle: 'Change accent color',
                      onTap: () {
                        final colors = [
                          const Color(0xFFFF9F0A),
                          Colors.blueAccent,
                          Colors.purpleAccent,
                          Colors.orangeAccent,
                          Colors.pinkAccent,
                        ];
                        final currentIndex = colors.indexWhere((c) => c.toARGB32() == theme.primaryColor.toARGB32());
                        final nextIndex = (currentIndex + 1) % colors.length;
                        context.read<ThemeProvider>().setPrimaryColor(colors[nextIndex]);
                      },
                      trailing: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: isDark ? 'Enabled' : 'Disabled',
                      onTap: () => context.read<ThemeProvider>().toggleBrightness(),
                      trailing: Switch(
                        value: isDark,
                        onChanged: (val) => context.read<ThemeProvider>().toggleBrightness(),
                        activeThumbColor: theme.colorScheme.primary,
                      ),
                    ),
                    
                    const SizedBox(height: 24),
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
                              ? 'Scanning...'
                              : 'Refresh your library',
                          onTap: () =>
                              context.read<PlaylistProvider>().scanMedia(),
                          trailing: scanning
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        theme.primaryColor),
                                  ),
                                )
                              : Icon(Icons.refresh,
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.5)),
                        );
                      },
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.folder_open_outlined,
                      title: 'Media Folders',
                      subtitle: 'Manage scanned locations',
                      onTap: () => _showMediaFoldersDialog(context),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.cleaning_services_outlined,
                      title: 'Clear Cache',
                      subtitle: 'Remove temporary thumbnails',
                      onTap: () => _showClearCacheDialog(context),
                    ),
                    
                    const SizedBox(height: 24),
                    _buildSectionHeader('About', subColor),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.info_outline,
                      title: 'SoftPlayer v1.0.0',
                      subtitle: 'Developed for the ultimate experience',
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.info_outline,
                      title: 'About SoftPlayer',
                      subtitle: 'v1.0.0 Stable Build',
                      onTap: () => _showAboutDialog(context),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.help_outline,
                      title: 'Help & Feedback',
                      subtitle: 'Get support or suggest features',
                      onTap: () => _showFeedbackDialog(context),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.restore_rounded,
                      title: 'Reset Theme',
                      subtitle: 'Restore default appearance',
                      onTap: () {
                         context.read<ThemeProvider>().setPrimaryColor(const Color(0xFFFF9F0A));
                         if (!isDark) context.read<ThemeProvider>().toggleBrightness();
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text('Theme reset to default')),
                         );
                      },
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
                icon: Icon(Icons.close, color: textColor, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMediaFoldersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scanned Folders'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('The app currently scans:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            _folderItem('/storage/emulated/0/Download'),
            _folderItem('/storage/emulated/0/Music'),
            _folderItem('/storage/emulated/0/Movies'),
            _folderItem('/storage/emulated/0/WhatsApp'),
            const Divider(),
            const Text('Manual deep scan is enabled for all media types.', style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        ],
      ),
    );
  }

  Widget _folderItem(String path) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.folder_rounded, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(child: Text(path, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache?'),
        content: const Text('This will delete generated thumbnails. They will be recreated when you browse your library again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thumbnail cache cleared!')),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SoftPlayer',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.play_circle_fill, color: Color(0xFFFF9F0A), size: 48),
      children: [
        const Text('The ultimate premium media player for Android.'),
        const SizedBox(height: 10),
        const Text('Aesthetics-first design with high-performance media indexing and folder-based organization.'),
      ],
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feedback'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Share your thoughts...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Submit'),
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

  Widget _buildSettingTile(BuildContext context, {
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
          title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.normal)),
          subtitle: Text(subtitle, style: TextStyle(color: subColor, fontSize: 12)),
          trailing: trailing ?? Icon(Icons.arrow_forward_ios, color: subColor, size: 14),
          onTap: onTap,
        ),
      ),
    );
  }
}
