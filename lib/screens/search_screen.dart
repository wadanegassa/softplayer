import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/mini_player.dart';
import '../models/media_model.dart';
import 'dart:async';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Selector<ThemeProvider, int>(
      selector: (_, t) => Object.hash(t.dominantColor, t.brightness),
      builder: (context, _, child) {
        final themeProvider = context.read<ThemeProvider>();
        final isDark = themeProvider.brightness == Brightness.dark;
        final textColor = isDark ? Colors.white : Colors.black;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: themeProvider.backgroundGradient,
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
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
                                  color:
                                      isDark ? Colors.white10 : Colors.black12,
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
                                            color: textColor
                                                .withValues(alpha: 0.6),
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
                                  if (_debounce?.isActive ?? false) {
                                    _debounce!.cancel();
                                  }
                                  _debounce = Timer(
                                      const Duration(milliseconds: 300), () {
                                    if (mounted) {
                                      setState(() => _query = value);
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Selector<PlaylistProvider, List<MediaModel>>(
                        selector: (context, playlist) => playlist.allMedia,
                        builder: (context, allMedia, child) {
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

                      final lowerQuery = _query.toLowerCase();
                      final results = allMedia.where((m) {
                        return m.title.toLowerCase().contains(lowerQuery) ||
                               m.artist.toLowerCase().contains(lowerQuery);
                      }).toList();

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
                        physics: const BouncingScrollPhysics(),
                        cacheExtent: 400,
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final m = results[index];
                          return MediaTile(key: ValueKey(m.id), media: m);
                        },
                      );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: MiniPlayer(),
              ),
            ],
          ),
        );
      },
    );
  }
}
