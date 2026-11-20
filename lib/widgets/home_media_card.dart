import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../providers/selection_provider.dart';
import '../screens/playlist_library_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'lazy_video_thumbnail.dart';

class HomeMediaCard extends StatelessWidget {
  final MediaModel media;
  final String? heroTag;

  const HomeMediaCard({super.key, required this.media, this.heroTag});

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final isSelected = context.select<SelectionProvider, bool>(
      (p) => p.isSelected(media.id),
    );
    final isSelectionMode = context.select<SelectionProvider, bool>(
      (p) => p.isSelectionMode,
    );

    return GestureDetector(
      onTap: () {
        final selectionProvider = context.read<SelectionProvider>();
        if (isSelectionMode) {
          selectionProvider.toggleSelection(media.id);
          return;
        }
        if (media.isVideo) {
          final videoPlaylist = context.read<PlaylistProvider>().videoMedia;
          context.read<VideoPlayerProvider>().playMedia(
            media,
            context.read<PlayerProvider>(),
            videoPlaylist,
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VideoPlayerScreen()),
          );
        } else {
          context.read<VideoPlayerProvider>().stop();
          context.read<PlayerProvider>().playMedia(
            media,
            context.read<PlaylistProvider>().audioMedia,
          );
        }
      },
      onLongPress: () {
        if (!isSelectionMode) {
          context.read<SelectionProvider>().enterSelectionMode(media.id);
        }
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        decoration: isSelected
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.primaryColor.withValues(alpha: 0.1),
              )
            : null,
        padding: isSelected ? const EdgeInsets.all(4) : EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Artwork
            Hero(
              tag: heroTag ?? 'home-art-${media.id}',
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surface.withValues(
                    alpha: isDark ? 0.3 : 0.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark 
                          ? Colors.black.withValues(alpha: 0.1) 
                          : theme.primaryColor.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      media.isVideo
                          ? LazyVideoThumbnail(
                              videoPath: media.path,
                              artPath: media.artPath,
                            )
                          : (int.tryParse(media.id) != null
                              ? QueryArtworkWidget(
                                  id: int.parse(media.id),
                                  type: ArtworkType.AUDIO,
                                  artworkWidth: 140,
                                  artworkHeight: 140,
                                  artworkFit: BoxFit.cover,
                                  artworkBorder: BorderRadius.circular(12),
                                  nullArtworkWidget: _buildPlaceholder(context),
                                  keepOldArtwork: true,
                                )
                              : _buildPlaceholder(context)),
                      if (media.isVideo) ...[
                        // Dark scrim
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                        ),
                        // Play button overlay
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.black,
                              size: 24,
                            ),
                          ),
                        ),
                        // Duration badge
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _formatDuration(media.duration),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (isSelectionMode)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.primaryColor
                                  : Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: Colors.white,
                                  )
                                : const SizedBox(width: 18, height: 18),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    media.title,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Artist
                  Text(
                    media.artist,
                    style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          media.isVideo ? Icons.movie_outlined : Icons.music_note_rounded,
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          size: 48,
        ),
      ),
    );
  }
}

class HomePlaylistCard extends StatelessWidget {
  final String playlistName;
  final bool isAudio;
  final bool isGrid;

  const HomePlaylistCard({
    super.key,
    required this.playlistName,
    required this.isAudio,
    this.isGrid = false,
  });

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '${h}h ${m}m' : '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    context.select<PlaylistProvider, String>((p) {
      final list = p
          .getPlaylistMedia(playlistName, audio: isAudio)
          .where((m) => m.isVideo == !isAudio)
          .toList();
      var ms = 0;
      final b = StringBuffer('${list.length}');
      for (final m in list) {
        ms += m.durationMs;
        b.write('|${m.id}|${m.durationMs}');
      }
      b.write('|t$ms');
      return b.toString();
    });
    final playlistProvider = context.read<PlaylistProvider>();
    final mediaList =
        playlistProvider.getPlaylistMedia(playlistName, audio: isAudio);
    final validMedia = mediaList.where((m) => m.isVideo == !isAudio).toList();
    final realTrackCount = validMedia.length;

    int totalMs = 0;
    for (final m in validMedia) {
      totalMs += m.durationMs;
    }
    final duration = Duration(milliseconds: totalMs);

    // Take first 4 items for collage
    final collageMedia = validMedia.take(4).toList();

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PlaylistDetailScreen(
              playlistName: playlistName,
              isAudio: isAudio,
            ),
          ),
        );
      },
      child: Container(
        width: isGrid ? double.infinity : 200,
        margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: isDark 
                  ? Colors.black.withValues(alpha: 0.2) 
                  : theme.primaryColor.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Collage Cover
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.primaryColor.withValues(alpha: 0.1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: collageMedia.isEmpty
                      ? Center(
                          child: Icon(
                            isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
                            color: theme.primaryColor.withValues(alpha: 0.3),
                            size: 40,
                          ),
                        )
                      : _buildCollage(context, collageMedia, isAudio),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlistName,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$realTrackCount items • ${_formatDuration(duration)}',
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Material(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            if (mediaList.isNotEmpty) {
                              if (isAudio) {
                                context.read<PlayerProvider>().playMedia(mediaList.first, mediaList);
                              } else {
                                context.read<VideoPlayerProvider>().playMedia(
                                  mediaList.first,
                                  context.read<PlayerProvider>(),
                                  mediaList,
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const VideoPlayerScreen()),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: theme.primaryColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildCollage(BuildContext context, List<MediaModel> media, bool isAudio) {
    final count = media.length.clamp(1, 4);

    if (count == 1) {
      return SizedBox.expand(child: _buildCover(media[0], isAudio, useVignette: true));
    }

    if (count == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 13, child: _buildCover(media[0], isAudio)),
          const SizedBox(width: 1.5),
          Expanded(flex: 7, child: _buildCover(media[1], isAudio)),
        ],
      );
    }

    if (count == 3) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 6, child: _buildCover(media[0], isAudio)),
          const SizedBox(width: 1.5),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: _buildCover(media[1], isAudio)),
                const SizedBox(height: 1.5),
                Expanded(flex: 4, child: _buildCover(media[2], isAudio)),
              ],
            ),
          ),
        ],
      );
    }

    // 4 Items: Cool "Zig-Zag" Mosaic
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 6, child: _buildCover(media[0], isAudio)),
              const SizedBox(width: 1.5),
              Expanded(flex: 4, child: _buildCover(media[1], isAudio)),
            ],
          ),
        ),
        const SizedBox(height: 1.5),
        Expanded(
          flex: 5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 4, child: _buildCover(media[2], isAudio)),
              const SizedBox(width: 1.5),
              Expanded(flex: 6, child: _buildCover(media[3], isAudio)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCover(MediaModel media, bool isAudio, {bool useVignette = false}) {
    return Container(
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.5),
        gradient: useVignette 
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.1),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.3),
              ],
            ) 
          : null,
      ),
      child: media.isVideo
          ? LazyVideoThumbnail(
              videoPath: media.path,
              artPath: media.artPath,
            )
          : _buildAudioCover(media, isAudio),
    );
  }

  Widget _buildAudioCover(MediaModel media, bool isAudio) {
    final id = int.tryParse(media.id);
    if (id != null) {
      return QueryArtworkWidget(
        id: id,
        type: ArtworkType.AUDIO,
        artworkWidth: 200,
        artworkHeight: 200,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        nullArtworkWidget: _fileOrPlaceholder(media, isAudio),
        keepOldArtwork: true,
      );
    }
    return _fileOrPlaceholder(media, isAudio);
  }

  Widget _fileOrPlaceholder(MediaModel media, bool isAudio) {
    final path = media.artPath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPlaceholder(isAudio),
        );
      }
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(isAudio),
      );
    }
    return _buildPlaceholder(isAudio);
  }

  Widget _buildPlaceholder(bool isAudio) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth * 0.4;
        return Container(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          child: Icon(
            isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
            size: size.clamp(12, 32),
          ),
        );
      },
    );
  }
}

class HomeFavoritesOverviewCard extends StatelessWidget {
  final bool isAudio;

  const HomeFavoritesOverviewCard({
    super.key,
    required this.isAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    context.select<PlaylistProvider, String>((p) {
      final favs = isAudio ? p.audioFavorites : p.videoFavorites;
      return '${favs.length}_${p.getTotalFavoritesDuration(isAudio).inMilliseconds}';
    });
    final playlistProvider = context.read<PlaylistProvider>();
    final favorites =
        isAudio ? playlistProvider.audioFavorites : playlistProvider.videoFavorites;
    
    return GestureDetector(
      onTap: () {
        // Navigation handled by broader context or specific screen logic
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 20),
        child: Stack(
          children: [
            // Decorative background stacks
            Positioned(
              right: 10,
              top: 10,
              bottom: 10,
              child: Container(
                width: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.primaryColor.withValues(alpha: 0.1),
                ),
              ),
            ),
            
            // Main Card
            Container(
              width: 190,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.primaryColor,
                    theme.primaryColor.withValues(alpha: 0.8),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    // Large Background Heart Icon
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 150,
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.15),
                      ),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: theme.colorScheme.onPrimary,
                              size: 24,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Collection',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Favorites',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${favorites.length} items',
                                    style: TextStyle(
                                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Material(
                                color: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  onTap: () {
                                    if (favorites.isNotEmpty) {
                                      if (isAudio) {
                                        context.read<PlayerProvider>().playMedia(favorites.first, favorites);
                                      } else {
                                        context.read<VideoPlayerProvider>().playMedia(
                                          favorites.first,
                                          context.read<PlayerProvider>(),
                                          favorites,
                                        );
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const VideoPlayerScreen()),
                                        );
                                      }
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: theme.colorScheme.onPrimary,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
