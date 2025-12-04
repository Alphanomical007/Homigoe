import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Step 4: Training
class TrainingStep extends StatefulWidget {
  const TrainingStep({
    super.key,
    required this.onFinish,
    required this.onBack,
    this.initialData,
  });

  final Function(Map<String, dynamic>) onFinish;
  final VoidCallback onBack;
  final Map<String, dynamic>? initialData;

  @override
  State<TrainingStep> createState() => _TrainingStepState();
}

class _TrainingStepState extends State<TrainingStep> {
  final Map<String, bool> _completedModules = {};
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _trainingModules = [
    {
      'id': 'safety',
      'title': 'Safety Guidelines',
      'duration': '10 min',
      'description': 'Learn essential safety practices for service providers',
      'icon': Icons.health_and_safety_outlined,
      'content': 'Safety is our top priority. Always wear protective gear, assess the site for hazards, and follow local safety regulations. Report any incidents immediately.',
    },
    {
      'id': 'customer_service',
      'title': 'Customer Service Excellence',
      'duration': '15 min',
      'description': 'Master communication and customer satisfaction',
      'icon': Icons.support_agent_outlined,
      'content': 'Great service starts with a smile. Be punctual, polite, and professional. Listen to customer needs and clean up after the job is done.',
    },
    {
      'id': 'platform',
      'title': 'Platform Navigation',
      'duration': '8 min',
      'description': 'Get familiar with the Homigoe partner app',
      'icon': Icons.phone_android_outlined,
      'content': 'Learn how to accept jobs, manage your schedule, track earnings, and update your profile. Keep your app updated for the best experience.',
    },
    {
      'id': 'payments',
      'title': 'Payment & Billing',
      'duration': '5 min',
      'description': 'Understand how payments and earnings work',
      'icon': Icons.payments_outlined,
      'content': 'Earnings are transferred weekly. You can track daily earnings in the dashboard. Ensure your bank details are correct to avoid delays.',
    },
  ];

  @override
  void initState() {
    super.initState();
    final completed = widget.initialData?['completedModules'] as Map<String, dynamic>?;
    if (completed != null) {
      _completedModules.addAll(completed.cast<String, bool>());
    }
  }

  @override
  Widget build(BuildContext context) {
    final allCompleted = _trainingModules.every(
      (module) => _completedModules[module['id'] as String] == true,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Training Modules',
            style: DesignTokens.displayMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete all training modules to get started',
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textHigh,
            ),
          ),
          const SizedBox(height: 32),
          LinearProgressIndicator(
            value: _completedModules.length / _trainingModules.length,
            backgroundColor: DesignTokens.surfaceMuted,
            color: DesignTokens.primary,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${_completedModules.length} of ${_trainingModules.length} modules completed',
            style: DesignTokens.caption.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
          const SizedBox(height: 24),
          ..._trainingModules.map((module) {
            final moduleId = module['id'] as String;
            final isCompleted = _completedModules[moduleId] == true;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildModuleCard(
                context,
                module: module,
                isCompleted: isCompleted,
                onTap: () => _handleModuleTap(module),
              ),
            );
          }),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: DesignTokens.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: DesignTokens.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Complete all modules to submit your application for approval',
                    style: DesignTokens.caption.copyWith(
                      color: DesignTokens.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSubmitting ? null : widget.onBack,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    side: BorderSide(color: DesignTokens.borderSubtle),
                  ),
                  child: Text(
                    'Back',
                    style: DesignTokens.label.copyWith(
                      color: DesignTokens.textHigh,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: allCompleted && !_isSubmitting ? _handleFinish : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: DesignTokens.textOnPrimary,
                          ),
                        )
                      : Text(
                          'Finish & Submit',
                          style: DesignTokens.label.copyWith(
                            color: DesignTokens.textOnPrimary,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required Map<String, dynamic> module,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: DesignTokens.borderSubtle),
      ),
      color: DesignTokens.surface,
      child: InkWell(
        onTap: isCompleted ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? DesignTokens.primary.withValues(alpha: 0.1)
                      : DesignTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : module['icon'] as IconData,
                  color: isCompleted
                      ? DesignTokens.primary
                      : DesignTokens.textMuted,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module['title'] as String,
                      style: DesignTokens.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      module['description'] as String,
                      style: DesignTokens.caption.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: DesignTokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        module['duration'] as String,
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ),
                  if (isCompleted)
                    Icon(
                      Icons.verified,
                      color: DesignTokens.primary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleModuleTap(Map<String, dynamic> module) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(module['title'] as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(module['content'] as String),
            const SizedBox(height: 16),
            const LinearProgressIndicator(), // Simulate progress
            const SizedBox(height: 8),
            Text(
              'Training in progress...',
              style: DesignTokens.caption.copyWith(
                color: DesignTokens.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _completeModule(module['id'] as String);
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  void _completeModule(String moduleId) {
    setState(() {
      _completedModules[moduleId] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Module completed!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: DesignTokens.success,
      ),
    );
  }

  Future<void> _handleFinish() async {
    setState(() {
      _isSubmitting = true;
    });

    // Simulate async submission
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      widget.onFinish({
        'completedModules': _completedModules,
        'completedAt': DateTime.now().toIso8601String(),
      });
    }
  }
}
