import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/providers/court_provider.dart';
import 'package:pickleball_app/models/court.dart';
import 'package:pickleball_app/screens/courts/court_details_screen.dart';
import 'package:pickleball_app/widgets/custom_card.dart';
import 'package:pickleball_app/widgets/loading_widget.dart';
import 'package:pickleball_app/widgets/empty_state_widget.dart';

class CourtListScreen extends StatefulWidget {
  const CourtListScreen({super.key});

  @override
  State<CourtListScreen> createState() => _CourtListScreenState();
}

class _CourtListScreenState extends State<CourtListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  String _selectedSurface = 'all';
  bool _showFilters = false;

  final List<String> _filters = ['all', 'available', 'occupied', 'maintenance'];
  final List<String> _surfaces = ['all', 'Indoor', 'Outdoor', 'Hard', 'Clay'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pickleball Courts'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_showFilters ? 120 : 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name or code...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showFilters ? Icons.filter_list : Icons.filter_list_outlined,
                        color: _showFilters ? const Color(0xFF2E7D32) : null,
                      ),
                      onPressed: () {
                        setState(() {
                          _showFilters = !_showFilters;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                if (_showFilters) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        const Text('Status: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        ..._filters.map((filter) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(filter.toUpperCase()),
                                selected: _selectedFilter == filter,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedFilter = filter;
                                  });
                                },
                                backgroundColor: Colors.grey.shade100,
                                selectedColor: const Color(0xFF2E7D32).withOpacity(0.2),
                                labelStyle: TextStyle(
                                  color: _selectedFilter == filter
                                      ? const Color(0xFF2E7D32)
                                      : Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )),
                        const SizedBox(width: 8),
                        const Text('Surface: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        ..._surfaces.map((surface) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(surface),
                                selected: _selectedSurface == surface,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedSurface = surface;
                                  });
                                },
                                backgroundColor: Colors.grey.shade100,
                                selectedColor: const Color(0xFF2E7D32).withOpacity(0.2),
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: Consumer<CourtProvider>(
        builder: (context, courtProvider, child) {
          if (courtProvider.isLoading && courtProvider.courts.isEmpty) {
            return const LoadingWidget();
          }

          if (courtProvider.courts.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.sports_tennis,
              message: 'No courts available',
              subtitle: 'Check back later for court availability',
            );
          }

          List<Court> filteredCourts = courtProvider.courts;

          if (_selectedFilter != 'all') {
            filteredCourts = filteredCourts
                .where((court) => court.status == _selectedFilter)
                .toList();
          }

          if (_selectedSurface != 'all') {
            filteredCourts = filteredCourts
                .where((court) => court.surfaceType == _selectedSurface)
                .toList();
          }

          if (_searchController.text.isNotEmpty) {
            filteredCourts = filteredCourts
                .where((court) =>
                    court.name
                        .toLowerCase()
                        .contains(_searchController.text.toLowerCase()) ||
                    court.code
                        .toLowerCase()
                        .contains(_searchController.text.toLowerCase()))
                .toList();
          }

          if (filteredCourts.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.search_off,
              message: 'No courts found',
              subtitle: 'Try adjusting your filters',
            );
          }

          return RefreshIndicator(
            onRefresh: () => courtProvider.fetchCourts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredCourts.length,
              itemBuilder: (context, index) {
                final court = filteredCourts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: CourtCard(
                    court: court,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourtDetailsScreen(court: court),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class CourtCard extends StatelessWidget {
  final Court court;
  final VoidCallback onTap;

  const CourtCard({
    super.key,
    required this.court,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: CustomCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                color: Colors.grey.shade200,
                image: court.image != null
                    ? DecorationImage(
                        image: NetworkImage(court.image!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  if (court.image == null)
                    Center(
                      child: Icon(
                        Icons.sports_tennis,
                        size: 50,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: court.statusColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        court.statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          court.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          court.code,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.grid_view, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            court.surfaceType,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            'Max ${court.maxPlayers} players',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            '${court.openTime} - ${court.closeTime}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ...court.amenities.take(3).map((amenity) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                amenity,
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
                              ),
                            ),
                          )),
                      if (court.amenities.length > 3)
                        Text(
                          '+${court.amenities.length - 3}',
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hourly Rate',
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                          ),
                          Text(
                            '\$${court.hourlyRate.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: court.status == 'available' ? onTap : null,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(120, 40),
                        ),
                        child: Text(
                            court.status == 'available' ? 'Book Now' : 'View Details'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}