import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/store.dart';
import 'screens/calendar_screen.dart';
import 'screens/family_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/vault_screen.dart';
import 'theme.dart';

class CooApp extends StatelessWidget {
  const CooApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coo',
      debugShowCheckedModeBanner: false,
      theme: buildCooTheme(),
      home: const RootGate(),
    );
  }
}

/// Shows onboarding until the family has a profile, then the main app.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final hasProfile = context.select<CooStore, bool>((s) => s.profile != null);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: hasProfile ? const HomeShell(key: ValueKey('home')) : const OnboardingScreen(key: ValueKey('onboarding')),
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
      JourneyScreen(onOpenFamily: () => _go(3)),
      const VaultScreen(),
      const CalendarScreen(),
      const FamilyScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: CooColors.line))),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.route_outlined), selectedIcon: Icon(Icons.route), label: 'Journey', tooltip: ''),
            NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Vault', tooltip: ''),
            NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar', tooltip: ''),
            NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Family', tooltip: ''),
          ],
        ),
      ),
    );
  }
}
