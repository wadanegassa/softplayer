import 'package:flutter/material.dart';

/// Responsive column count for audio/video/favorite grids across phones, tablets, and foldables.
int libraryGridCrossAxisCount(double width) {
  if (width >= 1200) return 6;
  if (width >= 900) return 5;
  if (width >= 600) return 4;
  if (width >= 400) return 3;
  return 2;
}

double _mediaAspectRatio(double width) {
  if (width >= 900) return 0.78;
  if (width >= 600) return 0.82;
  return 0.85;
}

double _playlistCardAspectRatio(double width) {
  if (width >= 900) return 0.72;
  if (width >= 600) return 0.76;
  return 0.8;
}

/// Grid delegate for library media tiles (album art cards).
SliverGridDelegate libraryMediaGridDelegate(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: libraryGridCrossAxisCount(width),
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    childAspectRatio: _mediaAspectRatio(width),
  );
}

/// Grid delegate for playlist overview cards on the playlist tab.
SliverGridDelegate libraryPlaylistGridDelegate(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: libraryGridCrossAxisCount(width),
    crossAxisSpacing: 20,
    mainAxisSpacing: 20,
    childAspectRatio: _playlistCardAspectRatio(width),
  );
}
