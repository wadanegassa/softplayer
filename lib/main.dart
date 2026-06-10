import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'package:simple_pip_mode/pip_widget.dart';
import 'package:video_player/video_player.dart';
import 'services/storage_service.dart';
import 'services/audio_handler.dart';
import 'providers/player_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/video_player_provider.dart';
import 'providers/selection_provider.dart';
import 'screens/splash_screen.dart';
import 'core/ui/app_scroll_behavior.dart';

late AudioHandler audioHandler;
final storageService = StorageService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await storageService.init();

  audioHandler = await AudioService.init(
    builder: () => SoftAudioHandler(storageService: storageService),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.softplayer.audio',
      androidNotificationChannelName: 'Audio Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidShowNotificationBadge: true,
      androidNotificationIcon: 'mipmap/launcher_icon',
    ),
  );

  final themeProvider = ThemeProvider(storageService);
  final playlistProvider = PlaylistProvider(storageService: storageService);
  final playerProvider = PlayerProvider(
    audioHandler: audioHandler,
    storageService: storageService,
  );

  String? lastArtPath;
  playerProvider.addListener(() {
    final media = playerProvider.currentMedia;
    if (media?.artPath != lastArtPath) {
      lastArtPath = media?.artPath;
      themeProvider.updateThemeFromImage(media?.artPath);
    }
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: playlistProvider),
        ChangeNotifierProvider.value(value: playerProvider),
        ChangeNotifierProvider(create: (_) => VideoPlayerProvider()),
        ChangeNotifierProvider(create: (_) => SelectionProvider()),
      ],
      child: const SoftPlayerApp(),
    ),
  );
}

class SoftPlayerApp extends StatelessWidget {
  const SoftPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Only rebuild MaterialApp when the actual theme changes (brightness or primaryColor).
    // dominantColor and isGridView do NOT affect the theme — keep them out of this hash.
    return Selector<ThemeProvider, (int, int)>(
      selector: (_, t) => (t.primaryColor.toARGB32(), t.brightness.index),
      builder: (context, _, child) {
        final themeProvider = context.read<ThemeProvider>();
        return MaterialApp(
          title: 'SoftPlayer',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.currentTheme,
          themeAnimationDuration: const Duration(milliseconds: 380),
          themeAnimationCurve: Curves.easeInOutCubic,
          scrollBehavior: const AppScrollBehavior(),
          home: const SplashScreen(),
          builder: (context, child) {
            return PipWidget(
              pipChild: const PipVideoLayout(),
              child: child!,
            );
          },
        );
      },
    );
  }
}

class PipVideoLayout extends StatelessWidget {
  const PipVideoLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoPlayerProvider>(
      builder: (context, provider, child) {
        final controller = provider.controller;
        if (controller == null || !provider.isInitialized) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio > 0
                  ? controller.value.aspectRatio
                  : 16 / 9,
              child: FittedBox(
                fit: provider.aspectRatio,
                child: SizedBox(
                  width: controller.value.size.width > 0 ? controller.value.size.width : 1920,
                  height: controller.value.size.height > 0 ? controller.value.size.height : 1080,
                  child: VideoPlayer(controller),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
