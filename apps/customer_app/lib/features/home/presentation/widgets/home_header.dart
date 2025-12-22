import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/theme/seasonal_theme.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/domain/models/saved_address.dart';
import '../../../profile/presentation/pages/manage_addresses_screen.dart';
import 'santa_sleigh_animation.dart';

class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double expandedHeight;
  final double collapsedHeight; // We might want a smaller collapsed height

  HomeHeaderDelegate({
    this.expandedHeight = 280.0,
    this.collapsedHeight = 110.0,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    // Calculate collapse percentage (0.0 = fully expanded, 1.0 = fully collapsed)
    final progress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // final isCollapsed = progress > 0.6; // Unused for now

    return Consumer(
      builder: (context, ref, child) {
        // Important: using only Opacity still performs layout. During scroll
        // and pinned-header layout, the actual header height can be small even
        // if shrinkOffset/progress values haven't fully reflected it yet.
        // Gate the expanded Column using the real constraints to avoid
        // RenderFlex overflow.
        final topInset = MediaQuery.of(context).padding.top + 10;
        const bottomInset = 80.0; // Space to clear search bar

        final themeConfig = ref.watch(seasonalConfigProvider);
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

        String address = currentAddress.trim();
        if (address.isEmpty || address == 'Location not available') {
          final defaultAddress = profile?.defaultAddress;
          if (defaultAddress != null) {
            final parts = <String>[
              defaultAddress.line1,
              if ((defaultAddress.line2 ?? '').trim().isNotEmpty) defaultAddress.line2!.trim(),
              defaultAddress.city,
              defaultAddress.state,
              defaultAddress.postalCode,
            ].where((part) => part.trim().isNotEmpty).toList();
            address = (defaultAddress.formattedAddress ?? parts.join(', ')).trim();
          }
        }
        
        // --- THEME COLORS ---
        final isChristmas = themeConfig.theme == SeasonalTheme.christmas;
        final gradientColors = isChristmas
            ? [
                themeConfig.primaryGradientStart ?? const Color(0xFFD32F2F),
                themeConfig.primaryGradientEnd ?? const Color(0xFFB71C1C)
              ]
            : [
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surface
              ];

        final colorScheme = Theme.of(context).colorScheme;
        final textColor = isChristmas ? Colors.white : colorScheme.onSurface;
        final searchBg = isChristmas ? Colors.white : colorScheme.surfaceContainerHighest;
        final searchFg = isChristmas ? Colors.grey[500] : colorScheme.onSurfaceVariant;
        final searchIcon = isChristmas ? Colors.grey[400] : colorScheme.onSurfaceVariant.withValues(alpha: 0.8);
        final searchDivider = isChristmas ? Colors.grey[200] : colorScheme.outline.withValues(alpha: 0.2);

        return LayoutBuilder(
          builder: (context, constraints) {
            final expandedContentHeight = constraints.maxHeight - topInset - bottomInset;
            final bool showExpandedContent = expandedContentHeight >= 140;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. BACKGROUND
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: gradientColors,
                    ),
                  ),
                ),

                // 2. SNOWFALL (Christmas Only)
                if (isChristmas && themeConfig.enableSnow)
                  Opacity(
                    opacity: (1.0 - progress).clamp(0.0, 1.0),
                    child: const RepaintBoundary(
                      child: SnowfallWidget(),
                    ),
                  ),

                // 3. MAIN CONTENT (Expanded State)
                if (showExpandedContent)
                  Positioned(
                    top: topInset,
                    left: 16,
                    right: 60, // Space for profile icon
                    bottom: bottomInset, // Padding to clear search bar (48 + 12 + buffer)
                    child: Opacity(
                      opacity: (1.0 - (progress * 2)).clamp(0.0, 1.0), // Fade out faster
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER: HOME · Name, Location
                          _buildLocationHeader(context, ref, address, textColor, userName: userName),

                          const SizedBox(height: 16),

                          // HERO TEXT
                          Text(
                            "Services in",
                            style: AppTextStyles.heroLabel.copyWith(
                              color: textColor.withValues(alpha: 0.9),
                            ),
                          ),
                          // ANIMATED MINUTES
                          // For now static, Phase 8 will hook up real logic
                          Row(
                            children: [
                              Text(
                                "8 minutes",
                                style: AppTextStyles.heroDeliveryTime.copyWith(
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

            // SANTA CLAUS (Flying Animation)
            if (isChristmas)
              const Positioned(
                top: 40, 
                left: 0,
                right: 0,
                child: IgnorePointer(child: SantaSleighAnimation()), 
              ),

            // SANTA CLAUS (Bottom Right of Header)
            if (isChristmas)
              Positioned(
                bottom: 70, // Above search bar
                right: -20,
                child: Opacity(
                  opacity: (1.0 - (progress * 3)).clamp(0.0, 1.0),
                  child: Image.network(
                    'https://cdn-icons-png.flaticon.com/512/3799/3799988.png', // 3D Santa Icon
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

            // 4. COLLAPSED TITLE (Fade In)
            if (shrinkOffset > 50)
              Positioned(
                 top: MediaQuery.of(context).padding.top + 10,
                 left: 16,
                 right: 60, // Space for profile icon
                 child: Opacity(
                   opacity: (progress * 2 - 1).clamp(0.0, 1.0), // Fade in late
                   child: Row(
                     children: [
                       Expanded(
                         child: _buildLocationHeader(context, ref, address, textColor, isCompact: true, userName: userName),
                       ),
                     ],
                   ),
                 ),
              ),

            // 5. PROFILE ICON (Always Visible - Top Right)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12, // Slightly adjusted top
              right: 20, // More margin from right
              child: GestureDetector(
                onTap: () {
                   Navigator.of(context).push(
                     MaterialPageRoute(builder: (_) => const ProfilePage()),
                   );
                },
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: textColor.withValues(alpha: 0.2), width: 1),
                    color: Colors.white.withValues(alpha: 0.2), 
                  ),
                  child: CircleAvatar(
                    radius: 20, // Slightly larger touch target
                    backgroundColor: Colors.grey[200],
                    backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                    child: user?.photoUrl == null 
                      ? Icon(Icons.person, color: Colors.grey[600], size: 22)
                      : null,
                  ),
                ),
              ),
            ),


                // 5. SEARCH BAR (Pinned at bottom)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12, // Always pinned to bottom
                  child: GestureDetector(
                    onTap: () => _openSearch(context),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: searchBg,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: searchIcon),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Search 'plumber'...",
                              style: TextStyle(
                                color: searchFg,
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            color: searchDivider,
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.mic_none_rounded, color: searchIcon),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLocationHeader(BuildContext context, WidgetRef ref, String address, Color textColor, {required String userName, bool isCompact = false}) {
     
     // Simplify address
     String shortAddress = "Location";
     final parts = address.split(',');
     if (parts.length >= 2) {
       shortAddress = "${parts[0]}, ${parts[1]}"; // e.g., "12th Main, Indiranagar"
     } else {
       shortAddress = address;
     }

     return GestureDetector(
       onTap: () => _openAddressPicker(context, ref),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         mainAxisSize: MainAxisSize.min,
         children: [
           Row(
             crossAxisAlignment: CrossAxisAlignment.center, // Align center
             children: [
               Text(
                 "HOME · $userName",
                 style: AppTextStyles.label.copyWith(
                   color: textColor, 
                   fontWeight: FontWeight.w800,
                   fontSize: isCompact ? 16 : 14, // Slightly larger
                   letterSpacing: 0.5,
                 ),
                 overflow: TextOverflow.ellipsis,
               ),
               Icon(Icons.arrow_drop_down, color: textColor, size: 20),
             ],
           ),
           if (!isCompact)
            Text(
              shortAddress, // Just address, cleaner
              style: AppTextStyles.headerLocation.copyWith(
                color: textColor.withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
           if (isCompact)
             Text(
               shortAddress,
               style: TextStyle(color: textColor.withValues(alpha: 0.8), fontSize: 11),
               maxLines: 1, overflow: TextOverflow.ellipsis,
             )
         ],
       ),
     );
  }

  Future<void> _openAddressPicker(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ManageAddressesScreen(),
      ),
    );

    final profile = ref.read(profileControllerProvider).value;
    final List<SavedAddress> addresses =
        profile?.addresses ?? const <SavedAddress>[];
    if (addresses.isEmpty) {
      return;
    }

    final defaultAddress = addresses.firstWhere(
      (SavedAddress a) => a.isDefault,
      orElse: () => addresses.first,
    );

    final parts = <String>[
      if (defaultAddress.line1.isNotEmpty) defaultAddress.line1,
      if (defaultAddress.line2?.isNotEmpty == true) defaultAddress.line2!,
      if (defaultAddress.city.isNotEmpty) defaultAddress.city,
      if (defaultAddress.state.isNotEmpty) defaultAddress.state,
      if (defaultAddress.postalCode.isNotEmpty) defaultAddress.postalCode,
    ].where((part) => part.trim().isNotEmpty).toList();

    final formatted = defaultAddress.formattedAddress ?? parts.join(', ');
    if (formatted.isNotEmpty) {
      ref.read(currentAddressProvider.notifier).state = formatted;
    }
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SearchScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

// --- SNOWFALL PAINTER ---
class SnowfallWidget extends StatefulWidget {
  const SnowfallWidget({super.key});

  @override
  State<SnowfallWidget> createState() => _SnowfallWidgetState();
}

class _SnowfallWidgetState extends State<SnowfallWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_SnowFlake> _flakes = [];
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..repeat();
    
    // Generate flakes
    for (int i = 0; i < 50; i++) {
      _flakes.add(_generateFlake());
    }
  }

  _SnowFlake _generateFlake() {
    return _SnowFlake(
      x: _rnd.nextDouble(),
      y: _rnd.nextDouble(),
      size: _rnd.nextDouble() * 3 + 1,
      speed: _rnd.nextDouble() * 0.005 + 0.002,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Update positions
        for (var flake in _flakes) {
          flake.y += flake.speed;
          if (flake.y > 1.0) {
            flake.y = -0.1;
            flake.x = _rnd.nextDouble();
          }
        }
        return CustomPaint(
          painter: _SnowPainter(_flakes),
          size: Size.infinite,
        );
      },
    );
  }
}

class _SnowFlake {
  double x;
  double y; // 0.0 to 1.0
  double size;
  double speed;

  _SnowFlake({required this.x, required this.y, required this.size, required this.speed});
}

class _SnowPainter extends CustomPainter {
  final List<_SnowFlake> flakes;

  _SnowPainter(this.flakes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.4);
    for (var flake in flakes) {
      canvas.drawCircle(
        Offset(flake.x * size.width, flake.y * size.height),
        flake.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
