import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import 'package:video_player/video_player.dart';
import 'glass_container.dart';
import 'dart:io';

class VideoMiniPlayer extends StatelessWidget {
  const VideoMiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.watch<VideoPlayerProvider>();
    final media = videoProvider.currentMedia;

    if (media == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const VideoPlayerScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  const begin = Offset(0.0, 1.0);
                  const end = Offset.zero;
                  const curve = Curves.easeInOutCubic;
                  var tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: curve));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
          ),
        );
      },
      child: GlassContainer(
        padding: const EdgeInsets.all(8),
        borderRadius: 20,
        opacity: isDark ? 0.15 : 0.6,
        child: Row(
          children: [
            Hero(
              tag: 'mini-video-art-${media.id}',
              child: Container(
                width: 60,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      videoProvider.isInitialized
                          ? SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                clipBehavior: Clip.hardEdge,
                                child: SizedBox(
                                  width: videoProvider.controller!.value.size.width,
                                  height: videoProvider.controller!.value.size.height,
                                  child: VideoPlayer(videoProvider.controller!),
                                ),
                              ),
                            )
                          : (media.artPath != null
                              ? Image.file(
                                  File(media.artPath!),
                                  width: 60,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  cacheWidth: 150,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildPlaceholder(context),
                                )
                              : _buildPlaceholder(context)),
                      if (!videoProvider.isPlaying)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.3),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    media.artist,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                videoProvider.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: textColor,
                size: 32,
              ),
              onPressed: () {
                videoProvider.isPlaying
                    ? videoProvider.pause()
                    : videoProvider.play();
              },
            ),
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: textColor,
                size: 28,
              ),
              onPressed: () => videoProvider.stop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 48,
      height: 48,
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Icon(
        Icons.movie_outlined, 
        color: theme.colorScheme.primary.withValues(alpha: 0.4), 
        size: 24,
      ),
    );
  }
}
