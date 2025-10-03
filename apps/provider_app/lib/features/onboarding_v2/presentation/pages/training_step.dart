import 'package:flutter/material.dart';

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
    },
    {
      'id': 'customer_service',
      'title': 'Customer Service Excellence',
      'duration': '15 min',
      'description': 'Master communication and customer satisfaction',
      'icon': Icons.support_agent_outlined,
    },
    {
      'id': 'platform',
      'title': 'Platform Navigation',
      'duration': '8 min',
      'description': 'Get familiar with the Homigo partner app',
      'icon': Icons.phone_android_outlined,
    },
    {
      'id': 'payments',
      'title': 'Payment & Billing',
      'duration': '5 min',
      'description': 'Understand how payments and earnings work',
      'icon': Icons.payments_outlined,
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
    final theme = Theme.of(context);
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
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete all training modules to get started',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 32),
          LinearProgressIndicator(
            value: _completedModules.length / _trainingModules.length,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${_completedModules.length} of ${_trainingModules.length} modules completed',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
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
                onTap: () => _handleModuleTap(moduleId),
              ),
            );
          }),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Complete all modules to submit your application for approval',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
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
                  ),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: allCompleted && !_isSubmitting ? _handleFinish : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Finish & Submit'),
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
    final theme = Theme.of(context);

    return Card(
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
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : module['icon'] as IconData,
                  color: isCompleted
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module['title'] as String,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      module['description'] as String,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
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
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        module['duration'] as String,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  if (isCompleted)
                    Icon(
                      Icons.verified,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleModuleTap(String moduleId) {
    // Simulate module completion
    setState(() {
      _completedModules[moduleId] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Module completed!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.primary,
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
