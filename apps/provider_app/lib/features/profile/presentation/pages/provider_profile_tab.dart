import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../data/services/provider_profile_service.dart';
import '../../domain/models/provider_profile.dart';
import 'provider_profile_page.dart';

/// Adapter tab that fetches the current provider profile and renders the rich profile page
class ProviderProfileTab extends StatefulWidget {
  const ProviderProfileTab({super.key});

  @override
  State<ProviderProfileTab> createState() => _ProviderProfileTabState();
}

class _ProviderProfileTabState extends State<ProviderProfileTab> {
  final _service = ProviderProfileService();
  Future<ProviderProfile?>? _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getCurrentProfile();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProviderProfile?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text('No profile found', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          );
        }

        final p = snapshot.data!;
        final data = ProviderProfileData(
          id: p.id,
          name: p.name,
          email: p.email,
          phone: p.phone,
          bio: 'Experienced professional ready to serve. Passionate about quality and customer satisfaction.',
          profileImageUrl: p.profileImageUrl ?? '',
          services: p.services,
          hourlyRate: 499, // demo rate
          experienceYears: DateTime.now().year - p.createdAt.year,
          jobsCompleted: p.totalJobs,
          rating: p.rating,
          reviewCount: p.totalJobs, // demo
          certifications: const [],
          workSampleUrls: const [],
          isVerified: p.totalJobs > 25,
          joinedDate: p.createdAt,
          address: p.address ?? '—',
          availability: const {
            'Mon': true,
            'Tue': true,
            'Wed': true,
            'Thu': true,
            'Fri': true,
            'Sat': false,
            'Sun': false,
          },
        );

        return ProviderProfilePage(
          providerData: data,
          isOwnProfile: true,
        );
      },
    );
  }
}
