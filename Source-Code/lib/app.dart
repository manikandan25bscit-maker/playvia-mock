import 'package:material_ui/material_ui.dart';

import 'screens/playvia_landing_screen.dart';
import 'theme/playvia_theme.dart';

class PlayviaApp extends StatelessWidget {
  const PlayviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Playvia',
      debugShowCheckedModeBanner: false,
      theme: PlayviaTheme.dark,
      darkTheme: PlayviaTheme.dark,
      themeMode: ThemeMode.dark,
      home: const PlayviaLandingScreen(),
    );
  }
}
