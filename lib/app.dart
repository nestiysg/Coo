import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/store.dart';
import 'screens/account_screen.dart';
import 'screens/baby_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/family_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/vault_screen.dart';
import 'services/auth_service.dart';
import 'services/theme_controller.dart';
import 'theme.dart';

class CooApp extends StatefulWidget {
  const CooApp({super.key});

  @override
  State<CooApp> createState() => _CooAppState();
}

class _CooAppState extends State<CooApp> {
  ThemeController? _theme;
  CooPalette? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final t = context.read<ThemeController>();
    if (!identical(t, _theme)) {
      _theme?.removeListener(_onTheme);
      _theme = t..addListener(_onTheme);
      _shown = CooTheme.palette;
    }
  }

  @override
  void dispose() {
    _theme?.removeListener(_onTheme);
    super.dispose();
  }

  /// Coo's colours are read as the screens build, so when the theme changes every screen,
  /// including open sheets and pushed pages, is rebuilt.
  void _onTheme() {
    if (identical(_shown, CooTheme.palette)) return;
    _shown = CooTheme.palette;
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = CooTheme.palette;
    final dark = p.brightness == Brightness.dark;
    return MaterialApp(
      title: 'Coo',
      debugShowCheckedModeBanner: false,
      theme: buildCooTheme(p),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: child!,
      ),
      home: const RootGate(),
    );
  }
}

/// Shows onboarding until the family has a profile, then (once) the question about saving to a
/// Nestiy account, then the main app.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final hasProfile = context.select<CooStore, bool>((s) => s.profile != null);
    final asked = context.select<CooStore, bool>((s) => s.accountAsked);
    final signedIn = context.select<AuthService, bool>((a) => a.signedIn);
    final Widget child;
    if (!hasProfile) {
      child = const OnboardingScreen(key: ValueKey('onboarding'));
    } else if (!asked && !signedIn) {
      child = AccountScreen(
        key: const ValueKey('account'),
        prompt: true,
        onDone: () => context.read<CooStore>().markAccountAsked(),
      );
    } else {
      child = const HomeShell(key: ValueKey('home'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: child,
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final tabs = [
      JourneyScreen(onOpenFamily: () => _go(4), onOpenBaby: () => _go(1)),
      BabyScreen(onOpenFamily: () => _go(4)),
      const VaultScreen(),
      const CalendarScreen(),
      const FamilyScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: CooColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Journey',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.child_care_outlined),
              selectedIcon: Icon(Icons.child_care),
              label: 'Baby',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Vault',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Calendar',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Family',
              tooltip: '',
            ),
          ],
        ),
      ),
    );
  }
}
