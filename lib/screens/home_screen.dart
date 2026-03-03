import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/media_tile.dart';
import 'audio_library_screen.dart';
import 'video_library_screen.dart';
import 'favorite_library_screen.dart';
import 'playlist_library_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeView(),
    const AudioLibraryScreen(),
    const VideoLibraryScreen(),
    const FavoriteLibraryScreen(),
    const PlaylistLibraryScreen(),
  ];

  final List<String> _titles = ['Home', 'Audio', 'Video', 'Favorite', 'Playlist'];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    
    return Scaffold(
      backgroundColor: themeProvider.brightness == Brightness.dark ? const Color(0xFF0F0F14) : Colors.white,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: themeProvider.backgroundGradient,
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _titles[_selectedIndex],
                        style: TextStyle(
                          color: themeProvider.brightness == Brightness.dark ? Colors.white : Colors.black,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.settings_outlined, 
                          color: themeProvider.brightness == Brightness.dark ? Colors.white : Colors.black, 
                          size: 28
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SettingsScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                
                // Active Screen
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _screens,
                  ),
                ),
              ],
            ),
          ),
          
          // Mini Player
          const Positioned(
            bottom: 80,
            left: 20,
            right: 20,
            child: MiniPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 70,
        margin: const EdgeInsets.only(bottom: 10, left: 10, right: 10),
        decoration: BoxDecoration(
          color: themeProvider.brightness == Brightness.dark 
            ? Colors.white.withValues(alpha: 0.03) 
            : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: themeProvider.brightness == Brightness.dark ? Colors.white10 : Colors.black12
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, Icons.home_filled, Icons.home_outlined, 'Home'),
            _buildNavItem(1, Icons.music_note, Icons.music_note_outlined, 'Audio'),
            _buildNavItem(2, Icons.videocam, Icons.videocam_outlined, 'Video'),
            _buildNavItem(3, Icons.favorite, Icons.favorite_border, 'Favorite'),
            _buildNavItem(4, Icons.playlist_play, Icons.playlist_play, 'Playlist'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData filledIcon, IconData outlineIcon, String label) {
    final isSelected = _selectedIndex == index;
    final themeProvider = context.read<ThemeProvider>();
    final color = isSelected 
        ? themeProvider.currentTheme.primaryColor 
        : (themeProvider.brightness == Brightness.dark ? Colors.white54 : Colors.black54);
    
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isSelected ? filledIcon : outlineIcon, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final textColor = theme.brightness == Brightness.dark ? Colors.white : Colors.black;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final favorites = playlist.favorites;
        
        return CustomScrollView(
          slivers: [
            // Favorites Section
            if (favorites.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Favorites',
                    style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => MediaTile(media: favorites[index]),
                  childCount: favorites.length > 5 ? 5 : favorites.length,
                ),
              ),
            ],

            // All Media Section (Brief)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Recently Added',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => MediaTile(media: playlist.allMedia[index]),
                childCount: playlist.allMedia.length > 10 ? 10 : playlist.allMedia.length,
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      },
    );
  }
}
