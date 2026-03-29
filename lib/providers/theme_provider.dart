import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../services/storage_service.dart';

class ThemeProvider with ChangeNotifier {
  Color _primaryColor = const Color(0xFFFF9F0A);
  Brightness _brightness = Brightness.dark;
  Color _dominantColor = const Color(0xFF1E1E1E);
  String? _lastImagePath;
  bool _isGridView = false;
  
  final StorageService _storageService;

  ThemeProvider(this._storageService) {
    _loadSettings();
  }

  void _loadSettings() {
    final savedColor = _storageService.getPrimaryColor();
    if (savedColor != null) {
      _primaryColor = Color(savedColor);
    }

    final savedTheme = _storageService.getThemeMode();
    if (savedTheme != null) {
      _brightness = savedTheme ? Brightness.dark : Brightness.light;
    }

    final savedGridView = _storageService.getGridView();
    if (savedGridView != null) {
      _isGridView = savedGridView;
    }
    notifyListeners();
  }

  Color get primaryColor => _primaryColor;
  Brightness get brightness => _brightness;
  Color get dominantColor => _dominantColor;
  bool get isGridView => _isGridView;

  ThemeData get currentTheme {
    final bool isDark = _brightness == Brightness.dark;
    final scaffoldColor = isDark ? const Color(0xFF0F0F14) : const Color(0xFFF8FAFC); // Slate 50 (Premium Ice Blue)
    final surfaceColor = isDark ? const Color(0xFF15151A) : Colors.white;

    return ThemeData(
      useMaterial3: true,
      brightness: _brightness,
      scaffoldBackgroundColor: scaffoldColor,
      primaryColor: _primaryColor,
      splashFactory: InkRipple.splashFactory,
      splashColor: _primaryColor.withValues(alpha: 0.12),
      highlightColor: _primaryColor.withValues(alpha: 0.05),
      textTheme: isDark 
        ? GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme)
        : GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: _brightness,
        primary: _primaryColor,
        surface: surfaceColor,
        onSurface: isDark ? Colors.white : const Color(0xFF0F172A), // Slate 900 for better contrast
        secondary: isDark ? _primaryColor.withValues(alpha: 0.7) : _primaryColor.withValues(alpha: 0.8),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      _dominantColor.withValues(alpha: 0.1),
      _brightness == Brightness.dark ? const Color(0xFF0F0F14) : const Color(0xFFF1F5F9),
    ],
  );

  void toggleBrightness() {
    _brightness = _brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    _storageService.setThemeMode(_brightness == Brightness.dark);
    notifyListeners();
  }

  void setPrimaryColor(Color color) {
    _primaryColor = color;
    _storageService.setPrimaryColor(color.toARGB32());
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    _storageService.setGridView(_isGridView);
    notifyListeners();
  }

  Future<void> updateThemeFromImage(String? imagePath) async {
    if (imagePath == _lastImagePath && imagePath != null) return;
    _lastImagePath = imagePath;

    if (imagePath == null) {
      if (_dominantColor != const Color(0xFF1E1E1E)) {
        _dominantColor = const Color(0xFF1E1E1E);
        notifyListeners();
      }
      return;
    }

    try {
      // MASSIVE OPTIMIZATION: Resize image to 50x50 before processing.
      // This reduces calculation complexity by orders of magnitude (e.g., 500x500 = 250k pixels vs 50x50 = 2.5k pixels).
      final palette = await PaletteGenerator.fromImageProvider(
        ResizeImage(FileImage(File(imagePath)), width: 50, height: 50),
        maximumColorCount: 10,
        filters: [], // No filters for maximum speed
      );
      
      final newColor = palette.dominantColor?.color ?? const Color(0xFF1E1E1E);
      
      // GUARD: Only notify if the color change is perceptible to avoid redundant UI rebuilds.
      // Simple equality check is usually enough, but we could do more complex delta-E if needed.
      if (newColor.toARGB32() != _dominantColor.toARGB32()) {
        _dominantColor = newColor;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error generating palette: $e");
    }
  }
}
