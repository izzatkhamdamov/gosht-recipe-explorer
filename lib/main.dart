import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'screens/main_screen.dart';
import 'services/settings_storage.dart';

/// The app starts here.
///
/// main() is "async" because we first read the saved dark mode setting
/// from shared_preferences, so the app opens directly in the right theme.
Future<void> main() async {
  // Required before using plugins (like shared_preferences) inside main().
  WidgetsFlutterBinding.ensureInitialized();

  bool startInDarkMode = false;
  try {
    startInDarkMode = await SettingsStorage().loadDarkMode();
  } catch (error) {
    // If the setting cannot be read, just start in light mode.
  }

  runApp(GoshtApp(startInDarkMode: startInDarkMode));
}

/// The root widget of GÖSHT.
///
/// It is a StatefulWidget because it remembers whether dark mode is on.
/// When the user toggles the theme we call setState(), and the whole
/// app is redrawn with the new colors.
class GoshtApp extends StatefulWidget {
  final bool startInDarkMode;

  const GoshtApp({super.key, this.startInDarkMode = false});

  @override
  State<GoshtApp> createState() => _GoshtAppState();
}

class _GoshtAppState extends State<GoshtApp> {
  final SettingsStorage _settingsStorage = SettingsStorage();
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.startInDarkMode;
  }

  /// Switches between light and dark mode and saves the choice.
  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    _settingsStorage.saveDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GÖSHT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainScreen(onToggleTheme: _toggleTheme),
    );
  }
}
