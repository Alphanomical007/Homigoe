import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../favorites/data/favorites_service.dart';
import '../../../search/domain/models/service_provider.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/modern_card.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/service_variant.dart';
import '../../data/services_repository.dart';
import '../../../../data/models/service_model.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/pages/cart_page.dart';


/// Enhanced service detail page with rich information display and booking flow
class ServiceDetailPage extends ConsumerStatefulWidget {
  final Service service;
  final VoidCallback? onAddToCart;

  const ServiceDetailPage({
    super.key,
    required this.service,
    this.onAddToCart,
  });

  @override
  ConsumerState<ServiceDetailPage> createState() =>
      _ServiceDetailPageState();
}

class _ServiceDetailPageState extends ConsumerState<ServiceDetailPage> {
  late PageController _imageCarouselController;
  int _currentImageIndex = 0;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  ServiceVariant? _selectedVariant;

  static const List<String> _allTimeSlots = <String>[
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _imageCarouselController = PageController();
    _selectedVariant = widget.service.defaultVariant;
  }

  @override
  void dispose() {
    _imageCarouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Check if favorited
    final favoritesAsync = ref.watch(favoritesStreamProvider);
    final isFavorite = favoritesAsync.maybeWhen(
      data: (favorites) => favorites.any((f) => f.providerId == widget.service.id),
      orElse: () => false,
    );
    final availableTimeSlots = _availableTimeSlots;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Image Carousel App Bar
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            automaticallyImplyLeading: true,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  // Image carousel
                  PageView(
                    controller: _imageCarouselController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    children: widget.service.galleryImages.map((imageUrl) {
                      return Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          color: colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      );
                    }).toList(),
                  ),
                  // Image indicators
                  if (widget.service.galleryImages.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          widget.service.galleryImages.length,
                          (index) => Container(
                            margin: EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs / 2,
                            ),
                          width: _currentImageIndex == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == index
                                ? colorScheme.primary
                                : Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Service Details Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.service.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              widget.service.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      IconButton(
                        onPressed: () async {
                          // Create a ServiceProvider from the service
                          final provider = ServiceProvider(
                            id: widget.service.id,
                            name: widget.service.name,
                            category: widget.service.subCategoryId,
                            photoUrl: widget.service.imageUrl,
                            rating: widget.service.rating,
                            reviewCount: widget.service.reviewCount,
                            description: widget.service.description,
                          );
                          
                          final service = ref.read(favoritesServiceProvider);
                          try {
                            await service.toggleFavorite(provider: provider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isFavorite 
                                    ? 'Removed from favorites' 
                                    : 'Added to favorites'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Rating & Reviews
                  ModernCard(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _DetailMetric(
                          icon: Icons.star,
                          label: 'Rating',
                          value: widget.service.formattedRating,
                        ),
                        _DetailMetric(
                          icon: Icons.access_time,
                          label: 'Duration',
                          value: widget.service.formattedDuration,
                        ),
                        _DetailMetric(
                          icon: Icons.price_change,
                          label: 'Price',
                          value: widget.service.formattedPrice,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Variants/Options
                  if (widget.service.hasVariants) ...[
                    Text(
                      'Service Variants',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: widget.service.variants.map((variant) {
                        final isSelected =
                            _selectedVariant?.id == variant.id;
                        return ChoiceChip(
                          label: Text(
                            '${variant.name} - ₹${variant.price.toStringAsFixed(0)}',
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedVariant = variant;
                            });
                          },
                          backgroundColor:
                              colorScheme.surfaceContainerHighest,
                          selectedColor: colorScheme.primary,
                          labelStyle:
                              theme.textTheme.labelMedium?.copyWith(
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: AppSpacing.lg),
                  ],

                  // Date & Time Selection
                  Text(
                    'Select Date & Time',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.3),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TableCalendar(
                      firstDay: DateTime.now(),
                      lastDay:
                          DateTime.now().add(const Duration(days: 30)),
                      focusedDay: _selectedDate,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDate, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDate = selectedDay;
                          _selectedTimeSlot = null;
                        });
                      },
                      calendarStyle: CalendarStyle(
                        selectedDecoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: colorScheme.primary
                              .withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                      ),
                      headerStyle: HeaderStyle(
                        titleCentered: true,
                        formatButtonShowsNext: false,
                        titleTextStyle:
                            theme.textTheme.titleMedium!,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Time Slots
                  Text(
                    'Available Time Slots',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  if (availableTimeSlots.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'No slots left for the selected date. Please choose another day.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedTimeSlot = availableTimeSlots.first;
                          });
                        },
                        icon: const Icon(Icons.flash_on_rounded),
                        label: const Text('Pick earliest'),
                      ),
                    ),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: availableTimeSlots.map((slot) {
                        final isSelected = _selectedTimeSlot == slot;
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.surfaceContainerHighest,
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: colorScheme.outline.withValues(alpha: 0.2),
                                  ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTimeSlot = slot;
                              });
                            },
                            child: Text(
                              slot,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isSelected
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  SizedBox(height: AppSpacing.xl),

                  // What's Included
                  ModernCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "What's Included",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: AppSpacing.md),
                        ...widget.service.includes.map((item) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 20,
                                  color: colorScheme.primary,
                                ),
                                SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomSheet: Container(
        color: colorScheme.surface,
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Price',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  Text(
                    _selectedVariant?.price.toStringAsFixed(0) ?? 
                        widget.service.basePrice.toStringAsFixed(0),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
                 child: PrimaryButton(
                  text: 'Book Now',
                  onPressed: () {
                    if (_selectedTimeSlot == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a time slot')),
                      );
                      return;
                    }

                    final time = _parseTimeOfDay(_selectedTimeSlot!);

                    // Add to cart
                    final subService = widget.service.toSubService(variant: _selectedVariant);
                    ref.read(cartProvider.notifier).addItem(
                      subService,
                      date: _selectedDate,
                      time: time,
                    );
                    
                    // Show feedback and navigate
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${subService.name} added to cart'),
                        action: SnackBarAction(
                          label: 'VIEW CART',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CartPage()),
                            );
                          },
                        ),
                      ),
                    );

                    // Navigate strictly to cart as this is "Book Now"
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    );
                  },
                ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> get _availableTimeSlots {
    final selected = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (selected != today) {
      return _allTimeSlots;
    }

    return _allTimeSlots.where((slot) {
      final tod = _parseTimeOfDay(slot);
      final slotDateTime = DateTime(
        selected.year,
        selected.month,
        selected.day,
        tod.hour,
        tod.minute,
      );
      return slotDateTime.isAfter(now.add(const Duration(minutes: 15)));
    }).toList(growable: false);
  }

  TimeOfDay _parseTimeOfDay(String raw) {
    final parts = raw.trim().split(' ');
    final clock = parts[0].split(':');
    int hour = int.parse(clock[0]);
    final minute = int.parse(clock[1]);
    final suffix = parts.length > 1 ? parts[1].toUpperCase() : 'AM';
    if (suffix == 'PM' && hour != 12) hour += 12;
    if (suffix == 'AM' && hour == 12) hour = 0;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class _DetailMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Icon(icon, size: 24, color: colorScheme.primary),
        SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: AppSpacing.xs / 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

final serviceByIdProvider = FutureProvider.family<ServiceModel?, String>((ref, id) {
  return ref.read(servicesRepositoryProvider).getServiceById(id);
});

class ServiceDetailScreenWrapper extends ConsumerWidget {
  final String serviceId;

  const ServiceDetailScreenWrapper({
    super.key,
    required this.serviceId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceByIdProvider(serviceId));

    return serviceAsync.when(
      data: (serviceModel) {
        if (serviceModel == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Service not found')),
          );
        }
        return ServiceDetailPage(service: serviceModel.toDomain());
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $error')),
      ),
    );
  }
}

extension ServiceModelMapper on ServiceModel {
  Service toDomain() {
    return Service(
      id: id,
      subCategoryId: category,
      name: serviceName,
      description: description,
      // Use icon if it looks like a URL, otherwise fallback
      imageUrl: icon.startsWith('http') 
          ? icon 
          : 'https://images.unsplash.com/photo-1581578731117-104f2a963b21?auto=format&fit=crop&w=800&q=80',
      basePrice: basePriceInDollars,
      durationMinutes: estimatedDurationMinutes,
      rating: averageRating,
      reviewCount: totalBookings,
      isPopular: averageRating > 4.5,
      isNew: false,
      includes: const [], 
      badges: const [],
      variants: const [],
      sortOrder: 0,
    );
  }
}
