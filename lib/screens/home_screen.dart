import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:softplayer/screens/search_screen.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/mini_video_player.dart';
import '../widgets/home_media_card.dart';
import '../widgets/home_favorite_card.dart';
import 'package:share_plus/share_plus.dart';
import 'audio_library_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/selection_provider.dart';
import '../models/media_model.dart';
import '../services/open_media_service.dart';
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

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final playlist = context.read<PlaylistProvider>();
      final player = context.read<PlayerProvider>();
      final video = context.read<VideoPlayerProvider>();
      await playlist.scanMedia();
      if (!mounted) return;
      // Don't fight an external "Open with" launch.
      if (OpenMediaService.instance.openedFromExternal) return;
      final restoredVideo =
          await video.restoreLastSession(playlist.allMedia, player);
      if (!restoredVideo && mounted) {
        await player.restoreLastSession(playlist.allMedia);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _pageForIndex(int index) {
    switch (index) {
      case 0:
        return HomeView(onNavigate: _onItemTapped);
      case 1:
        return const AudioLibraryScreen();
      case 2:
        return const VideoLibraryScreen();
      case 3:
        return const PlaylistLibraryScreen();
      case 4:
        return const FavoriteLibraryScreen();
      default:
        return const SizedBox.shrink();
    }
  }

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
    
    // Use targeted Selectors instead of top-level select to prevent nuclear rebuilds
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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
                          builder: (context) {
                            return IconButton(
                              icon: Icon(
                                Icons.menu_rounded,
                                color: colorScheme.onSurface,
                                size: 28,
                              ),
                              onPressed: () {
                                Scaffold.of(context).openDrawer();
                              },
                            );
                          },
                        ),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.08),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                )),
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            _titles[_selectedIndex],
                            key: ValueKey<int>(_selectedIndex),
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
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
                            if (_selectedIndex == 1 || _selectedIndex == 2)
                              Builder(
                                builder: (context) {
                                  final currentSort = context.watch<PlaylistProvider>().sortMode;
                                  final modeLabels = {
                                    SortMode.dateAdded: 'Last Added',
                                    SortMode.alphabetical: 'Alphabetical',
                                    SortMode.recent: 'Last Played',
                                    SortMode.size: 'File Size',
                                    SortMode.duration: 'Duration',
                                  };
                                  return PopupMenuButton<SortMode>(
                                    icon: Icon(
                                      Icons.swap_vert_rounded,
                                      color: colorScheme.onSurface,
                                      size: 28,
                                    ),
                                    tooltip: 'Sort',
                                    onSelected: (mode) =>
                                        context.read<PlaylistProvider>().sortMode = mode,
                                    itemBuilder: (context) =>
                                        SortMode.values.map((mode) {
                                      final selected = mode == currentSort;
                                      return PopupMenuItem<SortMode>(
                                        value: mode,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (selected)
                                              Padding(
                                                padding: const EdgeInsets.only(right: 12),
                                                child: Icon(Icons.check, size: 18, color: theme.primaryColor),
                                              )
                                            else
                                              const SizedBox(width: 30),
                                            Text(modeLabels[mode]!),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),

                            if (_selectedIndex != 0)
                              Selector<ThemeProvider, bool>(
                                selector: (_, tp) => tp.isGridView,
                                builder: (context, isGridView, child) {
                                  return IconButton(
                                    icon: Icon(
                                      isGridView
                                          ? Icons.view_list_rounded
                                          : Icons.grid_view_rounded,
                                      color: colorScheme.onSurface,
                                      size: 28,
                                    ),
                                    onPressed: () => context
                                        .read<ThemeProvider>()
                                        .toggleViewMode(),
                                    tooltip: isGridView
                                        ? 'List View'
                                        : 'Grid View',
                                  );
                                },
                              ),

                            PopupMenuButton<int>(
                              icon: Icon(
                                Icons.more_vert,
                                color: colorScheme.onSurface,
                                size: 28,
                              ),
                              tooltip: 'Settings & more',
                              offset: const Offset(0, 50),
                              constraints: const BoxConstraints(
                                minWidth: 240,
                                maxWidth: 320,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              color: colorScheme.surface,
                              elevation: 4,
                              iconColor: colorScheme.onSurface,
                              surfaceTintColor: colorScheme.surface,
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

                  // Active Screen - PageView for sliding navigation as requested
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      itemCount: 5,
                      itemBuilder: (context, index) => _pageForIndex(index),
                    ),
                  ),
                ],
              ),

            // Mini Player - Targeted Selector to avoid broad rebuilds
            Selector2<PlayerProvider, VideoPlayerProvider, bool>(
              selector: (_, p, v) =>
                  (p.currentMedia != null || v.currentMedia != null) &&
                  !v.isMiniPlayer &&
                  !v.isInSystemPip,
              builder: (context, isActive, child) {
                if (!isActive) return const SizedBox.shrink();
                return const Positioned(
                  bottom: 15,
                  left: 20,
                  right: 20,
                  child: MiniPlayer(),
                );
              },
            ),

            // Manually positioned FAB in Stack for Z-order control
            if (_selectedIndex == 3)
              Selector2<PlayerProvider, VideoPlayerProvider, bool>(
                // Move up ONLY for docked players (audio or non-mini video)
                selector: (_, p, v) => (p.currentMedia != null || (v.currentMedia != null && !v.isMiniPlayer)),
                builder: (context, shouldAvoid, child) {
                  return Positioned(
                    bottom: shouldAvoid ? 80.0 : 16.0,
                    right: 16,
                    child: FloatingActionButton(
                      onPressed: () => showCreatePlaylistDialog(context, initialIsAudio: true),
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(Icons.add, color: Colors.white),
                    ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
                  );
                },
              ),

            // Mini Video Player Overlay
            const MiniVideoPlayer(),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: Selector<SelectionProvider, (bool, int)>(
        selector: (_, s) => (s.isSelectionMode, s.selectedCount),
        builder: (context, sel, child) {
          final selection = context.read<SelectionProvider>();
          if (sel.$1) {
            return _buildSelectionToolbar(context, selection);
          }
          return RepaintBoundary(
            child: Theme(
              data: Theme.of(context).copyWith(
                splashFactory: InkRipple.splashFactory,
                splashColor: theme.primaryColor.withValues(alpha: 0.14),
                highlightColor: theme.primaryColor.withValues(alpha: 0.06),
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                enableFeedback: true,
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
                mouseCursor: SystemMouseCursors.click,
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
          Flexible(
            child: Text(
              '${selection.selectedCount} selected',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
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
                  showCreatePlaylistDialog(context, initialIsAudio: context.read<PlaylistProvider>().audioPlaylists.isNotEmpty || context.read<PlaylistProvider>().audioMedia.isNotEmpty);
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
      player.toggleShuffle();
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
                'Ultra-Modern SoftPlayer v1.0.8',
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
  void initState() {
    super.initState();
    // Smart default: If only video playlists or favorites exist, set toggle to video
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playlist = context.read<PlaylistProvider>();
      if (playlist.audioPlaylists.isEmpty && playlist.videoPlaylists.isNotEmpty) {
        setState(() => _isPlaylistAudio = false);
      }
      if (playlist.audioFavorites.isEmpty && playlist.videoFavorites.isNotEmpty) {
        setState(() => _isFavoriteAudio = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Selector<PlaylistProvider, ({bool hasPlaylists, bool hasFavorites})>(
      selector: (_, playlist) => (
        hasPlaylists: playlist.audioPlaylists.isNotEmpty ||
            playlist.videoPlaylists.isNotEmpty,
        hasFavorites: playlist.audioFavorites.isNotEmpty ||
            playlist.videoFavorites.isNotEmpty,
      ),
      builder: (context, flags, _) {
        final hasPlaylists = flags.hasPlaylists;
        final hasFavorites = flags.hasFavorites;

        final sections = <Widget>[
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ];

        if (hasPlaylists) {
          sections.add(_buildPlaylistsSection(context, textColor));
          sections.add(const SliverToBoxAdapter(child: SizedBox(height: 32)));
        }

        if (hasFavorites) {
          sections.add(_buildFavoritesSection(context, textColor));
          sections.add(const SliverToBoxAdapter(child: SizedBox(height: 32)));
        }

        sections.add(_buildAudiosSection(context, textColor));
        sections.add(const SliverToBoxAdapter(child: SizedBox(height: 32)));
        sections.add(_buildVideosSection(context, textColor));
        sections.add(const SliverToBoxAdapter(child: SizedBox(height: 20)));

        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: sections,
          ),
        );
      },
    );
  }

  Widget _buildFavoritesSection(BuildContext context, Color textColor) {
    return SliverMainAxisGroup(
      slivers: [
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
            height: 250,
            child: Selector<PlaylistProvider, List<MediaModel>>(
              selector: (context, playlist) => _isFavoriteAudio
                  ? playlist.audioFavorites
                  : playlist.videoFavorites,
              builder: (context, favorites, child) {
                if (favorites.isEmpty) {
                  return _buildEmptyState(
                    context,
                    'No ${_isFavoriteAudio ? 'audio' : 'video'} favorites yet',
                    Icons.favorite_rounded,
                    () => widget.onNavigate(4),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 400,
                  itemCount: favorites.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return HomeFavoritesOverviewCard(isAudio: _isFavoriteAudio);
                    }
                    final favorite = favorites[index - 1];
                    return HomeFavoriteCard(
                      media: favorite,
                      heroTag: 'fav-${favorite.id}',
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAudiosSection(BuildContext context, Color textColor) {
    return SliverMainAxisGroup(
      slivers: [
        _buildSectionHeader(
          context,
          'Your Audios',
          textColor,
          () => widget.onNavigate(1),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 220,
            child: Selector<PlaylistProvider, ({List<MediaModel> media, bool isScanning})>(
              selector: (context, playlist) => (
                media: playlist.audioMedia,
                isScanning: playlist.isScanning,
              ),
              builder: (context, state, child) {
                final audioMedia = state.media;
                final isScanning = state.isScanning;

                if (audioMedia.isEmpty && isScanning) {
                  return _buildMediaSkeletonCards();
                }

                if (audioMedia.isEmpty) {
                  return _buildEmptyState(
                    context,
                    'No audio found',
                    Icons.music_note_rounded,
                    () => widget.onNavigate(1),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 400,
                  itemCount: audioMedia.length > 15 ? 15 : audioMedia.length,
                  itemBuilder: (context, index) {
                    final media = audioMedia[index];
                    return HomeMediaCard(
                      media: media,
                      heroTag: 'audio-${media.id}',
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideosSection(BuildContext context, Color textColor) {
    return SliverMainAxisGroup(
      slivers: [
        _buildSectionHeader(
          context,
          'Your Videos',
          textColor,
          () => widget.onNavigate(2),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 220,
            child: Selector<PlaylistProvider, ({List<MediaModel> media, bool isScanning})>(
              selector: (context, playlist) => (
                media: playlist.videoMedia,
                isScanning: playlist.isScanning,
              ),
              builder: (context, state, child) {
                final videoMedia = state.media;
                final isScanning = state.isScanning;

                if (videoMedia.isEmpty && isScanning) {
                  return _buildMediaSkeletonCards();
                }

                if (videoMedia.isEmpty) {
                  return _buildEmptyState(
                    context,
                    'No videos found',
                    Icons.videocam_rounded,
                    () => widget.onNavigate(2),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 400,
                  itemCount: videoMedia.length > 15 ? 15 : videoMedia.length,
                  itemBuilder: (context, index) {
                    final media = videoMedia[index];
                    return HomeMediaCard(
                      media: media,
                      heroTag: 'video-${media.id}',
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Returns a shimmer row of skeleton cards that match [HomeMediaCard]'s
  /// 140 × 140 artwork + title + artist layout. Displayed while scanning.
  Widget _buildMediaSkeletonCards() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.07);
    final highlightColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.14);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Artwork placeholder
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                const SizedBox(height: 12),
                // Title placeholder
                Container(
                  width: 110,
                  height: 13,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                // Artist placeholder
                Container(
                  width: 75,
                  height: 11,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaylistsSection(BuildContext context, Color textColor) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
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
            height: 250,
            child: Selector<PlaylistProvider, Map<String, List<String>>>(
              selector: (context, playlist) => _isPlaylistAudio
                  ? playlist.audioPlaylists
                  : playlist.videoPlaylists,
              builder: (context, playlists, child) {
                if (playlists.isEmpty) {
                  return _buildEmptyState(
                    context,
                    'No ${_isPlaylistAudio ? 'audio' : 'video'} playlists yet',
                    Icons.playlist_add_rounded,
                    () => widget.onNavigate(3),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 400,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final name = playlists.keys.elementAt(index);
                    return HomePlaylistCard(
                      playlistName: name,
                      isAudio: _isPlaylistAudio,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 36,
              color: theme.primaryColor.withValues(alpha: 0.6),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .scale(begin: const Offset(0.88, 0.88), end: const Offset(1.08, 1.08), duration: 2000.ms),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to explore',
              style: TextStyle(
                color: theme.primaryColor.withValues(alpha: 0.45),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
