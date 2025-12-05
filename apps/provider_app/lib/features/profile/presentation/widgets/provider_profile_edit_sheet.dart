import 'package:flutter/material.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../data/services/provider_profile_service.dart';
import '../../domain/models/provider_profile.dart';
import '../pages/service_area_page.dart';

class ProviderProfileEditSheet extends StatefulWidget {
  const ProviderProfileEditSheet({
    super.key,
    required this.profile,
    required this.service,
  });

  final ProviderProfile profile;
  final ProviderProfileService service;

  @override
  State<ProviderProfileEditSheet> createState() => _ProviderProfileEditSheetState();
}

class _ProviderProfileEditSheetState extends State<ProviderProfileEditSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _bioController;
  late final TextEditingController _hourlyRateController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _gstNumberController;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _addressController = TextEditingController(text: widget.profile.address ?? '');
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
    _hourlyRateController = TextEditingController(
      text: widget.profile.hourlyRate != null
          ? widget.profile.hourlyRate!.toStringAsFixed(0)
          : '',
    );
    _businessNameController = TextEditingController(text: widget.profile.businessName ?? '');
    _gstNumberController = TextEditingController(text: widget.profile.gstNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    _hourlyRateController.dispose();
    _businessNameController.dispose();
    _gstNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Edit profile', style: DesignTokens.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Update the details providers share with customers.',
                style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: DesignTokens.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: DesignTokens.bodySmall.copyWith(color: DesignTokens.error),
                  ),
                ),
              Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    _buildTextField(
                      controller: _nameController,
                      label: 'Display name',
                      hintText: 'Alex Johnson',
                      textCapitalization: TextCapitalization.words,
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Phone number',
                      hintText: '+1 555 0123',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ServiceAreaPage(
                              profile: widget.profile,
                              service: widget.service,
                            ),
                          ),
                        ).then((_) {
                          // Ideally refresh locally if returned value
                        });
                      },
                      child: IgnorePointer(
                        child: _buildTextField(
                          controller: _addressController,
                          label: 'Service area (Tap to edit)',
                          hintText: 'San Francisco, CA',
                          keyboardType: TextInputType.streetAddress,
                          suffixIcon: const Icon(Icons.map),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _businessNameController,
                      label: 'Business Name (Optional)',
                      hintText: 'Joe\'s Plumbing',
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _gstNumberController,
                      label: 'GST Number (Optional)',
                      hintText: '22AAAAA0000A1Z5',
                      textCapitalization: TextCapitalization.characters,
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }
                        final String pattern = r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$';
                        final RegExp regex = RegExp(pattern);
                        if (!regex.hasMatch(value.trim())) {
                          return 'Enter a valid GST Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _hourlyRateController,
                      label: 'Hourly rate (optional)',
                      hintText: '500',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (String? value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return null;
                        }
                        final double? parsed = double.tryParse(trimmed);
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid hourly rate';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _bioController,
                      label: 'Short bio',
                      hintText: 'Tell customers what makes your services unique.',
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DesignTokens.textMuted,
                        side: BorderSide(color: DesignTokens.borderSubtle),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _handleSavePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DesignTokens.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save changes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Future<void> _handleSavePressed() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final String bio = _bioController.text.trim();
    final String address = _addressController.text.trim();
    final String rateText = _hourlyRateController.text.trim();
    final String businessName = _businessNameController.text.trim();
    final String gstNumber = _gstNumberController.text.trim();

    try {
      final ProviderProfile? updated = await widget.service.updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: address.isEmpty ? null : address,
        bio: bio.isEmpty ? null : bio,
        hourlyRate: rateText.isEmpty ? null : double.tryParse(rateText),
        businessName: businessName.isEmpty ? null : businessName,
        gstNumber: gstNumber.isEmpty ? null : gstNumber,
      );

      if (!mounted) {
        return;
      }

      if (updated == null) {
        setState(() {
          _errorMessage = 'Something went wrong. Please try again.';
        });
        return;
      }

      Navigator.pop(context, updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (error) {
      setState(() {
        _errorMessage = 'Failed to save changes. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
