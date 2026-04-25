import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/models/court.dart';
import 'package:pickleball_app/models/queue.dart';
import 'package:pickleball_app/providers/auth_provider.dart';
import 'package:pickleball_app/providers/queue_provider.dart';
import 'package:pickleball_app/providers/court_provider.dart';
import 'package:pickleball_app/widgets/custom_card.dart';
import 'package:pickleball_app/widgets/custom_button.dart';
import 'package:pickleball_app/widgets/loading_widget.dart';
import 'package:pickleball_app/widgets/empty_state_widget.dart';

class QueueScreen extends StatefulWidget {
  final Court? initialCourt;

  const QueueScreen({super.key, this.initialCourt});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  Court? _selectedCourt;
  int _partySize = 2;
  TimeOfDay? _preferredStartTime;
  int _preferredDuration = 1;

  final List<int> _partySizes = [1, 2, 3, 4, 5, 6, 7, 8];
  final List<int> _durations = [1, 2, 3, 4];

  @override
  void initState() {
    super.initState();
    _selectedCourt = widget.initialCourt;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<QueueProvider>(context, listen: false)
                  .fetchQueueEntries();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Court Selector
          SizedBox(
            height: 80,
            child: Consumer<CourtProvider>(
              builder: (context, courtProvider, child) {
                if (courtProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: courtProvider.courts.length,
                  itemBuilder: (context, index) {
                    final court = courtProvider.courts[index];
                    final isSelected = _selectedCourt?.id == court.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCourt = court;
                        });
                        Provider.of<QueueProvider>(context, listen: false)
                            .fetchQueueEntries(courtId: court.id);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2E7D32)
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            court.name,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Join Queue Button
          if (_selectedCourt != null && _selectedCourt!.status == 'available')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: CustomButton(
                text: 'Join Queue for ${_selectedCourt!.name}',
                onPressed: _showJoinQueueDialog,
                icon: Icons.queue,
              ),
            ),

          // Queue List
          Expanded(
            child: Consumer<QueueProvider>(
              builder: (context, queueProvider, child) {
                if (queueProvider.isLoading && queueProvider.queueEntries.isEmpty) {
                  return const LoadingWidget();
                }

                if (queueProvider.queueEntries.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.queue,
                    message: 'No one in queue',
                    subtitle: 'Be the first to join!',
                  );
                }

                final currentUserId =
                    Provider.of<AuthProvider>(context, listen: false).user?.id;

                return RefreshIndicator(
                  onRefresh: () => queueProvider.fetchQueueEntries(
                    courtId: _selectedCourt?.id,
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: queueProvider.queueEntries.length,
                    itemBuilder: (context, index) {
                      final queueEntry = queueProvider.queueEntries[index];
                      final isUserQueue = queueEntry.userId == currentUserId;
                      return _buildQueueCard(queueEntry, index + 1, isUserQueue);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueCard(QueueEntry entry, int position, bool isUserQueue) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: isUserQueue
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2E7D32).withOpacity(0.05),
                    const Color(0xFF2E7D32).withOpacity(0.1),
                  ],
                )
              : null,
        ),
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isUserQueue
                  ? const Color(0xFF2E7D32).withOpacity(0.2)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                position.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isUserQueue
                      ? const Color(0xFF2E7D32)
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ),
          title: Text(
            isUserQueue ? 'You (Position $position)' : 'Player ${entry.userId}',
            style: TextStyle(
              fontWeight: isUserQueue ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text('Party Size: ${entry.partySize} players'),
              if (entry.preferredStartTime != null)
                Text('Preferred: ${entry.preferredStartTime}'),
              Text('Duration: ${entry.preferredDuration} hour(s)'),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: entry.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    color: entry.statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isUserQueue && entry.status == 'waiting') ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => _cancelQueue(entry.id),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(60, 28),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showJoinQueueDialog() {
    // Reset to current values
    int localPartySize = _partySize;
    TimeOfDay? localPreferredStartTime = _preferredStartTime;
    int localPreferredDuration = _preferredDuration;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Join Queue'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: localPartySize,
                    decoration: const InputDecoration(
                      labelText: 'Party Size',
                      border: OutlineInputBorder(),
                    ),
                    items: _partySizes.map((size) {
                      return DropdownMenuItem(
                        value: size,
                        child: Text('$size players'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        localPartySize = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Preferred Start Time'),
                    subtitle: Text(localPreferredStartTime != null
                        ? localPreferredStartTime!.format(context)
                        : 'Not specified'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setDialogState(() {
                          localPreferredStartTime = time;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: localPreferredDuration,
                    decoration: const InputDecoration(
                      labelText: 'Preferred Duration',
                      border: OutlineInputBorder(),
                    ),
                    items: _durations.map((duration) {
                      return DropdownMenuItem(
                        value: duration,
                        child: Text('$duration hour(s)'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        localPreferredDuration = value!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    setState(() {
                      _partySize = localPartySize;
                      _preferredStartTime = localPreferredStartTime;
                      _preferredDuration = localPreferredDuration;
                    });
                    Navigator.pop(context);
                    await _joinQueue();
                  },
                  child: const Text('Join Queue'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _joinQueue() async {
    if (_selectedCourt == null) return;

    final queueProvider = Provider.of<QueueProvider>(context, listen: false);
    final preferredTimeStr = _preferredStartTime != null
        ? _preferredStartTime!.format(context)
        : null;

    final success = await queueProvider.joinQueue(
      courtId: _selectedCourt!.id,
      partySize: _partySize,
      preferredStartTime: preferredTimeStr,
      preferredDuration: _preferredDuration,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully joined the queue!'),
          backgroundColor: Colors.green,
        ),
      );
      await queueProvider.fetchQueueEntries(courtId: _selectedCourt?.id);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to join queue. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _cancelQueue(int queueId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel Queue'),
          content: const Text(
              'Are you sure you want to cancel your queue position?'),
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
      final queueProvider = Provider.of<QueueProvider>(context, listen: false);
      final success = await queueProvider.cancelQueue(queueId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Queue cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
        await queueProvider.fetchQueueEntries(courtId: _selectedCourt?.id);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to cancel queue'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}