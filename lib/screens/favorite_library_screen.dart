import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';

class FavoriteLibraryScreen extends StatelessWidget {
  const FavoriteLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final subColor = isDark ? Colors.white54 : Colors.black54;
    final iconColor = isDark ? Colors.white24 : Colors.black26;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final favorites = playlist.favorites;
        
        if (favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 64, color: iconColor),
                const SizedBox(height: 16),
                Text('No favorites yet', style: TextStyle(color: subColor)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: favorites.length,
          itemBuilder: (context, index) => MediaTile(media: favorites[index]),
        );
      },
    );
  }
}
