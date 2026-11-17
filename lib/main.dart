import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/store.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/feed_reminders.dart';
import 'services/reminder_controller.dart';
import 'services/sync_service.dart';
import 'services/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = CooStore(prefs);
  final api = ApiClient();
  final auth = AuthService(api);
  final sync = SyncService(store: store, auth: auth, api: api, prefs: prefs);
  final reminders = kIsWeb ? NoFeedReminders() : LocalFeedReminders();
  final theme = ThemeController(prefs);
  ReminderController(store, reminders);

  runApp(
    CooProviders(
      store: store,
      auth: auth,
      sync: sync,
      reminders: reminders,
      theme: theme,
      child: const CooApp(),
    ),
  );

  // Restore the Nestiy sign-in, then bring the journey up to date with the account.
  unawaited(auth.restore().then((_) => auth.signedIn ? sync.connect() : null));
}

/// Everything the screens use, in one place (the tests build the app the same way).
class CooProviders extends StatelessWidget {
  const CooProviders({
    super.key,
    required this.store,
    required this.auth,
    required this.sync,
    required this.reminders,
    required this.theme,
    required this.child,
  });

  final CooStore store;
  final AuthService auth;
  final SyncService sync;
  final FeedReminders reminders;
  final ThemeController theme;
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<CooStore>.value(value: store),
      ChangeNotifierProvider<AuthService>.value(value: auth),
      ChangeNotifierProvider<SyncService>.value(value: sync),
      Provider<FeedReminders>.value(value: reminders),
      ChangeNotifierProvider<ThemeController>.value(value: theme),
    ],
    child: child,
  );
}
