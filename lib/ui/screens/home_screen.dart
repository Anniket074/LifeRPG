import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'task_list_screen.dart';
import 'profile_screen.dart';
import 'battles_screen.dart';
import 'focus_dashboard_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const TaskListScreen(),
      const BattlesScreen(),
      const FocusDashboardScreen(),
      const LeaderboardScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: AppTheme.background,
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerHighest.withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.onSurface.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 48,
                offset: const Offset(0, 24)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.dashboard),
            _buildNavItem(1, Icons.sports_kabaddi), // swords
            _buildNavItem(2, Icons.timer),
            _buildNavItem(3, Icons.leaderboard),
            _buildNavItem(4, Icons.person),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: isActive
              ? const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight)
              : null,
          boxShadow: isActive
              ? [
                  BoxShadow(
                      color: AppTheme.primary.withOpacity(0.2), blurRadius: 10)
                ]
              : [],
        ),
        child: Icon(
          icon,
          color: isActive
              ? AppTheme.onPrimary
              : AppTheme.onSurface.withOpacity(0.4),
          size: 24,
        ),
      ),
    );
  }
}
