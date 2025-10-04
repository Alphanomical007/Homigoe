import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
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
  late final Stream<ProviderProfile?> _profileStream = _service.getProfileStream();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ProviderProfile?>(
      stream: _profileStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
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
