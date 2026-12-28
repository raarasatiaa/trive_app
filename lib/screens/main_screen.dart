import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/constants.dart';
import 'budget_screen.dart';
import 'explore_screen.dart';
import 'profile_screen.dart';
import 'trip_screen.dart';

/// Layar utama dengan empat tab: Explore, Trip, Budget, dan Profile.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<_TabInfo> _tabs = <_TabInfo>[
    _TabInfo(
      label: 'Explore',
      title: 'Jelajahi destinasi',
      description: 'Temukan destinasi menarik dan inspirasi perjalanan untuk trip berikutnya.',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    _TabInfo(
      label: 'Trip',
      title: 'Rencanakan trip',
      description:
          'Susun itinerary dan kelola rencana perjalananmu di satu tempat.',
      icon: Icons.luggage_outlined,
      activeIcon: Icons.luggage_rounded,
    ),
    _TabInfo(
      label: 'Budget',
      title: 'Atur budget',
      description: 'Catat dan pantau pengeluaran agar budget perjalanan tetap terkendali.',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    _TabInfo(
      label: 'Profile',
      title: 'Profil kamu',
      description: 'Kelola informasi akun dan preferensi perjalananmu di sini.',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final _TabInfo activeTab = _tabs[_selectedIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        titleSpacing: 20,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
        title: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                size: 20,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                activeTab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'Trive Travel',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: IndexedStack(
              index: _selectedIndex,
              children: const <Widget>[
                ExploreScreen(),
                TripScreen(),
                BudgetScreen(),
                ProfileScreen(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: _tabs
            .map(
              (_TabInfo tab) => BottomNavigationBarItem(
                icon: Icon(tab.icon),
                activeIcon: Icon(tab.activeIcon),
                label: tab.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _TabInfo {
  const _TabInfo({
    required this.label,
    required this.title,
    required this.description,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String title;
  final String description;
  final IconData icon;
  final IconData activeIcon;
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.tab});

  final _TabInfo tab;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minHeight = math.max(0.0, constraints.maxHeight - 48);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              AppColors.primarySoft,
                              AppColors.primary.withValues(alpha: 0.16),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          tab.activeIcon,
                          size: 40,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        tab.title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tab.description,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.construction_rounded,
                              size: 16,
                              color: AppColors.primaryDark,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Segera hadir',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
