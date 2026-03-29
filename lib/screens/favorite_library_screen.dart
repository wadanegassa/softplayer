import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/layout/library_layout.dart';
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: PillToggle(
            leftText: 'Audio',
            rightText: 'Video',
            isLeftSelected: _isAudio,
            onChanged: (val) => setState(() => _isAudio = val),
          ),
        ),
        Expanded(
          child: Selector<PlaylistProvider, List<MediaModel>>(
            selector: (_, p) =>
                _isAudio ? p.audioFavorites : p.videoFavorites,
            builder: (context, favorites, _) {
              return Selector<ThemeProvider, bool>(
                selector: (_, t) => t.isGridView,
                builder: (context, isGridView, _) {
                  final playlist = context.read<PlaylistProvider>();
                  return RefreshIndicator(
                    onRefresh: () => playlist.scanMedia(),
                    child: favorites.isEmpty
                        ? _buildEmptyFavorites(colorScheme, subColor)
                        : isGridView
                            ? _buildFavoritesGrid(context, favorites)
                            : _buildFavoritesList(favorites),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyFavorites(ColorScheme colorScheme, Color subColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 64,
                    color: colorScheme.primary.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No ${_isAudio ? 'audio' : 'video'} favorites',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add some items to your favorites',
                    style: TextStyle(color: subColor, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavoritesGrid(BuildContext context, List<MediaModel> favorites) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: libraryMediaGridDelegate(context),
      itemCount: favorites.length,
      itemBuilder: (context, index) => MediaGridTile(
        key: ValueKey(favorites[index].id),
        media: favorites[index],
      ),
    );
  }

  Widget _buildFavoritesList(List<MediaModel> favorites) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      physics: const AlwaysScrollableScrollPhysics(),
      cacheExtent: 400,
      itemCount: favorites.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: MediaTile(
          key: ValueKey(favorites[index].id),
          media: favorites[index],
        ),
      ),
    );
  }
}
