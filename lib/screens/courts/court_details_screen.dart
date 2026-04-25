import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/models/court.dart';
import 'package:pickleball_app/screens/bookings/booking_screen.dart';
import 'package:pickleball_app/screens/queue/queue_screen.dart';
import 'package:pickleball_app/screens/courts/schedule_screen.dart';
import 'package:pickleball_app/widgets/custom_button.dart';
import 'package:pickleball_app/widgets/status_chip.dart';

class CourtDetailsScreen extends StatefulWidget {
  final Court court;

  const CourtDetailsScreen({super.key, required this.court});

  @override
  State<CourtDetailsScreen> createState() => _CourtDetailsScreenState();
}

class _CourtDetailsScreenState extends State<CourtDetailsScreen> {
  int _selectedTab = 0;
  final List<String> _tabs = ['Overview', 'Schedule', 'Amenities'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.court.name),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Hero Image Section
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              image: widget.court.image != null
                  ? DecorationImage(
                      image: NetworkImage(widget.court.image!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: widget.court.image == null
                ? Icon(
                    Icons.sports_tennis,
                    size: 80,
                    color: Colors.grey.shade400,
                  )
                : null,
          ),
          
          // Status Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: widget.court.statusColor.withOpacity(0.1),
            child: Row(
              children: [
                StatusChip(
                  label: widget.court.statusText,
                  color: widget.court.statusColor,
                ),
                const Spacer(),
                if (widget.court.status == 'available')
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                if (widget.court.status == 'occupied')
                  const Icon(
                    Icons.block,
                    color: Color(0xFFF44336),
                    size: 20,
                  ),
                const SizedBox(width: 8),
                Text(
                  widget.court.status == 'available'
                      ? 'Available Now'
                      : widget.court.status == 'occupied'
                          ? 'Currently Occupied'
                          : 'Under Maintenance',
                  style: TextStyle(
                    color: widget.court.statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Tabs
          Container(
            color: Colors.white,
            child: Row(
              children: List.generate(_tabs.length, (index) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTab = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == index
                                ? const Color(0xFF2E7D32)
                                : Colors.grey.shade200,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        _tabs[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _selectedTab == index
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          
          // Tab Content
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildOverviewTab(),
                ScheduleScreen(courtId: widget.court.id),
                _buildAmenitiesTab(),
              ],
            ),
          ),
          
          // Action Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Join Queue',
                    onPressed: widget.court.status == 'available' ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QueueScreen(initialCourt: widget.court),
                        ),
                      );
                    } : null,
                    isOutlined: true,
                    icon: Icons.queue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Book Now',
                    onPressed: widget.court.status == 'available' ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(court: widget.court),
                        ),
                      );
                    } : null,
                    icon: Icons.calendar_today,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.info_outline,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Court Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Court Code', widget.court.code),
                  const Divider(),
                  _buildInfoRow('Surface Type', widget.court.surfaceType),
                  const Divider(),
                  _buildInfoRow('Max Players', '${widget.court.maxPlayers} players'),
                  const Divider(),
                  _buildInfoRow('Operating Hours', '${widget.court.openTime} - ${widget.court.closeTime}'),
                  const Divider(),
                  _buildInfoRow('Hourly Rate', '\$${widget.court.hourlyRate.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.court.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.5,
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Amenities',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.5,
            ),
            itemCount: widget.court.amenities.length,
            itemBuilder: (context, index) {
              final amenity = widget.court.amenities[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getAmenityIcon(amenity),
                      size: 20,
                      color: const Color(0xFF2E7D32),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        amenity,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'lights':
        return Icons.lightbulb_outline;
      case 'parking':
        return Icons.local_parking;
      case 'water':
        return Icons.water_drop;
      case 'restrooms':
        return Icons.bathroom;
      case 'chairs':
        return Icons.chair;
      case 'shade':
        return Icons.umbrella;
      default:
        return Icons.star_outline;
    }
  }
}