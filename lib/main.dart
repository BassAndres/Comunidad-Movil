import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'services/audio_controller.dart';
import 'services/library_service.dart';
import 'services/lyrics_service.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.bgBottom,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ValentineApp());
}

class ValentineApp extends StatelessWidget {
  const ValentineApp({super.key});

  @override
  Widget build(BuildContext context) {
    final library = LibraryService();
    return MultiProvider(
      providers: [
        Provider<LibraryService>.value(value: library),
        Provider<LyricsService>(
          create: (_) => LyricsService(),
          dispose: (_, s) => s.dispose(),
        ),
        ChangeNotifierProvider<AudioController>(
          create: (_) => AudioController(library),
        ),
      ],
      child: MaterialApp(
        title: 'Valentine',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}
