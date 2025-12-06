import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';


import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../home/domain/models/provider_job.dart';
import '../widgets/job_completion_dialog.dart';
import '../../data/services/job_firestore_service.dart';

/// Active job details screen with mark as complete functionality
class ActiveJobDetailsScreen extends StatefulWidget {
  final ProviderJob job;

  const ActiveJobDetailsScreen({
    super.key,
    required this.job,
  });

  @override
  State<ActiveJobDetailsScreen> createState() => _ActiveJobDetailsScreenState();
}

class _ActiveJobDetailsScreenState extends State<ActiveJobDetailsScreen> {
  bool _isUpdatingStatus = false;
  final JobFirestoreService _jobService = JobFirestoreService();
  late ProviderJob _currentJob;
  StreamSubscription<ProviderJob?>? _jobSubscription;

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
    _subscribeToJobUpdates();
  }

  @override
  void dispose() {
    _jobSubscription?.cancel();
    super.dispose();
  }

  void _subscribeToJobUpdates() {

    _jobSubscription?.cancel();
    _jobSubscription = _jobService.watchJobById(widget.job.id).listen((job) {
      if (!mounted || job == null) {
        return;
      }
      setState(() {
        _currentJob = job;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProviderJob job = _currentJob;
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text(
          'Job Details',
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _handleCallCustomer,
            icon: const Icon(Icons.phone_outlined),
            tooltip: 'Call Customer',
          ),
          IconButton(
            onPressed: _handleChatWithCustomer,
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Chat with Customer',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildJobHeader(),
                    const SizedBox(height: 24),
                    _buildCustomerInfo(),
                    const SizedBox(height: 24),
                    _buildJobDetails(),
                    const SizedBox(height: 24),
                    _buildLocationInfo(),
                    if (job.instructions != null) ...[
                      const SizedBox(height: 24),
                      _buildInstructions(),
                    ],
                  ],
                ),
              ),
            ),
            // Mark as Complete Button - Fixed at bottom
            if (job.status == JobStatus.inProgress ||
                job.status == JobStatus.confirmed)
              _buildMarkCompleteButton(),
          ],
        ),
      ),
    );
  }

  /// Build job header with status and price
  Widget _buildJobHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _currentJob.serviceIconData,
                  color: DesignTokens.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentJob.serviceName,
                      style: DesignTokens.headlineSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentJob.serviceDescription,
                      style: DesignTokens.bodyMedium.copyWith(
                        color: DesignTokens.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _currentJob.statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _currentJob.statusText,
                  style: DesignTokens.labelSmall.copyWith(
                    color: _currentJob.statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _currentJob.formattedPrice,
                style: DesignTokens.titleLarge.copyWith(
                  color: DesignTokens.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build customer information section
  Widget _buildCustomerInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Information',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
        backgroundImage: _currentJob.customerPhoto != null
          ? NetworkImage(_currentJob.customerPhoto!)
                    : null,
        child: _currentJob.customerPhoto == null
                    ? Icon(
                        Icons.person,
                        color: DesignTokens.primary,
                        size: 28,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentJob.customerName,
                      style: DesignTokens.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 16,
                          color: DesignTokens.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _currentJob.customerPhone,
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build job timing details
  Widget _buildJobDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Job Schedule',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: DesignTokens.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentJob.formattedDate,
                      style: DesignTokens.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.access_time_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time Slot',
                      style: DesignTokens.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentJob.timeSlot,
                      style: DesignTokens.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build location information section
  Widget _buildLocationInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Location',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _currentJob.address,
                  style: DesignTokens.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SecondaryButton(
              title: 'Open in Maps',
              onPressed: _handleOpenInMaps,
            ),
          ),
        ],
      ),
    );
  }

  /// Build instructions section if available
  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Special Instructions',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: DesignTokens.secondary.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              _currentJob.instructions!,
              style: DesignTokens.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build the prominent "Mark as Complete" button
  Widget _buildMarkCompleteButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        border: Border(
          top: BorderSide(
            color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: SafeArea(
        child: PrimaryButton(
          title: 'Mark Job as Complete',
          onPressed: _handleMarkAsComplete,
          isLoading: _isUpdatingStatus,
        ),
      ),
    );
  }

  /// Handle mark as complete action with confirmation
  Future<void> _handleMarkAsComplete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => JobCompletionDialog(
        job: _currentJob,
      ),
    );

    if (confirmed == true) {
      await _updateJobStatusToCompleted();
    }
  }

  /// Update job status to completed in Firestore
  Future<void> _updateJobStatusToCompleted() async {
    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      // Update job status using the Firestore service
      await _jobService.updateJobStatus(_currentJob.id, JobStatus.completed);

      setState(() {
        _currentJob = _currentJob.copyWith(
          status: JobStatus.completed,
          completedAt: DateTime.now(),
          requiresRating: true,
        );
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Job marked as complete successfully! Customer will be notified to rate your service.'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 4),
          ),
        );

        // Navigate back to jobs list
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to complete job: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  /// Handle call customer action
  Future<void> _handleCallCustomer() async {
    final phoneNumber = _currentJob.customerPhone;
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number available')),
      );
      return;
    }

    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        throw 'Could not launch dialer';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch dialer: $e'),
            action: SnackBarAction(
              label: 'Copy Number',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: phoneNumber));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Phone number copied to clipboard')),
                );
              },
            ),
          ),
        );
      }
    }
  }

  /// Handle chat with customer action
  void _handleChatWithCustomer() {
    final phoneNumber = _currentJob.customerPhone;
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chat is unavailable and no phone number is on file.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chat unavailable'),
        content: Text(
          'Please contact ${_currentJob.customerName.isNotEmpty ? _currentJob.customerName : 'the customer'} by phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleCallCustomer();
            },
            child: const Text('Call Customer'),
          ),
        ],
      ),
    );
  }

  /// Handle open in maps action
  Future<void> _handleOpenInMaps() async {
    final address = _currentJob.address;
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No address available')),
      );
      return;
    }

    // Create a query string for the address
    final query = Uri.encodeComponent(address);
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    
    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch maps';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open maps: $e')),
        );
      }
    }
  }
}
