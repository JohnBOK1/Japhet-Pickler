import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/providers/auth_provider.dart';
import 'package:pickleball_app/providers/court_provider.dart';
import 'package:pickleball_app/providers/booking_provider.dart';
import 'package:pickleball_app/providers/queue_provider.dart';
import 'package:pickleball_app/screens/courts/court_list_screen.dart';
import 'package:pickleball_app/screens/bookings/my_bookings_screen.dart';
import 'package:pickleball_app/screens/queue/queue_screen.dart';
import 'package:pickleball_app/screens/profile/profile_screen.dart';
import 'package:pickleball_app/screens/courts/court_details_screen.dart';
import 'package:pickleball_app/widgets/custom_card.dart';
import 'package:pickleball_app/widgets/loading_widget.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int _currentIndex = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const CourtListScreen(),
      const QueueScreen(),
      const MyBookingsScreen(),
      const ProfileScreen(),
    ];
    
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CourtProvider>(context, listen: false).fetchCourts();
      Provider.of<BookingProvider>(context, listen: false).fetchBookings();
      Provider.of<QueueProvider>(context, listen: false).fetchQueueEntries();
    });
  }

  // Method to change tab from anywhere in the app
  void changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_tennis_outlined),
            activeIcon: Icon(Icons.sports_tennis),
            label: 'Courts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.queue_outlined),
            activeIcon: Icon(Icons.queue),
            label: 'Queue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeDashboardState = context.findAncestorStateOfType<_HomeDashboardState>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pickleball Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // Navigate to notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            Provider.of<CourtProvider>(context, listen: false).fetchCourts(),
            Provider.of<BookingProvider>(context, listen: false).fetchBookings(),
            Provider.of<QueueProvider>(context, listen: false).fetchQueueEntries(),
          ]);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WelcomeCard(onBookCourtTap: () {
                if (homeDashboardState != null) {
                  homeDashboardState.changeTab(1); // Switch to Courts tab
                }
              }),
              const SizedBox(height: 24),
              const StatsGrid(),
              const SizedBox(height: 24),
              QuickActions(
                onBookCourtTap: () {
                  if (homeDashboardState != null) {
                    homeDashboardState.changeTab(1); // Switch to Courts tab
                  }
                },
                onJoinQueueTap: () {
                  if (homeDashboardState != null) {
                    homeDashboardState.changeTab(2); // Switch to Queue tab
                  }
                },
                onRentGearTap: () {
                  if (homeDashboardState != null) {
                    homeDashboardState.changeTab(3); // Switch to Bookings tab
                  }
                },
              ),
              const SizedBox(height: 24),
              const UpcomingBookings(),
              const SizedBox(height: 24),
              const RecentCourts(),
            ],
          ),
        ),
      ),
    );
  }
}

class WelcomeCard extends StatelessWidget {
  final VoidCallback onBookCourtTap;

  const WelcomeCard({super.key, required this.onBookCourtTap});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    
    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
                child: const Icon(
                  Icons.person,
                  size: 30,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.name ?? 'Player',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: onBookCourtTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ready to play?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Book a court now →',
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final courtProvider = Provider.of<CourtProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);
    final queueProvider = Provider.of<QueueProvider>(context);

    if (courtProvider.isLoading) {
      return const LoadingWidget();
    }

    final availableCourts = courtProvider.courts.where((c) => c.status == 'available').length;
    final activeBookings = bookingProvider.bookings.where((b) => b.status == 'confirmed').length;
    final queueEntries = queueProvider.queueEntries.length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Available Courts',
            value: availableCourts.toString(),
            icon: Icons.sports_tennis,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Active Bookings',
            value: activeBookings.toString(),
            icon: Icons.calendar_today,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'In Queue',
            value: queueEntries.toString(),
            icon: Icons.queue,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class QuickActions extends StatelessWidget {
  final VoidCallback onBookCourtTap;
  final VoidCallback onJoinQueueTap;
  final VoidCallback onRentGearTap;

  const QuickActions({
    super.key,
    required this.onBookCourtTap,
    required this.onJoinQueueTap,
    required this.onRentGearTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.sports_tennis,
                label: 'Book Court',
                onTap: onBookCourtTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                icon: Icons.queue,
                label: 'Join Queue',
                onTap: onJoinQueueTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                icon: Icons.shopping_bag,
                label: 'Rent Gear',
                onTap: onRentGearTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2E7D32), size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpcomingBookings extends StatelessWidget {
  const UpcomingBookings({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final upcomingBookings = bookingProvider.bookings
        .where((b) => b.status == 'confirmed')
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Upcoming Bookings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                final homeDashboardState = context.findAncestorStateOfType<_HomeDashboardState>();
                if (homeDashboardState != null) {
                  homeDashboardState.changeTab(3); // Switch to Bookings tab
                }
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (upcomingBookings.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.calendar_today, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'No upcoming bookings',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          ...upcomingBookings.map((booking) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CustomCard(
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.sports_tennis,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                title: Text('Court ${booking.bookingNumber}'),
                subtitle: Text('${booking.bookingDate} • ${booking.startTime}'),
                trailing: Chip(
                  label: Text(booking.status),
                  backgroundColor: booking.statusColor.withOpacity(0.1),
                  labelStyle: TextStyle(color: booking.statusColor),
                ),
              ),
            ),
          )),
      ],
    );
  }
}

class RecentCourts extends StatelessWidget {
  const RecentCourts({super.key});

   @override
  Widget build(BuildContext context) {
    final courtProvider = Provider.of<CourtProvider>(context);
    final recentCourts = courtProvider.courts.take(3).toList();
    final homeDashboardState = context.findAncestorStateOfType<_HomeDashboardState>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recommended Courts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                if (homeDashboardState != null) {
                  homeDashboardState.changeTab(1); // Switch to Courts tab
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2E7D32),
              ),
              child: const Text(
                'View All',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (courtProvider.isLoading)
          const LoadingWidget()
        else if (recentCourts.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.sports_tennis, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'No courts available',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          ...recentCourts.map((court) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CustomCard(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CourtDetailsScreen(court: court),
                  ),
                );
              },
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.sports_tennis,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                title: Text(court.name),
                subtitle: Text('${court.surfaceType} • \$${court.hourlyRate}/hr'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: court.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    court.statusText,
                    style: TextStyle(
                      fontSize: 12,
                      color: court.statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          )),
      ],
    );
  }
}