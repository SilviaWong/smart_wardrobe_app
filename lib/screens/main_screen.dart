import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:smart_wardrobe_app/screens/dashboard_screen.dart';
import 'package:smart_wardrobe_app/screens/wardrobe_screen.dart';
import 'package:smart_wardrobe_app/screens/declutter_screen.dart';
import 'package:smart_wardrobe_app/screens/add_item_screen.dart';
import 'package:smart_wardrobe_app/screens/profile_screen.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardScreen(),
    const WardrobeScreen(),
    const AddItemScreen(),
    const DeclutterScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.secondaryText,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.shirt), label: 'Wardrobe'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.plusCircle, size: 32), label: 'Add'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.sparkles), label: 'Declutter'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
