import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    _getVersion();
  }

  Future<void> _getVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = packageInfo.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2E7D32).withOpacity(0.1),
                    const Color(0xFF2E7D32).withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.sports_tennis,
                size: 60,
                color: Color(0xFF2E7D32),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // App Name
            const Text(
              'Pickleball Court Management',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // Version
            Text(
              'Version $_version',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'The ultimate app for managing pickleball courts, bookings, and queue systems. Book courts, join queues, rent equipment, and more!',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Info Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildInfoTile(
                    icon: Icons.star,
                    title: 'Rate Us',
                    subtitle: 'Love our app? Leave a review',
                    onTap: () {
                      // Open store for rating
                    },
                  ),
                  _buildInfoTile(
                    icon: Icons.share,
                    title: 'Share App',
                    subtitle: 'Share with friends',
                    onTap: () {
                      // Share app
                    },
                  ),
                  _buildInfoTile(
                    icon: Icons.privacy_tip,
                    title: 'Privacy Policy',
                    subtitle: 'Read our privacy policy',
                    onTap: () {
                      // Show privacy policy
                      _showPrivacyPolicy();
                    },
                  ),
                  _buildInfoTile(
                    icon: Icons.description,
                    title: 'Terms of Service',
                    subtitle: 'Read our terms',
                    onTap: () {
                      // Show terms
                      _showTermsOfService();
                    },
                  ),
                  _buildInfoTile(
                    icon: Icons.security,
                    title: 'Security',
                    subtitle: 'Learn about our security measures',
                    onTap: () {
                      // Show security info
                      _showSecurityInfo();
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Footer
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '© 2024 Pickleball Court Management System\nAll rights reserved',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF2E7D32), size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF2E7D32)),
        onTap: onTap,
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Privacy Policy'),
          content: const SingleChildScrollView(
            child: Text(
              'We value your privacy. This app collects minimal personal information necessary for court bookings and queue management. Your data is encrypted and never shared with third parties without your consent.\n\n'
              'Data Collected:\n'
              '• Name and contact information\n'
              '• Booking history\n'
              '• Payment information (securely processed)\n\n'
              'You can request data deletion at any time by contacting support.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Terms of Service'),
          content: const SingleChildScrollView(
            child: Text(
              'By using this app, you agree to:\n\n'
              '• Provide accurate information for bookings\n'
              '• Cancel bookings within the allowed time frame\n'
              '• Respect court usage rules and other players\n'
              '• Pay all confirmed booking fees\n'
              '• Follow queue system etiquette\n\n'
              'Violation of terms may result in account suspension.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showSecurityInfo() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Security'),
          content: const SingleChildScrollView(
            child: Text(
              'Security Measures:\n\n'
              '• End-to-end encryption for all personal data\n'
              '• Secure payment processing via Stripe\n'
              '• Regular security audits\n'
              '• Two-factor authentication available\n'
              '• Automatic session timeout\n'
              '• Secure token-based API authentication\n\n'
              'Your security is our top priority.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}