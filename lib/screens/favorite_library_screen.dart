import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
            selector: (context, playlist) => _isAudio
                ? playlist.audioFavorites
                : playlist.videoFavorites,
            builder: (context, favorites, child) {
              final playlist = context.read<PlaylistProvider>();
              return RefreshIndicator(
                onRefresh: () => playlist.scanMedia(),
                child: favorites.isEmpty
                    ? _buildEmptyFavorites(colorScheme, subColor)
                    : context.watch<ThemeProvider>().isGridView
                        ? _buildFavoritesGrid(favorites)
                        : _buildFavoritesList(favorites),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyFavorites(ColorScheme colorScheme, Color subColor) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isAudio ? Icons.favorite_border_rounded : Icons.favorite_border_rounded,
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
  }

  Widget _buildFavoritesGrid(List<MediaModel> favorites) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: favorites.length,
      itemBuilder: (context, index) => MediaGridTile(
        media: favorites[index],
      ).animate().fadeIn(delay: (index * 30).ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildFavoritesList(List<MediaModel> favorites) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: favorites.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: MediaTile(
          media: favorites[index],
        ),
      ).animate().fadeIn(delay: (index * 40).ms).slideX(begin: 0.1, end: 0),
    );
  }
}
