import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../booking/presentation/pages/booking_flow_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../../config/payment_config.dart';
import '../../../booking/application/booking_flow_coordinator.dart';
import '../widgets/location_header.dart';
import '../widgets/service_list_item_card.dart';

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
              title: const LocationHeader(),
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
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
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
    List<ServiceData> services,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: <Widget>[
            for (final ServiceData service in services)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ServiceListItemCard(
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

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${feature[0].toUpperCase()}${feature.substring(1)} coming soon')),
    );
  }
}

const List<ServiceData> _services = [
  ServiceData(
    title: 'Premium Home Cleaning',
    subtitle: 'Spotless, eco-friendly upkeep for every room.',
    icon: Icons.cleaning_services_outlined,
    estimatedTime: '60 mins',
    suggestedAddress: '221B Baker Street',
  ),
  ServiceData(
    title: 'AC Service & Repair',
    subtitle: 'Certified technicians for tune-ups and fixes.',
    icon: Icons.ac_unit,
    estimatedTime: '45 mins',
    suggestedAddress: '17 Cherry Tree Lane',
  ),
  ServiceData(
    title: 'Expert Plumbing',
    subtitle: 'Leaks, installs, and everything in between.',
    icon: Icons.plumbing,
    estimatedTime: '50 mins',
  ),
];

const List<ServiceData> _recommended = [
  ServiceData(
    title: 'Electrical Safety Check',
    subtitle: 'Prevent surprises with a quick home audit.',
    icon: Icons.electric_bolt,
    estimatedTime: '40 mins',
  ),
  ServiceData(
    title: 'Furniture Assembly',
    subtitle: 'Flat-pack pros with zero guesswork.',
    icon: Icons.chair_alt_outlined,
    estimatedTime: '90 mins',
  ),
];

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
