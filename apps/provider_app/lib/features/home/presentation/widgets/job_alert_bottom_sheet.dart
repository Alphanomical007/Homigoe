import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/models/provider_job.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/primary_button.dart';

/// Job alert bottom sheet that appears when a new job is assigned
class JobAlertBottomSheet extends StatefulWidget {
  final ProviderJob job;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final Duration? autoRejectDuration;

  const JobAlertBottomSheet({
    super.key,
    required this.job,
    this.onAccept,
    this.onReject,
    this.autoRejectDuration,
  });

  @override
  State<JobAlertBottomSheet> createState() => _JobAlertBottomSheetState();
}

class _JobAlertBottomSheetState extends State<JobAlertBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  
  int? _remainingSeconds;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Start animation
    _animationController.forward();
    
    // Auto-reject timer if specified
    if (widget.autoRejectDuration != null) {
      _remainingSeconds = widget.autoRejectDuration!.inSeconds;
      _startCountdown();
    }
    
    // Vibrate to alert provider
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _remainingSeconds != null && _remainingSeconds! > 0) {
        setState(() {
          _remainingSeconds = _remainingSeconds! - 1;
        });
        
        if (_remainingSeconds! > 0) {
          _startCountdown();
        } else {
          _handleReject();
        }
      }
    });
  }

  Future<void> _handleAccept() async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    // Provide haptic feedback
    HapticFeedback.selectionClick();
    
    // Close bottom sheet with animation
    await _animationController.reverse();
    
    if (mounted) {
      Navigator.of(context).pop('accepted');
      widget.onAccept?.call();
    }
  }

  Future<void> _handleReject() async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    // Provide haptic feedback
    HapticFeedback.lightImpact();
    
    // Close bottom sheet with animation
    await _animationController.reverse();
    
    if (mounted) {
      Navigator.of(context).pop('rejected');
      widget.onReject?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * 300),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  // Alert header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            Icons.notification_important,
                            color: Colors.green[700],
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New Job Alert!',
                                style: AppTextStyles.h4.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                              Text(
                                'You have received a new job request',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_remainingSeconds != null)
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '$_remainingSeconds',
                                style: AppTextStyles.h6.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[700],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Job details card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Service type and price
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                widget.job.serviceIconData,
                                color: Colors.blue[600],
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.job.serviceName,
                                    style: AppTextStyles.h6.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                  Text(
                                    widget.job.serviceDescription,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.job.formattedPrice,
                                style: AppTextStyles.h6.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Customer info
                        _buildInfoRow(
                          icon: Icons.person,
                          iconColor: Colors.purple,
                          label: 'Customer',
                          value: widget.job.customerName,
                          subtitle: widget.job.customerPhone,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Location
                        _buildInfoRow(
                          icon: Icons.location_on,
                          iconColor: Colors.red,
                          label: 'Location',
                          value: widget.job.address,
                          isExpandable: true,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Time slot
                        _buildInfoRow(
                          icon: Icons.access_time,
                          iconColor: Colors.orange,
                          label: 'Scheduled Time',
                          value: '${widget.job.formattedDate} • ${widget.job.timeSlot}',
                        ),
                        
                        if (widget.job.instructions != null && 
                            widget.job.instructions!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          
                          // Special instructions
                          _buildInfoRow(
                            icon: Icons.note,
                            iconColor: Colors.blue,
                            label: 'Special Instructions',
                            value: widget.job.instructions!,
                            isExpandable: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Action buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        // Reject button (subtle)
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: _isProcessing ? null : _handleReject,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.grey[400]!,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isProcessing)
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.grey[600]!,
                                      ),
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.grey[700],
                                  ),
                                const SizedBox(width: 8),
                                Text(
                                  'Reject',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // Accept button (prominent)
                        Expanded(
                          flex: 3,
                          child: PrimaryButton(
                            title: 'Accept Job',
                            onPressed: _isProcessing ? null : _handleAccept,
                            isLoading: _isProcessing,
                            height: 50,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Bottom safe area
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    String? subtitle,
    bool isExpandable = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: iconColor.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
                maxLines: isExpandable ? null : 2,
                overflow: isExpandable ? null : TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Helper function to show job alert bottom sheet
Future<String?> showJobAlert({
  required BuildContext context,
  required ProviderJob job,
  VoidCallback? onAccept,
  VoidCallback? onReject,
  Duration? autoRejectDuration,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => JobAlertBottomSheet(
      job: job,
      onAccept: onAccept,
      onReject: onReject,
      autoRejectDuration: autoRejectDuration ?? const Duration(seconds: 30),
    ),
  );
}