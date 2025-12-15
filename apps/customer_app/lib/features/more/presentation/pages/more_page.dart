import 'package:flutter/material.dart';



import '../../../../features/bookings/presentation/pages/my_bookings_page.dart';

/// A hub screen to access utilities, showcases, and auxiliary pages
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: SafeArea(
        child: ListView(
        children: [




          const _SectionHeader('My Stuff'),
          _NavTile(
            title: 'My Bookings',
            subtitle: 'View your recent bookings',
            icon: Icons.bookmarks_outlined,
            builder: (_) => const MyBookingsPage(),
          ),
        ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;

  const _NavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: builder),
      ),
    );
  }
}
