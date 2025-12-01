import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/services.dart';
import 'theme/app_theme.dart';
import 'screens/screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode for better game experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  final storageService = StorageService();
  await storageService.initialize();

  final audioService = AudioService();
  await audioService.initialize();

  final iapService = IAPService();
  await iapService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => storageService),
        ChangeNotifierProvider(create: (_) => audioService),
        ChangeNotifierProvider(create: (_) => iapService),
        ChangeNotifierProvider(create: (_) => GameEngine()),
      ],
      child: const ColorClashPuzzleApp(),
    ),
  );
}

/// Main app widget.
class ColorClashPuzzleApp extends StatelessWidget {
  const ColorClashPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageService>(
      builder: (context, storage, child) {
        return MaterialApp(
          title: 'Color Clash Puzzle',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: storage.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const HomeScreen(),
        );
      },
    );
  }
}
