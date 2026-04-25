import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/models/court.dart';
import 'package:pickleball_app/providers/booking_provider.dart';
import 'package:pickleball_app/providers/equipment_provider.dart';
import 'package:pickleball_app/widgets/custom_button.dart';
import 'package:pickleball_app/widgets/loading_widget.dart';
import 'package:pickleball_app/screens/payments/payments_screen.dart';

class BookingScreen extends StatefulWidget {
  final Court court;

  const BookingScreen({super.key, required this.court});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  int _playerCount = 2;
  String? _notes;
  final List<Map<String, dynamic>> _selectedEquipment = [];
  bool _isLoading = false;

  final List<int> _playerOptions = [2, 4, 6, 8];

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && picked != _startTime) {
      setState(() {
        _startTime = picked;
        // Auto-set end time to 1 hour later
        final newHour = picked.hour + 1;
        _endTime = TimeOfDay(
          hour: newHour > 23 ? 23 : newHour,
          minute: picked.minute,
        );
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null && picked != _endTime) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  double _calculateTotal() {
    final duration = _endTime.hour - _startTime.hour;
    final courtFee = (duration > 0 ? duration : 0) * widget.court.hourlyRate;
    final equipmentFee = _selectedEquipment.fold<double>(
      0,
      (sum, item) => sum + ((item['rate'] as double) * (item['quantity'] as int)),
    );
    return courtFee + equipmentFee;
  }

  Future<void> _createBooking() async {
    setState(() {
      _isLoading = true;
    });

    final bookingData = {
      'court_id': widget.court.id,
      'booking_date': DateFormat('yyyy-MM-dd').format(_selectedDate),
      'start_time': _startTime.format(context),
      'end_time': _endTime.format(context),
      'player_count': _playerCount,
      'notes': _notes,
      'equipment': _selectedEquipment,
    };

    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final success = await bookingProvider.createBooking(bookingData);

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentsScreen(
            amount: _calculateTotal(),
            bookingId: bookingProvider.currentBooking?.id,
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to create booking. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Court'),
        backgroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Court Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.sports_tennis,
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
                                  widget.court.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${widget.court.surfaceType} • \$${widget.court.hourlyRate}/hour',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Booking Form
                  const Text(
                    'Booking Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Date'),
                    subtitle: Text(DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _selectDate,
                  ),
                  const Divider(),

                  // Start Time
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Start Time'),
                    subtitle: Text(_startTime.format(context)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _selectStartTime,
                  ),
                  const Divider(),

                  // End Time
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('End Time'),
                    subtitle: Text(_endTime.format(context)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _selectEndTime,
                  ),
                  const Divider(),

                  // Player Count
                  ListTile(
                    leading: const Icon(Icons.people),
                    title: const Text('Number of Players'),
                    trailing: DropdownButton<int>(
                      value: _playerCount,
                      items: _playerOptions.map((count) {
                        return DropdownMenuItem(
                          value: count,
                          child: Text('$count players'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _playerCount = value!;
                        });
                      },
                    ),
                  ),
                  const Divider(),

                  // Equipment Rental Section
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Equipment Rental',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _showEquipmentDialog,
                        child: const Text('Add Equipment'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_selectedEquipment.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.shopping_bag_outlined, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'No equipment selected',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._selectedEquipment.map((item) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.sports_tennis),
                            title: Text(item['name'] as String),
                            subtitle: Text('\$${item['rate']} x ${item['quantity']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _selectedEquipment.remove(item);
                                });
                              },
                            ),
                          ),
                        )),
                  const Divider(),

                  // Notes
                  TextFormField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      hintText: 'Any special requests or requirements?',
                      alignLabelWithHint: true,
                    ),
                    onChanged: (value) {
                      _notes = value;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Price Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Court Fee'),
                            Text(
                              '\$${(widget.court.hourlyRate * (_endTime.hour - _startTime.hour > 0 ? _endTime.hour - _startTime.hour : 0)).toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Equipment Fee'),
                            Text(
                              '\$${_selectedEquipment.fold<double>(0, (sum, item) => sum + ((item['rate'] as double) * (item['quantity'] as int))).toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${_calculateTotal().toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Proceed to Payment',
                    onPressed: _createBooking,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  void _showEquipmentDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<EquipmentProvider>(
          builder: (context, equipmentProvider, child) {
            if (equipmentProvider.isLoading) {
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            return StatefulBuilder(
              builder: (context, setModalState) {
                return DraggableScrollableSheet(
                  initialChildSize: 0.7,
                  minChildSize: 0.5,
                  maxChildSize: 0.9,
                  expand: false,
                  builder: (context, scrollController) {
                    return Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Text(
                            'Select Equipment',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: equipmentProvider.equipment.length,
                            itemBuilder: (context, index) {
                              final equipment = equipmentProvider.equipment[index];
                              final existingIndex = _selectedEquipment.indexWhere(
                                (item) => item['id'] == equipment.id,
                              );
                              final quantity = existingIndex >= 0
                                  ? _selectedEquipment[existingIndex]['quantity'] as int
                                  : 0;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.sports_tennis,
                                          color: Color(0xFF2E7D32),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              equipment.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '\$${equipment.rentalRate}/hour',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove),
                                            onPressed: quantity > 0
                                                ? () {
                                                    setModalState(() {
                                                      setState(() {
                                                        if (quantity == 1) {
                                                          _selectedEquipment.removeWhere(
                                                            (item) => item['id'] == equipment.id,
                                                          );
                                                        } else {
                                                          _selectedEquipment[existingIndex]['quantity'] = quantity - 1;
                                                        }
                                                      });
                                                    });
                                                  }
                                                : null,
                                          ),
                                          Text(
                                            quantity.toString(),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add),
                                            onPressed: quantity < equipment.availableQuantity
                                                ? () {
                                                    setModalState(() {
                                                      setState(() {
                                                        if (quantity == 0) {
                                                          _selectedEquipment.add({
                                                            'id': equipment.id,
                                                            'name': equipment.name,
                                                            'rate': equipment.rentalRate,
                                                            'quantity': 1,
                                                          });
                                                        } else {
                                                          _selectedEquipment[existingIndex]['quantity'] = quantity + 1;
                                                        }
                                                      });
                                                    });
                                                  }
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: CustomButton(
                            text: 'Done',
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}