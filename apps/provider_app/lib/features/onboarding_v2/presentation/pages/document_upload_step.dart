import 'package:flutter/material.dart';

/// Step 3: Document Upload
class DocumentUploadStep extends StatefulWidget {
  const DocumentUploadStep({
    super.key,
    required this.onNext,
    required this.onBack,
    this.initialData,
  });

  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final Map<String, dynamic>? initialData;

  @override
  State<DocumentUploadStep> createState() => _DocumentUploadStepState();
}

class _DocumentUploadStepState extends State<DocumentUploadStep> {
  bool _idUploaded = false;
  bool _proofOfAddressUploaded = false;
  bool _certificationUploaded = false;
  bool _insuranceUploaded = false;

  @override
  void initState() {
    super.initState();
    final docs = widget.initialData?['documents'] as Map<String, dynamic>?;
    if (docs != null) {
      _idUploaded = docs['idUploaded'] as bool? ?? false;
      _proofOfAddressUploaded = docs['proofOfAddressUploaded'] as bool? ?? false;
      _certificationUploaded = docs['certificationUploaded'] as bool? ?? false;
      _insuranceUploaded = docs['insuranceUploaded'] as bool? ?? false;
    }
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
            'Document Upload',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload required documents for verification',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 32),
          _buildDocumentCard(
            context,
            title: 'Government ID',
            subtitle: 'Driver\'s license, passport, or state ID',
            icon: Icons.badge_outlined,
            isUploaded: _idUploaded,
            isRequired: true,
            onUpload: () => _handleUpload('id'),
          ),
          const SizedBox(height: 16),
          _buildDocumentCard(
            context,
            title: 'Proof of Address',
            subtitle: 'Utility bill or bank statement (within 3 months)',
            icon: Icons.home_outlined,
            isUploaded: _proofOfAddressUploaded,
            isRequired: true,
            onUpload: () => _handleUpload('address'),
          ),
          const SizedBox(height: 16),
          _buildDocumentCard(
            context,
            title: 'Professional Certifications',
            subtitle: 'Relevant trade or skill certifications',
            icon: Icons.workspace_premium_outlined,
            isUploaded: _certificationUploaded,
            isRequired: false,
            onUpload: () => _handleUpload('certification'),
          ),
          const SizedBox(height: 16),
          _buildDocumentCard(
            context,
            title: 'Insurance Coverage',
            subtitle: 'Liability insurance (if applicable)',
            icon: Icons.shield_outlined,
            isUploaded: _insuranceUploaded,
            isRequired: false,
            onUpload: () => _handleUpload('insurance'),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your documents are encrypted and securely stored. They will only be used for verification purposes.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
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

  Widget _buildDocumentCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required bool isRequired,
    required VoidCallback onUpload,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: isUploaded ? null : onUpload,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isUploaded
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isUploaded ? Icons.check_circle : icon,
                  color: isUploaded
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isRequired) ...[
                          const SizedBox(width: 4),
                          Text(
                            '*',
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUploaded)
                Icon(
                  Icons.upload_file_outlined,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleUpload(String docType) {
    // Simulate document upload
    setState(() {
      switch (docType) {
        case 'id':
          _idUploaded = true;
          break;
        case 'address':
          _proofOfAddressUploaded = true;
          break;
        case 'certification':
          _certificationUploaded = true;
          break;
        case 'insurance':
          _insuranceUploaded = true;
          break;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Document uploaded successfully'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleNext() {
    if (!_idUploaded || !_proofOfAddressUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload all required documents'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    widget.onNext({
      'documents': {
        'idUploaded': _idUploaded,
        'proofOfAddressUploaded': _proofOfAddressUploaded,
        'certificationUploaded': _certificationUploaded,
        'insuranceUploaded': _insuranceUploaded,
      },
    });
  }
}
