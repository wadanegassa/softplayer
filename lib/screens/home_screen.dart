import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:softplayer/screens/search_screen.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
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

class _CustomFabLocation extends FloatingActionButtonLocation {
  final FloatingActionButtonLocation location;
  final double offsetY;

  const _CustomFabLocation(this.location, this.offsetY);

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final Offset standardOffset = location.getOffset(scaffoldGeometry);
    return Offset(
      standardOffset.dx,
      standardOffset.dx == 0 ? standardOffset.dy : standardOffset.dy - offsetY,
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  late final List<Widget> _screens = [
    HomeView(
      onNavigate: (index) {
        _onItemTapped(index);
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
    final player = context.watch<PlayerProvider>();
    final video = context.watch<VideoPlayerProvider>();

    final bool isPlayerActive =
        player.currentMedia != null || video.currentMedia != null;
    final fabLocation = isPlayerActive
        ? const _CustomFabLocation(FloatingActionButtonLocation.endFloat, 80)
        : FloatingActionButtonLocation.endFloat;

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
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      children: _screens,
                    ),
                  ),
                ],
              ),
            ),

            // Mini Player
            const Positioned(
              bottom: 15,
              left: 20,
              right: 20,
              child: MiniPlayer(),
            ),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      floatingActionButtonLocation: fabLocation,
      floatingActionButton: _selectedIndex == 3
          ? FloatingActionButton(
              onPressed: () => showCreatePlaylistDialog(context),
              backgroundColor: theme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: Consumer<SelectionProvider>(
        builder: (context, selection, child) {
          if (selection.isSelectionMode) {
            return _buildSelectionToolbar(context, selection);
          }
          return Theme(
            data: Theme.of(context).copyWith(
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: colorScheme.onSurface.withValues(alpha: 0.03),
              selectedItemColor: theme.primaryColor,
              unselectedItemColor: colorScheme.onSurface.withValues(
                alpha: 0.54,
              ),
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
              elevation: 0,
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
          );
        },
      ),
    );
  }

  Widget _buildSelectionToolbar(
    BuildContext context,
    SelectionProvider selection,
  ) {
    final theme = Theme.of(context);
    final playlist = context.read<PlaylistProvider>();

    return Container(
      height: 70,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => selection.exitSelectionMode(),
          ),
          Text(
            '${selection.selectedCount} selected',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              List<MediaModel> currentList = [];
              if (_selectedIndex == 1) currentList = playlist.audioMedia;
              if (_selectedIndex == 2) currentList = playlist.videoMedia;
              if (_selectedIndex == 0) currentList = playlist.allMedia;
              selection.toggleAll(currentList);
            },
            tooltip: 'Select All',
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              playlist.toggleFavoritesBatch(selection.selectedIds.toList());
              selection.exitSelectionMode();
            },
            tooltip: 'Favorite',
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add),
            onPressed: () =>
                _showBatchPlaylistDialog(context, selection, playlist),
            tooltip: 'Add to Playlist',
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final selectedMedia = playlist.allMedia
                  .where((m) => selection.selectedIds.contains(m.id))
                  .toList();
              final paths = selectedMedia.map((m) => XFile(m.path)).toList();
              if (paths.isNotEmpty) {
                await Share.shareXFiles(
                  paths,
                  text: 'Check out these media files!',
                );
              }
            },
            tooltip: 'Share',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, selection, playlist),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }

  void _showBatchPlaylistDialog(
    BuildContext context,
    SelectionProvider selection,
    PlaylistProvider playlist,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final playlists = playlist.playlists.keys;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add Selected to Playlist',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (playlists.isEmpty)
                const ListTile(title: Text('No playlists yet'))
              else
                ...playlists.map(
                  (name) => ListTile(
                    leading: const Icon(Icons.playlist_add),
                    title: Text(name),
                    onTap: () {
                      playlist.addToPlaylistBatch(
                        name,
                        selection.selectedIds.toList(),
                      );
                      selection.exitSelectionMode();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Create New Playlist'),
                onTap: () {
                  Navigator.pop(context);
                  showCreatePlaylistDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    SelectionProvider selection,
    PlaylistProvider playlist,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Items?'),
        content: Text(
          'Are you sure you want to delete ${selection.selectedCount} items permanently from your device?',
>>>>>>> 3831059 (feat(home): replace IndexedStack with PageView and add FAB offset for MiniPlayer)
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

class HomeView extends StatelessWidget {
  final Function(int) onNavigate;
  const HomeView({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
<<<<<<< HEAD
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Text(
                  'Featured Playlists',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 160,
                child: playlist.playlists.isEmpty
                    ? _buildEmptyState(context, 'No playlists yet', Icons.queue_music_rounded, () => onNavigate(3))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.playlists.length,
                        itemBuilder: (context, index) {
                          final name = playlist.playlists.keys.elementAt(index);
                          final count = playlist.playlists[name]?.length ?? 0;
                          return HomePlaylistCard(
                            playlistName: name,
                            trackCount: count,
                          );
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            _buildSectionHeader('Your Audio', textColor, () => onNavigate(1)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: playlist.audioMedia.isEmpty
                    ? _buildEmptyState(context, 'No audio found', Icons.music_note_rounded, () => onNavigate(1))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.audioMedia.length > 15 ? 15 : playlist.audioMedia.length,
                        itemBuilder: (context, index) {
                          return HomeMediaCard(media: playlist.audioMedia[index]);
                        },
=======
        return RefreshIndicator(
          onRefresh: () => playlist.scanMedia(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Featured Playlists Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Featured Playlists',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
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
                      Expanded(
                        child: Text(
                          'Your Favorites',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildPillToggle(
                        'Audio',
                        'Video',
                        _isFavoriteAudio,
                        (val) => setState(() => _isFavoriteAudio = val),
>>>>>>> 3831059 (feat(home): replace IndexedStack with PageView and add FAB offset for MiniPlayer)
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            _buildSectionHeader('Your Videos', textColor, () => onNavigate(2)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: playlist.videoMedia.isEmpty
                    ? _buildEmptyState(context, 'No videos found', Icons.videocam_rounded, () => onNavigate(2))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.videoMedia.length > 15 ? 15 : playlist.videoMedia.length,
                        itemBuilder: (context, index) {
                          return HomeMediaCard(media: playlist.videoMedia[index]);
                        },
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            _buildSectionHeader('Your Favorites', textColor, () => onNavigate(4)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: playlist.favorites.isEmpty
                    ? _buildEmptyState(context, 'No favorites yet', Icons.favorite_rounded, () => onNavigate(4))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: playlist.favorites.length,
                        itemBuilder: (context, index) {
                          return HomeMediaCard(media: playlist.favorites[index]);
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

  Widget _buildSectionHeader(String title, Color textColor, VoidCallback onSeeAll) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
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

  Widget _buildEmptyState(BuildContext context, String message, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.3 : 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.1),
          ),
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
