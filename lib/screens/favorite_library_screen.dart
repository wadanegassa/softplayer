import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/pill_toggle.dart';

class FavoriteLibraryScreen extends StatefulWidget {
  const FavoriteLibraryScreen({super.key});

  @override
  State<FavoriteLibraryScreen> createState() => _FavoriteLibraryScreenState();
}

class _FavoriteLibraryScreenState extends State<FavoriteLibraryScreen> {
  bool _isAudio = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final iconColor = colorScheme.onSurface.withValues(alpha: 0.26);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: PillToggle(
            leftText: 'Audio',
            rightText: 'Video',
            isLeftSelected: _isAudio,
            onChanged: (val) => setState(() => _isAudio = val),
          ),
        ),
        Expanded(
          child: Consumer<PlaylistProvider>(
            builder: (context, playlist, child) {
              final favorites = _isAudio
                  ? playlist.audioFavorites
                  : playlist.videoFavorites;

              return RefreshIndicator(
                onRefresh: () => playlist.scanMedia(),
                child: favorites.isEmpty
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height - 300,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isAudio
                                      ? Icons.music_note_outlined
                                      : Icons.videocam_outlined,
                                  size: 64,
                                  color: iconColor,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No ${_isAudio ? 'audio' : 'video'} favorites yet',
                                  style: TextStyle(color: subColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) =>
                            MediaTile(media: favorites[index]),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
