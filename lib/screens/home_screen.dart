import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:softplayer/screens/search_screen.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/home_media_card.dart';
import 'package:share_plus/share_plus.dart';
import 'audio_library_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/selection_provider.dart';
import '../models/media_model.dart';
import 'video_library_screen.dart';
import 'playlist_library_screen.dart';
import 'favorite_library_screen.dart';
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
    
    // Use select to prevent rebuilding the entire HomeScreen on minor playback changes
    final bool isPlayerActive = context.select<PlayerProvider, bool>((p) => p.currentMedia != null) || 
                                context.select<VideoPlayerProvider, bool>((v) => v.currentMedia != null);

    final fabLocation = isPlayerActive
        ? const _CustomFabLocation(FloatingActionButtonLocation.endFloat, 80)
        : FloatingActionButtonLocation.endFloat;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Gradient
            Selector<ThemeProvider, LinearGradient>(
              selector: (context, themeProvider) => themeProvider.backgroundGradient,
              builder: (context, gradient, child) => Container(
                decoration: BoxDecoration(gradient: gradient),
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
                                          Icons.shuffle_rounded,
                                          color: colorScheme.onSurface,
                                          size: 20,
                                        ),
                                        title: const Text('Shuffle All'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 2,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.palette_outlined,
                                          color: colorScheme.onSurface,
                                          size: 20,
                                        ),
                                        title: const Text('Accent Color'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 3,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.bar_chart_rounded,
                                          color: colorScheme.onSurface,
                                          size: 20,
                                        ),
                                        title: const Text('Library Stats'),
                                      ),
                                    ),
                                    PopupMenuItem<int>(
                                      value: 4,
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.settings_outlined,
                                          color: colorScheme.onSurface,
                                          size: 20,
                                        ),
                                        title: const Text('Settings'),
                                      ),
                                    ),
                                  ],
                               onSelected: (int value) {
                                  switch (value) {
                                    case 1:
                                      _shuffleAll(context);
                                      break;
                                    case 2:
                                      _showColorPicker(context);
                                      break;
                                    case 3:
                                      _showLibraryStats(context);
                                      break;
                                    case 4:
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const SettingsScreen(),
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
                  icon: Icon(Icons.music_note),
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
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final idsToDelete = selection.selectedIds.toList();
              await playlist.deleteMediaBatch(idsToDelete);
              selection.exitSelectionMode();
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Deleted ${idsToDelete.length} items'),
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _shuffleAll(BuildContext context) {
    final playlist = context.read<PlaylistProvider>();
    final player = context.read<PlayerProvider>();
    final allAudio = playlist.audioMedia;
    if (allAudio.isNotEmpty) {
      final shuffled = List<MediaModel>.from(allAudio)..shuffle();
      player.playMedia(shuffled.first, shuffled);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shuffling entire library... 🔀')),
      );
    }
  }

  void _showColorPicker(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();
    final colors = [
      const Color(0xFFFF9F0A), // Original Orange
      const Color(0xFF2196F3), // Blue
      const Color(0xFF9C27B0), // Purple
      const Color(0xFF4CAF50), // Green
      const Color(0xFFE91E63), // Pink
      const Color(0xFF009688), // Teal
      const Color(0xFFF44336), // Red
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accent Color'),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: colors.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  themeProvider.setPrimaryColor(colors[index]);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: colors[index],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: themeProvider.primaryColor == colors[index]
                          ? Colors.white
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showLibraryStats(BuildContext context) {
    final playlist = context.read<PlaylistProvider>();
    final audioCount = playlist.audioMedia.length;
    final videoCount = playlist.videoMedia.length;
    final favoriteCount = playlist.favorites.length;
    final playlistCount = playlist.playlists.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Library Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _statRow(context, Icons.graphic_eq_rounded, 'Total Songs', audioCount.toString()),
            _statRow(context, Icons.videocam_rounded, 'Total Videos', videoCount.toString()),
            _statRow(context, Icons.favorite_rounded, 'Favorites', favoriteCount.toString()),
            _statRow(context, Icons.playlist_play_rounded, 'Playlists', playlistCount.toString()),
            const Divider(),
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                'Ultra-Modern SoftPlayer v1.0.0',
                style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _statRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Text(label),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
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
                  child: (_isPlaylistAudio
                              ? playlist.audioPlaylists
                              : playlist.videoPlaylists)
                          .isEmpty
                      ? _buildEmptyState(
                          context,
                          'No ${_isPlaylistAudio ? 'audio' : 'video'} playlists yet',
                          Icons.playlist_add_rounded,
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
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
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
                            return HomeMediaCard(
                              media: favorite,
                              heroTag: 'fav-${favorite.id}',
                            );
                          },
                        ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              _buildSectionHeader(
                context,
                'Your Audio',
                textColor,
                () => widget.onNavigate(1),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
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
                            final media = playlist.audioMedia[index];
                            return HomeMediaCard(
                              media: media,
                              heroTag: 'audio-${media.id}',
                            );
                          },
                        ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              _buildSectionHeader(
                context,
                'Your Videos',
                textColor,
                () => widget.onNavigate(2),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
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
                            final media = playlist.videoMedia[index];
                            return HomeMediaCard(
                              media: media,
                              heroTag: 'video-${media.id}',
                            );
                          },
                        ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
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
    BuildContext context,
    String title,
    Color textColor,
    VoidCallback onSeeAll,
  ) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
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

  Widget _buildEmptyState(
    BuildContext context,
    String message,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: theme.primaryColor.withValues(alpha: 0.7),
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 2000.ms),
              const SizedBox(height: 16),
              Text(
                message,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap to create or explore',
                style: TextStyle(
                  color: theme.primaryColor.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
