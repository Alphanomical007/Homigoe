import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../search/domain/models/service_provider.dart';
import '../../../search/data/provider_profile_repository.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../favorites/data/favorites_service.dart';
import '../../../../shared/theme/design_tokens.dart';

class ProviderDetailsPage extends ConsumerStatefulWidget {
  final ServiceProvider provider;

  const ProviderDetailsPage({
    super.key,
    required this.provider,
  });

  @override
  ConsumerState<ProviderDetailsPage> createState() => _ProviderDetailsPageState();
}

class _ProviderDetailsPageState extends ConsumerState<ProviderDetailsPage> {
  bool _isFavorite = false;
  bool _isLoading = true;
  ServiceProvider? _resolvedProvider;
  ProviderProfileInsights? _insights;

  @override
  void initState() {
    super.initState();
    _hydrateProvider();
  }

  ServiceProvider get _activeProvider => _resolvedProvider ?? widget.provider;

  Future<void> _hydrateProvider() async {
    final repository = ref.read(providerProfileRepositoryProvider);
    final resolved = await repository.resolveProviderProfile(
      providerId: widget.provider.id,
      fallback: widget.provider,
    );
    final insights = await repository.resolveProviderInsights(
      providerId: widget.provider.id,
    );

    if (mounted) {
      setState(() {
        _resolvedProvider = resolved ?? widget.provider;
        _insights = insights;
      });
    }

    await _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final service = ref.read(favoritesServiceProvider);
    final isFav = await service.isFavorite(_activeProvider.id);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final service = ref.read(favoritesServiceProvider);
    final provider = _activeProvider;
    try {
      await service.toggleFavorite(provider: provider);
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isFavorite 
              ? 'Added to favorites' 
              : 'Removed from favorites'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: Text(
          _activeProvider.name,
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: DesignTokens.surface,
        elevation: 0,
        actions: [
          if (!_isLoading)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? DesignTokens.error : DesignTokens.textMedium,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider Photo
            Container(
              width: double.infinity,
              height: 250,
              color: DesignTokens.surface,
              child: _activeProvider.photoUrl != null
                  ? Image.network(
                      _activeProvider.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
            
            // Provider Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _activeProvider.name,
                          style: DesignTokens.headlineMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (_activeProvider.isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DesignTokens.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: DesignTokens.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: DesignTokens.labelSmall.copyWith(
                                  color: DesignTokens.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _activeProvider.category,
                    style: DesignTokens.titleMedium.copyWith(
                      color: DesignTokens.textMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Rating
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Icon(Icons.star, color: DesignTokens.warning, size: 24),
                      Text(
                        _activeProvider.rating.toStringAsFixed(1),
                        style: DesignTokens.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '(${_activeProvider.reviewCount} reviews)',
                        style: DesignTokens.bodyMedium.copyWith(
                          color: DesignTokens.textMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Availability
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _activeProvider.isAvailable
                              ? DesignTokens.success
                              : DesignTokens.error,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _activeProvider.isAvailable ? 'Available' : 'Unavailable',
                        style: DesignTokens.bodyMedium.copyWith(
                          color: _activeProvider.isAvailable
                              ? DesignTokens.success
                              : DesignTokens.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  _buildQuickActions(),

                  if (_insights != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Trust & Performance',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _metricTile(
                          icon: Icons.work_outline,
                          label: 'Completed Jobs',
                          value: _insights!.completedJobs.toString(),
                        ),
                        _metricTile(
                          icon: Icons.check_circle_outline,
                          label: 'Total Jobs',
                          value: _insights!.totalJobs.toString(),
                        ),
                        _metricTile(
                          icon: Icons.bolt_outlined,
                          label: 'Avg Response',
                          value: _insights!.averageResponseMinutes == null
                              ? 'N/A'
                              : '${_insights!.averageResponseMinutes!.toStringAsFixed(0)} min',
                        ),
                        _metricTile(
                          icon: Icons.people_outline,
                          label: 'Retention',
                          value: _insights!.customerRetentionRate == null
                              ? 'N/A'
                              : '${_insights!.customerRetentionRate}%',
                        ),
                      ],
                    ),
                    if (_insights!.lastActiveAt != null) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: DesignTokens.textMedium,
                          ),
                          Text(
                            'Last active ${_formatDateTime(_insights!.lastActiveAt!)}',
                            style: DesignTokens.bodySmall.copyWith(
                              color: DesignTokens.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_insights!.availabilityByDay.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Availability',
                        style: DesignTokens.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _insights!.availabilityByDay.entries.map((entry) {
                          final day = _formatDayLabel(entry.key);
                          final isAvailable = entry.value;
                          return Chip(
                            label: Text(day),
                            avatar: Icon(
                              isAvailable ? Icons.check : Icons.close,
                              size: 16,
                              color: isAvailable
                                  ? DesignTokens.success
                                  : DesignTokens.textMuted,
                            ),
                            backgroundColor: (isAvailable
                                    ? DesignTokens.success
                                    : DesignTokens.textMuted)
                                .withValues(alpha: 0.10),
                            side: BorderSide.none,
                            labelStyle: DesignTokens.bodySmall.copyWith(
                              color: isAvailable
                                  ? DesignTokens.success
                                  : DesignTokens.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                  
                  // Description
                  if (_activeProvider.description != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'About',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _activeProvider.description!,
                      style: DesignTokens.bodyLarge.copyWith(
                        color: DesignTokens.textMedium,
                        height: 1.5,
                      ),
                    ),
                  ],
                  
                  // Services
                    if (_activeProvider.services != null && 
                      _activeProvider.services!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Services Offered',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _activeProvider.services!.map((service) {
                        return Chip(
                          label: Text(service),
                          backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                          labelStyle: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.primary,
                          ),
                          side: BorderSide.none,
                        );
                      }).toList(),
                    ),
                  ],
                  
                  // Joined Date
                  if (_activeProvider.joinedAt != null) ...[
                    const SizedBox(height: 24),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: DesignTokens.textMedium,
                        ),
                        Text(
                          'Member since ${_formatDate(_activeProvider.joinedAt!)}',
                          style: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: DesignTokens.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.person,
          size: 80,
          color: DesignTokens.primary,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final phone = _insights?.phoneNumber;
    final String? phoneValue = (phone != null && phone.trim().isNotEmpty)
        ? phone.trim()
        : null;
    final hasPhone = phoneValue != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: hasPhone ? () => _launchPhone(phoneValue) : null,
                icon: const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: hasPhone ? () => _launchSms(phoneValue) : null,
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Message'),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _handleBookNow,
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Book'),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: hasPhone ? () => _launchPhone(phoneValue) : null,
                icon: const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: hasPhone ? () => _launchSms(phoneValue) : null,
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Message'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _handleBookNow,
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Book'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchPhone(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone.trim());
    if (!await launchUrl(uri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to place call right now.')),
      );
    }
  }

  Future<void> _launchSms(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    final uri = Uri(scheme: 'sms', path: phone.trim());
    if (!await launchUrl(uri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open messages right now.')),
      );
    }
  }

  Future<void> _handleBookNow() async {
    final services = _activeProvider.services
            ?.where((value) => value.trim().isNotEmpty)
            .map((value) => value.trim())
            .toList(growable: false) ??
        const <String>[];

    if (services.isEmpty) {
      _openSearchForService(_activeProvider.category.isNotEmpty
          ? _activeProvider.category
          : _activeProvider.name);
      return;
    }

    final selectedService = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose service to book',
                  style: DesignTokens.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _activeProvider.name,
                  style: DesignTokens.bodyMedium.copyWith(
                    color: DesignTokens.textMedium,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: services.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: DesignTokens.borderSubtle),
                        ),
                        title: Text(service),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pop(service),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    final query = selectedService ?? services.first;
    _openSearchForService(query);
  }

  void _openSearchForService(String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          initialQuery: query,
          initialPreferredProviderId: _activeProvider.id,
        ),
      ),
    );
  }

  Widget _metricTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: DesignTokens.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: DesignTokens.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: DesignTokens.labelSmall.copyWith(
                    color: DesignTokens.textMedium,
                  ),
                ),
                Text(
                  value,
                  style: DesignTokens.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatDateTime(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatDayLabel(String rawKey) {
    final key = rawKey.trim().toLowerCase();
    const map = {
      'monday': 'Mon',
      'tuesday': 'Tue',
      'wednesday': 'Wed',
      'thursday': 'Thu',
      'friday': 'Fri',
      'saturday': 'Sat',
      'sunday': 'Sun',
    };
    return map[key] ?? (rawKey.isEmpty ? 'Day' : rawKey);
  }
}
