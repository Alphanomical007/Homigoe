import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/navigation/app_routes.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import 'provider_entry_gate.dart';

class ProviderOnboardingFlowPage extends ConsumerStatefulWidget {
  const ProviderOnboardingFlowPage({
    super.key,
    required this.providerId,
    required this.email,
    this.initialName,
    this.initialPhone,
  });

  final String providerId;
  final String email;
  final String? initialName;
  final String? initialPhone;

  @override
  ConsumerState<ProviderOnboardingFlowPage> createState() =>
      _ProviderOnboardingFlowPageState();
}

class _ProviderOnboardingFlowPageState
    extends ConsumerState<ProviderOnboardingFlowPage> {
  final PageController _controller = PageController();

  int _step = 0;
  bool _saving = false;

  final GlobalKey<FormState> _profileFormKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();

  final GlobalKey<FormState> _payoutFormKey = GlobalKey<FormState>();
  final TextEditingController _bankAccountNumber = TextEditingController();
  final TextEditingController _ifsc = TextEditingController();
  final TextEditingController _bankAccountHolder = TextEditingController();

  // Predefined list of services matching strict IDs from seed data.
  // Reused from ProviderServiceCatalogPage.
  final Map<String, String> _availableServices = const {
    'cleaning': 'Home Cleaning',
    'pest_control': 'Pest Control',
    'plumbing': 'Plumbing',
    'electrical': 'Electrical',
    'painting': 'Painting',
    'carpentry': 'Carpentry',
    'ac_repair': 'AC Repair',
    'appliance_repair': 'Appliance Repair',
    'salon_at_home': 'Salon at Home',
  };

  Set<String> _selectedServices = <String>{};

  @override
  void initState() {
    super.initState();
    _name.text = widget.initialName?.trim() ?? '';
    _phone.text = widget.initialPhone?.trim() ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(providerProfileStreamProvider).valueOrNull;
      if (profile != null) {
        setState(() {
          if (_name.text.trim().isEmpty) _name.text = profile.name;
          if (_phone.text.trim().isEmpty) _phone.text = profile.phone;
          _address.text = profile.address ?? '';
          _selectedServices = Set<String>.from(profile.services);
          _bankAccountNumber.text = profile.bankAccountNumber ?? '';
          _ifsc.text = profile.ifscCode ?? '';
          _bankAccountHolder.text = profile.bankAccountHolderName ?? '';
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _bankAccountNumber.dispose();
    _ifsc.dispose();
    _bankAccountHolder.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_saving) return;

    // Validate current step.
    if (_step == 0) {
      if (!(_profileFormKey.currentState?.validate() ?? false)) {
        return;
      }
    }

    if (_step == 1) {
      if (_selectedServices.isEmpty) {
        _showSnackBar('Select at least one service.', isError: true);
        return;
      }
    }

    if (_step == 2) {
      if (!(_payoutFormKey.currentState?.validate() ?? false)) {
        return;
      }
    }

    // Persist progress silently so users can resume.
    await _persistProgress(isFinal: _step == 2);

    if (!mounted) return;

    if (_step >= 2) {
      // Final: after save, user will be allowed into shell by ProviderEntryGate.
      Navigator.of(context).pushAndRemoveUntil(
        AppRoutes.slide<void>(const ProviderEntryGate()),
        (route) => false,
      );
      return;
    }

    setState(() => _step += 1);
    await _controller.animateToPage(
      _step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _back() async {
    if (_saving) return;
    if (_step == 0) {
      Navigator.of(context).maybePop();
      return;
    }

    setState(() => _step -= 1);
    await _controller.animateToPage(
      _step,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _persistProgress({required bool isFinal}) async {
    setState(() => _saving = true);
    try {
      await ref.read(providerProfileServiceProvider).updateProfile(
            providerId: widget.providerId,
            email: widget.email,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim().isEmpty ? null : _address.text.trim(),
            services: _selectedServices.toList(growable: false),
            bankAccountNumber: _bankAccountNumber.text.trim(),
            ifscCode: _ifsc.text.trim().toUpperCase(),
            bankAccountHolderName: _bankAccountHolder.text.trim().isEmpty
                ? null
                : _bankAccountHolder.text.trim(),
            onboardingCompleted: isFinal,
          );
    } catch (e) {
      _showSnackBar('Could not save: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? DesignTokens.error : DesignTokens.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = const <String>['Profile', 'Services', 'Payout'];

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _saving ? null : _back,
        ),
        title: const Text('Complete your setup'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _ProgressHeader(
                steps: steps,
                activeStep: _step,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _ProfileStep(
                    formKey: _profileFormKey,
                    name: _name,
                    phone: _phone,
                    address: _address,
                    email: widget.email,
                  ),
                  _ServicesStep(
                    availableServices: _availableServices,
                    selectedServices: _selectedServices,
                    onToggle: (key) {
                      setState(() {
                        if (_selectedServices.contains(key)) {
                          _selectedServices.remove(key);
                        } else {
                          _selectedServices.add(key);
                        }
                      });
                    },
                  ),
                  _PayoutStep(
                    formKey: _payoutFormKey,
                    bankAccountNumber: _bankAccountNumber,
                    ifsc: _ifsc,
                    bankAccountHolder: _bankAccountHolder,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DesignTokens.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _saving ? null : _next,
              child: Text(_saving
                  ? 'Saving…'
                  : (_step >= 2 ? 'Finish setup' : 'Continue')),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.steps,
    required this.activeStep,
  });

  final List<String> steps;
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          steps[activeStep],
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 7,
            value: (activeStep + 1) / steps.length,
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

class _ProfileStep extends StatelessWidget {
  const _ProfileStep({
    required this.formKey,
    required this.name,
    required this.phone,
    required this.address,
    required this.email,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController address;
  final String email;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InfoCard(
              icon: Icons.info_outline,
              title: 'Your profile',
              subtitle:
                  'This helps customers trust you and helps us pay you faster.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'Enter your name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Name is required';
                if (value.length < 2) return 'Enter a valid name';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: email,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '10-digit mobile number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Phone is required';
                final digits = value.replaceAll(RegExp(r'\D'), '');
                if (digits.length < 10) return 'Enter a valid phone number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: address,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Service area (optional)',
                hintText: 'City / locality / address',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesStep extends StatelessWidget {
  const _ServicesStep({
    required this.availableServices,
    required this.selectedServices,
    required this.onToggle,
  });

  final Map<String, String> availableServices;
  final Set<String> selectedServices;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InfoCard(
          icon: Icons.handyman_outlined,
          title: 'Choose your services',
          subtitle:
              'Select what you offer. You can edit this later from your profile.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final entry in availableServices.entries)
              FilterChip(
                selected: selectedServices.contains(entry.key),
                label: Text(entry.value),
                onSelected: (_) => onToggle(entry.key),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Selected: ${selectedServices.length}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _PayoutStep extends StatelessWidget {
  const _PayoutStep({
    required this.formKey,
    required this.bankAccountNumber,
    required this.ifsc,
    required this.bankAccountHolder,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController bankAccountNumber;
  final TextEditingController ifsc;
  final TextEditingController bankAccountHolder;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InfoCard(
              icon: Icons.account_balance_outlined,
              title: 'Payout details',
              subtitle:
                  'Required to withdraw your weekly earnings to your bank.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: bankAccountHolder,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Account holder name (optional)',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: bankAccountNumber,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Bank account number',
                prefixIcon: Icon(Icons.numbers_outlined),
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Account number is required';
                final digits = value.replaceAll(RegExp(r'\s'), '');
                if (digits.length < 8) return 'Enter a valid account number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: ifsc,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'IFSC code',
                hintText: 'e.g. HDFC0001234',
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'IFSC is required';
                if (value.length < 8) return 'Enter a valid IFSC';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
