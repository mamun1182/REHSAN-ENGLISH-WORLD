import 'package:flutter/material.dart';
import 'screens/splash_cover_screen.dart';
import 'services/database_service.dart';
import 'services/settings_service.dart';
import 'services/tts_service.dart';
import 'widgets/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsService = SettingsService();
  final dbService = DatabaseService();

  await settingsService.init();
  await dbService.init();
  await TtsService().init();

  runApp(
    RehsanEnglishWorldApp(
      settingsService: settingsService,
      dbService: dbService,
    ),
  );
}

class RehsanEnglishWorldApp extends StatelessWidget {
  final SettingsService settingsService;
  final DatabaseService dbService;

  const RehsanEnglishWorldApp({
    super.key,
    required this.settingsService,
    required this.dbService,
  });

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settingsService: settingsService,
      dbService: dbService,
      child: ListenableBuilder(
        listenable: settingsService,
        builder: (context, _) {
          final s = settingsService.settings;
          final p = s.palette;
          return MaterialApp(
            title: '${s.childName} ENGLISH WORLD',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: p.isDark ? Brightness.dark : Brightness.light,
              colorSchemeSeed: p.primary,
              scaffoldBackgroundColor: p.scaffoldBg,
            ),
            home: const SplashCoverScreen(),
          );
        },
      ),
    );
  }
}
