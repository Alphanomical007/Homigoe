import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../services/presentation/pages/service_detail_page.dart';
import '../../../search/presentation/pages/search_page.dart';

/// Home page displaying available services
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get current user from auth state (with fallback for demo mode)
    final authState = ref.watch(authControllerProvider);
    
    String userName = 'Demo User';
    authState.whenOrNull(
      authenticated: (user) {
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          userName = user.displayName!.split(' ').first;
        } else {
          userName = user.email.split('@').first.capitalize();
        }
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Dynamic Greeting Header - SliverAppBar
            _buildSliverAppBar(context, userName, ref),
            
            // Search Bar - SliverPersistentHeader
            _buildSliverSearchBar(context),
            
            // Welcome Section - SliverToBoxAdapter
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: _buildWelcomeSection(userName),
              ),
            ),
            
            // Service Grid - SliverGrid
            _buildSliverServiceGrid(context),
            
            // Promotional Banners - SliverList
            _buildSliverBanners(context),
            
            // Live Requests Feed - SliverList
            _buildSliverLiveRequests(context),
            
            // Quick Access Section - SliverToBoxAdapter
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _buildQuickAccessSection(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build the Sliver App Bar with greeting
  Widget _buildSliverAppBar(BuildContext context, String userName, WidgetRef ref) {
    return SliverAppBar(
      backgroundColor: AppColors.primary,
      expandedHeight: 120,
      floating: true,
      snap: true,
      pinned: false,
      elevation: 4,
      shadowColor: AppColors.primary.withValues(alpha: 0.3),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
        title: Text(
          'Hello, $userName!',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withValues(alpha: 0.8),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppColors.textOnPrimary,
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Notifications feature coming soon!'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.menu,
            color: AppColors.textOnPrimary,
          ),
          onSelected: (value) async {
            switch (value) {
              case 'profile':
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile feature coming soon!'),
                    duration: Duration(seconds: 2),
                  ),
                );
                break;
              case 'history':
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Booking history feature coming soon!'),
                    duration: Duration(seconds: 2),
                  ),
                );
                break;
              case 'logout':
                await _showLogoutDialog(context, ref);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Profile'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'history',
              child: ListTile(
                leading: Icon(Icons.history),
                title: Text('Booking History'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text('Logout', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build the persistent search bar
  Widget _buildSliverSearchBar(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SearchBarDelegate(),
    );
  }

  /// Build the service grid using SliverGrid
  Widget _buildSliverServiceGrid(BuildContext context) {
    final services = [
      {
        'title': 'AC Service & Repair',
        'description': 'Professional AC installation, maintenance, and repair services',
        'icon': Icons.ac_unit,
        'gradient': const LinearGradient(
          colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'title': 'Express Home Cleaning',
        'description': 'Quick and thorough cleaning services for your home',
        'icon': Icons.cleaning_services,
        'gradient': const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'title': 'Plumbing Services',
        'description': 'Expert plumbing repairs and installations',
        'icon': Icons.plumbing,
        'gradient': const LinearGradient(
          colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'title': 'Electrical Services',
        'description': 'Electrical repairs, wiring, and installations',
        'icon': Icons.electrical_services,
        'gradient': const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'title': 'Painting Services',
        'description': 'Interior and exterior painting by professionals',
        'icon': Icons.format_paint,
        'gradient': const LinearGradient(
          colors: [Color(0xFFBA68C8), Color(0xFF9C27B0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'title': 'Carpentry Work',
        'description': 'Custom woodwork and furniture repairs',
        'icon': Icons.handyman,
        'gradient': const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
    ];

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final service = services[index];
            return _buildServiceGridCard(
              context: context,
              title: service['title'] as String,
              description: service['description'] as String,
              icon: service['icon'] as IconData,
              gradient: service['gradient'] as Gradient,
              onTap: () => _navigateToService(context, service['title'] as String),
            );
          },
          childCount: services.length,
        ),
      ),
    );
  }

  /// Build promotional banners section
  Widget _buildSliverBanners(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Special Offers',
              style: AppTextStyles.h4.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                itemBuilder: (context, index) {
                  return _buildPromoBanner(context, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build live requests feed section
  Widget _buildSliverLiveRequests(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Live Requests',
              style: AppTextStyles.h4.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'See what others are booking',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(3, (index) => _buildLiveRequestItem(context, index)),
          ],
        ),
      ),
    );
  }

  /// Build welcome section
  Widget _buildWelcomeSection(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What service do you need today?',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose from our professional home services',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Build individual service grid card
  Widget _buildServiceGridCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withValues(alpha: 0.8),
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build promotional banner
  Widget _buildPromoBanner(BuildContext context, int index) {
    final banners = [
      {
        'title': '20% Off AC Service',
        'subtitle': 'Valid till this weekend',
        'color': Colors.orange.shade700,
      },
      {
        'title': 'Free Home Inspection',
        'subtitle': 'For new customers',
        'color': Colors.green.shade700,
      },
      {
        'title': 'Express Cleaning',
        'subtitle': 'Same day booking',
        'color': Colors.purple.shade700,
      },
    ];

    final banner = banners[index];
    return Container(
      width: 280,
      margin: EdgeInsets.only(right: index < banners.length - 1 ? 16 : 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: banner['color'] as Color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            banner['title'] as String,
            style: AppTextStyles.h5.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            banner['subtitle'] as String,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  /// Build live request item
  Widget _buildLiveRequestItem(BuildContext context, int index) {
    final requests = [
      'AC repair booked in Koramangala',
      'Home cleaning scheduled in HSR Layout',
      'Plumbing service requested in Whitefield',
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              requests[index],
              style: AppTextStyles.bodyMedium,
            ),
          ),
          Text(
            '${index + 1}m ago',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Build quick access section
  Widget _buildQuickAccessSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.phone,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help?',
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Contact our support team',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support contact feature coming soon!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Call Now',
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Navigate to specific service
  void _navigateToService(BuildContext context, String serviceName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceDetailPage(
          serviceName: serviceName,
          serviceDescription: _getServiceDescription(serviceName),
          serviceIcon: _getServiceIcon(serviceName),
          serviceGradient: _getServiceGradient(serviceName),
        ),
      ),
    );
  }

  /// Map service name to an icon
  IconData _getServiceIcon(String name) {
    switch (name) {
      case 'AC Service & Repair':
        return Icons.ac_unit;
      case 'Express Home Cleaning':
        return Icons.cleaning_services;
      case 'Plumbing Services':
        return Icons.plumbing;
      case 'Electrical Services':
        return Icons.electrical_services;
      case 'Painting Services':
        return Icons.format_paint;
      case 'Carpentry Work':
        return Icons.handyman;
      default:
        return Icons.build;
    }
  }

  /// Map service name to a gradient
  Gradient _getServiceGradient(String name) {
    switch (name) {
      case 'AC Service & Repair':
        return const LinearGradient(
          colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Express Home Cleaning':
        return const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Plumbing Services':
        return const LinearGradient(
          colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Electrical Services':
        return const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Painting Services':
        return const LinearGradient(
          colors: [Color(0xFFBA68C8), Color(0xFF9C27B0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Carpentry Work':
        return const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  /// Provide a short description for each service
  String _getServiceDescription(String name) {
    switch (name) {
      case 'AC Service & Repair':
        return 'Professional AC installation, maintenance, and repair services';
      case 'Express Home Cleaning':
        return 'Quick and thorough cleaning services for your home';
      case 'Plumbing Services':
        return 'Expert plumbing repairs and installations';
      case 'Electrical Services':
        return 'Electrical repairs, wiring, and installations';
      case 'Painting Services':
        return 'Interior and exterior painting by professionals';
      case 'Carpentry Work':
        return 'Custom woodwork and furniture repairs';
      default:
        return 'High-quality home services by verified professionals';
    }
  }

  /// Show logout confirmation dialog
  Future<void> _showLogoutDialog(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await ref.read(authControllerProvider.notifier).signOut();
      } catch (e) {
        if (context.mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      }
    }
  }
}

/// Extension to capitalize strings
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}

/// Custom delegate for the persistent search bar
class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 80;
  
  @override
  double get maxExtent => 80;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search for services...',
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: AppColors.primary,
            ),
            suffixIcon: Icon(
              Icons.tune,
              color: AppColors.textSecondary,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const SearchPage(),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}