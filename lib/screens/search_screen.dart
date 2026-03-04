import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/mini_player.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.brightness == Brightness.dark;
    final primaryColor = themeProvider.currentTheme.primaryColor;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F14) : Colors.white,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: themeProvider.backgroundGradient,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: textColor,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Container(
                          height: 55,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark ? Colors.white10 : Colors.black12,
                            ),
                          ),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              hintText: 'Search songs, artists...',
                              hintStyle: TextStyle(
                                color: textColor.withValues(alpha: 0.4),
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: textColor.withValues(alpha: 0.6),
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: textColor.withValues(alpha: 0.6),
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _query = value);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Results
                Expanded(
                  child: Consumer<PlaylistProvider>(
                    builder: (context, playlist, child) {
                      final results = _query.isEmpty
                          ? []
                          : playlist.allMedia
                                .where(
                                  (m) =>
                                      m.title.toLowerCase().contains(
                                        _query.toLowerCase(),
                                      ) ||
                                      m.artist.toLowerCase().contains(
                                        _query.toLowerCase(),
                                      ),
                                )
                                .toList();

                      if (_query.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_rounded,
                                size: 80,
                                color: textColor.withValues(alpha: 0.1),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Search for your favorite music',
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.3),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (results.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sentiment_dissatisfied_rounded,
                                size: 80,
                                color: textColor.withValues(alpha: 0.1),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No results found for "$_query"',
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.3),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          return MediaTile(media: results[index]);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Mini Player
          const Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: MiniPlayer(),
          ),
        ],
      ),
    );
  }
}
