class ReviewModel {
  final String reviewId;
  final String bookingId;
  final String studentId;
  final String studentName;
  final String tutorId;
  final double rating;
  final String comment;
  final DateTime timestamp;

  ReviewModel({
    required this.reviewId,
    required this.bookingId,
    required this.studentId,
    required this.studentName,
    required this.tutorId,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String id) {
    return ReviewModel(
      reviewId: id,
      bookingId: map['bookingId'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      tutorId: map['tutorId'] ?? '',
      rating: map['rating'] != null ? (map['rating'] as num).toDouble() : 0.0,
      comment: map['comment'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'studentId': studentId,
      'studentName': studentName,
      'tutorId': tutorId,
      'rating': rating,
      'comment': comment,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
