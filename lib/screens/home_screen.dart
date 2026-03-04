import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:softplayer/screens/search_screen.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/media_tile.dart';
import 'audio_library_screen.dart';
import 'video_library_screen.dart';
import 'favorite_library_screen.dart';
import 'playlist_library_screen.dart';
import 'settings_screen.dart';
import '../widgets/drawer.dart';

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
    const PlaylistLibraryScreen(),
    const FavoriteLibraryScreen(),
  ];

  final List<String> _titles = [
    'Home',
    'Audio',
    'Video',
    'Playlist',
    'Favorite',
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: themeProvider.brightness == Brightness.dark
          ? const Color(0xFF0F0F14)
          : Colors.white,
      body: SafeArea(
        child: Stack(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5.0,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          // Wrap with a Builder to get the correct context
                          builder: (context) {
                            return IconButton(
                              icon: Icon(
                                Icons.sort,
                                color:
                                    themeProvider.brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                size: 28,
                              ),
                              onPressed: () {
                                Scaffold.of(context).openDrawer();
                              },
                            );
                          },
                        ),

                        Text(
                          _titles[_selectedIndex],
                          style: TextStyle(
                            color: themeProvider.brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.search_outlined,
                                color:
                                    themeProvider.brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                size: 28,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SearchScreen(),
                                  ),
                                );
                              },
                            ),

                            PopupMenuButton<int>(
                              icon: Icon(
                                Icons.more_vert,
                                color:
                                    themeProvider.brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                size: 28,
                              ),
                              // Optional: tooltip when long-pressed
                              tooltip: 'Settings & more',
                              // Position the menu below the button (default is already good)
                              offset: const Offset(0, 50),
                              // Shape / style (optional - matches modern look)
                              constraints: const BoxConstraints(
                                minWidth:
                                    240, // ← start here (default is ~200–220)
                                maxWidth:
                                    320, // optional: cap it so it doesn't go too wide on big screens
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              color: themeProvider.brightness == Brightness.dark
                                  ? Colors.grey[900]
                                  : Colors.white,
                              elevation: 4,
                              iconColor:
                                  themeProvider.brightness == Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
                              surfaceTintColor:
                                  themeProvider.brightness == Brightness.dark
                                  ? Colors.grey[900]
                                  : Colors.white,
                              // The menu items
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<int>>[
                                    PopupMenuItem<int>(
                                      value: 1,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.settings_outlined,
                                          color:
                                              themeProvider.brightness ==
                                                  Brightness.dark
                                              ? Colors.white
                                              : Colors.black,
                                          size: 20,
                                        ),
                                        title: Text('Settings'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 2,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.person,
                                          color:
                                              themeProvider.brightness ==
                                                  Brightness.dark
                                              ? Colors.white
                                              : Colors.black,
                                          size: 20,
                                        ),
                                        title: Text('Profile'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 3,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.notifications,
                                          color:
                                              themeProvider.brightness ==
                                                  Brightness.dark
                                              ? Colors.white
                                              : Colors.black,
                                          size: 20,
                                        ),
                                        title: Text('Notifications'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 4,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.help_outline,
                                          color:
                                              themeProvider.brightness ==
                                                  Brightness.dark
                                              ? Colors.white
                                              : Colors.black,
                                          size: 20,
                                        ),
                                        title: Text('Help & Feedback'),
                                      ),
                                    ),
                                    // const PopupMenuDivider(),
                                  ],
                              // What happens when user selects an item
                              onSelected: (int value) {
                                switch (value) {
                                  case 1:
                                    // Original action: open full Settings screen
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const SettingsScreen(),
                                      ),
                                    );
                                    break;
                                  case 2:
                                    // Example: go to profile
                                    // Navigator.push(... ProfileScreen());
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Profile tapped'),
                                      ),
                                    );
                                    break;
                                  case 3:
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Notifications tapped'),
                                      ),
                                    );
                                    break;
                                  case 4:
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Help tapped'),
                                      ),
                                    );
                                    break;
                                }
                              },
                            ),
                          ],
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
      ),
      drawer: const AppDrawer(),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: themeProvider.brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.black.withValues(alpha: 0.03),
          selectedItemColor: themeProvider.currentTheme.primaryColor,
          unselectedItemColor: themeProvider.brightness == Brightness.dark
              ? Colors.white54
              : Colors.black54,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.normal,
          ),
          elevation: 0, // removes shadow to look closer to your original
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.music_note_outlined),
              activeIcon: Icon(Icons.music_note),
              label: 'Audio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.videocam_outlined),
              activeIcon: Icon(Icons.videocam),
              label: 'Video',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.playlist_play),
              activeIcon: Icon(Icons.playlist_play_outlined),
              label: 'Playlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'Favorite',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final textColor = theme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final favorites = playlist.favorites;

        return CustomScrollView(
          slivers: [
            // Favorites Section
            if (favorites.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Favorites',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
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
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => MediaTile(media: playlist.allMedia[index]),
                childCount: playlist.allMedia.length > 10
                    ? 10
                    : playlist.allMedia.length,
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      },
    );
  }
}
