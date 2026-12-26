import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/booking_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/tab_icon.dart';

class ClientShell extends ConsumerWidget {
  const ClientShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Live counts so the tabs surface activity without being opened.
    final unreadMessages = ref.watch(unreadMessageCountProvider);
    final actionableBookings = ref.watch(actionableBookingCountProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: TabIcon(
              icon: Icons.event_note_outlined,
              count: actionableBookings,
            ),
            selectedIcon: TabIcon(
              icon: Icons.event_note,
              count: actionableBookings,
            ),
            label: 'Bookings',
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
            label: 'Chat',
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
