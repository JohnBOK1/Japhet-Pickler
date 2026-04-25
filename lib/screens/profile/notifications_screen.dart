import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _bookingReminders = true;
  bool _queueUpdates = true;
  bool _promotionalOffers = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            // Notification Channels Section
            _buildSection(
              title: 'Notification Channels',
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Receive push notifications on your device'),
                  value: _pushNotifications,
                  onChanged: (value) {
                    setState(() {
                      _pushNotifications = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.notifications_active, color: Color(0xFF2E7D32)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Receive notifications via email'),
                  value: _emailNotifications,
                  onChanged: (value) {
                    setState(() {
                      _emailNotifications = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.email, color: Color(0xFF2E7D32)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('SMS Notifications'),
                  subtitle: const Text('Receive notifications via text message'),
                  value: _smsNotifications,
                  onChanged: (value) {
                    setState(() {
                      _smsNotifications = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.sms, color: Color(0xFF2E7D32)),
                ),
              ],
            ),
            
            // Notification Types Section
            _buildSection(
              title: 'Notification Types',
              children: [
                SwitchListTile(
                  title: const Text('Booking Reminders'),
                  subtitle: const Text('Get reminders about your upcoming bookings'),
                  value: _bookingReminders,
                  onChanged: (value) {
                    setState(() {
                      _bookingReminders = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.calendar_today, color: Color(0xFF2E7D32)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Queue Updates'),
                  subtitle: const Text('Get notified when you reach the front of the queue'),
                  value: _queueUpdates,
                  onChanged: (value) {
                    setState(() {
                      _queueUpdates = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.queue, color: Color(0xFF2E7D32)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Promotional Offers'),
                  subtitle: const Text('Receive special offers and discounts'),
                  value: _promotionalOffers,
                  onChanged: (value) {
                    setState(() {
                      _promotionalOffers = value;
                    });
                  },
                  activeColor: const Color(0xFF2E7D32),
                  secondary: const Icon(Icons.local_offer, color: Color(0xFF2E7D32)),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Note: Changes will be applied immediately',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}