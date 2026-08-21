import 'package:flutter/material.dart';
import 'package:ticket_app/app/museum_tab.dart';

class MuseumShell extends StatelessWidget {
  const MuseumShell({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
    required this.body,
  });

  final MuseumTab activeTab;
  final ValueChanged<MuseumTab> onTabSelected;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: MuseumTab.values.indexOf(activeTab),
        height: 78,
        backgroundColor: const Color(0xFF0B1220),
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFE879F9).withValues(alpha: 0.18),
        onDestinationSelected: (int index) {
          onTabSelected(MuseumTab.values[index]);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark_rounded),
            label: '馆藏',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box_rounded),
            label: '归档',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
