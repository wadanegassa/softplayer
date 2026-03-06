import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:softplayer/screens/search_screen.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/home_media_card.dart';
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

  late final List<Widget> _screens = [
    HomeView(
      onNavigate: (index) {
        setState(() => _selectedIndex = index);
      },
    ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Gradient
            Container(
              decoration: BoxDecoration(
                gradient: context.watch<ThemeProvider>().backgroundGradient,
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
                                color: colorScheme.onSurface,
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
                            color: colorScheme.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.search_outlined,
                                color: colorScheme.onSurface,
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
                                color: colorScheme.onSurface,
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
                              color: colorScheme.surface,
                              elevation: 4,
                              iconColor: colorScheme.onSurface,
                              surfaceTintColor: colorScheme.surface,
                              // The menu items
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<int>>[
                                    PopupMenuItem<int>(
                                      value: 1,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.settings_outlined,
                                          color: colorScheme.onSurface,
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
                                          color: colorScheme.onSurface,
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
                                          color: colorScheme.onSurface,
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
                                          color: colorScheme.onSurface,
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
            Consumer2<PlayerProvider, VideoPlayerProvider>(
              builder: (context, player, video, child) {
                if (player.currentMedia == null && video.currentMedia == null) {
                  return const SizedBox.shrink();
                }
                return const Positioned(
                  bottom: 15,
                  left: 20,
                  right: 20,
                  child: MiniPlayer(),
                );
              },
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
          backgroundColor: colorScheme.onSurface.withValues(alpha: 0.03),
          selectedItemColor: theme.primaryColor,
          unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.54),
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

class HomeView extends StatefulWidget {
  final Function(int) onNavigate;
  const HomeView({super.key, required this.onNavigate});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _isPlaylistAudio = true;
  bool _isFavoriteAudio = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Featured Playlists Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Featured Playlists',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildPillToggle(
                      'Audio',
                      'Video',
                      _isPlaylistAudio,
                      (val) => setState(() => _isPlaylistAudio = val),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180,
                child: playlist.playlists.isEmpty
                    ? _buildEmptyState(
                        context,
                        'No playlists yet',
                        Icons.queue_music_rounded,
                        () => widget.onNavigate(3),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _isPlaylistAudio
                            ? playlist.audioPlaylists.length
                            : playlist.videoPlaylists.length,
                        itemBuilder: (context, index) {
                          final playlists = _isPlaylistAudio
                              ? playlist.audioPlaylists
                              : playlist.videoPlaylists;
                          final name = playlists.keys.elementAt(index);
                          final count = playlists[name]?.length ?? 0;
                          return HomePlaylistCard(
                            playlistName: name,
                            trackCount: count,
                            isAudio: _isPlaylistAudio,
                          );
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Your Favorites Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Favorites',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildPillToggle(
                      'Audio',
                      'Video',
                      _isFavoriteAudio,
                      (val) => setState(() => _isFavoriteAudio = val),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180,
                child:
                    (_isFavoriteAudio
                            ? playlist.audioFavorites
                            : playlist.videoFavorites)
                        .isEmpty
                    ? _buildEmptyState(
                        context,
                        'No ${_isFavoriteAudio ? 'audio' : 'video'} favorites yet',
                        Icons.favorite_rounded,
                        () => widget.onNavigate(4),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount:
                            (_isFavoriteAudio
                                    ? playlist.audioFavorites
                                    : playlist.videoFavorites)
                                .length,
                        itemBuilder: (context, index) {
                          final favorite = (_isFavoriteAudio
                              ? playlist.audioFavorites
                              : playlist.videoFavorites)[index];
                          return HomeMediaCard(media: favorite);
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            _buildSectionHeader(
              'Your Audio',
              textColor,
              () => widget.onNavigate(1),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: playlist.audioMedia.isEmpty
                    ? _buildEmptyState(
                        context,
                        'No audio found',
                        Icons.music_note_rounded,
                        () => widget.onNavigate(1),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.audioMedia.length > 15
                            ? 15
                            : playlist.audioMedia.length,
                        itemBuilder: (context, index) {
                          return HomeMediaCard(
                            media: playlist.audioMedia[index],
                          );
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            _buildSectionHeader(
              'Your Videos',
              textColor,
              () => widget.onNavigate(2),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: playlist.videoMedia.isEmpty
                    ? _buildEmptyState(
                        context,
                        'No videos found',
                        Icons.videocam_rounded,
                        () => widget.onNavigate(2),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.videoMedia.length > 15
                            ? 15
                            : playlist.videoMedia.length,
                        itemBuilder: (context, index) {
                          return HomeMediaCard(
                            media: playlist.videoMedia[index],
                          );
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      },
    );
  }

  Widget _buildPillToggle(
    String leftText,
    String rightText,
    bool isLeftSelected,
    Function(bool) onChanged,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 140,
      height: 36,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isLeftSelected
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: Container(
              width: 70,
              height: 36,
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(true),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      leftText,
                      style: TextStyle(
                        color: isLeftSelected
                            ? Colors.white
                            : theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                        fontSize: 12,
                        fontWeight: isLeftSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(false),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      rightText,
                      style: TextStyle(
                        color: !isLeftSelected
                            ? Colors.white
                            : theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                        fontSize: 12,
                        fontWeight: !isLeftSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    Color textColor,
    VoidCallback onSeeAll,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Show all',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String message,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(
            alpha: isDark ? 0.3 : 0.5,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: colorScheme.onSurface.withValues(alpha: 0.3),
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
