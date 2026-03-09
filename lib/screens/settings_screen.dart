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
    final playlist = context.watch<PlaylistProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: context.watch<ThemeProvider>().backgroundGradient,
            ),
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
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.refresh_rounded,
                      title: 'Scan Media',
                      subtitle: playlist.isScanning ? 'Scanning...' : 'Refresh your library',
                      onTap: () => playlist.scanMedia(),
                      trailing: playlist.isScanning 
                        ? SizedBox(
                            width: 20, 
                            height: 20, 
                            child: CircularProgressIndicator(
                              strokeWidth: 2, 
                              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                            )
                          )
                        : Icon(Icons.refresh, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
                    ),
                    _buildSettingTile(
                      context,
                      isDark: isDark,
                      icon: Icons.folder_open_outlined,
                      title: 'Media Folders',
                      subtitle: 'Manage scanned locations',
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
                      icon: Icons.help_outline,
                      title: 'Help & Feedback',
                      subtitle: 'Get support or suggest features',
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
