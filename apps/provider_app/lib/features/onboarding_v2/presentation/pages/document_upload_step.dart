import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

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
  
  final Map<String, bool> _isUploading = {
    'id': false,
    'address': false,
    'certification': false,
    'insurance': false,
  };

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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Document Upload',
            style: DesignTokens.displayMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload required documents for verification',
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textHigh,
            ),
          ),
          const SizedBox(height: 32),
          _buildDocumentCard(
            context,
            title: 'Government ID',
            subtitle: 'Driver\'s license, passport, or state ID',
            icon: Icons.badge_outlined,
            isUploaded: _idUploaded,
            isUploading: _isUploading['id'] ?? false,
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
            isUploading: _isUploading['address'] ?? false,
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
            isUploading: _isUploading['certification'] ?? false,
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
            isUploading: _isUploading['insurance'] ?? false,
            isRequired: false,
            onUpload: () => _handleUpload('insurance'),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: DesignTokens.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your documents are encrypted and securely stored. They will only be used for verification purposes.',
                    style: DesignTokens.caption.copyWith(
                      color: DesignTokens.textMuted,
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
                  onPressed: _handleNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: Text(
                    'Continue',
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

  Widget _buildDocumentCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required bool isUploading,
    required bool isRequired,
    required VoidCallback onUpload,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: DesignTokens.borderSubtle),
      ),
      color: DesignTokens.surface,
      child: InkWell(
        onTap: (isUploaded || isUploading) ? null : onUpload,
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
                      ? DesignTokens.primary.withValues(alpha: 0.1)
                      : DesignTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: isUploading
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: DesignTokens.primary,
                        ),
                      )
                    : Icon(
                        isUploaded ? Icons.check_circle : icon,
                        color: isUploaded
                            ? DesignTokens.primary
                            : DesignTokens.textMuted,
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
                          style: DesignTokens.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isRequired) ...[
                          const SizedBox(width: 4),
                          Text(
                            '*',
                            style: TextStyle(
                              color: DesignTokens.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: DesignTokens.caption.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUploaded && !isUploading)
                Icon(
                  Icons.upload_file_outlined,
                  color: DesignTokens.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleUpload(String docType) async {
    setState(() {
      _isUploading[docType] = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isUploading[docType] = false;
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
        content: const Text('Document uploaded successfully'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: DesignTokens.success,
      ),
    );
  }

  void _handleNext() {
    if (!_idUploaded || !_proofOfAddressUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please upload all required documents'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: DesignTokens.error,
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
