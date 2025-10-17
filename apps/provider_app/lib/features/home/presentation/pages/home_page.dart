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
      body: _buildPage(_currentIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Earnings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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