import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/history_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/screens/setting_screen.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import 'quick_calculator_screen.dart';
import 'tax_breakdown_screen.dart';
import 'split_bill_screen.dart';
import 'history_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    QuickCalculatorScreen(),
    TaxBreakdownScreen(),
    SplitBillScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();
      context.read<CalculatorProvider>().initFromSettings(settings);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 3) {
            context.read<HistoryProvider>().loadHistory();
          }
        },
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveUtils(context);

    final items = [
      _NavItem(Icons.calculate_rounded, Icons.calculate_outlined, 'Calculator'),
      _NavItem(Icons.pie_chart_rounded, Icons.pie_chart_outline_rounded,
          'Breakdown'),
      _NavItem(Icons.group_rounded, Icons.group_outlined, 'Split'),
      _NavItem(Icons.history_rounded, Icons.history_outlined, 'History'),
      _NavItem(Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: const Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: r.isSmall ? 6 : 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: r.isSmall ? 10 : 16,
                          vertical: r.isSmall ? 4 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primarySurface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(r.radiusSM),
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textMuted,
                          size: r.isSmall ? 20 : 22,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: r.fontXS,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData activeIcon;
  final IconData icon;
  final String label;
  const _NavItem(this.activeIcon, this.icon, this.label);
}
