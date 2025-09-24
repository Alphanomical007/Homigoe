import 'package:flutter/material.dart';

import '../../../../features/demo/demo_home_page.dart';
import '../../../../demo/rating_demo_page.dart';
import '../../../../features/demo/theme_showcase_page.dart';
import '../../../../features/demo/widget_showcase_page.dart';
import '../../../../features/empty_states/presentation/widgets/empty_state_widgets.dart';
import '../../../../features/bookings/presentation/pages/my_bookings_page.dart';

/// A hub screen to access demos, showcases, and aux pages added earlier
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: ListView(
        children: [
          const _SectionHeader('Demos'),
          _NavTile(
            title: 'Demo Home',
            subtitle: 'Dynamic services, quick actions',
            icon: Icons.home_outlined,
            builder: (_) => const DemoHomePage(),
          ),
          _NavTile(
            title: 'Rating Demo',
            subtitle: 'Rate & review flow with bottom sheet',
            icon: Icons.star_rate_outlined,
            builder: (_) => const RatingDemoPage(),
          ),

          const _SectionHeader('Showcases'),
          _NavTile(
            title: 'Theme Showcase',
            subtitle: 'Typography, colors, components',
            icon: Icons.palette_outlined,
            builder: (_) => const ThemeShowcasePage(),
          ),
          _NavTile(
            title: 'Widget Showcase',
            subtitle: 'Buttons, inputs, cards, etc.',
            icon: Icons.widgets_outlined,
            builder: (_) => const WidgetShowcasePage(),
          ),

          const _SectionHeader('Utilities'),
          _NavTile(
            title: 'Empty States',
            subtitle: 'Network and generic empty states',
            icon: Icons.hourglass_empty_outlined,
            // Use a simple scaffold to preview empty states widgets
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Empty States Preview')),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  NetworkErrorEmptyState(onRetry: () {}),
                  const SizedBox(height: 16),
                  ErrorEmptyState(
                    title: 'Something went wrong',
                    description: 'Please try again later',
                    onRetry: () {},
                  ),
                ],
              ),
            ),
          ),

          const _SectionHeader('My Stuff'),
          _NavTile(
            title: 'My Bookings',
            subtitle: 'View your recent bookings',
            icon: Icons.bookmarks_outlined,
            builder: (_) => const MyBookingsPage(),
          ),
        ],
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
