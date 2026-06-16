enum BookingStatus { pending, accepted, rejected, active, completed, cancelled }

class BookingModel {
  final String bookingId;
  final String studentId;
  final String studentName;
  final String tutorId;
  final String tutorName;
  final String subject;
  final DateTime dateTime;
  final double hourlyRate;
  final double durationHours;
  final double totalAmount;
  final bool isOnline; // true = online video call, false = in-person
  final BookingStatus status;
  final String meetingRoomId;
  final DateTime timestamp;

  BookingModel({
    required this.bookingId,
    required this.studentId,
    required this.studentName,
    required this.tutorId,
    required this.tutorName,
    required this.subject,
    required this.dateTime,
    required this.hourlyRate,
    required this.durationHours,
    required this.totalAmount,
    required this.isOnline,
    required this.status,
    required this.meetingRoomId,
    required this.timestamp,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    BookingStatus parsedStatus = BookingStatus.pending;
    for (var value in BookingStatus.values) {
      if (value.name == map['status']) {
        parsedStatus = value;
        break;
      }
    }

    return BookingModel(
      bookingId: id,
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      tutorId: map['tutorId'] ?? '',
      tutorName: map['tutorName'] ?? '',
      subject: map['subject'] ?? '',
      dateTime: DateTime.tryParse(map['dateTime'] ?? '') ?? DateTime.now(),
      hourlyRate: map['hourlyRate'] != null ? (map['hourlyRate'] as num).toDouble() : 0.0,
      durationHours: map['durationHours'] != null ? (map['durationHours'] as num).toDouble() : 1.0,
      totalAmount: map['totalAmount'] != null ? (map['totalAmount'] as num).toDouble() : 0.0,
      isOnline: map['isOnline'] ?? true,
      status: parsedStatus,
      meetingRoomId: map['meetingRoomId'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'studentId': studentId,
      'studentName': studentName,
      'tutorId': tutorId,
      'tutorName': tutorName,
      'subject': subject,
      'dateTime': dateTime.toIso8601String(),
      'hourlyRate': hourlyRate,
      'durationHours': durationHours,
      'totalAmount': totalAmount,
      'isOnline': isOnline,
      'status': status.name,
      'meetingRoomId': meetingRoomId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  BookingModel copyWith({
    BookingStatus? status,
    String? meetingRoomId,
  }) {
    return BookingModel(
      bookingId: bookingId,
      studentId: studentId,
      studentName: studentName,
      tutorId: tutorId,
      tutorName: tutorName,
      subject: subject,
      dateTime: dateTime,
      hourlyRate: hourlyRate,
      durationHours: durationHours,
      totalAmount: totalAmount,
      isOnline: isOnline,
      status: status ?? this.status,
      meetingRoomId: meetingRoomId ?? this.meetingRoomId,
      timestamp: timestamp,
    );
  }
}
