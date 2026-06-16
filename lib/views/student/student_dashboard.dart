import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking_model.dart';
import '../shared/components.dart';
import 'tutor_search_view.dart';
import 'student_profile_view.dart';
import '../shared/chat_view.dart';
import '../shared/video_call_view.dart';
import 'live_tracking_view.dart';
import '../auth/login_view.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<BookingProvider>(context, listen: false).listenToBookings(user.uid, user.role);
      }
    });
  }

  void _onEmergencyRequest() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final bookingProv = Provider.of<BookingProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Emergency Tutor Match'),
        content: const Text('We will automatically match you with the highest-rated, verified tutor matching your location details and subject criteria.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Searching for a tutor...')));
              
              BookingModel? booking = await bookingProv.findAndAutoMatchTutor(
                student: auth.currentUser!,
                subject: 'Mathematics',
                maxRate: 50.0,
                minRating: 4.0,
                searchDistanceKm: 15.0,
                isOnline: true,
              );
              
              if (booking != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Matched with Tutor: ${booking.tutorName}! booking status pending.')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No matching available tutors found at this time.')),
                );
              }
            },
            child: const Text('Find Match'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(key) {
    final theme = Theme.of(key);
    final auth = Provider.of<AuthProvider>(key);
    final bookingProv = Provider.of<BookingProvider>(key);

    if (auth.currentUser == null) {
      return const LoginView();
    }

    final pages = [
      _buildHome(key, auth, bookingProv),
      const TutorSearchView(),
      const StudentProfileView(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _onEmergencyRequest,
              label: const Text('Emergency Match', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.bolt, color: Colors.white),
              backgroundColor: Colors.amber[800],
            )
          : null,
    );
  }

  Widget _buildHome(BuildContext context, AuthProvider auth, BookingProvider bookingProv) {
    final theme = Theme.of(context);
    final user = auth.currentUser!;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Greeting & Profile Photo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  Text(
                    user.name,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              UserAvatar(imageUrl: user.avatarUrl, radius: 26),
            ],
          ),
          const SizedBox(height: 24),

          // Learning Progress Widget
          GlassCard(
            gradient: const LinearGradient(
              colors: [Color(0xFF3F51B5), Color(0xFF00155E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Learning Progress Tracker',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '12 Hours Scheduled this month',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: 0.6,
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.analytics, color: Colors.white, size: 28),
                )
              ],
            ),
          ),
          const SizedBox(height: 28),

          // AI Tutor Recommendations Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI Recommended Tutors',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                'See All',
                style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
              )
            ],
          ),
          const SizedBox(height: 12),

          // AI Recommendations Cards Horizontal Slider
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildRecCard(context, 'Dr. Aris Vance', 'Ph.D. Physics', 4.9, 'Physics, Algebra', 'https://api.dicebear.com/7.x/adventurer/svg?seed=aris'),
                _buildRecCard(context, 'Samantha Lee', 'M.Sc. Mathematics', 4.8, 'Calculus, Trigonometry', 'https://api.dicebear.com/7.x/adventurer/svg?seed=samantha'),
                _buildRecCard(context, 'Michael K.', 'Senior Software Engineer', 4.7, 'Python, Dart, Javascript', 'https://api.dicebear.com/7.x/adventurer/svg?seed=michael'),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Active Sessions Header
          Text(
            'Your Booking Sessions',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Bookings List
          bookingProv.studentBookings.isEmpty
              ? GlassCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          Icon(Icons.calendar_today, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 12),
                          const Text('No bookings found. Search tutors above to start.'),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: bookingProv.studentBookings.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, idx) {
                    final booking = bookingProv.studentBookings[idx];
                    return _buildBookingItem(context, booking, bookingProv);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildRecCard(BuildContext context, String name, String qualification, double rating, String topics, String avatar) {
    final theme = Theme.of(context);
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatar(imageUrl: avatar, radius: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleMedium?.copyWith(fontSize: 14), overflow: TextOverflow.ellipsis),
                      Text(qualification, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(topics, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(rating.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const TutorSearchView()));
                  },
                  child: const Text('View Profile', style: TextStyle(fontSize: 12)),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBookingItem(BuildContext context, BookingModel booking, BookingProvider provider) {
    final theme = Theme.of(context);
    Color statusColor = Colors.orange;
    if (booking.status == BookingStatus.accepted) statusColor = Colors.blue;
    if (booking.status == BookingStatus.active) statusColor = Colors.green;
    if (booking.status == BookingStatus.completed) statusColor = Colors.grey;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.subject,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text('Tutor: ${booking.tutorName}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                '${booking.dateTime.hour}:${booking.dateTime.minute.toString().padLeft(2, '0')} - Duration: ${booking.durationHours} hrs',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Chat Option
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatView(
                          roomId: booking.bookingId,
                          otherUserName: booking.tutorName,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Chat', style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Conditional Action: Live Track (for offline) or Call (for online)
              if (booking.status == BookingStatus.active || booking.status == BookingStatus.accepted)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (booking.isOnline) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VideoCallView(
                              callId: booking.meetingRoomId,
                              isCaller: true,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveTrackingView(
                              tutorId: booking.tutorId,
                              tutorName: booking.tutorName,
                            ),
                          ),
                        );
                      }
                    },
                    icon: Icon(booking.isOnline ? Icons.video_call : Icons.map_outlined, size: 16),
                    label: Text(booking.isOnline ? 'Join Call' : 'Track Tutor', style: const TextStyle(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
            ],
          )
        ],
      ),
    );
  }
}
