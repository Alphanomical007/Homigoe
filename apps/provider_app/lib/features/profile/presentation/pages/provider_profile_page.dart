
import 'package:universal_io/io.dart';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/theme/design_tokens.dart';

import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';

import '../../data/services/provider_profile_service.dart';
import '../../domain/models/provider_portfolio_item.dart';
import '../../domain/models/provider_profile.dart';
import '../../domain/models/provider_service_offering.dart';
import '../widgets/provider_profile_edit_sheet.dart';
import '../widgets/provider_service_offering_sheet.dart';
import '../../../location/presentation/pages/add_edit_address_screen.dart';
import '../widgets/status_slide_button.dart';

/// Enhanced provider profile page with trust signals
class ProviderProfilePage extends StatefulWidget {
  const ProviderProfilePage({
    super.key,
    required this.profile,
    required this.service,
    this.isOwnProfile = false,
  });

  final ProviderProfile profile;
  final ProviderProfileService service;
  final bool isOwnProfile;

  @override
  State<ProviderProfilePage> createState() => _ProviderProfilePageState();
}

class _ProviderProfilePageState extends State<ProviderProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ProviderProfile _profile;
  final Map<String, String> _resolvedPortfolioUrls = <String, String>{};
  final Set<String> _pendingPortfolioKeys = <String>{};
  final Set<String> _failedPortfolioKeys = <String>{};



  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _tabController = TabController(length: 4, vsync: this);
    _primePortfolioResolution();
  }

  @override
  void didUpdateWidget(covariant ProviderProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile != widget.profile) {
      _profile = widget.profile;
      _primePortfolioResolution();
    }
  }

  /// Calculate profile completion percentage
  double _calculateCompletion() {
    int completed = 0;
    int total = 20;

    if (_profile.name.isNotEmpty) completed++;
    if (_profile.email.isNotEmpty) completed++;
    if (_profile.phone.isNotEmpty) completed++;
    if (_profile.profileImageUrl?.isNotEmpty ?? false) completed++;
    if (_profile.bio?.isNotEmpty ?? false) completed++;
    if (_profile.dateOfBirth != null) completed++;
    if (_profile.gender?.isNotEmpty ?? false) completed++;
    if (_profile.alternatePhone?.isNotEmpty ?? false) completed++;
    if (_profile.address?.isNotEmpty ?? false) completed++;
    if (_profile.businessName?.isNotEmpty ?? false) completed++;
    if (_profile.gstNumber?.isNotEmpty ?? false) completed++;
    if (_profile.panNumber?.isNotEmpty ?? false) completed++;
    if (_profile.bankAccountNumber?.isNotEmpty ?? false) completed++;
    if (_profile.language?.isNotEmpty ?? false) completed++;
    if (_profile.workingRadius?.isNotEmpty ?? false) completed++;
    if (_profile.certifications.isNotEmpty) completed++;
    if (_profile.specializations.isNotEmpty) completed++;
    completed++; // notificationsEnabled
    completed++; // isVerified
    completed++; // isActive

    return (completed / total) * 100;
  }

  /// Handle photo selection from gallery or camera
  Future<void> _handlePhotoUpdate() async {
    final ImagePicker picker = ImagePicker();
    
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Uploading photo...'),
            duration: Duration(seconds: 10), // Long duration while uploading
          ),
        );

        final String? downloadUrl = await _uploadToFirebaseStorage(image.path);

        if (downloadUrl != null && mounted) {
          final bool success = await widget.service.updateProfileImage(
            downloadUrl,
            providerId: _profile.id,
          );

          if (success && mounted) {
            setState(() {
              _profile = _profile.copyWith(profileImageUrl: downloadUrl);
            });
            
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile photo updated successfully!'),
                backgroundColor: DesignTokens.success,
              ),
            );
          } else {
             throw 'Failed to update profile';
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating photo: $e'),
            backgroundColor: DesignTokens.error,
          ),
        );
      }
    }
  }

  Future<String?> _uploadToFirebaseStorage(String filePath) async {
    try {
      final File file = File(filePath);
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String storagePath = 'provider_profiles/${_profile.id}/profile_image_$timestamp.jpg';
      
      final Reference ref = FirebaseStorage.instance.ref().child(storagePath);
      final UploadTask uploadTask = ref.putFile(file);
      
      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading to Firebase Storage: $e');
      return null;
    }
  }

  void _primePortfolioResolution() {
    final List<ProviderPortfolioItem> items = _profile.portfolio;
    bool needsRebuild = false;

    if (items.isEmpty) {
      if (_resolvedPortfolioUrls.isNotEmpty ||
          _pendingPortfolioKeys.isNotEmpty ||
          _failedPortfolioKeys.isNotEmpty) {
        _resolvedPortfolioUrls.clear();
        _pendingPortfolioKeys.clear();
        _failedPortfolioKeys.clear();
        needsRebuild = true;
      }
      if (needsRebuild && mounted) {
        setState(() {});
      }
      return;
    }

    final Set<String> activeKeys = <String>{};
    for (int index = 0; index < items.length; index++) {
      activeKeys.add(_portfolioKeyForItem(items[index], index));
    }

    final List<String> resolvedKeys = List<String>.from(_resolvedPortfolioUrls.keys);
    for (final String key in resolvedKeys) {
      if (!activeKeys.contains(key)) {
        _resolvedPortfolioUrls.remove(key);
        needsRebuild = true;
      }
    }

    final List<String> pendingKeys = List<String>.from(_pendingPortfolioKeys);
    for (final String key in pendingKeys) {
      if (!activeKeys.contains(key)) {
        _pendingPortfolioKeys.remove(key);
        needsRebuild = true;
      }
    }

    final List<String> failedKeys = List<String>.from(_failedPortfolioKeys);
    for (final String key in failedKeys) {
      if (!activeKeys.contains(key)) {
        _failedPortfolioKeys.remove(key);
        needsRebuild = true;
      }
    }

    for (int index = 0; index < items.length; index++) {
      final ProviderPortfolioItem item = items[index];
      if (!item.requiresStorageResolution) {
        continue;
      }

      final String key = _portfolioKeyForItem(item, index);
      if (_resolvedPortfolioUrls.containsKey(key) || _pendingPortfolioKeys.contains(key)) {
        continue;
      }

      _failedPortfolioKeys.remove(key);
      _queuePortfolioResolution(item, key);
    }

    if (needsRebuild && mounted) {
      setState(() {});
    }
  }

  String _portfolioKeyForItem(ProviderPortfolioItem item, int index) {
    final String? storagePath = item.storagePath;
    if (storagePath != null && storagePath.isNotEmpty) {
      return storagePath;
    }

    final String? url = item.url;
    if (url != null && url.isNotEmpty) {
      return url;
    }

    final String description = item.description ?? 'portfolio';
    return 'portfolio_${index}_$description';
  }

  Future<String?> _resolveStorageDownloadUrl(ProviderPortfolioItem item) async {
    final String? path = item.storagePath;
    if (path == null || path.isEmpty) {
      return null;
    }

    try {
      final Reference ref = FirebaseStorage.instance.ref(path);
      return await ref.getDownloadURL();
    } on FirebaseException catch (_) {
      if (kDebugMode) {
        // debugPrint('Failed to fetch download URL for $path: ${error.code}');
      }
      return null;
    } catch (_) {
      if (kDebugMode) {
        // debugPrint('Failed to fetch download URL for $path: $error');
      }
      return null;
    }
  }

  void _queuePortfolioResolution(ProviderPortfolioItem item, String key) {
    if (!mounted) {
      return;
    }

    _pendingPortfolioKeys.add(key);
    setState(() {});

    _resolveStorageDownloadUrl(item).then((String? url) {
      if (!mounted) {
        return;
      }

      if (url == null || url.isEmpty) {
        setState(() {
          _pendingPortfolioKeys.remove(key);
          _failedPortfolioKeys.add(key);
        });
        return;
      }

      setState(() {
        _pendingPortfolioKeys.remove(key);
        _failedPortfolioKeys.remove(key);
        _resolvedPortfolioUrls[key] = url;
      });
    });
  }

  void _retryPortfolioImage(ProviderPortfolioItem item, int index) {
    if (!item.requiresStorageResolution) {
      return;
    }

    final String key = _portfolioKeyForItem(item, index);
    if (_pendingPortfolioKeys.contains(key)) {
      return;
    }

    _failedPortfolioKeys.remove(key);
    _queuePortfolioResolution(item, key);
  }

  int get _experienceYears {
    final DateTime now = DateTime.now();
    final int years = now.year - _profile.createdAt.year;
    return years < 0 ? 0 : years;
  }

  int get _reviewCount => _profile.totalJobs;

  String get _hourlyRateText {
    if (_profile.hourlyRate == null) {
      return widget.isOwnProfile ? 'Set your rate' : 'Contact for pricing';
    }
    return '₹${_profile.hourlyRate!.toStringAsFixed(0)}/hour starting rate';
  }

  String get _servicesHeadline {
    if (_profile.services.isEmpty) {
      return widget.isOwnProfile ? 'Add your first service' : 'No services listed yet';
    }
    final Iterable<String> shown = _profile.services.take(2);
    final int hidden = _profile.services.length - shown.length;
    if (hidden <= 0) {
      return shown.join(' • ');
    }
    return '${shown.join(' • ')} • +$hidden more';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshProfile() async {
    try {
      final ProviderProfile? refreshed = await widget.service.getCurrentProfile(
        providerId: _profile.id,
      );
      if (refreshed != null && mounted) {
        setState(() {
          _profile = refreshed;
        });
      }
    } catch (_) {
      // debugPrint('Error refreshing profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: RefreshIndicator(
        onRefresh: _refreshProfile,
        child: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    if (widget.isOwnProfile) _buildProfileCompletionCard(),
                    _buildProfileHeader(),
                    _buildTrustSignals(),
                    _buildTabBar(),
                  ],
                ),
              ),
              
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAboutTab(),
                    _buildServicesTab(),
                    _buildReviewsTab(),
                    _buildGalleryTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: widget.isOwnProfile 
        ? Padding(
            padding: const EdgeInsets.only(bottom: 80.0),
            child: _buildEditFAB(),
          )
        : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  SliverAppBar _buildSliverAppBar() {
    final String? imageUrl = _profile.profileImageUrl;

    return SliverAppBar(
      expandedHeight: 280,
      floating: false,
      pinned: true,
      backgroundColor: Theme.of(context).colorScheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Rich gradient background
            Container(
              color: Colors.white,
            ),
            // Pattern overlay (optional, keeping it simple for now)
            
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(height: 60),
                  Stack(
                    children: <Widget>[
                      GestureDetector(
                        onTap: widget.isOwnProfile ? _handlePhotoUpdate : null,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade200, width: 4),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(55),
                            child: imageUrl != null && imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                                      return _buildFallbackAvatar();
                                    },
                                  )
                                : _buildFallbackAvatar(),
                          ),
                        ),
                      ),
                      if (widget.isOwnProfile)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _handlePhotoUpdate,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      if (_profile.totalJobs > 25)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: DesignTokens.success,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.verified,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _profile.name,
                    style: DesignTokens.headlineLarge.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _servicesHeadline,
                      style: DesignTokens.bodyMedium.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        if (widget.isOwnProfile)
          const SizedBox.shrink(),
        if (!widget.isOwnProfile)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'report',
                child: Text('Report Provider'),
              ),
              PopupMenuItem<String>(
                value: 'block',
                child: Text('Block Provider'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildFallbackAvatar() {
    return Container(
      color: Colors.grey[300],
      child: const Icon(
        Icons.person,
        size: 50,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          // Stats Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _buildStatItem(
                    Icons.star_rounded,
                    _profile.rating.toStringAsFixed(1),
                    '$_reviewCount reviews',
                    Colors.amber,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.grey.shade200),
                Expanded(
                  child: _buildStatItem(
                    Icons.work_rounded,
                    _profile.totalJobs.toString(),
                    'Jobs Done',
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.grey.shade200),
                Expanded(
                  child: _buildStatItem(
                    Icons.verified_rounded,
                    '$_experienceYears',
                    'Years Exp.',
                    Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Status Slider (Only for Owner)
          if (widget.isOwnProfile) ...[
            StatusSlideButton(
              isOnline: _profile.isOnline,
              onStatusChanged: _handleStatusChange,
              isLoading: false, // Could bind to a loading state if needed
            ),
            const SizedBox(height: 24),
          ],
          
          // Action Grid (Only for Owner)
          if (widget.isOwnProfile) 
            _buildActionGrid()
          else
            _buildVisitorActions(),

        ],
      ),
    );
  }

  Widget _buildVisitorActions() {
    return Column(
      children: [
        // Rate display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.currency_rupee_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _hourlyRateText,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Booking Buttons
        Row(
          children: <Widget>[
            Expanded(
              child: PrimaryButton(
                label: 'Book Now',
                onPressed: _showBookingDialog,
                icon: Icons.calendar_today_rounded,
              ),
            ),
            const SizedBox(width: 12),
            SecondaryButton(
              label: 'Message',
              onPressed: _showMessageDialog,
              icon: Icons.chat_bubble_outline_rounded,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildActionCard(
          title: 'My Services',
          icon: Icons.category_rounded,
          color: Colors.blue,
          onTap: () => _tabController.animateTo(1), // Switch to Services tab
        ),
        _buildActionCard(
          title: 'Calendar',
          icon: Icons.calendar_month_rounded,
          color: Colors.purple,
          onTap: () {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Calendar management coming soon!')),
            );
          },
        ),
        _buildActionCard(
          title: 'Earnings',
          icon: Icons.account_balance_wallet_rounded,
          color: Colors.green,
          onTap: () {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Earnings dashboard coming soon!')),
            );
          },
        ),
        _buildActionCard(
          title: 'Settings',
          icon: Icons.settings_rounded,
          color: Colors.grey,
          onTap: () {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Settings coming soon!')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
             BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleStatusChange(bool isOnline) async {
     setState(() {
      // Optimistic update
      _profile = _profile.copyWith(isOnline: isOnline);
    });

    try {
      final updated = await widget.service.updateProfile(
        providerId: _profile.id,
        isOnline: isOnline,
      );
      
      if (updated != null && mounted) {
        setState(() {
          _profile = updated;
        });
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            content: Text(isOnline ? 'You are now Online!' : 'You are now Offline'),
            backgroundColor: isOnline ? DesignTokens.success : Colors.grey[800],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        // Revert on failure
        setState(() {
          _profile = _profile.copyWith(isOnline: !isOnline);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update status. Please try again.')),
        );
      }
    }
  }

  // Legacy method placeholder to avoid errors if referenced elsewhere
  Widget _buildProfileHeader_Legacy() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          // Stats Card with Glassmorphism
          Container(
             padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Theme.of(context).shadowColor.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _buildStatItem(
                    Icons.star_rounded,
                    _profile.rating.toStringAsFixed(1),
                    '$_reviewCount reviews',
                    Colors.amber,
                  ),
                ),
                Container(width: 1, height: 40, color: Theme.of(context).colorScheme.outlineVariant),
                Expanded(
                  child: _buildStatItem(
                    Icons.work_rounded,
                    _profile.totalJobs.toString(),
                    'Jobs Done',
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
                Container(width: 1, height: 40, color: Theme.of(context).colorScheme.outlineVariant),
                Expanded(
                  child: _buildStatItem(
                    Icons.verified_rounded,
                    '$_experienceYears',
                    'Years Exp.',
                    Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Action Buttons / Rate Card
          GestureDetector(
            onTap: widget.isOwnProfile ? _showHourlyRateEditDialog : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.02),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.currency_rupee_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _hourlyRateText,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (widget.isOwnProfile) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          if (!widget.isOwnProfile) ...<Widget>[
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: PrimaryButton(
                    label: 'Book Now',
                    onPressed: _showBookingDialog,
                    icon: Icons.calendar_today_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                SecondaryButton(
                  label: 'Message',
                  onPressed: _showMessageDialog,
                  icon: Icons.chat_bubble_outline_rounded,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return InkWell(
      onTap: () {
        // Show a brief tooltip or animation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label: $value'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'stat_$label',
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustSignals() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trust & Safety',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              if (_profile.totalJobs > 25)
                _buildTrustBadge(
                  Icons.verified_user,
                  'Identity Verified',
                  Theme.of(context).colorScheme.primary,
                ),
              _buildTrustBadge(
                Icons.security,
                'Background Checked',
                Theme.of(context).colorScheme.secondary,
              ),
              _buildTrustBadge(
                Icons.shield,
                'Insured & Bonded',
                Theme.of(context).colorScheme.tertiary,
              ),
              if (_profile.createdAt.isBefore(
                DateTime.now().subtract(const Duration(days: 365)),
              ))
                _buildTrustBadge(
                  Icons.star,
                  'Established Provider',
                  Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLocation() async {
    final ProviderAddressData? result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditAddressScreen(
          initialAddress: _profile.address,
          initialLatitude: _profile.latitude,
          initialLongitude: _profile.longitude,
        ),
      ),
    );

    if (result != null) {
      final updated = await widget.service.updateProfile(
        providerId: _profile.id,
        address: result.displayAddress,
        latitude: result.latitude,
        longitude: result.longitude,
        geohash: result.geohash,
      );
      
      if (updated != null && mounted) {
        setState(() {
          _profile = updated;
        });
      }
    }
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(text: 'About'),
          Tab(text: 'Services'),
          Tab(text: 'Reviews'),
          Tab(text: 'Gallery'),
        ],
      ),
    );
  }

  Widget _buildAboutTab() {
    final String bioText = _profile.bio?.trim() ?? '';
    final bool hasBio = bioText.isNotEmpty;
    final String? address = _profile.address?.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle('About Me', onEdit: widget.isOwnProfile ? _openEditProfileSheet : null),
          const SizedBox(height: 12),
          Text(
            hasBio
                ? bioText
                : widget.isOwnProfile
                    ? 'Share your experience, specialties, and what makes your services unique.'
                    : 'This provider has not added a bio yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionTitle('Experience & Focus Areas'),
          const SizedBox(height: 12),
          if (_profile.services.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _profile.services
                  .map(
                    (String service) => Chip(
                      label: Text(service),
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                      labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  .toList(),
            )
          else
            Text(
              widget.isOwnProfile
                  ? 'Add the services you offer to help customers find the right fit.'
                  : 'No focus areas listed yet.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          const SizedBox(height: 32),
          _buildSectionTitle('Professional Details', onEdit: widget.isOwnProfile ? _openEditProfileSheet : null),
          const SizedBox(height: 12),
          _buildInfoItem(
            Icons.calendar_today,
            'Member since ${_formatDate(_profile.createdAt)}',
          ),
          _buildInfoItem(
            Icons.location_on,
            address?.isNotEmpty == true
                ? address!
                : widget.isOwnProfile
                    ? 'Add your service area to let customers know where you work.'
                    : 'Service area not specified',
            onTap: widget.isOwnProfile ? _pickLocation : null,
            isMissing: widget.isOwnProfile && (address?.isEmpty ?? true),
          ),
          _buildInfoItem(
            Icons.phone,
            _profile.phone,
          ),
          _buildInfoItem(
            Icons.email,
            _profile.email,
          ),
          const SizedBox(height: 32),
              _buildSectionTitle('Business Information', onEdit: widget.isOwnProfile ? _showBusinessEditDialog : null),
          const SizedBox(height: 12),
          if (_profile.businessName?.isNotEmpty ?? false)
            _buildInfoItem(Icons.business, _profile.businessName!, onTap: widget.isOwnProfile ? _showBusinessEditDialog : null)
          else if (widget.isOwnProfile)
            _buildInfoItem(Icons.business, 'Add your business name', isMissing: true, onTap: _showBusinessEditDialog)
          else
            _buildInfoItem(Icons.business, 'Business name not provided'),

          if (_profile.gstNumber?.isNotEmpty ?? false)
            _buildInfoItem(Icons.receipt_long, 'GST: ${_profile.gstNumber}', onTap: widget.isOwnProfile ? _showBusinessEditDialog : null)
          else if (widget.isOwnProfile && (_profile.gstNumber?.isEmpty ?? true))
             _buildInfoItem(Icons.receipt_long, 'Add GST Number', isMissing: true, onTap: _showBusinessEditDialog),

          if (_profile.panNumber?.isNotEmpty ?? false)
            _buildInfoItem(Icons.credit_card, 'PAN: ${_profile.panNumber}', onTap: widget.isOwnProfile ? _showBusinessEditDialog : null)
          else if (widget.isOwnProfile && (_profile.panNumber?.isEmpty ?? true))
             _buildInfoItem(Icons.credit_card, 'Add PAN Number', isMissing: true, onTap: _showBusinessEditDialog),
          if (_profile.experienceYears > 0)
            _buildInfoItem(
              Icons.work_history,
              '${_profile.experienceYears} years of experience',
            ),
          if (_profile.certifications.isNotEmpty)
            _buildInfoItem(
              Icons.verified_user,
              'Certified: ${_profile.certifications.join(", ")}',
            ),
          const SizedBox(height: 32),
          _buildSectionTitle('Availability Snapshot'),
          const SizedBox(height: 12),
          _buildAvailabilityGrid(),
        ],
      ),
    );
  }

  Widget _buildServicesTab() {
    final List<ProviderServiceOffering> offerings = _profile.serviceCatalog;
    final List<String> simpleServices = _profile.services;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle('Services Offered'),
          const SizedBox(height: 16),
          if (offerings.isEmpty && simpleServices.isEmpty)
            _buildEmptyServicesState()
          else ...<Widget>[
            if (offerings.isNotEmpty)
              ...offerings.map(_buildServiceCard),
            if (offerings.isNotEmpty && simpleServices.isNotEmpty)
              const SizedBox(height: 12),
            if (simpleServices.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: simpleServices
                    .map(
                      (String service) => Chip(
                        label: Text(service),
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
          if (widget.isOwnProfile) ...<Widget>[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _openAddServiceSheet,
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Add another service'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    final bool hasReviews = _reviewCount > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Customer Reviews ($_reviewCount)'),
          const SizedBox(height: 16),
          if (!hasReviews)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.isOwnProfile
                        ? 'Collect your first review'
                        : 'No reviews yet',
                    style: DesignTokens.titleLarge.copyWith(color: DesignTokens.textHigh),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isOwnProfile
                        ? 'Finish jobs through Homigoe to collect verified customer reviews.'
                        : 'Customers have not left any reviews for this provider yet.',
                    style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DesignTokens.borderSubtle),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(
                        _profile.rating.toStringAsFixed(1),
                        style: DesignTokens.headlineLarge.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: List.generate(5, (int index) {
                          return Icon(
                            index < _profile.rating.round()
                                ? Icons.star
                                : Icons.star_border,
                            color: Theme.of(context).colorScheme.tertiary,
                            size: 20,
                          );
                        }),
                      ),
                      Text(
                        '$_reviewCount reviews',
                        style: DesignTokens.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: Column(
                      children: const <Widget>[
                        // Placeholder distribution until real analytics available.
                        SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ...List.generate(3, (int index) => _buildReviewItem(index)),
          ],
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildRatingBar(String label, double percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              label,
              style: DesignTokens.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.tertiary),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(percentage * 100).toInt()}%',
            style: DesignTokens.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(int index) {
    final reviews = [
      {
        'name': 'Sarah Johnson',
        'rating': 5,
        'date': '2 weeks ago',
        'comment': 'Excellent work! Very professional and completed the job on time. Highly recommend!',
        'service': 'House Cleaning',
      },
      {
        'name': 'Mike Chen',
        'rating': 4,
        'date': '1 month ago',
        'comment': 'Good quality work. Arrived on time and was very courteous. Will hire again.',
        'service': 'Plumbing',
      },
      {
        'name': 'Emma Davis',
        'rating': 5,
        'date': '2 months ago',
        'comment': 'Outstanding service! Fixed all our electrical issues quickly and efficiently.',
        'service': 'Electrical Work',
      },
    ];

    final review = reviews[index];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                child: Text(
                  review['name'].toString().substring(0, 1),
                  style: DesignTokens.bodyMedium.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review['name'].toString(),
                      style: DesignTokens.bodyMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        ...List.generate(5, (starIndex) {
                          return Icon(
                            starIndex < (review['rating'] as int)
                                ? Icons.star
                                : Icons.star_border,
                            color: Theme.of(context).colorScheme.tertiary,
                            size: 14,
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          review['date'].toString(),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            review['comment'].toString(),
            style: DesignTokens.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              review['service'].toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryTab() {
    final List<ProviderPortfolioItem> items = _profile.portfolio;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle('Work Gallery'),
          const SizedBox(height: 16),
          if (items.isEmpty)
            _buildEmptyPortfolioState()
          else
            _buildPortfolioGrid(items),
          if (widget.isOwnProfile)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _buildPortfolioManageHint(),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyPortfolioState() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.photo_library_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              widget.isOwnProfile
                  ? 'Showcase your recent projects'
                  : 'No work samples shared yet',
              style: DesignTokens.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.isOwnProfile) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Add photos from completed jobs using the provider dashboard to build trust.',
                style: DesignTokens.labelSmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioGrid(List<ProviderPortfolioItem> items) {
    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemBuilder: (BuildContext context, int index) {
        return _buildPortfolioTile(items[index], index);
      },
    );
  }

  Widget _buildPortfolioTile(ProviderPortfolioItem item, int index) {
    final String key = _portfolioKeyForItem(item, index);
    final String? resolvedUrl = item.hasDirectUrl ? item.url : _resolvedPortfolioUrls[key];
    final bool fetchFailed = _failedPortfolioKeys.contains(key);
    final bool isWaitingForStorageUrl =
        item.requiresStorageResolution && resolvedUrl == null && !fetchFailed;
    final bool canRetry = fetchFailed && item.requiresStorageResolution;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (resolvedUrl != null)
              Positioned.fill(
                child: Image.network(
                  resolvedUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                    return _buildPortfolioPlaceholder();
                  },
                  loadingBuilder:
                      (BuildContext _, Widget child, ImageChunkEvent? progress) {
                    if (progress == null) {
                      return child;
                    }
                    final int loaded = progress.cumulativeBytesLoaded;
                    final int? total = progress.expectedTotalBytes;
                    final double? value =
                        total != null && total > 0 ? loaded / total : null;
                    return _buildPortfolioLoadingPlaceholder(progressValue: value);
                  },
                ),
              )
            else
              Positioned.fill(
                child: _buildPortfolioPlaceholder(
                  isLoading: isWaitingForStorageUrl,
                  isError: fetchFailed,
                  onRetry: canRetry ? () => _retryPortfolioImage(item, index) : null,
                ),
              ),
            if (isWaitingForStorageUrl)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.2),
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
              ),
            if ((item.description?.isNotEmpty ?? false))
              _buildPortfolioCaption(item.description!),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioPlaceholder({
    bool isLoading = false,
    bool isError = false,
    VoidCallback? onRetry,
  }) {
    final IconData icon = isError ? Icons.refresh : Icons.photo_camera_back_outlined;
    final List<Widget> columnChildren = <Widget>[
      Icon(
        icon,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        size: 36,
      ),
    ];

    if (!isLoading) {
      columnChildren.add(const SizedBox(height: 8));
      columnChildren.add(
        Text(
          isError ? 'Tap to retry' : 'Awaiting image',
          style: DesignTokens.labelSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final Widget placeholder = Container(
      color: DesignTokens.surfaceMuted,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: columnChildren,
        ),
      ),
    );

    if (onRetry != null) {
      return GestureDetector(
        onTap: onRetry,
        behavior: HitTestBehavior.opaque,
        child: placeholder,
      );
    }

    return placeholder;
  }

  Widget _buildPortfolioLoadingPlaceholder({double? progressValue}) {
    return Container(
      color: DesignTokens.surfaceMuted,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          value: progressValue,
        ),
      ),
    );
  }

  Widget _buildPortfolioCaption(String description) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Colors.black.withValues(alpha: 0.0),
              Colors.black.withValues(alpha: 0.65),
            ],
          ),
        ),
        child: Text(
          description,
          style: DesignTokens.bodySmall.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildPortfolioManageHint() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Upload or remove work samples from the provider dashboard. Images stored in Firebase Storage will resolve automatically here.',
              style: DesignTokens.bodySmall.copyWith(
                color: DesignTokens.textMuted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onEdit}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: DesignTokens.headlineSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (onEdit != null)
           IconButton(
             icon: const Icon(Icons.edit_outlined, size: 20),
             color: Theme.of(context).colorScheme.primary,
             onPressed: onEdit,
             tooltip: 'Edit $title',
             padding: EdgeInsets.zero,
             constraints: const BoxConstraints(),
           ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String text, {VoidCallback? onTap, bool isMissing = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isMissing 
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.1)
                    : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon, 
                color: isMissing 
                    ? Theme.of(context).colorScheme.error 
                    : Theme.of(context).colorScheme.primary, 
                size: 18
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: isMissing 
                          ? Theme.of(context).colorScheme.error 
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: isMissing ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  if (onTap != null && !isMissing)
                    Text(
                      'Tap to edit',
                      style: DesignTokens.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 16, 
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityGrid() {
    final Map<String, bool> availability = _profile.availability;
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: days.map((day) {
        final bool isAvailable = availability[day] ?? false;
        return FilterChip(
          label: Text(day),
          selected: isAvailable,
          onSelected: widget.isOwnProfile
              ? (bool selected) async {
                  final Map<String, bool> newAvailability = Map.from(availability);
                  newAvailability[day] = selected;
                  await widget.service.updateProfile(
                    providerId: _profile.id,
                    availability: newAvailability,
                  );
                  _refreshProfile();
                }
              : null,
          selectedColor: Theme.of(context).colorScheme.primary,
          checkmarkColor: Theme.of(context).colorScheme.onPrimary,
          labelStyle: TextStyle(
            color: isAvailable
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal,
          ),
          backgroundColor: Theme.of(context).colorScheme.surface,
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isAvailable 
                  ? Colors.transparent 
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildServiceCard(ProviderServiceOffering offering) {
    final bool hasPrice = offering.basePrice != null;
    final bool hasDuration = offering.durationMinutes != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.design_services, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      offering.name,
                      style: DesignTokens.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (offering.category != null && offering.category!.isNotEmpty)
                      Text(
                        offering.category!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (!widget.isOwnProfile)
                OutlinedButton(
                  onPressed: () => _showBookingDialog(service: offering.name),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                    minimumSize: const Size(80, 36),
                  ),
                  child: const Text('Book'),
                ),
            ],
          ),
          if (offering.description != null && offering.description!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              offering.description!,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
                height: 1.4,
              ),
            ),
          ],
          if (hasPrice || hasDuration) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                if (hasPrice)
                  _buildServiceMetaChip(
                    icon: Icons.currency_rupee,
                    label: offering.basePrice!.toStringAsFixed(0),
                  ),
                if (hasPrice && hasDuration)
                  const SizedBox(width: 8),
                if (hasDuration)
                  _buildServiceMetaChip(
                    icon: Icons.timer,
                    label: '${offering.durationMinutes} min',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyServicesState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.handyman, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                    widget.isOwnProfile
                      ? 'Showcase what you offer'
                      : 'No services published yet',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.isOwnProfile
                ? 'Add your first service so customers know what you specialise in and how you price your work.'
                : 'This provider has not published their service catalog yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          if (widget.isOwnProfile) ...<Widget>[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _openAddServiceSheet,
              icon: const Icon(Icons.add),
              label: const Text('Add a service'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceMetaChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildEditFAB() {
    return FloatingActionButton(
      heroTag: 'profile-edit-fab',
      onPressed: _handleFabPressed,
      backgroundColor: Theme.of(context).colorScheme.primary,
      elevation: 4,
      shape: const CircleBorder(),
      child: Transform.translate(
        offset: const Offset(0, -2),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Future<void> _openEditProfileSheet() async {
    final ProviderProfile? updated = await showModalBottomSheet<ProviderProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return ProviderProfileEditSheet(
          profile: _profile,
          service: widget.service,
        );
      },
    );

    if (updated != null && mounted) {
      setState(() {
        _profile = updated;
      });
    }
  }

  Future<void> _openAddServiceSheet() async {
    final ProviderProfile? updated = await showModalBottomSheet<ProviderProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return ProviderServiceOfferingSheet(service: widget.service);
      },
    );

    if (updated != null && mounted) {
      setState(() {
        _profile = updated;
      });
      _tabController.animateTo(1);
    }
  }

  void _handleFabPressed() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit profile'),
                  subtitle: const Text('Update your information and bio'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _openEditProfileSheet();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_box_outlined),
                  title: const Text('Add new service'),
                  subtitle: const Text('Quickly showcase a new offering'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _openAddServiceSheet();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showHourlyRateEditDialog() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    double? newRate = _profile.hourlyRate;
    
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Hourly Rate'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: newRate?.toStringAsFixed(0),
            decoration: const InputDecoration(
              labelText: 'Hourly Rate',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
              helperText: 'Enter your starting price per hour',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a rate';
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              return null;
            },
            onSaved: (value) {
              if (value != null) {
                newRate = double.tryParse(value);
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                formKey.currentState?.save();
                await widget.service.updateProfile(
                  providerId: _profile.id,
                  hourlyRate: newRate,
                );
                if (context.mounted) {
                  Navigator.pop(context, true);
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hourly rate updated successfully'),
          backgroundColor: Colors.green, // Using standard color for now as DesignTokens might be risky
        ),
      );
      _refreshProfile();
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  void _showBookingDialog({String? service}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book ${_profile.name}'),
        content: Text('Would you like to book${service != null ? ' for $service' : ''}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to booking flow
            },
            child: const Text('Book Now'),
          ),
        ],
      ),
    );
  }

  void _showMessageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message ${_profile.name}'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Type your message...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Send message
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  /// Build profile completion card
  Widget _buildProfileCompletionCard() {
    final completion = _calculateCompletion();
    String message;
    Color progressColor;

    if (completion < 50) {
      message = 'Complete your profile to get more bookings!';
      progressColor = Theme.of(context).colorScheme.error;
    } else if (completion < 80) {
      message = 'Almost there! Add more details to stand out.';
      progressColor = Theme.of(context).colorScheme.tertiary; // Usually an accent/orange
    } else {
      message = 'Great profile! Keep it updated for best results.';
      progressColor = Theme.of(context).colorScheme.primary;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: progressColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assessment, color: progressColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Profile Completion',
                style: DesignTokens.headlineMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${completion.toInt()}%',
                style: DesignTokens.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: completion / 100,
              backgroundColor: progressColor.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          if (completion < 100) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!(_profile.profileImageUrl?.isNotEmpty ?? false))
                  _buildSuggestionChip('Add photo', Icons.photo_camera, onTap: _handlePhotoUpdate),
                if (!(_profile.bio?.isNotEmpty ?? false))
                  _buildSuggestionChip('Add bio', Icons.description, onTap: _openEditProfileSheet),
                if (!(_profile.businessName?.isNotEmpty ?? false))
                  _buildSuggestionChip('Business info', Icons.business, onTap: _showBusinessEditDialog),
                if (!(_profile.gstNumber?.isNotEmpty ?? false))
                  _buildSuggestionChip('Tax details', Icons.receipt, onTap: _showBusinessEditDialog),
                if (_profile.certifications.isEmpty)
                  _buildSuggestionChip('Certifications', Icons.verified_user, onTap: _openEditProfileSheet),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show business information edit dialog
  Future<void> _showBusinessEditDialog() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    String? businessName = _profile.businessName;
    String? gstNumber = _profile.gstNumber;
    String? panNumber = _profile.panNumber;
    String? businessReg = _profile.businessRegistrationNumber;
    String? bankAccount = _profile.bankAccountNumber;
    String? ifsc = _profile.ifscCode;
    String? accountHolder = _profile.bankAccountHolderName;

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Business Information'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: businessName,
                  decoration: const InputDecoration(
                    labelText: 'Business Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                  onChanged: (value) => businessName = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: gstNumber,
                  decoration: const InputDecoration(
                    labelText: 'GST Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.receipt_long),
                  ),
                  onChanged: (value) => gstNumber = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: businessReg,
                  decoration: const InputDecoration(
                    labelText: 'Business Registration Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  onChanged: (value) => businessReg = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: panNumber,
                  decoration: const InputDecoration(
                    labelText: 'PAN Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                  onChanged: (value) => panNumber = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: accountHolder,
                  decoration: const InputDecoration(
                    labelText: 'Account Holder Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  onChanged: (value) => accountHolder = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: bankAccount,
                  decoration: const InputDecoration(
                    labelText: 'Bank Account Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => bankAccount = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: ifsc,
                  decoration: const InputDecoration(
                    labelText: 'IFSC Code',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.qr_code),
                  ),
                  onChanged: (value) => ifsc = value,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                // Show saving indicator if needed, but for now just await
                await widget.service.updateProfile(
                  providerId: _profile.id,
                  businessName: businessName,
                  gstNumber: gstNumber,
                  businessRegistrationNumber: businessReg,
                  panNumber: panNumber,
                  bankAccountNumber: bankAccount,
                  ifscCode: ifsc,
                  bankAccountHolderName: accountHolder,
                );
                
                if (context.mounted) {
                  Navigator.pop(context, true);
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business information saved.'),
          backgroundColor: Colors.blue,
        ),
      );
      _refreshProfile();
    }
  }
}
