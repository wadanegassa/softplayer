import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import 'dart:io';
import '../providers/theme_provider.dart';

class MediaTile extends StatelessWidget {
  final MediaModel media;

  const MediaTile({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final isPlaying = playerProvider.currentMedia?.id == media.id;
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white54 : Colors.black54;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Hero(
        tag: 'art-${media.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: media.artPath != null 
            ? Image.file(
                File(media.artPath!), 
                width: 50, 
                height: 50, 
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildPlaceholder(isDark),
              )
            : _buildPlaceholder(isDark),
        ),
      ),
      title: Text(
        media.title,
        style: TextStyle(
          color: isPlaying ? theme.currentTheme.primaryColor : textColor, 
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        media.artist,
        style: TextStyle(color: subColor, fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPlaying && playerProvider.isPlaying)
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 12),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(theme.currentTheme.primaryColor),
              ),
            )
          else
            Icon(Icons.play_circle_outline, color: subColor.withValues(alpha: 0.3)),
          IconButton(
            icon: Icon(Icons.more_vert, color: subColor),
            onPressed: () => _showMediaOptions(context),
          ),
        ],
      ),
      onTap: () {
        context.read<PlayerProvider>().playMedia(
          media, 
          context.read<PlaylistProvider>().allMedia
        );
      },
    );
  }

  void _showMediaOptions(BuildContext context) {
    final theme = context.read<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white54 : Colors.black54;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E26) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final playlists = context.watch<PlaylistProvider>().playlists.keys;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.favorite, color: media.isFavorite ? Colors.red : subColor),
                title: Text(media.isFavorite ? 'Remove from Favorites' : 'Add to Favorites', style: TextStyle(color: textColor)),
                onTap: () {
                  context.read<PlaylistProvider>().toggleFavorite(media);
                  Navigator.pop(context);
                },
              ),
              Divider(color: textColor.withValues(alpha: 0.1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('Add to Playlist', style: TextStyle(color: subColor, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              if (playlists.isEmpty)
                ListTile(
                  title: Text('No playlists yet', style: TextStyle(color: subColor.withValues(alpha: 0.5))),
                )
              else
                ...playlists.map((name) => ListTile(
                  leading: Icon(Icons.playlist_add, color: subColor),
                  title: Text(name, style: TextStyle(color: textColor)),
                  onTap: () {
                    context.read<PlaylistProvider>().addToPlaylist(name, media);
                    Navigator.pop(context);
                  },
                )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      width: 50,
      height: 50,
      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
      child: Icon(Icons.music_note, color: isDark ? Colors.white24 : Colors.black26),
    );
  }
}

