
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyPage extends StatelessWidget {
  const EmergencyPage({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
     if (!await launchUrl(launchUri)) {
        throw Exception('Could not launch $launchUri');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
             Text(
              'My Emergency Details',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.6),
                fontSize: 14, 
                fontWeight: FontWeight.normal
              ),
            ),
             const SizedBox(height: 4),
             const Text(
              'Emergency Situation?',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18, 
                fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.black),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBE9E7), // Light reddish background
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFFFFCC00), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Please use the SOS alert only in case of a genuine emergency',
                        style: TextStyle(
                          color: Colors.brown[900],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              _EmergencyButton(
                icon: Icons.phone_in_talk, 
                label: 'Call Homigoe Emergency helpline',
                onPressed: () => _makePhoneCall('911'), // Replace with actual helpline
              ),
              const SizedBox(height: 16),
              
              _EmergencyButton(
                icon: Icons.medical_services_outlined, 
                label: 'Call Ambulance',
                onPressed: () => _makePhoneCall('102'),
              ),
              const SizedBox(height: 16),
              
              _EmergencyButton(
                icon: Icons.local_police_outlined, 
                label: 'Call Police',
                onPressed: () => _makePhoneCall('100'),
              ),

              const Spacer(),
              
              _BottomNavItem(
                icon: Icons.credit_card,
                label: 'My Insurance details',
                onTap: () {},
              ),
              const Divider(height: 1),
              _BottomNavItem(
                icon: Icons.contact_emergency,
                label: 'My Emergency Details',
                onTap: () {},
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _EmergencyButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF5F5F5),
          foregroundColor: Colors.black,
          elevation: 0,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.black87),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.w600,
                color: Colors.black87
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.black54),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.black26),
    );
  }
}
