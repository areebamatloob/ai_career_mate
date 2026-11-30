import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'careers_screen.dart';
import 'roadmap_screen.dart';
import 'interview_screen.dart';
import 'chat_screen.dart';

/// The main screen with the bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  int _homeRefresh = 0;

  // Tab tabhi banta hai jab pehli dafa kholein (ek saath paanch AI kaam nahi).
  final Set<int> _visited = {0};

  final List<String> _titles = [
    'AI Career Mate',
    'Career matches',
    'Your roadmap',
    'Interview prep',
    'Career mate',
  ];

  void _select(int i) {
    setState(() {
      _tab = i;
      _visited.add(i);
      if (i == 0) _homeRefresh++; // Home par wapas aane par data refresh
    });
  }

  Widget _page(int i) {
    switch (i) {
      case 0:
        return HomeScreen(onOpenTab: _select, refresh: _homeRefresh);
      case 1:
        return const CareersScreen();
      case 2:
        return const RoadmapScreen();
      case 3:
        return const InterviewScreen();
      default:
        return const ChatScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      for (int i = 0; i < 5; i++)
        _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab])),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.track_changes), label: 'Careers'),
          NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Roadmap'),
          NavigationDestination(
              icon: Icon(Icons.mic_none),
              selectedIcon: Icon(Icons.mic),
              label: 'Practice'),
          NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              selectedIcon: Icon(Icons.smart_toy),
              label: 'Chat'),
        ],
      ),
    );
  }
}