import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'earnings/earnings_screen.dart';
import 'settings/settings_screen.dart';
import 'shift/edit_shift_screen.dart';
import 'timer/timer_screen.dart';
import 'timesheet/timesheet_screen.dart';
import '../widgets/wh_design.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TimerScreen(isActive: _index == 0),
      const TimesheetScreen(),
      const EarningsScreen(),
      const SettingsScreen(),
    ];

    return WhScaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index == 1
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditShiftScreen(date: DateTime.now())),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 1.5),
                  color: AppColors.darkBackground,
                ),
                child: const Icon(Icons.add, color: AppColors.gold),
              ),
            )
          : null,
      bottomNavigationBar: WhBottomNav(currentIndex: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}
