import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/app/shell/tab_switch_transition.dart';

/// App shell that hosts tab content and the floating liquid-glass nav bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + FloatingNavBar.bottomInset;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          TabSwitchTransition(
            index: navigationShell.currentIndex,
            child: navigationShell,
          ),
          Positioned(
            left: FloatingNavBar.horizontalInset,
            right: FloatingNavBar.horizontalInset,
            bottom: bottomPadding,
            child: FloatingNavBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  // Re-tap current tab → branch root.
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
