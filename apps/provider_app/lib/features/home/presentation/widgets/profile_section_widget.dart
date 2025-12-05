import 'package:flutter/material.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Profile section widget for the provider dashboard
class ProfileSectionWidget extends StatelessWidget {
  final ProviderProfile profile;
  final VoidCallback? onEditProfile;
  final VoidCallback? onChangePhoto;
  final VoidCallback? onViewProfile;

  const ProfileSectionWidget({
    super.key,
    required this.profile,
    this.onEditProfile,
    this.onChangePhoto,
    this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: DesignTokens.shadowSm.last.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onViewProfile,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                DesignTokens.primary.withValues(alpha: 0.05),
                DesignTokens.primary.withValues(alpha: 0.1),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        color: DesignTokens.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Your Profile',
                        style: DesignTokens.headlineSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: DesignTokens.textHigh,
                        ),
                      ),
                    ],
                  ),
                  if (onEditProfile != null)
                    IconButton(
                      onPressed: onEditProfile,
                      icon: Icon(
                        Icons.edit,
                        color: DesignTokens.primary,
                        size: 20,
                      ),
                      tooltip: 'Edit Profile',
                    ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Profile content
              Row(
                children: [
                  // Profile photo
                  GestureDetector(
                    onTap: onChangePhoto,
                    child: Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: DesignTokens.primary.withValues(alpha: 0.3),
                              width: 2,
                            ),
                            boxShadow: DesignTokens.shadowSm,
                          ),
                          child: CircleAvatar(
                            radius: 38,
                            backgroundColor: DesignTokens.surfaceMuted,
                            backgroundImage: profile.profileImageUrl != null
                                ? NetworkImage(profile.profileImageUrl!)
                                : null,
                            child: profile.profileImageUrl == null
                                ? Icon(
                                    Icons.person,
                                    size: 40,
                                    color: DesignTokens.textMedium,
                                  )
                                : null,
                          ),
                        ),
                        if (onChangePhoto != null)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: DesignTokens.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Profile details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: DesignTokens.headlineSmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: DesignTokens.textHigh,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.phone,
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.textMedium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Rating row
                        Row(
                          children: [
                              Icon(
                                Icons.star,
                                size: 16,
                                color: DesignTokens.warning,
                              ),
                            const SizedBox(width: 4),
                            Text(
                              profile.rating.toStringAsFixed(1),
                              style: DesignTokens.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: DesignTokens.textMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${profile.totalJobs} jobs)',
                              style: DesignTokens.bodySmall.copyWith(
                                color: DesignTokens.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Quick stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DesignTokens.surface.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: DesignTokens.borderSubtle,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            label: 'Jobs Completed',
                            value: profile.totalJobs.toString(),
                            icon: Icons.check_circle,
                            color: Colors.green,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[300],
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            label: 'Rating',
                            value: profile.rating.toStringAsFixed(1),
                            icon: Icons.star,
                            color: DesignTokens.warning,
                          ),
                        ),
                      ],
                    ),
                    
                    if (profile.services.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      
                      // Services section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Services Offered',
                            style: DesignTokens.labelMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: DesignTokens.textMedium,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Services tags
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: profile.services
                                .take(3) // Show only first 3 services
                                .map((service) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: DesignTokens.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: DesignTokens.primary.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        service,
                                        style: DesignTokens.labelSmall.copyWith(
                                          color: DesignTokens.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          
                          if (profile.services.length > 3)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '+${profile.services.length - 3} more',
                                style: DesignTokens.labelSmall.copyWith(
                                  color: DesignTokens.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              if (onViewProfile != null) ...[
                const SizedBox(height: 16),
                
                // View full profile button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onViewProfile,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: DesignTokens.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Full Profile',
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: DesignTokens.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: color.withValues(alpha: 0.8),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: color.withValues(alpha: 0.9),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: DesignTokens.labelSmall.copyWith(
            color: DesignTokens.textMedium,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Compact version for smaller spaces
class CompactProfileSection extends StatelessWidget {
  final ProviderProfile profile;
  final VoidCallback? onTap;

  const CompactProfileSection({
    super.key,
    required this.profile,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Profile photo
              CircleAvatar(
                radius: 24,
                backgroundColor: DesignTokens.surfaceMuted,
                backgroundImage: profile.profileImageUrl != null
                    ? NetworkImage(profile.profileImageUrl!)
                    : null,
                child: profile.profileImageUrl == null
                    ? Icon(
                        Icons.person,
                        size: 24,
                        color: DesignTokens.textMedium,
                      )
                    : null,
              ),
              
              const SizedBox(width: 12),
              
              // Profile info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: DesignTokens.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: DesignTokens.textHigh,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 14,
                          color: DesignTokens.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          profile.rating.toStringAsFixed(1),
                          style: DesignTokens.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                            color: DesignTokens.textMedium,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '• ${profile.totalJobs} jobs',
                          style: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              Icon(
                Icons.arrow_forward_ios,
                color: DesignTokens.textMedium,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
