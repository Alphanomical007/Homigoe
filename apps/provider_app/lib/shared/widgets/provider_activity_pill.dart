import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:provider_app/shared/theme/design_tokens.dart' as dt;
import 'package:provider_app/features/jobs/domain/models/provider_job.dart';
import 'package:provider_app/features/jobs/presentation/providers/job_providers.dart';
import 'package:provider_app/features/jobs/presentation/pages/active_job_details_screen.dart';
import 'package:action_helpers/action_helpers.dart';
import 'package:provider_app/features/chat/presentation/pages/chat_page.dart';
import 'package:provider_app/features/chat/domain/models/chat_message.dart' as chat_models;

class ProviderActivityPill extends ConsumerStatefulWidget {
  const ProviderActivityPill({super.key});

  @override
  ConsumerState<ProviderActivityPill> createState() =>
      _ProviderActivityPillState();
}

class _ProviderActivityPillState extends ConsumerState<ProviderActivityPill> {
  static const double _pillHeight = 200;
  final PageController _pageController =
      PageController(viewportFraction: 0.95);
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. Get Active Jobs
    final activeJobsAsync = ref.watch(activeJobsProvider);

    // 2. Get Upcoming Jobs
    final upcomingJobsAsync = ref.watch(upcomingJobsProvider);

    final List<ProviderJob> activeJobs = activeJobsAsync.asData?.value ?? [];
    final List<ProviderJob> upcomingJobs = upcomingJobsAsync.asData?.value ?? [];

    // Combine lists, prioritizing Active
    final List<ProviderJob> allJobs = [...activeJobs, ...upcomingJobs];
    if (allJobs.isEmpty) return const SizedBox.shrink();

    final totalPages = allJobs.length;

    // Keep index in range if list shrinks.
    if (_pageIndex >= totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final newIndex = totalPages - 1;
        _pageController.jumpToPage(newIndex);
        setState(() => _pageIndex = newIndex);
      });
    }

    return SizedBox(
      height: _pillHeight,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: totalPages > 1
                ? const BouncingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            onPageChanged: (value) {
              if (value != _pageIndex) {
                setState(() => _pageIndex = value);
              }
            },
            itemCount: allJobs.length,
            itemBuilder: (context, index) {
              final job = allJobs[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4.0,
                ), // Spacing between cards
                child: _buildSingleJobPill(context, job),
              );
            },
          ),
          if (totalPages > 1)
            Positioned(
              right: 8,
              bottom: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '${_pageIndex + 1}/$totalPages',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSingleJobPill(BuildContext context, ProviderJob job) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(dt.DesignTokens.radiusLg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _navigateToDetails(context, job),
            child: Container(
              padding: EdgeInsets.all(dt.DesignTokens.spacing16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(dt.DesignTokens.radiusLg),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.6),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Row 1: Header + VIEW Button
                  Row(
                    children: [
                      // Job Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: dt.DesignTokens.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delivery_dining,
                          color: dt.DesignTokens.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getStatusTitle(context, job),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                            ),
                            Text(
                              _getStatusSubtitle(context, job),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.black54,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // VIEW Button (Style match)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: dt.DesignTokens.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'VIEW',
                          style: dt.DesignTokens.labelSmall.copyWith(
                            color: dt.DesignTokens.primary, // Green text
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
    
                  // Row 2: Address & Time Info
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            job.address,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.access_time,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(job.scheduledDate),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                  // Quick Action Chips
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Row(
                      children: [
                        _QuickChip(
                          icon: Icons.chat_bubble_outline,
                          label: 'Chat',
                          onTap: () => _handleChat(context, job),
                        ),
                        const SizedBox(width: 8),
                        _QuickChip(
                          icon: Icons.phone_outlined,
                          label: 'Call',
                          onTap: () => _handleCall(context, job),
                        ),
                        const SizedBox(width: 8),
                        _QuickChip(
                          icon: Icons.navigation_outlined,
                          label: 'Navigate',
                          onTap: () => _handleNavigate(context, job),
                        ),
                      ],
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

  String _getStatusTitle(BuildContext context, ProviderJob job) {
    switch (job.status) {
      case JobStatus.pending:
        return 'New Job Request';
      case JobStatus.confirmed:
        return 'Upcoming Service';
      case JobStatus.enRoute:
        return 'Heading to Location';
      case JobStatus.inProgress:
        return 'Service in Progress';
      case JobStatus.completed:
        return 'Job Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _getStatusSubtitle(BuildContext context, ProviderJob job) {
    switch (job.status) {
      case JobStatus.pending:
      case JobStatus.completed:
      case JobStatus.cancelled:
        return '${job.customerName} • ${_formatTime(job.scheduledDate)}';
      case JobStatus.confirmed:
      case JobStatus.enRoute:
        return '${job.customerName} • Provider coming';
      case JobStatus.inProgress:
        return '${job.customerName} • Work in progress';
    }
  }

  String _formatTime(DateTime date) {
    return DateFormat.jm().format(date);
  }

  void _navigateToDetails(BuildContext context, ProviderJob job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveJobDetailsScreen(job: job),
      ),
    );
  }

  void _handleChat(BuildContext context, ProviderJob job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(
          args: ChatPageArgs(
            jobId: job.id,
            jobTitle: job.serviceName,
            otherUserId: job.customerId,
            otherUserName: job.customerName,
            otherUserRole: chat_models.ChatParticipantRole.customer,
            currentUserRole: chat_models.ChatParticipantRole.provider,
            otherUserPhone: job.customerPhone,
            otherUserAvatar: job.customerPhoto,
            serviceIcon: job.serviceIconData,
          ),
        ),
      ),
    );
  }

  void _handleCall(BuildContext context, ProviderJob job) {
    ActionHelpers.makePhoneCall(context, job.customerPhone);
  }

  void _handleNavigate(BuildContext context, ProviderJob job) {
    // improved navigation using address via ActionHelpers
    ActionHelpers.openMap(context, job.address);
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickChip({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.black87, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


