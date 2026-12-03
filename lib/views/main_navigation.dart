import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/views/dashboard_screen.dart';
import 'package:plantphyto_ipm/views/diagnose_scanner.dart';
import 'package:plantphyto_ipm/views/field_logbook_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _switchTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeDashboardScreen(onNavigateToScanner: () => _switchTab(1)),
      const DiagnoseScannerScreen(),
      const FieldLogbookScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _switchTab,
        backgroundColor: AppColors.cardWhite,
        indicatorColor: AppColors.lightMintSurface,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primaryForestGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner_rounded, color: AppColors.primaryForestGreen),
            label: 'Diagnose',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: AppColors.primaryForestGreen),
            label: 'Field Logbook',
          ),
        ],
      ),
    );
  }
}
