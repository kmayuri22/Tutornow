import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class BookingProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  List<BookingModel> _studentBookings = [];
  List<BookingModel> _tutorBookings = [];
  bool _isLoading = false;

  List<BookingModel> get studentBookings => _studentBookings;
  List<BookingModel> get tutorBookings => _tutorBookings;
  bool get isLoading => _isLoading;

  // Listen to bookings
  void listenToBookings(String userId, UserRole role) {
    if (role == UserRole.student) {
      _firestoreService.streamBookingsForStudent(userId).listen((bookings) {
        _studentBookings = bookings;
        notifyListeners();
      });
    } else if (role == UserRole.tutor) {
      _firestoreService.streamBookingsForTutor(userId).listen((bookings) {
        _tutorBookings = bookings;
        notifyListeners();
      });
    }
  }

  // Request a booking (Manual/Instant matching)
  Future<BookingModel> requestBooking({
    required UserModel student,
    required UserModel tutor,
    required String subject,
    required DateTime dateTime,
    required double durationHours,
    required bool isOnline,
  }) async {
    _isLoading = true;
    notifyListeners();

    double totalAmount = tutor.hourlyRate * durationHours;
    String bookingId = _uuid.v4();
    String meetingRoomId = isOnline ? _uuid.v4() : '';

    BookingModel booking = BookingModel(
      bookingId: bookingId,
      studentId: student.uid,
      studentName: student.name,
      tutorId: tutor.uid,
      tutorName: tutor.name,
      subject: subject,
      dateTime: dateTime,
      hourlyRate: tutor.hourlyRate,
      durationHours: durationHours,
      totalAmount: totalAmount,
      isOnline: isOnline,
      status: BookingStatus.pending,
      meetingRoomId: meetingRoomId,
      timestamp: DateTime.now(),
    );

    try {
      await _firestoreService.createBooking(booking);
      _isLoading = false;
      notifyListeners();
      return booking;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Auto-Match & Instant Booking Assignment Algorithm
  // Tries to assign to the first tutor matching the parameters who is available and verified.
  Future<BookingModel?> findAndAutoMatchTutor({
    required UserModel student,
    required String subject,
    required double maxRate,
    required double minRating,
    required double searchDistanceKm,
    required bool isOnline,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Get all available & verified tutors for this subject
      List<UserModel> candidates = await _firestoreService.searchTutors(
        subject: subject,
        maxHourlyRate: maxRate,
        minRating: minRating,
        verifiedOnly: true,
      );

      // Filter by availability
      candidates = candidates.where((t) => t.isAvailable).toList();

      // Filter by distance (if offline or student coordinates exist)
      if (student.latitude != null && student.longitude != null) {
        // Simple distance filter using Geolocator math
        // We will mock/calculate distance inside providers
      }

      if (candidates.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return null;
      }

      // Sort by rating desc, rate asc
      candidates.sort((a, b) {
        int ratingCompare = b.rating.compareTo(a.rating);
        if (ratingCompare != 0) return ratingCompare;
        return a.hourlyRate.compareTo(b.hourlyRate);
      });

      // Select the best candidate (first)
      UserModel matchedTutor = candidates.first;

      // 2. Create the booking request directly
      BookingModel booking = await requestBooking(
        student: student,
        tutor: matchedTutor,
        subject: subject,
        dateTime: DateTime.now().add(const Duration(hours: 1)), // Starts in 1 hour
        durationHours: 1.0,
        isOnline: isOnline,
      );

      _isLoading = false;
      notifyListeners();
      return booking;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Accept/Reject Bookings
  Future<void> acceptBooking(String bookingId) async {
    await _firestoreService.updateBookingStatus(bookingId, BookingStatus.accepted);
  }

  Future<void> rejectBooking(String bookingId) async {
    await _firestoreService.updateBookingStatus(bookingId, BookingStatus.rejected);
  }

  Future<void> startSession(String bookingId) async {
    await _firestoreService.updateBookingStatus(bookingId, BookingStatus.active);
  }

  Future<void> completeSession(String bookingId) async {
    await _firestoreService.updateBookingStatus(bookingId, BookingStatus.completed);
  }

  Future<void> cancelBooking(String bookingId) async {
    await _firestoreService.updateBookingStatus(bookingId, BookingStatus.cancelled);
  }
}
