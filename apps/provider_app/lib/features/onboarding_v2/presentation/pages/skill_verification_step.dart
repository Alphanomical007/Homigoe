import 'package:flutter/material.dart';

/// Step 2: Skill Verification
class SkillVerificationStep extends StatefulWidget {
  const SkillVerificationStep({
    super.key,
    required this.onNext,
    required this.onBack,
    this.initialData,
  });

  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final Map<String, dynamic>? initialData;

  @override
  State<SkillVerificationStep> createState() => _SkillVerificationStepState();
}

class _SkillVerificationStepState extends State<SkillVerificationStep> {
  final List<String> _availableSkills = [
    'Plumbing',
    'Electrical Work',
    'Carpentry',
    'Painting',
    'HVAC',
    'Landscaping',
    'Cleaning',
    'Moving Services',
    'Appliance Repair',
    'General Handyman',
  ];

  late Set<String> _selectedSkills;
  late final TextEditingController _experienceController;
  late final TextEditingController _certificationController;

  @override
  void initState() {
    super.initState();
    final initialSkills = widget.initialData?['skills'] as List?;
    _selectedSkills = initialSkills?.cast<String>().toSet() ?? {};
    _experienceController = TextEditingController(
      text: widget.initialData?['experience'] as String?,
    );
    _certificationController = TextEditingController(
      text: widget.initialData?['certifications'] as String?,
    );
  }

  @override
  void dispose() {
    _experienceController.dispose();
    _certificationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skill Verification',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select your skills and provide verification details',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Select Your Skills',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableSkills.map((skill) {
              final isSelected = _selectedSkills.contains(skill);
              return FilterChip(
                label: Text(skill),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedSkills.add(skill);
                    } else {
                      _selectedSkills.remove(skill);
                    }
                  });
                },
                selectedColor: theme.colorScheme.primaryContainer,
                checkmarkColor: theme.colorScheme.primary,
              );
            }).toList(),
          ),
          if (_selectedSkills.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Please select at least one skill',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          TextFormField(
            controller: _experienceController,
            decoration: const InputDecoration(
              labelText: 'Years of Experience',
              hintText: 'e.g., 5 years',
              prefixIcon: Icon(Icons.work_outline),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _certificationController,
            decoration: const InputDecoration(
              labelText: 'Certifications (Optional)',
              hintText: 'List any relevant certifications',
              prefixIcon: Icon(Icons.verified_outlined),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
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
                  onPressed: _handleNext,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleNext() {
    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one skill'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    widget.onNext({
      'skills': _selectedSkills.toList(),
      'experience': _experienceController.text.trim(),
      'certifications': _certificationController.text.trim(),
    });
  }
}
