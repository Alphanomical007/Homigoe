import sys
content = """import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/pages/manage_addresses_screen.dart';

class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double expandedHeight;
  final double collapsedHeight;

  HomeHeaderDelegate({
    this.expandedHeight = 130.0,
    this.collapsedHeight = 110.0,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Consumer(
      builder: (context, ref, child) {
        final currentAddress = ref.watch(currentAddressProvider);
        final user = ref.watch(currentUserProvider);
        final profile = ref.watch(profileControllerProvider).valueOrNull;

        bool looksLikeEmail(String value) {
          final v = value.trim();
          return v.contains('@') && v.contains('.');
        }

        final profileName = (profile?.displayName ?? '').trim();
        final authName = (user?.displayName ?? '').trim();
        final userName = profileName.isNotEmpty && !looksLikeEmail(profileName)
            ? profileName
            : (authName.isNotEmpty && !looksLikeEmail(authName) ? authName : 'Guest');

        String locationText = currentAddress.trim();
        if (locationText.isEmpty || locationText == 'Location not available') {
          final defaultAddress = profile?.defaultAddress;
          if (defaultAddress != null) {
            final parts = <String>[
              defaultAddress.line1,
              if ((defaultAddress.line2 ?? '').trim().isNotEmpty) defaultAddress.line2!.trim(),
              defaultAddress.city,
            ];
            locationText = parts.where((p) => p.isNotEmpty).join(', ');
          }
        }
        if (locationText.isEmpty) locationText = 'Getting location...';

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        
        // Solid background like Swiggy/Zomato (usually dark or very clean surface)
        final bgColor = isDark ? const Color(0xFF141414) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black87;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: bgColor,
              ),
            ),
            // Header Content
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    // Location Row
                    _buildLocationHeader(context, locationText, textColor, userName: userName, isDark: isDark),
                    const SizedBox(height: 16),
                    // Search Bar
                    _buildSearchBar(context, textColor, isDark),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationHeader(BuildContext context, String locationText, Color textColor, {required String userName, required bool isDark}) {
    return Row(
      children: [
        Icon(Icons.location_on, color: const Color(0xFFE23744), size: 28),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageAddressesScreen()),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Home', 
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down, color: textColor, size: 20),
                  ],
                ),
                Text(
                  '$userName, $locationText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
          },
          child: CircleAvatar(
            backgroundColor: isDark ? const Color(0xFF2C2C2E) : Colors.grey.shade200,
            radius: 20,
            child: Icon(Icons.person, color: isDark ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, Color textColor, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const SearchScreen(),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          ),
        );
      },
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isDark ? null : Border.all(color: Colors.grey.shade300),
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.search, color: Color(0xFFE23744), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Search "restaurants"',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontSize: 15,
                ),
              ),
            ),
            Container(width: 1, height: 24, color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
            const SizedBox(width: 12),
            const Icon(Icons.mic, color: Color(0xFFE23744), size: 22),
          ],
        ),
      ),
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}
"""

with open("lib/features/home/presentation/widgets/home_header.dart", "w", encoding="utf-8") as f:
    f.write(content)
print("Home header fixed again!")
