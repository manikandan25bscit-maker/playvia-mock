import 'package:material_ui/material_ui.dart';

import 'screens/playvia_landing_screen.dart';
import 'services/locale_controller.dart';
import 'services/playvia_database.dart';
import 'services/theme_controller.dart';
import 'theme/playvia_theme.dart';

class PlayviaApp extends StatefulWidget {
  const PlayviaApp({super.key});

  @override
  State<PlayviaApp> createState() => _PlayviaAppState();
}

class _PlayviaAppState extends State<PlayviaApp> {
  @override
  void initState() {
    super.initState();
    ThemeController.instance.load();
    LocaleController.instance.load();
    PlayviaDatabase.instance.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeController.instance,
        LocaleController.instance,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'Playvia',
          debugShowCheckedModeBanner: false,
          theme: PlayviaTheme.light,
          darkTheme: PlayviaTheme.dark,
          themeMode: ThemeController.instance.mode,
          locale: Locale(LocaleController.instance.code),
          home: const PlayviaLandingScreen(),
        );
      },
    );
  }
}
