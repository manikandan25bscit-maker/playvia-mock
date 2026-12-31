import 'package:material_ui/material_ui.dart';

import 'screens/playvia_landing_screen.dart';
import 'theme/app_theme.dart';

class PlayviaApp extends StatelessWidget {
  const PlayviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Playvia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const PlayviaLandingScreen(),
    );
  }
}
