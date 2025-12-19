import 'package:universal_io/io.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/cards/modern_card.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/buttons/secondary_button.dart';
import '../../domain/models/customer_profile.dart';
import '../controllers/profile_controller.dart';
import 'package:customer_app/core/services/image_upload_service.dart';

/// Edit Profile Screen
/// 
/// Allows users to update their personal information including:
/// - Display name
/// - Phone number
/// - Birthday
/// - Email
/// - Profile photo
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final CustomerProfile profile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _photoUrlController;
  
  DateTime? _selectedBirthday;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _phoneController = TextEditingController(text: widget.profile.phoneNumber);
    _emailController = TextEditingController(text: widget.profile.email);
    _photoUrlController = TextEditingController(text: widget.profile.photoUrl);
    _selectedBirthday = widget.profile.dateOfBirth;
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }
  
  Future<void> _selectBirthday() async {
    final now = DateTime.now();
    final eighteenYearsAgo = DateTime(now.year - 18, now.month, now.day);
    
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthday ?? eighteenYearsAgo,
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Select your birthday',
    );
    
    if (picked != null && picked != _selectedBirthday) {
      setState(() {
        _selectedBirthday = picked;
      });
    }
  }
  
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }
  
  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 10) {
      return 'Phone number must be 10 digits';
    }
    return null;
  }
  
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }
  
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final updatedProfile = widget.profile.copyWith(
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        // email: _emailController.text.trim(), // Email usually not editable directly or requires verification
        dateOfBirth: _selectedBirthday,
        photoUrl: _photoUrlController.text.trim().isNotEmpty ? _photoUrlController.text.trim() : null,
        updatedAt: DateTime.now(),
      );

      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {


    
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Photo Section
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: DesignTokens.primary.withValues(alpha: 0.2),
                            width: 4,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                          backgroundImage: _photoUrlController.text.isNotEmpty
                              ? NetworkImage(_photoUrlController.text)
                              : null,
                          child: _photoUrlController.text.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: DesignTokens.primary,
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: DesignTokens.primary,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            onTap: () => _showPhotoOptions(),
                            customBorder: const CircleBorder(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.spacing8),
                  TextButton.icon(
                    onPressed: () => _showPhotoOptions(),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Change Photo'),
                    style: TextButton.styleFrom(
                      foregroundColor: DesignTokens.primary,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                filled: true,
                fillColor: DesignTokens.surfaceMuted,
              ),
              textCapitalization: TextCapitalization.words,
              validator: _validateName,
            ),
            
            const SizedBox(height: DesignTokens.spacing16),
            
            // Phone Field
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                hintText: '10-digit mobile number',
                prefixIcon: const Icon(Icons.phone_outlined),
                prefixText: '+91 ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                filled: true,
                fillColor: DesignTokens.surfaceMuted,
              ),
              keyboardType: TextInputType.phone,
              maxLength: 10,
              validator: _validatePhone,
            ),
            
            const SizedBox(height: DesignTokens.spacing16),
            
            // Birthday Field
            InkWell(
              onTap: _selectBirthday,
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Birthday',
                  hintText: 'Select your birthday',
                  prefixIcon: const Icon(Icons.cake_outlined),
                  suffixIcon: const Icon(Icons.calendar_today, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                  filled: true,
                  fillColor: DesignTokens.surfaceMuted,
                ),
                child: Text(
                  _selectedBirthday != null
                      ? DateFormat('dd MMM yyyy').format(_selectedBirthday!)
                      : 'Not set',
                  style: DesignTokens.bodyLarge.copyWith(
                    color: _selectedBirthday != null
                        ? DesignTokens.textHigh
                        : DesignTokens.textMuted,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: DesignTokens.spacing16),
            
            // Email Field
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter your email',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                filled: true,
                fillColor: DesignTokens.surfaceMuted,
              ),
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            
            const SizedBox(height: DesignTokens.spacing24),
            
            // Info Card
            InfoCard(
              title: 'Account security',
              subtitle: 'Your phone number and email are used for account security and notifications.',
              icon: Icons.info_outline,
              iconColor: DesignTokens.primary,
            ),
            
            const SizedBox(height: DesignTokens.spacing32),
            
            // Save Button
            PrimaryButton(
              onPressed: _isLoading ? null : _saveProfile,
              text: 'Save Changes',
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: DesignTokens.spacing16),
            
            // Cancel Button
            SecondaryButton(
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
              text: 'Cancel',
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Future<void> _handlePhotoUpdate(ImageSource source) async {
    Navigator.pop(context); // Close bottom sheet first
    
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null) return;

      if (mounted) {
        setState(() => _isLoading = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Uploading photo...'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Convert XFile to File
      final File file = File(image.path);
      
      // Upload using service
      final uploadService = ref.read(imageUploadServiceProvider);
      final downloadUrl = await uploadService.uploadImage(
        file: file,
        pathPrefix: 'customer_profiles/${widget.profile.uid}',
      );

      if (mounted) {
        setState(() {
          _photoUrlController.text = downloadUrl;
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo uploaded successfully! Don\'t forget to Save.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () => _handlePhotoUpdate(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () => _handlePhotoUpdate(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Enter Photo URL'),
                onTap: () {
                  Navigator.pop(context);
                  _showPhotoUrlDialog();
                },
              ),
              if (_photoUrlController.text.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _photoUrlController.clear();
                    });
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
  
  void _showPhotoUrlDialog() {
    final urlController = TextEditingController(text: _photoUrlController.text);
    
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter Photo URL'),
          content: TextField(
            controller: urlController,
            decoration: const InputDecoration(
              hintText: 'https://example.com/photo.jpg',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.url,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _photoUrlController.text = urlController.text;
                });
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
