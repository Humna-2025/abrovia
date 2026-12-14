import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/screens/home/home_dashboard_screen.dart';
import 'package:abrovia/screens/explore/explore_screen.dart';
import 'package:abrovia/screens/ai/ai_counsellor_screen.dart';
import 'package:abrovia/screens/applications/applications_screen.dart';
import 'package:abrovia/screens/profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeDashboardScreen(),
    ExploreScreen(),
    AiCounsellorScreen(),
    ApplicationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.borderLight)),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.softBlueBg,
          selectedIndex: _currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, size: 22),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryBlue, size: 22),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined, size: 22),
              selectedIcon: Icon(Icons.explore_rounded, color: AppColors.primaryBlue, size: 22),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined, size: 22),
              selectedIcon: Icon(Icons.auto_awesome, color: AppColors.primaryBlue, size: 22),
              label: 'AI Guide',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined, size: 22),
              selectedIcon: Icon(Icons.assignment_rounded, color: AppColors.primaryBlue, size: 22),
              label: 'Tracker',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, size: 22),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.primaryBlue, size: 22),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
