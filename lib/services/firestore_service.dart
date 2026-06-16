import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/payment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Update User Profile
  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  // Stream single user details (live updates)
  Stream<UserModel?> streamUserDetails(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  // Get Tutors matching filters
  Future<List<UserModel>> searchTutors({
    String? subject,
    double? maxHourlyRate,
    double? minRating,
    bool verifiedOnly = true,
  }) async {
    try {
      Query query = _db.collection('users').where('role', isEqualTo: 'tutor');

      if (verifiedOnly) {
        query = query.where('isVerified', isEqualTo: true);
      }

      QuerySnapshot snapshot = await query.get();
      List<UserModel> tutors = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Client side filtering for complex criteria
      if (subject != null && subject.isNotEmpty) {
        tutors = tutors.where((tutor) => 
          tutor.subjects.any((s) => s.toLowerCase().contains(subject.toLowerCase()))
        ).toList();
      }

      if (maxHourlyRate != null) {
        tutors = tutors.where((tutor) => tutor.hourlyRate <= maxHourlyRate).toList();
      }

      if (minRating != null) {
        tutors = tutors.where((tutor) => tutor.rating >= minRating).toList();
      }

      return tutors;
    } catch (e) {
      print("Error searching tutors: $e");
      return [];
    }
  }

  // Bookings CRUD
  Future<void> createBooking(BookingModel booking) async {
    await _db.collection('bookings').doc(booking.bookingId).set(booking.toMap());
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    await _db.collection('bookings').doc(bookingId).update({'status': status.name});
  }

  Future<void> updateBookingMeetingRoom(String bookingId, String roomId) async {
    await _db.collection('bookings').doc(bookingId).update({'meetingRoomId': roomId});
  }

  Stream<List<BookingModel>> streamBookingsForStudent(String studentId) {
    return _db.collection('bookings')
        .where('studentId', isEqualTo: studentId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<BookingModel>> streamBookingsForTutor(String tutorId) {
    return _db.collection('bookings')
        .where('tutorId', isEqualTo: tutorId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Reviews
  Future<void> addReview(ReviewModel review) async {
    await _db.collection('reviews').doc(review.reviewId).set(review.toMap());
    
    // Recalculate average rating for Tutor
    DocumentReference tutorRef = _db.collection('users').doc(review.tutorId);
    
    _db.runTransaction((transaction) async {
      DocumentSnapshot tutorSnap = await transaction.get(tutorRef);
      if (tutorSnap.exists) {
        double currentRating = tutorSnap.get('rating')?.toDouble() ?? 0.0;
        int currentCount = tutorSnap.get('reviewCount')?.toInt() ?? 0;
        
        int newCount = currentCount + 1;
        double newRating = ((currentRating * currentCount) + review.rating) / newCount;
        
        transaction.update(tutorRef, {
          'rating': newRating,
          'reviewCount': newCount,
        });
      }
    });
  }

  Stream<List<ReviewModel>> streamReviewsForTutor(String tutorId) {
    return _db.collection('reviews')
        .where('tutorId', isEqualTo: tutorId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Payments
  Future<void> recordPayment(PaymentModel payment) async {
    await _db.collection('payments').doc(payment.paymentId).set(payment.toMap());
  }

  Stream<List<PaymentModel>> streamPaymentsForTutor(String tutorId) {
    return _db.collection('payments')
        .where('tutorId', isEqualTo: tutorId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Admin Tools
  Stream<List<UserModel>> streamPendingTutors() {
    return _db.collection('users')
        .where('role', isEqualTo: 'tutor')
        .where('isVerified', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> verifyTutor(String tutorId, bool approve) async {
    if (approve) {
      await _db.collection('users').doc(tutorId).update({'isVerified': true});
    } else {
      // Rejecting deletes document verification or deletes user/resets verification docs
      await _db.collection('users').doc(tutorId).update({
        'isVerified': false,
        'verificationDocsUrl': '',
      });
    }
  }

  Future<Map<String, dynamic>> getAdminAnalytics() async {
    try {
      QuerySnapshot usersSnap = await _db.collection('users').get();
      QuerySnapshot bookingsSnap = await _db.collection('bookings').get();
      QuerySnapshot paymentsSnap = await _db.collection('payments').get();

      int studentsCount = usersSnap.docs.where((d) => d.get('role') == 'student').length;
      int tutorsCount = usersSnap.docs.where((d) => d.get('role') == 'tutor').length;
      int pendingTutors = usersSnap.docs.where((d) => d.get('role') == 'tutor' && d.get('isVerified') == false).length;

      double totalRevenue = 0.0;
      for (var doc in paymentsSnap.docs) {
        if (doc.get('status') == 'success') {
          totalRevenue += (doc.get('amount') as num).toDouble();
        }
      }

      return {
        'totalStudents': studentsCount,
        'totalTutors': tutorsCount,
        'pendingTutors': pendingTutors,
        'totalBookings': bookingsSnap.docs.length,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      print("Error calculating analytics: $e");
      return {
        'totalStudents': 0,
        'totalTutors': 0,
        'pendingTutors': 0,
        'totalBookings': 0,
        'totalRevenue': 0.0,
      };
    }
  }
}
