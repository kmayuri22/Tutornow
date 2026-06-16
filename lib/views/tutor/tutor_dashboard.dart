import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking_model.dart';
import '../../models/user_model.dart';
import '../shared/components.dart';
import '../../services/realtime_db_service.dart';
import '../../services/location_service.dart';
import 'verification_view.dart';
import 'earnings_view.dart';
import 'tutor_profile_view.dart';
import '../shared/chat_view.dart';
import '../shared/video_call_view.dart';
import '../auth/login_view.dart';

class TutorDashboard extends StatefulWidget {
  const TutorDashboard({Key? key}) : super(key: key);

  @override
  _TutorDashboardState createState() => _TutorDashboardState();
}

class _TutorDashboardState extends State<TutorDashboard> {
  final RealtimeDbService _dbService = RealtimeDbService();
  final LocationService _locationService = LocationService();
  
  int _currentIndex = 0;
  StreamSubscription<Position>? _gpsSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<BookingProvider>(context, listen: false).listenToBookings(user.uid, user.role);
        _evaluateLocationTracking();
      }
    });
  }

  // Handle GPS location updates when tutor has an "active" offline session
  void _evaluateLocationTracking() {
    final bookingProv = Provider.of<BookingProvider>(context, listen: false);
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final uid = authProv.currentUser?.uid;

    if (uid == null) return;

    // Check if there is an active, offline booking
    bool hasActiveOffline = bookingProv.tutorBookings.any(
      (b) => b.status == BookingStatus.active && !b.isOnline
    );

    if (hasActiveOffline && _gpsSubscription == null) {
      _gpsSubscription = _locationService.getLocationStream().listen((pos) {
        _dbService.updateTutorLocation(uid, pos.latitude, pos.longitude);
      });
    } else if (!hasActiveOffline && _gpsSubscription != null) {
      _gpsSubscription?.cancel();
      _gpsSubscription = null;
    }
  }

  @override
  void dispose() {
    _gpsSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);
    final bookingProv = Provider.of<BookingProvider>(context);

    if (auth.currentUser == null) {
      return const LoginView();
    }

    // Evaluate GPS tracking each time booking status changes
    _evaluateLocationTracking();

    final pages = [
      _buildHome(context, auth, bookingProv),
      const EarningsView(),
      const TutorProfileView(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: 'Earnings'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHome(BuildContext context, AuthProvider auth, BookingProvider bookingProv) {
    final theme = Theme.of(context);
    final user = auth.currentUser!;

    // Filter pending requests
    final pendingBookings = bookingProv.tutorBookings.where((b) => b.status == BookingStatus.pending).toList();
    final acceptedBookings = bookingProv.tutorBookings.where((b) => b.status != BookingStatus.pending && b.status != BookingStatus.rejected && b.status != BookingStatus.cancelled).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tutor Dashboard', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  Text(user.name, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              UserAvatar(imageUrl: user.avatarUrl, radius: 26, isVerified: user.isVerified),
            ],
          ),
          const SizedBox(height: 20),

          // Unverified Warn Banner
          if (!user.isVerified)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassCard(
                gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.1), Colors.orange.withOpacity(0.05)]),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('Verification Pending', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Admin must verify your qualification files before students can search or book you.', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const VerificationView()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('Upload Documents', style: TextStyle(fontSize: 12, color: Colors.white)),
                    )
                  ],
                ),
              ),
            ),

          // Online status switch (Only if verified)
          if (user.isVerified)
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Online & Available', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        user.isAvailable ? 'Students can book instant match sessions' : 'Offline / Unavailable',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      )
                    ],
                  ),
                  Switch(
                    value: user.isAvailable,
                    onChanged: (val) async {
                      await auth.toggleAvailability(val);
                    },
                    activeColor: theme.colorScheme.primary,
                  )
                ],
              ),
            ),
          const SizedBox(height: 24),

          // Pending match requests (Pop modal alerts simulation)
          if (pendingBookings.isNotEmpty) ...[
            Text('Booking Requests (${pendingBookings.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pendingBookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final booking = pendingBookings[idx];
                return GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(booking.subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('\$${booking.totalAmount.toStringAsFixed(2)}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Student: ${booking.studentName}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('Format: ${booking.isOnline ? 'Online Video Call' : 'Offline In-Person'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => bookingProv.rejectBooking(booking.bookingId),
                              child: const Text('Reject', style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => bookingProv.acceptBooking(booking.bookingId),
                              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary),
                              child: const Text('Accept', style: TextStyle(color: Colors.white)),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],

          // Active and Completed Bookings
          Text('Ongoing & Scheduled', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          acceptedBookings.isEmpty
              ? GlassCard(
                  child: const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text('No active scheduled classes found.'),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: acceptedBookings.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, idx) {
                    final booking = acceptedBookings[idx];
                    return _buildActiveBookingItem(context, booking, bookingProv);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildActiveBookingItem(BuildContext context, BookingModel booking, BookingProvider provider) {
    final theme = Theme.of(context);
    
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(booking.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
          const SizedBox(height: 6),
          Text('Student: ${booking.studentName}', style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 12),
          
          Row(
            children: [
              // Chat
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatView(roomId: booking.bookingId, otherUserName: booking.studentName),
                      ),
                    );
                  },
                  child: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 8),

              // Start / Complete Session Action
              if (booking.status == BookingStatus.accepted)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => provider.startSession(booking.bookingId),
                    style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary),
                    child: const Text('Start Class', style: TextStyle(color: Colors.white)),
                  ),
                ),

              if (booking.status == BookingStatus.active)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (booking.isOnline) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VideoCallView(callId: booking.meetingRoomId, isCaller: false),
                          ),
                        );
                      } else {
                        // For offline, show complete dialog
                        provider.completeSession(booking.bookingId);
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: Text(booking.isOnline ? 'Join Call' : 'Complete', style: const TextStyle(color: Colors.white)),
                  ),
                ),
            ],
          ),

          // If session is online call and active, allow completing it directly on dashboard too
          if (booking.status == BookingStatus.active && booking.isOnline) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => provider.completeSession(booking.bookingId),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.green)),
                child: const Text('Mark Complete', style: TextStyle(color: Colors.green)),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
