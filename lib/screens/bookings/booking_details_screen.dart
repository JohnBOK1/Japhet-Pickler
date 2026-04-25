import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/models/booking.dart';
import 'package:pickleball_app/providers/booking_provider.dart';
import 'package:pickleball_app/widgets/custom_button.dart';
import 'package:pickleball_app/screens/payments/payments_screen.dart';
import 'package:intl/intl.dart';

class BookingDetailsScreen extends StatefulWidget {
  final Booking booking;

  const BookingDetailsScreen({super.key, required this.booking});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(widget.booking.bookingDate);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.booking.statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.booking.statusColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getStatusIcon(widget.booking.status),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.booking.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: widget.booking.statusColor,
                          ),
                        ),
                        Text(
                          _getStatusMessage(widget.booking.status),
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.booking.statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Booking Information
            const Text(
              'Booking Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow('Booking Number', widget.booking.bookingNumber),
                    const Divider(),
                    _buildDetailRow('Date', DateFormat('EEEE, MMMM d, yyyy').format(date)),
                    const Divider(),
                    _buildDetailRow('Time', '${widget.booking.startTime} - ${widget.booking.endTime}'),
                    const Divider(),
                    _buildDetailRow('Court', 'Court #${widget.booking.courtId}'),
                    const Divider(),
                    _buildDetailRow('Players', '${widget.booking.playerCount} players'),
                    if (widget.booking.notes != null) ...[
                      const Divider(),
                      _buildDetailRow('Notes', widget.booking.notes!),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Payment Details
            const Text(
              'Payment Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow('Court Fee', '\$${widget.booking.courtFee.toStringAsFixed(2)}'),
                    const Divider(),
                    _buildDetailRow('Equipment Fee', '\$${widget.booking.equipmentFee.toStringAsFixed(2)}'),
                    const Divider(),
                    _buildDetailRow('Total Amount', '\$${widget.booking.totalAmount.toStringAsFixed(2)}',
                      isBold: true),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Status'),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: widget.booking.paymentStatusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.booking.paymentStatus.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.booking.paymentStatusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Actions
            if (widget.booking.status == 'pending')
              CustomButton(
                text: 'Pay Now',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentsScreen(
                        amount: widget.booking.totalAmount,
                        bookingId: widget.booking.id,
                      ),
                    ),
                  );
                },
                icon: Icons.payment,
              ),
            
            if (widget.booking.status == 'pending')
              const SizedBox(height: 12),
            
            if (widget.booking.status == 'pending' || widget.booking.status == 'confirmed')
              CustomButton(
                text: 'Cancel Booking',
                onPressed: () => _cancelBooking(),
                isOutlined: true,
                icon: Icons.cancel,
                buttonColor: Colors.red,
              ),
            
            if (widget.booking.status == 'confirmed')
              const SizedBox(height: 12),
            
            if (widget.booking.status == 'confirmed')
              CustomButton(
                text: 'Reschedule',
                onPressed: () {
                  // Implement reschedule functionality
                },
                isOutlined: true,
                icon: Icons.date_range,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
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
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? const Color(0xFF2E7D32) : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'confirmed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'completed':
        return Icons.flag;
      default:
        return Icons.info;
    }
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case 'pending':
        return 'Awaiting payment confirmation';
      case 'confirmed':
        return 'Your booking is confirmed';
      case 'cancelled':
        return 'This booking has been cancelled';
      case 'completed':
        return 'This booking has been completed';
      default:
        return '';
    }
  }

  Future<void> _cancelBooking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel Booking'),
          content: const Text('Are you sure you want to cancel this booking?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      final success = await bookingProvider.cancelBooking(widget.booking.id);

      setState(() {
        _isLoading = false;
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to cancel booking'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}