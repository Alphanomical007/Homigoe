import 'package:flutter/material.dart';
import 'provider_dashboard.dart';

/// Home page for the provider app
/// Uses the enhanced ProviderDashboard component with real-time analytics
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
                child: const Icon(Icons.attach_money),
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
        return const ProviderDashboard();
      case 1:
        // Services page - to be implemented
        return _buildPlaceholderPage('Services Management');
      case 2:
        // Schedule page - to be implemented
        return _buildPlaceholderPage('Schedule');
      case 3:
        // Earnings page - to be implemented
        return _buildPlaceholderPage('Earnings & Withdrawals');
      case 4:
        // Profile page - to be implemented
        return _buildPlaceholderPage('Profile Settings');
      default:
        return const ProviderDashboard();
    }
  }

  Widget _buildPlaceholderPage(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text('$title - Coming Soon'),
      ),
    );
  }
}