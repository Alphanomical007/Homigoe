import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../more/presentation/pages/privacy_policy_page.dart';
import '../../../more/presentation/pages/terms_of_service_page.dart';
import '../../../profile/presentation/pages/data_export_screen.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';

/// Help Center screen with FAQs and support options
class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Center'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search for help...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest,
                    border: InputBorder.none,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              
              // Tabs
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'FAQs'),
                  Tab(text: 'Contact'),
                  Tab(text: 'Policies'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFAQsTab(theme, colorScheme),
          _buildContactTab(theme, colorScheme),
          _buildPoliciesTab(theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildFAQsTab(ThemeData theme, ColorScheme colorScheme) {
    final faqs = _getFAQs();
    final width = MediaQuery.sizeOf(context).width;
    final horizontalInset = width >= 1200
      ? 40.0
      : width >= 900
        ? 24.0
        : 16.0;
    final quickTopics = <String>['Booking', 'Payment', 'Refund', 'Cancel', 'Safety'];
    final filteredFAQs = _searchQuery.isEmpty
        ? faqs
        : faqs.where((faq) =>
            faq['question']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            faq['answer']!.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    if (filteredFAQs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: EmptyStateCard(
            icon: Icons.search_off,
            title: 'No Results Found',
            message: 'We couldn\'t find any FAQs matching "$_searchQuery". Try different keywords or browse all topics.',
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalInset, 16, horizontalInset, 16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_searchQuery.isEmpty) ...[
                  Text(
                    'Quick topics',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: quickTopics
                        .map(
                          (topic) => ActionChip(
                            label: Text(topic),
                            onPressed: () {
                              _searchController.text = topic;
                              setState(() => _searchQuery = topic);
                            },
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                ],
                ...filteredFAQs.map((faq) => _FAQItem(
                      question: faq['question']!,
                      answer: faq['answer']!,
                      theme: theme,
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactTab(ThemeData theme, ColorScheme colorScheme) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalInset = width >= 1200
        ? 40.0
        : width >= 900
            ? 24.0
            : 16.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalInset, 16, horizontalInset, 16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _copyText(context, 'Support number copied', '1800-123-4567'),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy Number'),
            ),
            OutlinedButton.icon(
              onPressed: () => _copyText(context, 'Support email copied', 'support@homigoe.app'),
              icon: const Icon(Icons.alternate_email_rounded, size: 18),
              label: const Text('Copy Email'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.phone,
          title: 'Call Us',
          subtitle: '1800-XXX-XXXX',
          description: 'Available Mon-Sat, 9 AM - 6 PM',
          onTap: () => _launchUri(context, Uri(scheme: 'tel', path: '1800-123-4567')),
          color: Colors.blue,
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.email,
          title: 'Email Support',
          subtitle: 'support@homigoe.app',
          description: 'We\'ll respond within 24 hours',
          onTap: () => _launchUri(
            context,
            Uri(
              scheme: 'mailto',
              path: 'support@homigoe.app',
              query: 'subject=Homigoe%20Support%20Request',
            ),
          ),
          color: Colors.orange,
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.chat_bubble,
          title: 'Live Chat',
          subtitle: 'Chat with our support team',
          description: 'Available 24/7',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ChatListPage(),
              ),
            );
          },
          color: Colors.green,
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.feedback,
          title: 'Send Feedback',
          subtitle: 'Help us improve',
          description: 'Share your suggestions',
          onTap: () => _showFeedbackDialog(context),
          color: Colors.purple,
        ),
        const SizedBox(height: 24),
        Text(
          'Social Media',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SocialButton(
              icon: Icons.facebook,
              label: 'Facebook',
              onTap: () => _launchUri(
                context,
                Uri.parse('https://www.facebook.com/homigoe'),
              ),
            ),
            const SizedBox(width: 12),
            _SocialButton(
              icon: Icons.camera_alt,
              label: 'Instagram',
              onTap: () => _launchUri(
                context,
                Uri.parse('https://www.instagram.com/homigoe'),
              ),
            ),
            const SizedBox(width: 12),
            _SocialButton(
              icon: Icons.language,
              label: 'Twitter',
              onTap: () => _launchUri(
                context,
                Uri.parse('https://www.twitter.com/homigoe'),
              ),
            ),
          ],
        ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPoliciesTab(ThemeData theme, ColorScheme colorScheme) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalInset = width >= 1200
        ? 40.0
        : width >= 900
            ? 24.0
            : 16.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalInset, 16, horizontalInset, 16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        _PolicyCard(
          icon: Icons.privacy_tip,
          title: 'Privacy Policy',
          description: 'How we handle your data',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const PrivacyPolicyPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.description,
          title: 'Terms of Service',
          description: 'Terms and conditions',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const TermsOfServicePage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.cancel,
          title: 'Cancellation Policy',
          description: 'Booking cancellation rules',
          onTap: () => _showPolicyDialog(
            context,
            title: 'Cancellation Policy',
            body:
                '• Free cancellation up to 2 hours before service time.\n• 50% charge within 2 hours of service.\n• No charge for provider-initiated cancellations.',
          ),
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.currency_rupee,
          title: 'Refund Policy',
          description: 'How refunds work',
          onTap: () => _showPolicyDialog(
            context,
            title: 'Refund Policy',
            body:
                '• Instant refunds for prepaid cancellations within policy.\n• Refunds appear in 5-7 business days depending on bank.\n• Wallet refunds are instant.',
          ),
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.security,
          title: 'Safety Guidelines',
          description: 'Stay safe with Homigoe',
          onTap: () => _showPolicyDialog(
            context,
            title: 'Safety Guidelines',
            body:
                '• Providers are background-verified.\n• Share OTP only after identity verification.\n• Report suspicious behaviour via chat or call support.',
          ),
        ),
        const SizedBox(height: 24),
        // Data Export Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.download_outlined,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Data Privacy',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Download all your personal data stored in Homigoe (GDPR compliance)',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const DataExportScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Export My Data'),
              ),
            ],
          ),
        ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Map<String, String>> _getFAQs() {
    return [
      {
        'question': 'How do I book a service?',
        'answer': 'Browse services from the home page, select what you need, choose a time slot, and proceed to book. You can pay online or cash on delivery.',
      },
      {
        'question': 'Can I reschedule my booking?',
        'answer': 'Yes! Go to My Bookings, select your booking, and tap "Reschedule". You can change the date and time up to 4 hours before the scheduled service.',
      },
      {
        'question': 'How do I add money to my wallet?',
        'answer': 'Go to Profile > Wallet > Add Money. Choose your payment method (UPI, Card, Net Banking) and enter the amount. The money will be added instantly.',
      },
      {
        'question': 'What if I\'m not satisfied with the service?',
        'answer': 'We offer a 100% satisfaction guarantee. If you\'re not happy, contact support within 24 hours and we\'ll either send another professional or refund your payment.',
      },
      {
        'question': 'How do referrals work?',
        'answer': 'Share your referral code with friends. When they book their first service, you get ₹100 and they get ₹50 off. Find your code in Profile > Refer & Earn.',
      },
      {
        'question': 'Is my payment information secure?',
        'answer': 'Absolutely! We use bank-grade encryption and never store your card details. All payments are processed through secure payment gateways.',
      },
      {
        'question': 'Can I cancel a booking?',
        'answer': 'Yes, you can cancel up to 2 hours before the scheduled time for a full refund. Cancellations within 2 hours may incur a small fee.',
      },
      {
        'question': 'How are service providers verified?',
        'answer': 'All our professionals undergo background checks, skill verification, and ID verification before joining our platform.',
      },
      {
        'question': 'What if the provider doesn\'t show up?',
        'answer': 'We\'ll immediately assign another provider or process a full refund. Contact support if this happens.',
      },
      {
        'question': 'Do I need to pay tips?',
        'answer': 'Tips are not mandatory but appreciated. You can tip the service provider directly or through the app after service completion.',
      },
    ];
  }

  void _showFeedbackDialog(BuildContext context) {
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Help us improve Homigoe by sharing your thoughts'),
            const SizedBox(height: 16),
            TextField(
              controller: feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Your feedback...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thank you for your feedback!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not open ${uri.toString()}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showPolicyDialog(BuildContext context, {required String title, required String body}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyText(BuildContext context, String successMessage, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(successMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _FAQItem extends StatefulWidget {
  const _FAQItem({
    required this.question,
    required this.answer,
    required this.theme,
  });

  final String question;
  final String answer;
  final ThemeData theme;

  @override
  State<_FAQItem> createState() => _FAQItemState();
}

class _FAQItemState extends State<_FAQItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.question,
              style: widget.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.answer,
                style: widget.theme.textTheme.bodyMedium?.copyWith(
                  color: widget.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
