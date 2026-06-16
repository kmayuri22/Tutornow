import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/review_model.dart';
import '../../services/firestore_service.dart';
import '../shared/components.dart';
import 'booking_request_view.dart';

class TutorDetailView extends StatelessWidget {
  final UserModel tutor;
  final FirestoreService _firestoreService = FirestoreService();

  TutorDetailView({Key? key, required this.tutor}) : super(key: key);

  @override
  Widget build(context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(tutor.name),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              // Profile Header
              GlassCard(
                child: Row(
                  children: [
                    UserAvatar(imageUrl: tutor.avatarUrl, radius: 36, isVerified: tutor.isVerified),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tutor.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            tutor.subjects.join(', '),
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              RatingBar(rating: tutor.rating),
                              const SizedBox(width: 6),
                              Text(
                                '${tutor.rating.toStringAsFixed(1)} (${tutor.reviewCount} reviews)',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Bio
              Text('About Me', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GlassCard(
                child: Text(
                  tutor.bio.isNotEmpty ? tutor.bio : "No biography provided by tutor.",
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
              const SizedBox(height: 20),

              // Experience & Rates Stats Grid
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.history_edu, color: Colors.indigo, size: 28),
                          const SizedBox(height: 8),
                          const Text('Experience', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text('${tutor.experienceYears} Years', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.monetization_on, color: Colors.indigo, size: 28),
                          const SizedBox(height: 8),
                          const Text('Hourly Rate', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text('\$${tutor.hourlyRate.toStringAsFixed(0)}/hr', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // Reviews list header
              Text('Student Reviews', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              // Reviews Stream
              StreamBuilder<List<ReviewModel>>(
                stream: _firestoreService.streamReviewsForTutor(tutor.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final reviews = snapshot.data ?? [];
                  if (reviews.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('No reviews yet. Be the first to book and leave a review!'),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final review = reviews[idx];
                      return GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(review.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                RatingBar(rating: review.rating, size: 12),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(review.comment, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      );
                    },
                  );
                },
              )
            ],
          ),
          
          // Sticky Bottom Booking Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
              ),
              child: GradientButton(
                text: 'Book Session Now',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingRequestView(tutor: tutor),
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
