import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../shared/components.dart';
import 'tutor_detail_view.dart';

class TutorSearchView extends StatefulWidget {
  const TutorSearchView({Key? key}) : super(key: key);

  @override
  _TutorSearchViewState createState() => _TutorSearchViewState();
}

class _TutorSearchViewState extends State<TutorSearchView> {
  final FirestoreService _firestoreService = FirestoreService();
  final _searchController = TextEditingController();
  
  double _maxRate = 100.0;
  double _minRating = 0.0;
  List<UserModel> _tutors = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchTutors();
  }

  void _fetchTutors() async {
    setState(() => _isLoading = true);
    try {
      List<UserModel> results = await _firestoreService.searchTutors(
        subject: _searchController.text.trim(),
        maxHourlyRate: _maxRate,
        minRating: _minRating > 0 ? _minRating : null,
        verifiedOnly: true,
      );
      setState(() => _tutors = results);
    } catch (e) {
      print("Error fetching tutors: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(key) {
    final theme = Theme.of(key);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Tutors'),
      ),
      body: Column(
        children: [
          // Filter section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                // Search Input
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by subject (e.g. Physics, Math)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: () => _showFilterSheet(key),
                    ),
                  ),
                  onSubmitted: (_) => _fetchTutors(),
                ),
              ],
            ),
          ),
          
          // Tutor List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tutors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_search, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            const Text('No verified tutors found matching filters.'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _tutors.length,
                        itemBuilder: (ctx, idx) {
                          final tutor = _tutors[idx];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => TutorDetailView(tutor: tutor)),
                                );
                              },
                              child: GlassCard(
                                child: Row(
                                  children: [
                                    UserAvatar(imageUrl: tutor.avatarUrl, radius: 28, isVerified: tutor.isVerified),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                tutor.name,
                                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                '\$${tutor.hourlyRate.toStringAsFixed(0)}/hr',
                                                style: TextStyle(
                                                  color: theme.colorScheme.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              )
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            tutor.subjects.join(', '),
                                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              RatingBar(rating: tutor.rating, size: 14),
                                              const SizedBox(width: 6),
                                              Text(
                                                '${tutor.rating.toStringAsFixed(1)} (${tutor.reviewCount} reviews)',
                                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                                              ),
                                              const Spacer(),
                                              // Available tag
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: tutor.isAvailable 
                                                      ? Colors.green.withOpacity(0.1) 
                                                      : Colors.grey.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  tutor.isAvailable ? 'AVAILABLE' : 'OFFLINE',
                                                  style: TextStyle(
                                                    color: tutor.isAvailable ? Colors.green : Colors.grey,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          )
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Text('Max Hourly Rate: \$${_maxRate.toStringAsFixed(0)}'),
                  Slider(
                    value: _maxRate,
                    min: 10,
                    max: 150,
                    divisions: 14,
                    label: '\$${_maxRate.toStringAsFixed(0)}',
                    onChanged: (val) {
                      setSheetState(() => _maxRate = val);
                      setState(() => _maxRate = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text('Min Rating: ${_minRating == 0 ? 'Any' : _minRating.toStringAsFixed(1)} Stars'),
                  Slider(
                    value: _minRating,
                    min: 0,
                    max: 5,
                    divisions: 5,
                    label: _minRating.toStringAsFixed(0),
                    onChanged: (val) {
                      setSheetState(() => _minRating = val);
                      setState(() => _minRating = val);
                    },
                  ),
                  const SizedBox(height: 24),
                  GradientButton(
                    text: 'Apply Filters',
                    onPressed: () {
                      Navigator.pop(ctx);
                      _fetchTutors();
                    },
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
