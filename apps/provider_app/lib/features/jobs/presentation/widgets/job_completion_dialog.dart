import 'package:universal_io/io.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../home/domain/models/provider_job.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
// import '../../../../shared/widgets/buttons/secondary_button.dart';
import '../../../../shared/theme/design_tokens.dart';

class JobCompletionResult {
  final String? beforePhotoUrl;
  final String? afterPhotoUrl;

  JobCompletionResult({this.beforePhotoUrl, this.afterPhotoUrl});
}

/// Confirmation dialog for marking job as complete with photo evidence
class JobCompletionDialog extends ConsumerStatefulWidget {
  final ProviderJob job;

  const JobCompletionDialog({
    super.key,
    required this.job,
  });

  @override
  ConsumerState<JobCompletionDialog> createState() => _JobCompletionDialogState();
}

class _JobCompletionDialogState extends ConsumerState<JobCompletionDialog> {
  File? _beforePhoto;
  File? _afterPhoto;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isBefore) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image != null) {
      if (mounted) {
        setState(() {
          if (isBefore) {
            _beforePhoto = File(image.path);
          } else {
            _afterPhoto = File(image.path);
          }
        });
      }
    }
  }

  Future<void> _handleComplete() async {
    setState(() => _isUploading = true);

    try {
      String? beforeUrl;
      String? afterUrl;

      final uploadService = ref.read(imageUploadServiceProvider);

      if (_beforePhoto != null) {
        beforeUrl = await uploadService.uploadImage(
          file: _beforePhoto!,
          pathPrefix: 'job_evidence/${widget.job.id}',
          fileName: 'before_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      if (_afterPhoto != null) {
        afterUrl = await uploadService.uploadImage(
          file: _afterPhoto!,
          pathPrefix: 'job_evidence/${widget.job.id}',
          fileName: 'after_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      if (mounted) {
        Navigator.of(context).pop(
          JobCompletionResult(
            beforePhotoUrl: beforeUrl,
            afterPhotoUrl: afterUrl,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload photos: $e')),
        );
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: DesignTokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      contentPadding: EdgeInsets.zero,
      content: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildJobSummary(),
                    const SizedBox(height: 20),
                    _buildPhotoSection(),
                    const SizedBox(height: 20),
                    _buildWarningMessage(),
                    const SizedBox(height: 8),
                    Text(
                      'This action cannot be undone. The customer will be notified.',
                      style: DesignTokens.bodySmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: DesignTokens.primary.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: DesignTokens.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Mark Job as Complete',
            style: DesignTokens.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildJobSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DesignTokens.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.job.serviceIconData,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.job.serviceName,
                  style: DesignTokens.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Customer: ${widget.job.customerName}',
                style: DesignTokens.bodyMedium.copyWith(
                  color: DesignTokens.textMuted,
                ),
              ),
              Text(
                widget.job.formattedPrice,
                style: DesignTokens.labelLarge.copyWith(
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

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Job Evidence (Optional)',
          style: DesignTokens.labelLarge,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildPhotoUploadButton('Before', _beforePhoto, true)),
            const SizedBox(width: 12),
            Expanded(child: _buildPhotoUploadButton('After', _afterPhoto, false)),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoUploadButton(String label, File? photo, bool isBefore) {
    return InkWell(
      onTap: () => _pickImage(isBefore),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: DesignTokens.borderSubtle,
          ),
          image: photo != null
              ? DecorationImage(
                  image: FileImage(photo),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: photo == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo_outlined, color: DesignTokens.textMuted),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: DesignTokens.bodySmall.copyWith(
                      color: DesignTokens.textMuted,
                    ),
                  ),
                ],
              )
            : Container(
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(4),
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black54,
                  child: const Icon(Icons.edit, size: 12, color: Colors.white),
                ),
              ),
      ),
    );
  }

  Widget _buildWarningMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DesignTokens.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: DesignTokens.warning,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Are you sure you have completed the job and received payment?',
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.warning,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton( // Assuming this exists or using standard button
            label: 'Cancel',
            onPressed: _isUploading ? null : () => Navigator.of(context).pop(null),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PrimaryButton(
            label: _isUploading ? 'Uploading...' : 'Yes, Complete',
            onPressed: _isUploading ? null : _handleComplete,
            loading: _isUploading,
          ),
        ),
      ],
    );
  }
}
