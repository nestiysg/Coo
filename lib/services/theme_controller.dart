import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';

/// "Auto" ([system]) follows the phone's dark mode setting, even while Coo is open.
enum CooThemeMode { system, light, dark }

/// The person's light / dark choice (Family › Appearance), saved on this phone.
class ThemeController extends ChangeNotifier with WidgetsBindingObserver {
  ThemeController(this._prefs, {Brightness Function()? platformBrightness})
    : _platformBrightness = platformBrightness ?? _systemBrightness {
    final saved = _prefs.getString(_key);
    _mode =
        CooThemeMode.values.where((m) => m.name == saved).firstOrNull ??
        CooThemeMode.system;
    _apply();
    WidgetsBinding.instance.addObserver(this);
  }

  static const _key = 'coo-theme';
  final SharedPreferences _prefs;
  final Brightness Function() _platformBrightness;

  static Brightness _systemBrightness() =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  late CooThemeMode _mode;
  CooThemeMode get mode => _mode;

  CooPalette get palette => CooTheme.palette;
  bool get isDark => CooTheme.isDark;

  void setMode(CooThemeMode m) {
    if (m == _mode) return;
    _mode = m;
    _prefs.setString(_key, m.name);
    _apply();
  }

  @override
  void didChangePlatformBrightness() {
    if (_mode == CooThemeMode.system) _apply();
  }

  void _apply() {
    final dark = switch (_mode) {
      CooThemeMode.dark => true,
      CooThemeMode.light => false,
      CooThemeMode.system => _platformBrightness() == Brightness.dark,
    };
    final next = dark ? CooPalette.dark : CooPalette.light;
    if (identical(next, CooTheme.palette)) {
      notifyListeners(); // the mode changed even if the colours didn't
      return;
    }
    CooTheme.palette = next;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
