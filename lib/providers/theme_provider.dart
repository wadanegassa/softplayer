import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';

class ThemeProvider with ChangeNotifier {
  Color _primaryColor = const Color(0xffccff00);
  Brightness _brightness = Brightness.dark;
  Color _dominantColor = const Color(0xFF1E1E1E);

  Color get primaryColor => _primaryColor;
  Brightness get brightness => _brightness;
  Color get dominantColor => _dominantColor;

  ThemeData get currentTheme => ThemeData(
    useMaterial3: true,
    brightness: _brightness,
    scaffoldBackgroundColor: _brightness == Brightness.dark ? const Color(0xFF0F0F14) : Colors.white,
    primaryColor: _primaryColor,
    textTheme: _brightness == Brightness.dark 
      ? GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme)
      : GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
    colorScheme: ColorScheme.fromSeed(
      seedColor: _dominantColor,
      brightness: _brightness,
      primary: _primaryColor,
      surface: _brightness == Brightness.dark ? const Color(0xFF0F0F14) : Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
  );

  LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      _dominantColor.withValues(alpha: 0.4),
      _brightness == Brightness.dark ? const Color(0xFF0F0F14) : Colors.white,
    ],
  );

  void toggleBrightness() {
    _brightness = _brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    notifyListeners();
  }

  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  Future<void> updateThemeFromImage(String? imagePath) async {
    if (imagePath == null) {
      _dominantColor = const Color(0xFF1E1E1E);
      notifyListeners();
      return;
    }

    try {
      final palette = await PaletteGenerator.fromImageProvider(
        FileImage(File(imagePath)),
      );
      _dominantColor = palette.dominantColor?.color ?? const Color(0xFF1E1E1E);
      notifyListeners();
    } catch (e) {
      debugPrint("Error generating palette: $e");
    }
  }
}
