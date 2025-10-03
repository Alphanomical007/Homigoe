import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../booking/presentation/pages/booking_flow_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../../config/payment_config.dart';
import '../../../booking/application/booking_flow_coordinator.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: <Widget>[
            SliverAppBar(
              pinned: true,
              floating: false,
              automaticallyImplyLeading: false,
              centerTitle: false,
              backgroundColor: colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              titleSpacing: 16,
              toolbarHeight: 80,
              title: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showComingSoon(context, 'location selection'),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.location_on_outlined, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'My location',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to update',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: IconButton(
                    onPressed: () => _openProfile(context),
                    tooltip: 'Profile',
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.person_outline, color: colorScheme.primary),
                    ),
                  ),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(88),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Hero(
                    tag: 'search-bar',
                    child: GestureDetector(
                      onTap: () => _openSearch(context),
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Row(
                          children: [
                            SizedBox(width: 16),
                            Icon(Icons.search_rounded),
                            SizedBox(width: 12),
                            Text(
                              'Search for services...',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            _buildSectionHeader(context, title: 'Popular services near you'),
            _buildServiceList(context, ref, _services),
            _buildSectionHeader(
              context,
              title: 'Because you booked plumbing',
              subtitle: 'Professionals with top ratings in your area',
            ),
            _buildServiceList(context, ref, _recommended),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            _buildCommunityHighlights(context),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SearchScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const ProfilePage(),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${feature[0].toUpperCase()}${feature.substring(1)} coming soon')),
    );
  }

  SliverToBoxAdapter _buildSectionHeader(
    BuildContext context, {
    required String title,
    String? subtitle,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildServiceList(
    BuildContext context,
    WidgetRef ref,
    List<_Service> services,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: <Widget>[
            for (final _Service service in services)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ServiceCard(
                  service: service,
                  onTap: () async {
                    await HomigoHaptics.selectionChanged();
                    if (!context.mounted) return;
                    final BookingRequest? request = await BookingSheet.show(
                      context,
                      serviceName: service.title,
                      suggestedAddress: service.suggestedAddress,
                    );

                    if (!context.mounted || request == null) return;
                    final coordinator = ref.read(bookingFlowCoordinatorProvider);
                    await coordinator.startBooking(
                      context: context,
                      request: request,
                      amount: _estimatePriceForService(service.title),
                      currency: PaymentConfig.currency,
                      serviceIconKey: _mapIconToKey(service.icon),
                      serviceDescription: service.subtitle,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _estimatePriceForService(String title) {
    switch (title) {
      case 'Premium Home Cleaning':
      case 'Express Home Cleaning':
        return 1299;
      case 'AC Service & Repair':
        return 1499;
      case 'Expert Plumbing':
        return 899;
      case 'Electrical Safety Check':
        return 999;
      case 'Furniture Assembly':
        return 799;
      default:
        return 999;
    }
  }

  String _mapIconToKey(IconData icon) {
    if (icon == Icons.cleaning_services ||
        icon == Icons.cleaning_services_outlined) {
      return 'cleaning';
    }
    if (icon == Icons.ac_unit) return 'ac';
    if (icon == Icons.plumbing) return 'plumbing';
    if (icon == Icons.electric_bolt || icon == Icons.electrical_services) {
      return 'electrical';
    }
    if (icon == Icons.chair_alt_outlined) return 'furniture';
    return 'home_repair_service';
  }

  SliverToBoxAdapter _buildCommunityHighlights(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('Community highlights', style: textTheme.titleMedium),
                    FilledButton.tonal(
                      onPressed: () => _showComingSoon(context, 'Community'),
                      child: const Text('See stories'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: const <Widget>[
                    _HighlightChip(
                      icon: Icons.eco_outlined,
                      label: '98% eco-safe cleaning',
                    ),
                    _HighlightChip(
                      icon: Icons.favorite_outline,
                      label: 'Top-rated living room refresh',
                    ),
                    _HighlightChip(
                      icon: Icons.workspace_premium_outlined,
                      label: 'Elite pros in your neighbourhood',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final _Service service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: <Color>[
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: Icon(service.icon, color: theme.colorScheme.primary, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(service.title, style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      service.subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Icon(Icons.schedule, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Text(service.estimatedTime, style: textTheme.bodySmall),
                        const Spacer(),
                        FilledButton.tonal(
                          onPressed: onTap,
                          child: const Text('Book'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Chip(
      avatar: Icon(icon, size: 18, color: theme.colorScheme.primary),
      label: Text(label),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
      labelStyle: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
    );
  }
}

class _Service {
  const _Service({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.estimatedTime,
    this.suggestedAddress,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String estimatedTime;
  final String? suggestedAddress;
}

const List<_Service> _services = [
  _Service(
    title: 'Premium Home Cleaning',
    subtitle: 'Spotless, eco-friendly upkeep for every room.',
    icon: Icons.cleaning_services_outlined,
    estimatedTime: '60 mins',
    suggestedAddress: '221B Baker Street',
  ),
  _Service(
    title: 'AC Service & Repair',
    subtitle: 'Certified technicians for tune-ups and fixes.',
    icon: Icons.ac_unit,
    estimatedTime: '45 mins',
    suggestedAddress: '17 Cherry Tree Lane',
  ),
  _Service(
    title: 'Expert Plumbing',
    subtitle: 'Leaks, installs, and everything in between.',
    icon: Icons.plumbing,
    estimatedTime: '50 mins',
  ),
];

const List<_Service> _recommended = [
  _Service(
    title: 'Electrical Safety Check',
    subtitle: 'Prevent surprises with a quick home audit.',
    icon: Icons.electric_bolt,
    estimatedTime: '40 mins',
  ),
  _Service(
    title: 'Furniture Assembly',
    subtitle: 'Flat-pack pros with zero guesswork.',
    icon: Icons.chair_alt_outlined,
    estimatedTime: '90 mins',
  ),
];