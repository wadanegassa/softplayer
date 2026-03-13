import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../models/media_model.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../widgets/pill_toggle.dart';

class FavoriteLibraryScreen extends StatefulWidget {
  const FavoriteLibraryScreen({super.key});

  @override
  State<FavoriteLibraryScreen> createState() => _FavoriteLibraryScreenState();
}

class _FavoriteLibraryScreenState extends State<FavoriteLibraryScreen>
    with AutomaticKeepAliveClientMixin {
  bool _isAudio = true;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
          child: Selector<PlaylistProvider, List<MediaModel>>(
            selector: (context, playlist) => _isAudio
                ? playlist.audioFavorites
                : playlist.videoFavorites,
            builder: (context, favorites, child) {
              final playlist = context.read<PlaylistProvider>();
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
                                      ? Icons.music_note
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
                    : context.watch<ThemeProvider>().isGridView
                        ? GridView.builder(
                            padding: const EdgeInsets.only(
                                left: 16, right: 16, top: 0, bottom: 100),
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: favorites.length,
                            itemBuilder: (context, index) =>
                                MediaGridTile(media: favorites[index]),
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
