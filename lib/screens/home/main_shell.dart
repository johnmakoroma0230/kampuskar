import 'package:flutter/material.dart';

import '../departures/departures_screen.dart';
import '../profile/profile_screen.dart';
import '../trips/trip_history_screen.dart';
import 'home_screen.dart';

/// Passenger area with bottom navigation (Home, Trips, Departures, Profile).
/// Tabs keep their state thanks to [IndexedStack].
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialTab;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onSwitchTab: _goTo),
          const TripHistoryScreen(),
          const DeparturesScreen(),
          ProfileScreen(onSwitchTab: _goTo),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'Trips'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Departures'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

/// Tab indexes used across the shell.
class ShellTab {
  ShellTab._();
  static const home = 0;
  static const trips = 1;
  static const departures = 2;
  static const profile = 3;
}
