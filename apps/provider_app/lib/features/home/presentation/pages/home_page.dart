import 'package:flutter/material.dart';
import '../../../dashboard/presentation/pages/provider_dashboard_page.dart';
import '../../../services/presentation/pages/services_management_page.dart';
import '../../../schedule/presentation/pages/schedule_page.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import 'earnings_page.dart';

/// Home page for the provider app
/// Uses real pages for each tab instead of dummy widgets
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Semantics(
        label: 'Provider application main content',
        child: _buildPage(_currentIndex),
      ),
      bottomNavigationBar: Semantics(
        label: 'Main navigation with ${_currentIndex + 1} of 5 sections',
        button: false,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          items: [
            BottomNavigationBarItem(
              icon: Semantics(
                button: true,
                enabled: true,
                label: 'Home',
                child: const Icon(Icons.home),
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Semantics(
                button: true,
                enabled: true,
                label: 'Services - Manage your offered services',
                child: const Icon(Icons.business),
              ),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Semantics(
                button: true,
                enabled: true,
                label: 'Schedule - View your bookings',
                child: const Icon(Icons.calendar_today),
              ),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Semantics(
                button: true,
                enabled: true,
                label: 'Earnings - Check your income',
                child: const Icon(Icons.currency_rupee_rounded),
              ),
              label: 'Earnings',
            ),
            BottomNavigationBarItem(
              icon: Semantics(
                button: true,
                enabled: true,
                label: 'Profile - Your account settings',
                child: const Icon(Icons.person),
              ),
              label: 'Profile',
            ),
          ],
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        ),
      ),
    );
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const ProviderDashboardPage();
      case 1:
        return const ServicesManagementPage();
      case 2:
        return const SchedulePage();
      case 3:
        return const EarningsPage();
      case 4:
        return const ProviderProfileTab();
      default:
        return const ProviderDashboardPage();
    }
  }
}


