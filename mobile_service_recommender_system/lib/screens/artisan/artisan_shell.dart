import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/booking_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/tab_icon.dart';

class ArtisanShell extends ConsumerWidget {
  const ArtisanShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Live counts so the tabs surface activity without being opened.
    final unreadMessages = ref.watch(unreadMessageCountProvider);
    final pendingRequests = ref.watch(actionableBookingCountProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: TabIcon(icon: Icons.inbox_outlined, count: pendingRequests),
            selectedIcon: TabIcon(icon: Icons.inbox, count: pendingRequests),
            label: 'Requests',
          ),
          const NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: TabIcon(
              icon: Icons.chat_bubble_outline,
              count: unreadMessages,
            ),
            selectedIcon: TabIcon(
              icon: Icons.chat_bubble,
              count: unreadMessages,
            ),
            label: 'Messages',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
