import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../core/layout/library_layout.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../widgets/grouped_list_template.dart';
import '../models/media_model.dart';
import 'folder_detail_screen.dart';
import 'album_detail_screen.dart';
import 'artist_detail_screen.dart';

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  State<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends State<AudioLibraryScreen>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: subColor,
          indicatorColor: theme.primaryColor,
          dividerColor: Colors.transparent,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          enableFeedback: true,
          splashBorderRadius: BorderRadius.circular(12),
          physics: const BouncingScrollPhysics(),
          tabs: const [
            Tab(text: 'Songs'),
            Tab(text: 'Albums'),
            Tab(text: 'Artists'),
            Tab(text: 'Folders'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildAllSongsTab(context, subColor),
              _buildAlbumsTab(context, subColor),
              _buildArtistsTab(context, subColor),
              _buildFoldersTab(context, subColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllSongsTab(BuildContext context, Color subColor) {
    return Selector2<PlaylistProvider, ThemeProvider, (List<MediaModel>, bool)>(
      selector: (_, provider, theme) =>
          (provider.audioMedia, theme.isGridView),
      builder: (context, data, child) {
        final audioList = data.$1;
        final isGridView = data.$2;
        if (audioList.isEmpty) {
          return _buildEmptyState(context, 'No audio files found', subColor);
        }

        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: isGridView
              ? GridView.builder(
                  padding: const EdgeInsets.only(
                      top: 16, bottom: 100, left: 16, right: 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: libraryMediaGridDelegate(context),
                  itemCount: audioList.length,
                  itemBuilder: (context, index) => MediaGridTile(
                    key: ValueKey(audioList[index].id),
                    media: audioList[index],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100, top: 8),
                  physics: const AlwaysScrollableScrollPhysics(),
                  cacheExtent: 400,
                  itemExtent: 84.0,
                  itemCount: audioList.length,
                  itemBuilder: (context, index) => MediaTile(
                    key: ValueKey(audioList[index].id),
                    media: audioList[index],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildAlbumsTab(BuildContext context, Color subColor) {
    return Selector<PlaylistProvider, List<String>>(
      selector: (_, provider) => provider.audioAlbumNames,
      builder: (context, albumNames, child) {
        final albumMap = context.read<PlaylistProvider>().audioAlbums;
        final primary = Theme.of(context).primaryColor;

        return GroupedListTemplate(
          items: albumNames,
          emptyMessage: 'No albums found',
          leadingBuilder: (ctx, albumName) {
            final tracks = albumMap[albumName]!;
            final first = tracks.first;
            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 48,
                height: 48,
                color: primary.withValues(alpha: 0.1),
                child: first.artPath != null
                    ? Image.file(
                        File(first.artPath!),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.album_rounded, color: primary.withValues(alpha: 0.4)),
                      )
                    : Icon(Icons.album_rounded, color: primary.withValues(alpha: 0.4)),
              ),
            );
          },
          title: (albumName) => albumName,
          subtitle: (albumName) {
            final tracks = albumMap[albumName]!;
            final artist = tracks.first.artist;
            final count = tracks.length;
            return '$artist · $count ${count == 1 ? "song" : "songs"}';
          },
          onTap: (ctx, albumName) {
            final tracks = albumMap[albumName]!;
            Navigator.of(ctx).push(
              MaterialPageRoute(
                builder: (context) => AlbumDetailScreen(
                  albumName: albumName,
                  mediaList: tracks,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildArtistsTab(BuildContext context, Color subColor) {
    return Selector<PlaylistProvider, List<String>>(
      selector: (_, provider) => provider.audioArtistNames,
      builder: (context, artistNames, child) {
        final artistMap = context.read<PlaylistProvider>().audioArtists;
        final primary = Theme.of(context).primaryColor;

        return GroupedListTemplate(
          items: artistNames,
          emptyMessage: 'No artists found',
          leadingBuilder: (ctx, artistName) => CircleAvatar(
            radius: 24,
            backgroundColor: primary.withValues(alpha: 0.1),
            child: Icon(Icons.person_rounded, color: primary.withValues(alpha: 0.4)),
          ),
          title: (artistName) => artistName,
          subtitle: (artistName) {
            final tracks = artistMap[artistName]!;
            final count = tracks.length;
            return '$count ${count == 1 ? "song" : "songs"}';
          },
          onTap: (ctx, artistName) {
            final tracks = artistMap[artistName]!;
            Navigator.of(ctx).push(
              MaterialPageRoute(
                builder: (context) => ArtistDetailScreen(
                  artistName: artistName,
                  mediaList: tracks,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFoldersTab(BuildContext context, Color subColor) {
    return Selector<PlaylistProvider, List<String>>(
      selector: (_, provider) => provider.audioFolderNames,
      builder: (context, folderNames, child) {
        final folderMap = context.read<PlaylistProvider>().audioFolders;
        final primary = Theme.of(context).primaryColor;

        return GroupedListTemplate(
          items: folderNames,
          emptyMessage: 'No folders found',
          leadingBuilder: (ctx, folderName) => Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.folder_rounded, color: primary),
          ),
          title: (folderName) => folderName,
          subtitle: (folderName) {
            final count = folderMap[folderName]!.length;
            return '$count ${count == 1 ? "song" : "songs"}';
          },
          onTap: (ctx, folderName) {
            _showFolderContent(ctx, folderName, folderMap[folderName]!);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, Color subColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: subColor),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFolderContent(
    BuildContext context,
    String folderName,
    List<MediaModel> mediaList,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FolderDetailScreen(
          folderName: folderName,
          isAudio: true,
        ),
      ),
    );
  }
}
